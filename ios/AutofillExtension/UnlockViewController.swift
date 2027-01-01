import LocalAuthentication
import UIKit

/// 解锁界面：主密码输入框、解锁按钮、面容按钮、错误和等待提示。样子照主 App 的锁屏：
/// 上面一面钥匙墙，下面是标题和解锁区，键盘弹出时墙往上让位。
///
/// 进来时如果主 App 开过面容解锁，会自动弹一次面容；取消或失败后留在主密码。
/// 面容拿到的密钥打不开库时，流程会带着说明重新进来，这时不自动弹面容，免得反复弹。
/// 输错太多次时显示倒计时，倒计时结束前不能再试主密码，面容不受限制。
/// 第一次在这里用面容要先输一次主密码，说明里会写清楚。
/// 点了取消之后，还在跑的解锁结束时直接清零密钥，不再回调 `onUnlock`。
final class UnlockViewController: UIViewController, UITextFieldDelegate {
  var onUnlock: ((UnlockedVault) -> Void)?
  var onCancel: (() -> Void)?

  private let unlocker: VaultUnlocker

  private let scrollView = UIScrollView()
  private let wallView = KeyWallView()
  private let titleLabel = UILabel()
  private let messageLabel = UILabel()
  private let passwordField = UITextField()
  private let fieldBox = UIView()
  private let statusLabel = UILabel()
  private let statusIcon = UIImageView()
  private let statusBox = UIView()
  private let unlockButton = UIButton(type: .system)
  private let biometricButton = UIButton(type: .system)

  private var busy = false
  private var blockedByMainApp = false
  private var waitTimer: Timer?
  private var autoBiometricTried = false
  private let initialMessage: String?
  private let allowsAutomaticBiometrics: Bool
  private(set) var isCancelled = false

  private lazy var remainingFormatter: DateComponentsFormatter = {
    let formatter = DateComponentsFormatter()
    formatter.allowedUnits = [.minute, .second]
    formatter.unitsStyle = .full
    formatter.maximumUnitCount = 2
    return formatter
  }()

  init(
    unlocker: VaultUnlocker, initialMessage: String? = nil,
    allowsAutomaticBiometrics: Bool = true
  ) {
    self.unlocker = unlocker
    self.initialMessage = initialMessage
    self.allowsAutomaticBiometrics = allowsAutomaticBiometrics
    super.init(nibName: nil, bundle: nil)
  }

  @available(*, unavailable)
  required init?(coder: NSCoder) {
    fatalError("init(coder:) is not supported")
  }

  deinit {
    waitTimer?.invalidate()
  }

  override func viewDidLoad() {
    super.viewDidLoad()
    view.backgroundColor = KeywallColors.lockGround
    navigationItem.leftBarButtonItem = UIBarButtonItem(
      systemItem: .cancel,
      primaryAction: UIAction { [weak self] _ in self?.cancel() })
    navigationItem.largeTitleDisplayMode = .never
    KeywallStyle.apply(
      to: navigationItem, ground: nil, ink: KeywallColors.lockInk)
    buildLayout()
    refreshState()
    if let message = initialMessage, !blockedByMainApp, !isWaiting {
      setStatus(message, announce: true)
    }
  }

  /// 用户点了取消。
  func cancel() {
    isCancelled = true
    stopWaitCountdown()
    onCancel?()
  }

  override func viewDidAppear(_ animated: Bool) {
    super.viewDidAppear(animated)
    if allowsAutomaticBiometrics, !autoBiometricTried, !blockedByMainApp,
      !biometricButton.isHidden
    {
      autoBiometricTried = true
      unlockWithBiometrics()
    } else if passwordField.isEnabled {
      passwordField.becomeFirstResponder()
    }
  }

  override func viewWillDisappear(_ animated: Bool) {
    super.viewWillDisappear(animated)
    waitTimer?.invalidate()
    waitTimer = nil
  }

  // MARK: - 布局

