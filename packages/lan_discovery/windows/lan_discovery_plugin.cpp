// 用系统自带的 DNS-SD（dnsapi.dll，Windows 10 起）广播和查找设备。
// 连接由 Dart 的 Socket 建立，这里不碰数据。
//
// 系统在自己的线程上回调。回调里只把结果抄成 Message 发给一个隐藏窗口，其余都在
// 主线程做；程序退出时晚到的回调找不到窗口，丢掉就好，不会碰已经释放的东西。

#include "include/lan_discovery/lan_discovery_plugin_c_api.h"

// 必须在 windows.h 前面
#include <winsock2.h>
#include <ws2tcpip.h>

#include <windows.h>
#include <windns.h>

#include <flutter/method_channel.h>
#include <flutter/plugin_registrar_windows.h>
#include <flutter/standard_method_codec.h>

#include <atomic>
#include <map>
#include <memory>
#include <optional>
#include <string>
#include <utility>
#include <vector>

namespace {

using flutter::EncodableList;
using flutter::EncodableMap;
using flutter::EncodableValue;

constexpr wchar_t kWindowClass[] = L"KeystowLanDiscovery";
constexpr UINT kMessage = WM_APP + 1;

// 同一网络里谁都能广播，不能无限地查
constexpr size_t kMaxResolves = 64;

// 一次没查到就再试
constexpr int kResolveAttempts = 3;

std::string ToUtf8(const std::wstring& text) {
  if (text.empty()) return {};
  const int length =
      WideCharToMultiByte(CP_UTF8, 0, text.data(), static_cast<int>(text.size()),
                          nullptr, 0, nullptr, nullptr);
  std::string out(length, '\0');
  WideCharToMultiByte(CP_UTF8, 0, text.data(), static_cast<int>(text.size()),
                      out.data(), length, nullptr, nullptr);
  return out;
}

std::wstring ToWide(const std::string& text) {
  if (text.empty()) return {};
  const int length = MultiByteToWideChar(
      CP_UTF8, 0, text.data(), static_cast<int>(text.size()), nullptr, 0);
  std::wstring out(length, L'\0');
  MultiByteToWideChar(CP_UTF8, 0, text.data(), static_cast<int>(text.size()),
                      out.data(), length);
  return out;
}

// 系统线程发给主线程的结果
struct Message {
  enum class Kind { kRegister, kBrowse, kResolve };
  Kind kind;
  DWORD status = ERROR_SUCCESS;

  struct Record {
    std::wstring name;
    bool gone;
  };
  std::vector<Record> records;  // kBrowse

