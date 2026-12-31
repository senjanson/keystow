import AuthenticationServices
import UIKit
import UIKit.UIGestureRecognizerSubclass

/// 把结果交还给系统。扩展里由 `CredentialProviderViewController` 转给 `extensionContext`，
/// 测试里换成假的。
protocol AutofillRequestHandling: AnyObject {
  func completeRequest(with credential: LoginCredential)
  func completeRequest(withOneTimeCode code: String)
  func completeRequest(withText text: String)
  func cancelRequest(with code: ASExtensionError.Code)
}

/// 扩展的整个流程：解锁 → 读库 → 列表 → 选中返回。
///
/// 密钥只在这里持有（`vault`）：选中返回、取消、扩展消失时都清零。结束之后才完成的解锁
/// （比如派生途中点了取消）直接清零，不再进列表。
final class AutofillFlowController {
  typealias LoginReader = (UnlockedVault, CredentialKind) throws -> [LoginEntry]
  typealias IdleLimitReader = (UnlockedVault) -> TimeInterval?

  let navigation: UINavigationController
  weak var handler: AutofillRequestHandling?
  /// 系统这次要的是密码还是验证码。
  var kind: CredentialKind = .password
  /// 系统要的是“插入一段文字”，不是填某种凭据：验证码要当成普通文字交回去。
  var insertsText = false
  var serviceIdentifiers: [ASCredentialServiceIdentifier] = []
  /// 用户点了键盘上方的某条建议：解锁后直接填这一条（找不到或解不开时退回列表）。
  var requestedRecordId: String?

  private let files: VaultFiles?
  private let cipherAvailable: Bool
  private let makeUnlocker: (VaultFiles) -> VaultUnlocker
  private let readLogins: LoginReader
  private let readIdleLimit: IdleLimitReader
  private let copyCode: (String) -> Void

  /// 解锁后多久没有操作就锁定，nil 表示不自动锁定。读到主 App 的设置之前用最短的。
  private var idleLimit: TimeInterval? = AutofillIdleLimit.shortest
  private var idleSince: UInt64 = 0
  private var idleTimer: Timer?
  private var foregroundObserver: NSObjectProtocol?

  private(set) var vault: UnlockedVault?
  private(set) var isFinished = false

  init(
    navigation: UINavigationController,
    files: VaultFiles?,
    cipherAvailable: Bool,
    makeUnlocker: @escaping (VaultFiles) -> VaultUnlocker = { VaultUnlocker(files: $0) },
    readLogins: @escaping LoginReader = { try VaultDatabase.readLogins(from: $0, kind: $1) },
    readIdleLimit: @escaping IdleLimitReader = {
      AutofillIdleLimit.limit(forSetting: VaultDatabase.readLockTimeout(from: $0))
    },
    copyCode: @escaping (String) -> Void = OneTimeCodeClipboard.copy
  ) {
    self.navigation = navigation
    self.files = files
    self.cipherAvailable = cipherAvailable
    self.makeUnlocker = makeUnlocker
    self.readLogins = readLogins
    self.readIdleLimit = readIdleLimit
    self.copyCode = copyCode
  }

  deinit {
    idleTimer?.invalidate()
    foregroundObserver.map(NotificationCenter.default.removeObserver)
  }

  func start() {
    navigation.view.addGestureRecognizer(
      TouchObserver { [weak self] in self?.noteActivity() })
    // 设备休眠时计时器不走，回到前台补查一次
    foregroundObserver = NotificationCenter.default.addObserver(
      forName: .NSExtensionHostWillEnterForeground, object: nil, queue: .main
    ) { [weak self] _ in
      _ = self?.lockIfIdle()
    }
    navigation.setViewControllers([makeUnlockScreen()], animated: false)
  }