  private func buildLayout() {
    KeywallStyle.style(
      titleLabel, font: KeywallFont.scaled(40, .black, .largeTitle, maximum: 56),
      color: KeywallColors.lockInk)
    titleLabel.text = AutofillStrings.unlockTitle
    titleLabel.accessibilityTraits = .header

    KeywallStyle.style(
      messageLabel, font: KeywallFont.scaled(17, .semibold, .body), color: KeywallColors.lockInk)

    buildPasswordField()
    buildBiometricButton()
    buildStatus()

    // 面容是主按钮，放在输入框上面
    let panel = UIStackView(arrangedSubviews: [
      titleLabel, messageLabel, biometricButton, fieldBox, statusBox,
    ])
    panel.axis = .vertical
    panel.spacing = 10
    panel.setCustomSpacing(4, after: titleLabel)
    panel.setCustomSpacing(14, after: messageLabel)
    panel.translatesAutoresizingMaskIntoConstraints = false

    wallView.translatesAutoresizingMaskIntoConstraints = false
    scrollView.translatesAutoresizingMaskIntoConstraints = false
    scrollView.keyboardDismissMode = .interactive
    scrollView.alwaysBounceVertical = true
    view.clipsToBounds = true
    view.addSubview(wallView)
    view.addSubview(scrollView)
    scrollView.addSubview(panel)

    let content = scrollView.contentLayoutGuide
    let frame = scrollView.frameLayoutGuide
    let fillWidth = panel.widthAnchor.constraint(equalTo: frame.widthAnchor, constant: -48)
    fillWidth.priority = .defaultHigh
    NSLayoutConstraint.activate([
      scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
      scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
      scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
      // 键盘弹出时内容跟着上移，按钮不被挡住
      scrollView.bottomAnchor.constraint(equalTo: view.keyboardLayoutGuide.topAnchor),

      // 内容不够高时贴着底边，把上面让给钥匙墙；超出时可以滚动
      content.widthAnchor.constraint(equalTo: frame.widthAnchor),
      content.heightAnchor.constraint(greaterThanOrEqualTo: frame.heightAnchor),
      panel.topAnchor.constraint(greaterThanOrEqualTo: content.topAnchor, constant: 12),
      panel.bottomAnchor.constraint(equalTo: content.bottomAnchor, constant: -16),
      // iPhone Duo 的状态栏竖在一侧，左右安全区不对称
      panel.centerXAnchor.constraint(equalTo: view.safeAreaLayoutGuide.centerXAnchor),
      panel.widthAnchor.constraint(lessThanOrEqualToConstant: 480),
      panel.widthAnchor.constraint(
        lessThanOrEqualTo: view.safeAreaLayoutGuide.widthAnchor, constant: -48),
      fillWidth,

      // 墙的底边跟着标题走，超出屏幕顶边的部分裁掉
      wallView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
      wallView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
      wallView.bottomAnchor.constraint(equalTo: panel.topAnchor),
      wallView.heightAnchor.constraint(equalTo: view.heightAnchor),
    ])
  }