  std::vector<std::string> addresses;  // kResolve
  int port = 0;
  std::vector<std::pair<std::string, std::string>> txt;
};

std::atomic<HWND> g_window{nullptr};

// 传给系统的“上下文”只是编号，不是指针，晚到的回调不会碰到释放了的内存
void Post(void* id, std::unique_ptr<Message> message) {
  const HWND window = g_window.load();
  if (window && PostMessageW(window, kMessage, reinterpret_cast<WPARAM>(id),
                             reinterpret_cast<LPARAM>(message.get()))) {
    message.release();
  }
}

VOID WINAPI OnRegister(DWORD status, PVOID id, PDNS_SERVICE_INSTANCE instance) {
  if (instance) DnsServiceFreeInstance(instance);
  auto message = std::make_unique<Message>();
  message->kind = Message::Kind::kRegister;
  message->status = status;
  Post(id, std::move(message));
}

VOID WINAPI OnBrowse(DWORD status, PVOID id, PDNS_RECORD records) {
  auto message = std::make_unique<Message>();
  message->kind = Message::Kind::kBrowse;
  message->status = status;
  for (auto r = reinterpret_cast<PDNS_RECORDW>(records); r; r = r->pNext) {
    if (r->wType == DNS_TYPE_PTR && r->Data.PTR.pNameHost) {
      // 对方退出时会发一条有效期是 0 的
      message->records.push_back({r->Data.PTR.pNameHost, r->dwTtl == 0});
    }
  }
  if (records) DnsFree(records, DnsFreeRecordList);
  Post(id, std::move(message));
}

VOID WINAPI OnResolve(DWORD status, PVOID id, PDNS_SERVICE_INSTANCE instance) {
  auto message = std::make_unique<Message>();
  message->kind = Message::Kind::kResolve;
  message->status = status;
  if (instance) {
    char text[INET6_ADDRSTRLEN];
    if (instance->ip4Address &&
        InetNtopA(AF_INET, instance->ip4Address, text, sizeof(text))) {
      message->addresses.push_back(text);
    }
    if (instance->ip6Address &&
        InetNtopA(AF_INET6, instance->ip6Address, text, sizeof(text))) {
      std::string address = text;
      // 本地链路地址要说明走哪个网卡才连得上
      if (IN6_IS_ADDR_LINKLOCAL(
              reinterpret_cast<const IN6_ADDR*>(instance->ip6Address)) &&
          instance->dwInterfaceIndex != 0) {
        address += "%" + std::to_string(instance->dwInterfaceIndex);
      }
      message->addresses.push_back(std::move(address));
    }
    message->port = instance->wPort;
    for (DWORD i = 0; i < instance->dwPropertyCount; i++) {
      if (!instance->keys[i]) continue;
      const wchar_t* value = instance->values[i];
      message->txt.emplace_back(ToUtf8(instance->keys[i]),
                                value ? ToUtf8(value) : std::string());
    }
    DnsServiceFreeInstance(instance);
  }
  Post(id, std::move(message));
}

// 正在广播的一个服务。撤销要用登记时的那份请求，所以留到撤销完
struct Registration {
  ~Registration() {
    if (instance) DnsServiceFreeInstance(instance);
  }
  PDNS_SERVICE_INSTANCE instance = nullptr;
  DNS_SERVICE_REGISTER_REQUEST request{};
  bool registered = false;
  bool stopping = false;
};

struct Browse {
  std::wstring query;
  DNS_SERVICE_BROWSE_REQUEST request{};
  DNS_SERVICE_CANCEL cancel{};
};

struct Resolve {
  std::wstring query;
  int attempt = 1;
  DNS_SERVICE_RESOLVE_REQUEST request{};
  DNS_SERVICE_CANCEL cancel{};
};

class LanDiscoveryPlugin : public flutter::Plugin {
 public:
  explicit LanDiscoveryPlugin(flutter::PluginRegistrarWindows* registrar)
      : channel_(registrar->messenger(), "com.asen.password/lan_discovery",
                 &flutter::StandardMethodCodec::GetInstance()) {
    channel_.SetMethodCallHandler(
        [this](const auto& call, auto result) { Handle(call, *result); });

    const HINSTANCE module = GetModuleHandleW(nullptr);
    WNDCLASSW window_class{};
    window_class.lpfnWndProc = WindowProc;
    window_class.hInstance = module;
    window_class.lpszClassName = kWindowClass;
    RegisterClassW(&window_class);
    window_ = CreateWindowExW(0, kWindowClass, L"", 0, 0, 0, 0, 0, HWND_MESSAGE,
                              nullptr, module, nullptr);
    if (window_) {
      SetWindowLongPtrW(window_, GWLP_USERDATA,
                        reinterpret_cast<LONG_PTR>(this));
    }
    g_window = window_;
  }

  ~LanDiscoveryPlugin() override {
    StopBrowsing();
    // 广播跟着进程走，退出后系统会撤掉
    g_window = nullptr;
    if (window_) {
      SetWindowLongPtrW(window_, GWLP_USERDATA, 0);
      DestroyWindow(window_);
    }
    // 系统可能还在用这些请求，等不到它说用完了，就留给进程退出时一起回收
    for (auto& entry : registrations_) entry.second.release();
    for (auto& entry : browses_) entry.second.release();
    for (auto& entry : resolves_) entry.second.release();
  }

  LanDiscoveryPlugin(const LanDiscoveryPlugin&) = delete;
  LanDiscoveryPlugin& operator=(const LanDiscoveryPlugin&) = delete;

 private:
  static LRESULT CALLBACK WindowProc(HWND window, UINT message, WPARAM wparam,
                                     LPARAM lparam) {
    if (message != kMessage) {
      return DefWindowProcW(window, message, wparam, lparam);
    }
    std::unique_ptr<Message> result(reinterpret_cast<Message*>(lparam));
    auto plugin = reinterpret_cast<LanDiscoveryPlugin*>(
        GetWindowLongPtrW(window, GWLP_USERDATA));
    if (plugin) plugin->OnMessage(wparam, *result);
    return 0;
  }

  void Handle(const flutter::MethodCall<EncodableValue>& call,
              flutter::MethodResult<EncodableValue>& result) {
    const auto* args = std::get_if<EncodableMap>(call.arguments());
    const std::string& method = call.method_name();
    if (method == "advertise") {
      const auto type = Get<std::string>(args, "type");
      const auto name = Get<std::string>(args, "name");
      const auto port = Get<int32_t>(args, "port");
      const auto txt = Get<EncodableMap>(args, "txt");
      if (!type || !name || !port || !txt) {
        result.Error("bad_args");
        return;
      }
      Advertise(*type, *name, static_cast<WORD>(*port), *txt);
    } else if (method == "stopAdvertising") {
      StopAdvertising();
    } else if (method == "browse") {
      const auto type = Get<std::string>(args, "type");
      if (!type) {
        result.Error("bad_args");
        return;
      }
      StartBrowsing(*type);
    } else if (method == "stopBrowsing") {
      StopBrowsing();
    } else {
      result.NotImplemented();
      return;
    }
    result.Success();
  }

