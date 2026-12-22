import AuthenticationServices
import UIKit

/// 自动填充扩展的入口，由系统在用户点键盘上方的钥匙图标时创建。
///
/// 流程（解锁 → 读库 → 列表 → 返回）在 `AutofillFlowController` 里，这里只负责把结果
/// 交给 `extensionContext`。
class CredentialProviderViewController: ASCredentialProviderViewController,
  AutofillRequestHandling
{
  private let navigation = UINavigationController()
  private lazy var flow: AutofillFlowController = {
    let flow = AutofillFlowController(
      navigation: navigation, files: VaultFiles.appGroup(),
      cipherAvailable: SQLCipherLibrary.cipherVersion() != nil)
    flow.handler = self
    return flow
  }()

  override func viewDidLoad() {
    super.viewDidLoad()
    view.backgroundColor = .systemBackground

    addChild(navigation)
    navigation.view.translatesAutoresizingMaskIntoConstraints = false
    view.addSubview(navigation.view)
    NSLayoutConstraint.activate([
      navigation.view.topAnchor.constraint(equalTo: view.topAnchor),
      navigation.view.bottomAnchor.constraint(equalTo: view.bottomAnchor),
      navigation.view.leadingAnchor.constraint(equalTo: view.leadingAnchor),
      navigation.view.trailingAnchor.constraint(equalTo: view.trailingAnchor),
    ])
    navigation.didMove(toParent: self)
    flow.start()
  }

  /// 扩展界面被收起（系统关掉、用户下滑）：清零密钥。弹出的提示框和系统面容框不会触发。
  override func viewDidDisappear(_ animated: Bool) {
    super.viewDidDisappear(animated)
    if isBeingDismissed || isMovingFromParent || view.window == nil {
      flow.end()
    }
  }

  /// 用户从键盘上方打开扩展，要求列出可以填的条目。
  override func prepareCredentialList(for serviceIdentifiers: [ASCredentialServiceIdentifier]) {
    flow.kind = .password
    flow.serviceIdentifiers = serviceIdentifiers
  }

  /// 同上，光标在验证码输入框里。iOS 18 走这里；iOS 27 的 Safari 改走下面的“插入文字”。
  @available(iOS 18.0, *)
  override func prepareOneTimeCodeCredentialList(
    for serviceIdentifiers: [ASCredentialServiceIdentifier]
  ) {
    flow.kind = .oneTimeCode
    flow.serviceIdentifiers = serviceIdentifiers
  }

  /// 用户要插入一段文字：iOS 27 的 Safari 里点验证码框的钥匙键，或长按任意输入框选“自动填充”。
  /// 系统不说是哪个网站，也不说是什么框，所以只列验证码，不列密码，免得把密码填错地方。
  @available(iOS 18.0, *)
  override func prepareInterfaceForUserChoosingTextToInsert() {
    flow.kind = .oneTimeCode
    flow.insertsText = true
  }

  /// 用户点了键盘上方的建议，上一步要求了界面：解锁后直接填这一条。iOS 17 起密码和验证码
  /// 都走这里。
  @available(iOS 17.0, *)
  override func prepareInterfaceToProvideCredential(for credentialRequest: ASCredentialRequest) {
    if !flow.prepare(for: credentialRequest) { cancelRequest(with: .failed) }
  }

  @available(iOS 17.0, *)
  override func provideCredentialWithoutUserInteraction(
    for credentialRequest: ASCredentialRequest
  ) {
    cancelRequest(with: .userInteractionRequired)
  }

  /// iOS 16 及更早的系统只有密码，走下面两个。
  override func prepareInterfaceToProvideCredential(
    for credentialIdentity: ASPasswordCredentialIdentity
  ) {
    flow.requestedRecordId = credentialIdentity.recordIdentifier
    flow.serviceIdentifiers = [credentialIdentity.serviceIdentifier]
  }

  /// 用户直接点了系统给出的建议。没有界面就解不了锁，让系统改为打开扩展界面。
  override func provideCredentialWithoutUserInteraction(
    for credentialIdentity: ASPasswordCredentialIdentity
  ) {
    cancelRequest(with: .userInteractionRequired)
  }

  // MARK: - AutofillRequestHandling

  func completeRequest(with credential: LoginCredential) {
    extensionContext.completeRequest(
      withSelectedCredential: ASPasswordCredential(
        user: credential.username, password: credential.password),
      completionHandler: nil)
  }

  func completeRequest(withOneTimeCode code: String) {
    guard #available(iOS 18.0, *) else { return cancelRequest(with: .failed) }
    extensionContext.completeOneTimeCodeRequest(
      using: ASOneTimeCodeCredential(code: code), completionHandler: nil)
  }

  func completeRequest(withText text: String) {
    guard #available(iOS 18.0, *) else { return cancelRequest(with: .failed) }
    extensionContext.completeRequest(withTextToInsert: text, completionHandler: nil)
  }

  func cancelRequest(with code: ASExtensionError.Code) {
    extensionContext.cancelRequest(withError: ASExtensionError(code))
  }
}