  private func buildPasswordField() {
    passwordField.borderStyle = .none
    passwordField.font = KeywallFont.scaled(17, .semibold, .body)
    passwordField.adjustsFontForContentSizeCategory = true
    passwordField.textColor = KeywallColors.lockOnField
    passwordField.tintColor = KeywallColors.lockOnField
    passwordField.attributedPlaceholder = NSAttributedString(
      string: AutofillStrings.passwordPlaceholder,
      attributes: [.foregroundColor: KeywallColors.lockHint])
    passwordField.isSecureTextEntry = true
    passwordField.autocapitalizationType = .none
    passwordField.autocorrectionType = .no
    passwordField.spellCheckingType = .no
    passwordField.smartDashesType = .no
    passwordField.smartQuotesType = .no
    passwordField.returnKeyType = .go
    passwordField.enablesReturnKeyAutomatically = true
    passwordField.delegate = self
    passwordField.addAction(
      UIAction { [weak self] _ in self?.updateButtons() }, for: .editingChanged)

    // 和主 App 一样，解锁按钮是输入框行尾的箭头，名字留给读屏和长按放大
    unlockButton.configuration = .plain()
    unlockButton.configuration?.image = UIImage(
      systemName: "arrow.forward",
      withConfiguration: UIImage.SymbolConfiguration(pointSize: 17, weight: .bold))
    unlockButton.configuration?.contentInsets = .zero
    KeywallStyle.style(
      unlockButton, fill: KeywallColors.lockFieldButton,
      foreground: KeywallColors.lockOnFieldButton, cornerRadius: 14)
    unlockButton.accessibilityLabel = AutofillStrings.unlockButton
    unlockButton.showsLargeContentViewer = true
    unlockButton.largeContentTitle = AutofillStrings.unlockButton
    unlockButton.addInteraction(UILargeContentViewerInteraction())
    unlockButton.addAction(
      UIAction { [weak self] _ in self?.unlockWithPassword() }, for: .touchUpInside)

    fieldBox.backgroundColor = KeywallColors.lockField
    fieldBox.layer.cornerRadius = 20
    fieldBox.layer.cornerCurve = .continuous
    for child in [passwordField, unlockButton] {
      child.translatesAutoresizingMaskIntoConstraints = false
      fieldBox.addSubview(child)
    }
    NSLayoutConstraint.activate([
      passwordField.heightAnchor.constraint(greaterThanOrEqualToConstant: 60),
      passwordField.topAnchor.constraint(equalTo: fieldBox.topAnchor),
      passwordField.bottomAnchor.constraint(equalTo: fieldBox.bottomAnchor),
      passwordField.leadingAnchor.constraint(equalTo: fieldBox.leadingAnchor, constant: 20),
      unlockButton.leadingAnchor.constraint(equalTo: passwordField.trailingAnchor, constant: 8),
      unlockButton.trailingAnchor.constraint(equalTo: fieldBox.trailingAnchor, constant: -8),
      unlockButton.centerYAnchor.constraint(equalTo: fieldBox.centerYAnchor),
      unlockButton.widthAnchor.constraint(equalToConstant: 44),
      unlockButton.heightAnchor.constraint(equalToConstant: 44),
    ])
  }

  private func buildBiometricButton() {
    var biometricConfig = UIButton.Configuration.plain()
    biometricConfig.imagePadding = 10
    biometricConfig.contentInsets = NSDirectionalEdgeInsets(
      top: 8, leading: 16, bottom: 8, trailing: 16)
    biometricConfig.titleAlignment = .center
    switch unlocker.biometryType {
    case .touchID:
      biometricConfig.title = AutofillStrings.useTouchID
      biometricConfig.image = UIImage(systemName: "touchid")
    default:
      biometricConfig.title = AutofillStrings.useFaceID
      biometricConfig.image = UIImage(systemName: "faceid")
    }
    biometricButton.configuration = biometricConfig
    KeywallStyle.style(
      biometricButton, fill: KeywallColors.lockButton, foreground: KeywallColors.lockOnButton)
    biometricButton.heightAnchor.constraint(greaterThanOrEqualToConstant: 60).isActive = true
    biometricButton.addAction(
      UIAction { [weak self] _ in self?.unlockWithBiometrics() }, for: .touchUpInside)
  }