  /// 用户点了键盘上方的某条建议（iOS 17 起系统用这种请求）。认不出的类型返回 false。
  @available(iOS 17.0, *)
  func prepare(for request: ASCredentialRequest) -> Bool {
    if request.type == .password {
      kind = .password
    } else if #available(iOS 18.0, *), request.type == .oneTimeCode {
      kind = .oneTimeCode
    } else {
      return false
    }
    requestedRecordId = request.credentialIdentity.recordIdentifier
    serviceIdentifiers = [request.credentialIdentity.serviceIdentifier]
    return true
  }

  /// 扩展消失或被系统收回：清零密钥（包括列表里的验证码密钥），之后到来的结果都丢掉。
  func end() {
    isFinished = true
    lockVault()
    for case let list as CredentialListViewController in navigation.viewControllers {
      list.stop()
    }
  }

  func cancel() {
    guard !isFinished else { return }
    end()
    handler?.cancelRequest(with: .userCanceled)
  }

  // MARK: - 解锁

  private func makeUnlockScreen(message: String? = nil, allowsAutomaticBiometrics: Bool = true)
    -> UIViewController
  {
    // 链接到的不是 SQLCipher 时打不开密码库；没有 App Group 权限时找不到密码库
    guard cipherAvailable, let files = files else {
      return MessageViewController(
        title: nil, message: AutofillStrings.vaultUnavailable,
        onCancel: { [weak self] in self?.cancel() })
    }
    let unlock = UnlockViewController(
      unlocker: makeUnlocker(files), initialMessage: message,
      allowsAutomaticBiometrics: allowsAutomaticBiometrics)
    unlock.onUnlock = { [weak self] vault in
      guard let self = self else { return vault.lock() }
      self.didUnlock(vault)
    }
    unlock.onCancel = { [weak self] in self?.cancel() }
    return unlock
  }

  func didUnlock(_ vault: UnlockedVault) {
    guard !isFinished else { return vault.lock() }
    lockVault()
    self.vault = vault
    idleLimit = AutofillIdleLimit.shortest
    noteActivity()
    loadLogins()
  }

  /// 回到解锁页。面容的 dbKey 打不开库、太久没操作时用，不自动弹面容，免得反复弹。
  private func relock(message: String?) {
    lockVault()
    navigation.setViewControllers(
      [makeUnlockScreen(message: message, allowsAutomaticBiometrics: false)], animated: true)
  }

  // MARK: - 没有操作时锁定

  /// 有操作：从现在起重新计时。
  func noteActivity() {
    guard vault != nil, !lockIfIdle() else { return }
    idleSince = AutofillIdleLimit.now()
    scheduleIdleTimer()
  }

  private func scheduleIdleTimer() {
    idleTimer?.invalidate()
    idleTimer = nil
    guard vault != nil, let limit = idleLimit else { return }
    let remaining = max(0, limit - AutofillIdleLimit.seconds(since: idleSince))
    let timer = Timer(timeInterval: remaining, repeats: false) { [weak self] _ in
      guard let self = self, !self.lockIfIdle() else { return }
      self.scheduleIdleTimer()
    }
    // 滚动时也要走
    RunLoop.main.add(timer, forMode: .common)
    idleTimer = timer
  }

  /// 已经超时就清零密钥、回到解锁页，返回 true。
  private func lockIfIdle() -> Bool {
    guard vault != nil, idleSince != 0, let limit = idleLimit,
      AutofillIdleLimit.seconds(since: idleSince) >= limit
    else {
      return false
    }
    (navigation.topViewController?.presentedViewController as? UIAlertController)?
      .dismiss(animated: false)
    (navigation.topViewController as? CredentialListViewController)?.stop()
    relock(message: nil)
    return true
  }

  // MARK: - 读库

  private func loadLogins() {
    guard let vault = vault else { return }
    navigation.setViewControllers(
      [MessageViewController.loading(onCancel: { [weak self] in self?.cancel() })],
      animated: true)

    let read = readLogins
    let readIdleLimit = self.readIdleLimit
    let kind = self.kind
    Task { @MainActor [weak self] in
      let (result, idleLimit) = await Task.detached(priority: .userInitiated) {
        () -> (Result<[LoginEntry], Error>, TimeInterval?) in
        let result = Result { try read(vault, kind) }
        // 没读成的不再开一次库：主 App 正在写时又要等到超时
        guard case .success = result else { return (result, AutofillIdleLimit.shortest) }
        return (result, readIdleLimit(vault))
      }.value
      // 等待期间取消了、扩展消失了，或者已经换了一把密钥
      guard let self = self, !self.isFinished, self.vault === vault else { return }
      self.idleLimit = idleLimit
      self.scheduleIdleTimer()
      switch result {
      case .success(let entries):
        if let id = self.requestedRecordId {
          self.requestedRecordId = nil
          // 建议是以前登记的，条目的网址后来可能改了：和这次的网站对不上就让用户自己选
          let domains = LoginMatcher.requestedDomains(self.serviceIdentifiers)
          if let entry = entries.first(where: { $0.id == id }),
            LoginMatcher.matches(urls: entry.urls, domains: domains),
            entry.totp != nil || (try? vault.credential(for: entry)) != nil
          {
            self.select(entry)
            return
          }
        }
        self.showList(entries)
      case .failure(let error):
        self.handleReadError(error as? VaultReadError ?? .failed(-1), vault: vault)
      }
    }
  }

  private func handleReadError(_ error: VaultReadError, vault: UnlockedVault) {
    switch error {
    case .wrongKey where vault.method == .biometrics:
      relock(message: AutofillStrings.biometricDatabaseKeyOutdated)
    case .wrongKey, .damaged:
      // 主密码核对过验证块却打不开库：密钥记录和库不配套，要主 App 处理
      showMessage(AutofillStrings.vaultDamaged, retry: false)
    case .busy:
      showMessage(AutofillStrings.vaultBusy, retry: true)
    case .needsMainApp:
      showMessage(AutofillStrings.vaultNeedsMainApp, retry: true)
    case .databaseMissing:
      showMessage(AutofillStrings.vaultMissing, retry: false)
    case .cipherUnavailable:
      showMessage(AutofillStrings.vaultUnavailable, retry: false)
    case .failed:
      showMessage(AutofillStrings.readFailed, retry: true)
    }
  }

  /// 出错提示。能重试的留着密钥，点“重试”再读一次；不能重试的清零。
  private func showMessage(_ message: String, retry: Bool) {
    if !retry { lockVault() }
    let screen = MessageViewController(
      title: nil, message: message,
      actionTitle: retry ? AutofillStrings.tryAgain : nil,
      onAction: retry ? { [weak self] in self?.loadLogins() } : nil,
      onCancel: { [weak self] in self?.cancel() })
    navigation.setViewControllers([screen], animated: true)
  }

  // MARK: - 列表和返回

  private func showList(_ entries: [LoginEntry]) {
    let domains = LoginMatcher.requestedDomains(serviceIdentifiers)
    let list = CredentialListViewController(
      list: LoginList(entries: entries, domains: domains), domains: domains, kind: kind)
    list.onSelect = { [weak self] entry in self?.select(entry) }
    list.onCancel = { [weak self] in self?.cancel() }
    list.onActivity = { [weak self] in self?.noteActivity() }
    navigation.setViewControllers([list], animated: true)
  }

  func select(_ entry: LoginEntry) {
    guard !isFinished, !lockIfIdle(), let vault = vault else { return }
    if kind == .oneTimeCode, let totp = entry.totp {
      // 点下这一刻重新算，不用列表上显示的
      let code = totp.code(atMilliseconds: Date.nowMilliseconds)
      end()
      if insertsText {
        handler?.completeRequest(withText: code)
      } else {
        handler?.completeRequest(withOneTimeCode: code)
      }
      return
    }
    let credential: LoginCredential
    do {
      credential = try vault.credential(for: entry)
    } catch {
      let alert = UIAlertController(
        title: nil, message: AutofillStrings.credentialUnavailable, preferredStyle: .alert)
      alert.addAction(UIAlertAction(title: AutofillStrings.ok, style: .default))
      navigation.topViewController?.present(alert, animated: true)
      return
    }
    if let files = files, AutofillOptions.read(from: files).copyOneTimeCode,
      let code = vault.currentOneTimeCode(for: entry)
    {
      copyCode(code)
    }
    end()
    handler?.completeRequest(with: credential)
  }

  private func lockVault() {
    vault?.lock()
    vault = nil
    idleSince = 0
    idleTimer?.invalidate()
    idleTimer = nil
  }
}

