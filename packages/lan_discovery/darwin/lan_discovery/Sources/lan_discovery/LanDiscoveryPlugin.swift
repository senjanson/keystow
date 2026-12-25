import Foundation
import dnssd

#if os(iOS)
  import Flutter
#else
  import FlutterMacOS
#endif

/// 用系统的 Bonjour 广播和查找设备。连接由 Dart 的 Socket 建立，这里不碰数据。
///
/// 直接用 dns_sd，不用 NetService（已弃用，没有权限时不报错）和 NWListener
/// （只能广播自己监听的端口，而监听在 Dart 那边）。
public class LanDiscoveryPlugin: NSObject, FlutterPlugin {
  private let channel: FlutterMethodChannel
  private var registration: DNSServiceRef?
  private var browser: DNSServiceRef?
  private var lookups: [String: Lookup] = [:]

  init(channel: FlutterMethodChannel) {
    self.channel = channel
  }

  public static func register(with registrar: FlutterPluginRegistrar) {
    #if os(iOS)
      let messenger = registrar.messenger()
    #else
      let messenger = registrar.messenger
    #endif
    let channel = FlutterMethodChannel(
      name: "com.asen.password/lan_discovery", binaryMessenger: messenger)
    registrar.addMethodCallDelegate(LanDiscoveryPlugin(channel: channel), channel: channel)
  }

  public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    let args = call.arguments as? [String: Any] ?? [:]
    switch call.method {
    case "advertise":
      guard let type = args["type"] as? String, let name = args["name"] as? String,
        let port = args["port"] as? Int, let txt = args["txt"] as? [String: String]
      else {
        result(FlutterError(code: "bad_args", message: nil, details: nil))
        return
      }
      advertise(type: type, name: name, port: UInt16(port), txt: txt)
      result(nil)
    case "stopAdvertising":
      stop(&registration)
      result(nil)
    case "browse":
      guard let type = args["type"] as? String else {
        result(FlutterError(code: "bad_args", message: nil, details: nil))
        return
      }
      browse(type: type)
      result(nil)
    case "stopBrowsing":
      stopBrowsing()
      result(nil)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private func stop(_ ref: inout DNSServiceRef?) {
    if let r = ref { DNSServiceRefDeallocate(r) }
    ref = nil
  }

  private func stopBrowsing() {
    stop(&browser)
    lookups.values.forEach { $0.cancel() }
    lookups = [:]
  }

  /// 没给“本地网络”权限时 [code] 是 kDNSServiceErr_PolicyDenied（-65570）
  fileprivate func fail(_ event: String, _ code: DNSServiceErrorType) {
    channel.invokeMethod(event, arguments: ["code": Int(code)])
  }

  private var context: UnsafeMutableRawPointer { Unmanaged.passUnretained(self).toOpaque() }

  private static func from(_ context: UnsafeMutableRawPointer?) -> LanDiscoveryPlugin {
    Unmanaged<LanDiscoveryPlugin>.fromOpaque(context!).takeUnretainedValue()
  }

  // MARK: - 广播

  private func advertise(type: String, name: String, port: UInt16, txt: [String: String]) {
    stop(&registration)
    var record = Data()
    for (key, value) in txt {
      let entry = Data("\(key)=\(value)".utf8.prefix(255))
      record.append(UInt8(entry.count))
      record.append(entry)
    }
    let code = record.withUnsafeBytes { raw in
      DNSServiceRegister(
        &registration, 0, 0, name, type, nil, nil, port.bigEndian,
        UInt16(raw.count), raw.baseAddress,
        { _, _, code, name, _, _, context in
          let plugin = LanDiscoveryPlugin.from(context)
          if code == kDNSServiceErr_NoError {
            // 重名时系统会在后面加编号
            plugin.channel.invokeMethod(
              "advertised", arguments: ["name": name.map { String(cString: $0) } ?? ""])
          } else {
            plugin.fail("advertiseFailed", code)
          }
        }, context)
    }
    start(registration, code, "advertiseFailed")
  }

  // MARK: - 查找

  private func browse(type: String) {
    stopBrowsing()
    let code = DNSServiceBrowse(
      &browser, 0, 0, type, "local.",
      { _, flags, interface, code, name, type, domain, context in
        let plugin = LanDiscoveryPlugin.from(context)
        guard code == kDNSServiceErr_NoError else {
          plugin.fail("browseFailed", code)
          return
        }
        guard let name, let type, let domain else { return }
        plugin.changed(
          added: flags & kDNSServiceFlagsAdd != 0, interface: interface,
          name: String(cString: name), type: String(cString: type),
          domain: String(cString: domain))
      }, context)
    start(browser, code, "browseFailed")
  }

  private func changed(
    added: Bool, interface: UInt32, name: String, type: String, domain: String
  ) {
    // 同一台设备在每个网卡（Wi-Fi、网线）上各报一次
    let key = "\(name)/\(interface)"
    lookups.removeValue(forKey: key)?.cancel()
    if added {
      // 每查一台占一个系统连接。同一网络里谁都能广播，不设上限会把 App 的连接占满
      guard lookups.count < 64 else { return }
      let lookup = Lookup(name: name, interface: interface) { [weak self] found in
        self?.channel.invokeMethod("found", arguments: found)
      }
      lookups[key] = lookup
      lookup.start(type: type, domain: domain)
    } else if !lookups.keys.contains(where: { $0.hasPrefix("\(name)/") }) {
      channel.invokeMethod("lost", arguments: ["name": name])
    }
  }

  private func start(_ ref: DNSServiceRef?, _ code: DNSServiceErrorType, _ event: String) {
    guard code == kDNSServiceErr_NoError, let ref else {
      fail(event, code)
      return
    }
    let queued = DNSServiceSetDispatchQueue(ref, .main)
    if queued != kDNSServiceErr_NoError { fail(event, queued) }
  }
}

/// 查一台设备的端口和地址。取消或查到之前一直保留，地址变了会再报一次。
private final class Lookup {
  private let name: String
  private let interface: UInt32
  private let onFound: ([String: Any]) -> Void
  private var resolve: DNSServiceRef?
  private var query: DNSServiceRef?
  private var port = 0
  private var txt: [String: String] = [:]
  private var addresses: [String] = []

