import Flutter
import UIKit

/// UIScene 生命周期的场景代理（Flutter 3.44 模板写法）。iOS 27 起没有采用 UIScene
/// 的 App 启动即被系统终止。
class SceneDelegate: FlutterSceneDelegate {
  override func scene(
    _ scene: UIScene,
    willConnectTo session: UISceneSession,
    options connectionOptions: UIScene.ConnectionOptions
  ) {
    super.scene(scene, willConnectTo: session, options: connectionOptions)
    PostureChannel.shared.scene = scene as? UIWindowScene
  }
}

/// iPhone Duo 的折痕在哪、摄像头和状态栏占了哪几块，给 Flutter 排版用
/// （Dart 那边是 core/layout/duo_layout.dart）。
///
/// 每一块是 `[左, 上, 宽, 高]`，单位是点。`fold` 只在半开时有；iOS 27.1 以前整个是空。
final class PostureChannel {
  static let shared = PostureChannel()

  weak var scene: UIWindowScene?
  private var channel: FlutterMethodChannel?
  private weak var watched: UIView?
  private var last: NSDictionary?

  static func register(binaryMessenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(
      name: "com.sen.password_vault/posture", binaryMessenger: binaryMessenger)
    shared.channel = channel
    channel.setMethodCallHandler { call, result in
      guard call.method == "read" else { return result(FlutterMethodNotImplemented) }
      // 刚转屏时系统还没排好，等这一轮跑完再读；转屏动画结束后再看一次
      DispatchQueue.main.async {
        shared.watch()
        shared.last = shared.read()
        result(shared.last)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { shared.push() }
      }
    }
  }

  private var view: UIView? { scene?.windows.first?.rootViewController?.view }

  private func watch() {
    guard #available(iOS 27.1, *), let view, watched !== view else { return }
    watched = view
    view.addInteraction(UIHingeInteraction { [weak self] _, _ in
      self?.push()
      DispatchQueue.main.async { self?.push() }
    })
  }

  private func push() {
    let now = read()
    guard now != last else { return }
    last = now
    channel?.invokeMethod("changed", arguments: now)
  }

  private func read() -> NSDictionary? {
    guard #available(iOS 27.1, *), let view else { return nil }
    func box(_ r: CGRect) -> [Double] { [r.minX, r.minY, r.width, r.height].map(Double.init) }
    let result = NSMutableDictionary()
    result["covered"] = view.reservedRegions(kind: .occlusion).filter { $0.isActive }.map { box($0.frame) }
    if let fold = view.reservedRegions(kind: .division).first(where: { $0.isActive })?.frame, !fold.isEmpty {
      result["fold"] = box(fold)
    }
    return result
  }
}