/// 扩展里没有操作多久锁定，和主 App 前台的规则一致（lock_timeout.dart 的
/// `foregroundIdleLimit`）：0 是不自动锁定，其他值最短 30 秒，读不到按 30 秒。
enum AutofillIdleLimit {
  static let shortest: TimeInterval = 30

  static func limit(forSetting seconds: Int64?) -> TimeInterval? {
    guard let seconds = seconds else { return shortest }
    return seconds == 0 ? nil : max(shortest, TimeInterval(seconds))
  }

  /// 单调时钟，改系统时间不影响，设备休眠时也走。
  static func now() -> UInt64 { clock_gettime_nsec_np(CLOCK_MONOTONIC_RAW) }

  static func seconds(since start: UInt64) -> TimeInterval {
    TimeInterval(now() - start) / 1_000_000_000
  }
}

/// 只看有没有触摸，不拦下面的按钮和滚动。
private final class TouchObserver: UIGestureRecognizer {
  private let onTouch: () -> Void

  init(onTouch: @escaping () -> Void) {
    self.onTouch = onTouch
    super.init(target: nil, action: nil)
    cancelsTouchesInView = false
    delaysTouchesEnded = false
  }

  override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent) {
    onTouch()
    state = .failed
  }
}

/// 一段说明加取消按钮，可选一个操作按钮（重试）或转圈：不能解锁、读库出错、正在读库。
final class MessageViewController: UIViewController {
  private let message: String
  private let actionTitle: String?
  private let onAction: (() -> Void)?
  private let onCancel: () -> Void
  private let showsSpinner: Bool