  template <typename T>
  static std::optional<T> Get(const EncodableMap* args, const char* key) {
    if (!args) return std::nullopt;
    const auto found = args->find(EncodableValue(key));
    if (found == args->end()) return std::nullopt;
    const T* value = std::get_if<T>(&found->second);
    return value ? std::optional<T>(*value) : std::nullopt;
  }

  void Send(const char* method, EncodableMap args) {
    channel_.InvokeMethod(method,
                          std::make_unique<EncodableValue>(std::move(args)));
  }

  void Fail(const char* method, DWORD status) {
    Send(method, {{EncodableValue("code"),
                   EncodableValue(static_cast<int32_t>(status))}});
  }

  void OnMessage(uintptr_t id, const Message& message) {
    switch (message.kind) {
      case Message::Kind::kRegister:
        OnRegistered(id, message);
        break;
      case Message::Kind::kBrowse:
        OnBrowsed(id, message);
        break;
      case Message::Kind::kResolve:
        OnResolved(id, message);
        break;
    }
  }

  // ── 广播 ──

  void Advertise(const std::string& type, const std::string& name, WORD port,
                 const EncodableMap& txt) {
    StopAdvertising();

    // 地址不用填，系统用本机现在的全部地址
    wchar_t computer[256];
    DWORD length = ARRAYSIZE(computer);
    if (!GetComputerNameExW(ComputerNameDnsHostname, computer, &length)) {
      Fail("advertiseFailed", GetLastError());
      return;
    }
    const std::wstring host = std::wstring(computer, length) + L".local";
    const std::wstring service = ToWide(name + "." + type) + L".local";

    std::vector<std::wstring> keys, values;
    for (const auto& [key, value] : txt) {
      const auto* k = std::get_if<std::string>(&key);
      const auto* v = std::get_if<std::string>(&value);
      if (!k || !v) continue;
      keys.push_back(ToWide(*k));
      values.push_back(ToWide(*v));
    }
    std::vector<PCWSTR> key_pointers, value_pointers;
    for (const auto& key : keys) key_pointers.push_back(key.c_str());
    for (const auto& value : values) value_pointers.push_back(value.c_str());

    auto registration = std::make_unique<Registration>();
    registration->instance = DnsServiceConstructInstance(
        service.c_str(), host.c_str(), nullptr, nullptr, port, 0, 0,
        static_cast<DWORD>(keys.size()), key_pointers.data(),
        value_pointers.data());
    if (!registration->instance) {
      Fail("advertiseFailed", GetLastError());
      return;
    }
    const uintptr_t id = next_id_++;
    auto& request = registration->request;
    request.Version = DNS_QUERY_REQUEST_VERSION1;
    request.pServiceInstance = registration->instance;
    request.pRegisterCompletionCallback = OnRegister;
    request.pQueryContext = reinterpret_cast<PVOID>(id);
    const DWORD status = DnsServiceRegister(&request, nullptr);
    if (status != DNS_REQUEST_PENDING) {
      Fail("advertiseFailed", status);
      return;
    }
    registrations_[id] = std::move(registration);
    advertising_ = id;
  }

  void StopAdvertising() {
    const auto found = registrations_.find(std::exchange(advertising_, 0));
    if (found == registrations_.end()) return;
    found->second->stopping = true;
    // 还没登记好的，等登记好了再撤
    if (found->second->registered) Deregister(found);
  }

  void Deregister(
      std::map<uintptr_t, std::unique_ptr<Registration>>::iterator entry) {
    if (DnsServiceDeRegister(&entry->second->request, nullptr) !=
        DNS_REQUEST_PENDING) {
      registrations_.erase(entry);
    }
  }

  void OnRegistered(uintptr_t id, const Message& message) {
    const auto found = registrations_.find(id);
    if (found == registrations_.end()) return;
    auto& registration = *found->second;
    if (registration.registered || message.status != ERROR_SUCCESS) {
      // 撤销完了，或者没登记成
      const bool failed = !registration.registered && !registration.stopping;
      registrations_.erase(found);
      if (failed) {
        advertising_ = 0;
        Fail("advertiseFailed", message.status);
      }
      return;
    }
    registration.registered = true;
    if (registration.stopping) Deregister(found);
  }

  // ── 查找 ──

  void StartBrowsing(const std::string& type) {
    StopBrowsing();
    auto browse = std::make_unique<Browse>();
    browse->query = ToWide(type) + L".local";
    const uintptr_t id = next_id_++;
    auto& request = browse->request;
    request.Version = DNS_QUERY_REQUEST_VERSION1;
    request.QueryName = browse->query.c_str();
    request.pBrowseCallback = OnBrowse;
    request.pQueryContext = reinterpret_cast<PVOID>(id);
    const DNS_STATUS status = DnsServiceBrowse(&request, &browse->cancel);
    if (status != DNS_REQUEST_PENDING) {
      Fail("browseFailed", status);
      return;
    }
    suffix_ = L"." + browse->query;
    browses_[id] = std::move(browse);
    browsing_ = id;
  }