  init(name: String, interface: UInt32, onFound: @escaping ([String: Any]) -> Void) {
    self.name = name
    self.interface = interface
    self.onFound = onFound
  }

  private var context: UnsafeMutableRawPointer { Unmanaged.passUnretained(self).toOpaque() }

  private static func from(_ context: UnsafeMutableRawPointer?) -> Lookup {
    Unmanaged<Lookup>.fromOpaque(context!).takeUnretainedValue()
  }

  func start(type: String, domain: String) {
    let code = DNSServiceResolve(
      &resolve, 0, interface, name, type, domain,
      { _, _, _, code, _, host, port, length, record, context in
        guard code == kDNSServiceErr_NoError, let host else { return }
        let lookup = Lookup.from(context)
        lookup.port = Int(UInt16(bigEndian: port))
        lookup.txt = Lookup.parse(record, Int(length))
        lookup.queryAddresses(host)
      }, context)
    if code == kDNSServiceErr_NoError, let resolve {
      DNSServiceSetDispatchQueue(resolve, .main)
    }
  }

  func cancel() {
    if let r = resolve { DNSServiceRefDeallocate(r) }
    if let q = query { DNSServiceRefDeallocate(q) }
    resolve = nil
    query = nil
  }

  private func queryAddresses(_ host: UnsafePointer<CChar>) {
    if let q = query { DNSServiceRefDeallocate(q) }
    query = nil
    addresses = []
    let both = DNSServiceProtocol(kDNSServiceProtocol_IPv4 | kDNSServiceProtocol_IPv6)
    let code = DNSServiceGetAddrInfo(
      &query, 0, interface, both, host,
      { _, flags, _, code, _, address, _, context in
        guard code == kDNSServiceErr_NoError, let address else { return }
        let lookup = Lookup.from(context)
        if let text = Lookup.numericHost(address) {
          lookup.addresses.removeAll { $0 == text }
          if flags & kDNSServiceFlagsAdd != 0 { lookup.addresses.append(text) }
        }
        if flags & kDNSServiceFlagsMoreComing == 0, !lookup.addresses.isEmpty {
          lookup.onFound([
            "name": lookup.name, "port": lookup.port,
            "addresses": lookup.addresses, "txt": lookup.txt,
          ])
        }
      }, context)
    if code == kDNSServiceErr_NoError, let query {
      DNSServiceSetDispatchQueue(query, .main)
    }
  }

  private static func parse(_ record: UnsafePointer<UInt8>?, _ length: Int) -> [String: String] {
    guard let record else { return [:] }
    let bytes = [UInt8](UnsafeBufferPointer(start: record, count: length))
    var out: [String: String] = [:]
    var i = 0
    while i < bytes.count {
      let end = min(i + 1 + Int(bytes[i]), bytes.count)
      let entry = String(decoding: bytes[(i + 1)..<max(end, i + 1)], as: UTF8.self)
      if let eq = entry.firstIndex(of: "=") {
        out[String(entry[..<eq])] = String(entry[entry.index(after: eq)...])
      }
      i = end
    }
    return out
  }

  private static func numericHost(_ address: UnsafePointer<sockaddr>) -> String? {
    var host = [CChar](repeating: 0, count: Int(NI_MAXHOST))
    let code = getnameinfo(
      address, socklen_t(address.pointee.sa_len), &host, socklen_t(host.count),
      nil, 0, NI_NUMERICHOST)
    return code == 0 ? String(cString: host) : nil
  }
}