  /// 错误和倒计时单独垫一块浅黄底，直接写在朱红上不够醒目。
  private func buildStatus() {
    // 倒计时每秒变，数字等宽才不会让后面的字左右晃
    KeywallStyle.style(
      statusLabel,
      font: UIFontMetrics(forTextStyle: .subheadline).scaledFont(
        for: .monospacedDigitSystemFont(ofSize: 14, weight: .semibold)),
      color: KeywallColors.onNoticeFill)
    statusIcon.tintColor = KeywallColors.onNoticeFill
    statusIcon.preferredSymbolConfiguration = UIImage.SymbolConfiguration(
      textStyle: .subheadline, scale: .large)
    statusIcon.isAccessibilityElement = false
    statusIcon.setContentHuggingPriority(.required, for: .horizontal)
    statusIcon.setContentCompressionResistancePriority(.required, for: .horizontal)

    let row = UIStackView(arrangedSubviews: [statusIcon, statusLabel])
    row.spacing = 10
    row.alignment = .center
    row.translatesAutoresizingMaskIntoConstraints = false
    statusBox.backgroundColor = KeywallColors.noticeFill
    statusBox.layer.cornerRadius = 16
    statusBox.layer.cornerCurve = .continuous
    statusBox.addSubview(row)
    NSLayoutConstraint.activate([
      row.topAnchor.constraint(equalTo: statusBox.topAnchor, constant: 10),
      row.bottomAnchor.constraint(equalTo: statusBox.bottomAnchor, constant: -10),
      row.leadingAnchor.constraint(equalTo: statusBox.leadingAnchor, constant: 14),
      row.trailingAnchor.constraint(equalTo: statusBox.trailingAnchor, constant: -14),
    ])
    statusBox.isHidden = true
  }

  override func viewDidLayoutSubviews() {
    super.viewDidLayoutSubviews()
    wallView.visibleHeight = wallView.frame.maxY - view.safeAreaInsets.top
  }

  override func traitCollectionDidChange(_ previous: UITraitCollection?) {
    super.traitCollectionDidChange(previous)
    updateFieldBorder()
  }

  /// 有提示时给输入框描边。图层的颜色不会跟着明暗变，切换时要重新取一次。
  private func updateFieldBorder() {
    fieldBox.layer.borderWidth = statusBox.isHidden ? 0 : 2
    fieldBox.layer.borderColor =
      KeywallColors.lockFieldAlert.resolvedColor(with: traitCollection).cgColor
  }

  // MARK: - 状态

  /// 重新看能不能解锁、要不要等、有没有面容。
  private func refreshState() {
    if let error = unlocker.checkKeyRecord() {
      showNeedsMainApp(error)
      return
    }
    blockedByMainApp = false
    biometricButton.isHidden = !unlocker.canUseBiometrics()
    messageLabel.text =
      unlocker.needsPasswordBeforeBiometrics()
      ? AutofillStrings.unlockFirstTimeMessage : AutofillStrings.unlockMessage
    if let wait = unlocker.passwordWaitRemaining() {
      startWaitCountdown(wait)
    } else {
      updateButtons()
    }
  }

  private func showNeedsMainApp(_ error: VaultKeyRecordError) {
    blockedByMainApp = true
    stopWaitCountdown()
    switch error {
    case .missing: messageLabel.text = AutofillStrings.needsMainAppMissing
    case .pending: messageLabel.text = AutofillStrings.needsMainAppPending
    case .unreadable, .malformed: messageLabel.text = AutofillStrings.needsMainAppDamaged
    }
    passwordField.text = nil
    passwordField.resignFirstResponder()
    passwordField.isHidden = true
    fieldBox.isHidden = true
    unlockButton.isHidden = true
    biometricButton.isHidden = true
    setStatus(nil)
    UIAccessibility.post(notification: .screenChanged, argument: messageLabel)
  }

  private var isWaiting: Bool { waitTimer != nil }

  private func updateButtons() {
    let canUsePassword = !busy && !blockedByMainApp && !isWaiting
    passwordField.isEnabled = canUsePassword
    unlockButton.isEnabled = canUsePassword && !(passwordField.text ?? "").isEmpty
    biometricButton.isEnabled = !busy && !blockedByMainApp

    var config = unlockButton.configuration
    config?.showsActivityIndicator = busy
    unlockButton.configuration = config
  }

  private func setStatus(_ text: String?, announce: Bool = false, waiting: Bool = false) {
    statusLabel.text = text
    statusBox.isHidden = text == nil
    statusIcon.image = UIImage(systemName: waiting ? "timer" : "exclamationmark.circle")
    updateFieldBorder()
    if announce, let text = text {
      UIAccessibility.post(notification: .announcement, argument: text)
    }
  }