  void StopBrowsing() {
    // 停掉以后系统还会各回调一次，到那时才能释放
    const auto found = browses_.find(std::exchange(browsing_, 0));
    if (found != browses_.end()) DnsServiceBrowseCancel(&found->second->cancel);
    for (const auto& entry : resolving_) {
      DnsServiceResolveCancel(&resolves_[entry.second]->cancel);
    }
    resolving_.clear();
  }

  void OnBrowsed(uintptr_t id, const Message& message) {
    if (id != browsing_) {
      if (message.status == ERROR_CANCELLED) browses_.erase(id);
      return;
    }
    if (message.status != ERROR_SUCCESS) {
      Fail("browseFailed", message.status);
      return;
    }
    for (const auto& record : message.records) {
      const auto name = ServiceName(record.name);
      if (!name) continue;
      if (record.gone) {
        Send("lost", {{EncodableValue("name"), EncodableValue(*name)}});
      } else if (!resolving_.count(record.name)) {
        StartResolving(record.name, 1);
      }
    }
  }

  // “名字._keystow._tcp.local” 里的名字；不是我们的服务就没有
  std::optional<std::string> ServiceName(const std::wstring& full) const {
    if (full.size() <= suffix_.size()) return std::nullopt;
    const size_t length = full.size() - suffix_.size();
    if (_wcsicmp(full.c_str() + length, suffix_.c_str()) != 0) {
      return std::nullopt;
    }
    return ToUtf8(full.substr(0, length));
  }

  void StartResolving(const std::wstring& full, int attempt) {
    if (resolving_.size() >= kMaxResolves) return;
    auto resolve = std::make_unique<Resolve>();
    resolve->query = full;
    resolve->attempt = attempt;
    const uintptr_t id = next_id_++;
    auto& request = resolve->request;
    request.Version = DNS_QUERY_REQUEST_VERSION1;
    request.QueryName = resolve->query.data();
    request.pResolveCompletionCallback = OnResolve;
    request.pQueryContext = reinterpret_cast<PVOID>(id);
    if (DnsServiceResolve(&request, &resolve->cancel) != DNS_REQUEST_PENDING) {
      return;
    }
    resolves_[id] = std::move(resolve);
    resolving_[full] = id;
  }

  void OnResolved(uintptr_t id, const Message& message) {
    const auto found = resolves_.find(id);
    if (found == resolves_.end()) return;
    const std::unique_ptr<Resolve> resolve = std::move(found->second);
    resolves_.erase(found);
    const auto current = resolving_.find(resolve->query);
    // 已经停掉的查找
    if (current == resolving_.end() || current->second != id) return;
    resolving_.erase(current);

    const auto name = ServiceName(resolve->query);
    if (!name) return;
    if (message.status != ERROR_SUCCESS || message.addresses.empty()) {
      if (resolve->attempt < kResolveAttempts) {
        StartResolving(resolve->query, resolve->attempt + 1);
      }
      return;
    }
    EncodableList addresses;
    for (const auto& address : message.addresses) {
      addresses.push_back(EncodableValue(address));
    }
    EncodableMap txt;
    for (const auto& [key, value] : message.txt) {
      txt[EncodableValue(key)] = EncodableValue(value);
    }
    Send("found", {{EncodableValue("name"), EncodableValue(*name)},
                   {EncodableValue("port"), EncodableValue(message.port)},
                   {EncodableValue("addresses"), EncodableValue(addresses)},
                   {EncodableValue("txt"), EncodableValue(txt)}});
  }

  flutter::MethodChannel<EncodableValue> channel_;
  HWND window_ = nullptr;
  uintptr_t next_id_ = 1;

  // 登记过、还没撤完的；advertising_ 是现在这一个
  std::map<uintptr_t, std::unique_ptr<Registration>> registrations_;
  uintptr_t advertising_ = 0;

  std::map<uintptr_t, std::unique_ptr<Browse>> browses_;
  uintptr_t browsing_ = 0;
  std::wstring suffix_;

  std::map<uintptr_t, std::unique_ptr<Resolve>> resolves_;
  std::map<std::wstring, uintptr_t> resolving_;
};

}  // namespace

void LanDiscoveryPluginCApiRegisterWithRegistrar(
    FlutterDesktopPluginRegistrarRef registrar) {
  auto* windows =
      flutter::PluginRegistrarManager::GetInstance()
          ->GetRegistrar<flutter::PluginRegistrarWindows>(registrar);
  windows->AddPlugin(std::make_unique<LanDiscoveryPlugin>(windows));
}