  init(
    title: String?, message: String, actionTitle: String? = nil, onAction: (() -> Void)? = nil,
    showsSpinner: Bool = false, onCancel: @escaping () -> Void
  ) {
    self.message = message
    self.actionTitle = actionTitle
    self.onAction = onAction
    self.showsSpinner = showsSpinner
    self.onCancel = onCancel
    super.init(nibName: nil, bundle: nil)
    self.title = title
  }

  static func loading(onCancel: @escaping () -> Void) -> MessageViewController {
    MessageViewController(
      title: nil, message: AutofillStrings.loading, showsSpinner: true, onCancel: onCancel)
  }

  @available(*, unavailable)
  required init?(coder: NSCoder) {
    fatalError("init(coder:) is not supported")
  }

  override func viewDidLoad() {
    super.viewDidLoad()
    view.backgroundColor = KeywallColors.bg
    navigationItem.leftBarButtonItem = UIBarButtonItem(
      systemItem: .cancel,
      primaryAction: UIAction { [weak self] _ in self?.onCancel() })
    navigationItem.largeTitleDisplayMode = .never
    KeywallStyle.apply(
      to: navigationItem, ground: KeywallColors.bg, ink: KeywallColors.textPrimary)

    let label = UILabel()
    KeywallStyle.style(
      label, font: KeywallFont.scaled(17, .semibold, .body), color: KeywallColors.textPrimary)
    label.textAlignment = .center
    label.text = message

    var arranged: [UIView] = []
    if showsSpinner {
      let spinner = UIActivityIndicatorView(style: .medium)
      spinner.color = KeywallColors.textTertiary
      spinner.startAnimating()
      arranged.append(spinner)
    }
    arranged.append(label)
    if let actionTitle = actionTitle, let onAction = onAction {
      var config = UIButton.Configuration.plain()
      config.title = actionTitle
      let button = UIButton(configuration: config, primaryAction: UIAction { _ in onAction() })
      KeywallStyle.style(
        button, fill: KeywallColors.strongFill, foreground: KeywallColors.onStrongFill)
      button.heightAnchor.constraint(greaterThanOrEqualToConstant: 56).isActive = true
      arranged.append(button)
    }

    let stack = UIStackView(arrangedSubviews: arranged)
    stack.axis = .vertical
    stack.spacing = 20
    stack.translatesAutoresizingMaskIntoConstraints = false

    let scrollView = UIScrollView()
    scrollView.translatesAutoresizingMaskIntoConstraints = false
    view.addSubview(scrollView)
    scrollView.addSubview(stack)
    NSLayoutConstraint.activate([
      scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
      scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
      scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
      scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
      stack.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor, constant: 48),
      stack.bottomAnchor.constraint(
        equalTo: scrollView.contentLayoutGuide.bottomAnchor, constant: -24),
      stack.leadingAnchor.constraint(
        equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 24),
      stack.trailingAnchor.constraint(
        equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -24),
    ])
    UIAccessibility.post(notification: .screenChanged, argument: label)
  }
}