  private func startWaitCountdown(_ remaining: TimeInterval) {
    stopWaitCountdown()
    passwordField.text = nil
    passwordField.resignFirstResponder()
    let deadline = Date().addingTimeInterval(remaining)
    showRemaining(remaining, announce: true)
    let timer = Timer(timeInterval: 1, repeats: true) { [weak self] _ in
      guard let self = self else { return }
      let left = deadline.timeIntervalSinceNow
      if left <= 0 {
        // 以文件为准再核对一次：主 App 期间可能又记了一次失败，或者已经解锁清掉了
        self.stopWaitCountdown()
        if let wait = self.unlocker.passwordWaitRemaining() {
          self.startWaitCountdown(wait)
        } else {
          self.setStatus(nil)
          self.updateButtons()
        }
      } else {
        self.showRemaining(left, announce: false)
      }
    }
    RunLoop.main.add(timer, forMode: .common)
    waitTimer = timer
    updateButtons()
  }

  private func stopWaitCountdown() {
    waitTimer?.invalidate()
    waitTimer = nil
  }

  private func showRemaining(_ remaining: TimeInterval, announce: Bool) {
    let seconds = max(1, remaining.rounded(.up))
    let text = remainingFormatter.string(from: seconds) ?? "\(Int(seconds))s"
    setStatus(AutofillStrings.throttled(text), announce: announce, waiting: true)
  }

  // MARK: - 解锁

  func textFieldShouldReturn(_ textField: UITextField) -> Bool {
    unlockWithPassword()
    return false
  }

  private func unlockWithPassword() {
    guard !busy, !blockedByMainApp, !isWaiting,
      let password = passwordField.text, !password.isEmpty
    else { return }
    busy = true
    setStatus(nil)
    updateButtons()

    Task { @MainActor [weak self] in
      guard let self = self else { return }
      let outcome = await self.unlocker.unlock(password: password)
      self.busy = false
      if self.isCancelled {
        if case .unlocked(let vault) = outcome { vault.lock() }
        return
      }
      switch outcome {
      case .unlocked(let vault):
        self.passwordField.text = nil
        self.updateButtons()
        self.onUnlock?(vault)
      case .wrongPassword(let retryAfter):
        self.passwordField.text = nil
        if let retryAfter = retryAfter {
          self.startWaitCountdown(retryAfter)
        } else {
          self.setStatus(AutofillStrings.wrongPassword, announce: true)
          self.updateButtons()
          self.passwordField.becomeFirstResponder()
        }
      case .throttled(let retryAfter):
        self.startWaitCountdown(retryAfter)
      case .needsMainApp(let error):
        self.showNeedsMainApp(error)
      case .failed:
        self.setStatus(AutofillStrings.unlockFailed, announce: true)
        self.updateButtons()
      }
    }
  }

  private func unlockWithBiometrics() {
    guard !busy, !blockedByMainApp else { return }
    busy = true
    passwordField.resignFirstResponder()
    updateButtons()

    Task { @MainActor [weak self] in
      guard let self = self else { return }
      let outcome = await self.unlocker.unlockWithBiometrics(
        reason: AutofillStrings.biometricReason,
        fallbackTitle: AutofillStrings.biometricFallback)
      self.busy = false
      if self.isCancelled {
        if case .unlocked(let vault) = outcome { vault.lock() }
        return
      }
      switch outcome {
      case .unlocked(let vault):
        self.stopWaitCountdown()
        self.updateButtons()
        self.onUnlock?(vault)
        return
      case .unavailable:
        self.biometricButton.isHidden = !self.unlocker.canUseBiometrics()
      case .cancelled:
        break
      case .keyMismatch:
        self.setStatus(AutofillStrings.biometricKeyMismatch, announce: true)
      case .needsMainApp(let error):
        self.showNeedsMainApp(error)
        return
      case .failed:
        self.setStatus(AutofillStrings.unlockFailed, announce: true)
      }
      self.updateButtons()
      if self.passwordField.isEnabled {
        self.passwordField.becomeFirstResponder()
      }
    }
  }
}
