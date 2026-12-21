import LocalAuthentication
import UIKit

/// 解锁界面：主密码输入框、解锁按钮、面容按钮、错误和等待提示。
///
/// 进来时如果主 App 开过面容解锁，会自动弹一次面容；取消或失败后留在主密码。
/// 面容拿到的密钥打不开库时，流程会带着说明重新进来，这时不自动弹面容，免得反复弹。
/// 输错太多次时显示倒计时，倒计时结束前不能再试主密码，面容不受限制。
/// 点了取消之后，还在跑的解锁结束时直接清零密钥，不再回调 `onUnlock`。
final class UnlockViewController: UIViewController, UITextFieldDelegate {
  var onUnlock: ((UnlockedVault) -> Void)?
  var onCancel: (() -> Void)?

  private let unlocker: VaultUnlocker

  private let scrollView = UIScrollView()
  private let iconView = UIImageView()
  private let titleLabel = UILabel()
  private let messageLabel = UILabel()
  private let passwordField = UITextField()
  private let statusLabel = UILabel()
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
    view.backgroundColor = .systemBackground
    navigationItem.leftBarButtonItem = UIBarButtonItem(
      systemItem: .cancel,
      primaryAction: UIAction { [weak self] _ in self?.cancel() })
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
    let symbolConfig = UIImage.SymbolConfiguration(textStyle: .largeTitle)
    iconView.image = UIImage(systemName: "lock.fill", withConfiguration: symbolConfig)
    iconView.tintColor = .tintColor
    iconView.contentMode = .scaleAspectFit
    iconView.adjustsImageSizeForAccessibilityContentSizeCategory = true
    iconView.isAccessibilityElement = false

    configure(titleLabel, style: .title2, color: .label)
    // 加粗后仍跟随动态字体
    titleLabel.font = UIFontMetrics(forTextStyle: .title2).scaledFont(
      for: .systemFont(ofSize: 22, weight: .bold))
    titleLabel.text = AutofillStrings.unlockTitle
    titleLabel.accessibilityTraits = .header

    configure(messageLabel, style: .subheadline, color: .secondaryLabel)
    messageLabel.text = AutofillStrings.unlockMessage

    passwordField.borderStyle = .roundedRect
    passwordField.font = .preferredFont(forTextStyle: .body)
    passwordField.adjustsFontForContentSizeCategory = true
    passwordField.placeholder = AutofillStrings.passwordPlaceholder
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

    configure(statusLabel, style: .footnote, color: .systemRed)
    statusLabel.isHidden = true

    var unlockConfig = UIButton.Configuration.filled()
    unlockConfig.title = AutofillStrings.unlockButton
    unlockConfig.buttonSize = .large
    unlockButton.configuration = unlockConfig
    unlockButton.addAction(
      UIAction { [weak self] _ in self?.unlockWithPassword() }, for: .touchUpInside)

    var biometricConfig = UIButton.Configuration.plain()
    biometricConfig.buttonSize = .large
    biometricConfig.imagePadding = 8
    switch unlocker.biometryType {
    case .touchID:
      biometricConfig.title = AutofillStrings.useTouchID
      biometricConfig.image = UIImage(systemName: "touchid")
    default:
      biometricConfig.title = AutofillStrings.useFaceID
      biometricConfig.image = UIImage(systemName: "faceid")
    }
    biometricButton.configuration = biometricConfig
    biometricButton.addAction(
      UIAction { [weak self] _ in self?.unlockWithBiometrics() }, for: .touchUpInside)

    let stack = UIStackView(arrangedSubviews: [
      iconView, titleLabel, messageLabel, passwordField, statusLabel, unlockButton,
      biometricButton,
    ])
    stack.axis = .vertical
    stack.spacing = 16
    stack.setCustomSpacing(8, after: titleLabel)
    stack.setCustomSpacing(24, after: messageLabel)
    stack.setCustomSpacing(8, after: passwordField)
    stack.translatesAutoresizingMaskIntoConstraints = false

    scrollView.translatesAutoresizingMaskIntoConstraints = false
    scrollView.keyboardDismissMode = .interactive
    scrollView.alwaysBounceVertical = true
    view.addSubview(scrollView)
    scrollView.addSubview(stack)

    let content = scrollView.contentLayoutGuide
    let frame = scrollView.frameLayoutGuide
    NSLayoutConstraint.activate([
      scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
      scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
      scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
      // 键盘弹出时内容跟着上移，按钮不被挡住
      scrollView.bottomAnchor.constraint(equalTo: view.keyboardLayoutGuide.topAnchor),

      stack.topAnchor.constraint(equalTo: content.topAnchor, constant: 32),
      stack.bottomAnchor.constraint(equalTo: content.bottomAnchor, constant: -24),
      stack.leadingAnchor.constraint(equalTo: frame.leadingAnchor, constant: 24),
      stack.trailingAnchor.constraint(equalTo: frame.trailingAnchor, constant: -24),
      passwordField.heightAnchor.constraint(greaterThanOrEqualToConstant: 44),
    ])
  }

  private func configure(_ label: UILabel, style: UIFont.TextStyle, color: UIColor) {
    label.font = .preferredFont(forTextStyle: style)
    label.adjustsFontForContentSizeCategory = true
    label.textColor = color
    label.textAlignment = .center
    label.numberOfLines = 0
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
    messageLabel.textColor = .label
    passwordField.text = nil
    passwordField.resignFirstResponder()
    passwordField.isHidden = true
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

  private func setStatus(_ text: String?, announce: Bool = false) {
    statusLabel.text = text
    statusLabel.isHidden = text == nil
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
    setStatus(AutofillStrings.throttled(text), announce: announce)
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
