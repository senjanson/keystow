#include "flutter_window.h"

#include <flutter/standard_method_codec.h>
#include <wtsapi32.h>

#include <optional>
#include <string>
#include <utility>
#include <variant>

#include "flutter/generated_plugin_registrant.h"

namespace {

// 别的程序可能正开着剪贴板，等一小会儿
bool OpenClipboardSoon(HWND window) {
  for (int i = 0; !OpenClipboard(window); i++) {
    if (i == 10) return false;
    Sleep(10);
  }
  return true;
}

// 剪贴板打开着时才能调用。成功后内存归系统
bool PutOnClipboard(UINT format, const void* data, size_t size) {
  HGLOBAL memory = GlobalAlloc(GMEM_MOVEABLE, size);
  if (memory == nullptr) return false;
  void* target = GlobalLock(memory);
  if (target != nullptr) {
    memcpy(target, data, size);
    GlobalUnlock(memory);
    if (SetClipboardData(format, memory) != nullptr) return true;
  }
  GlobalFree(memory);
  return false;
}

// 写入密码，并告诉系统不要放进剪贴板历史（Win+V）、不要同步到别的电脑
bool SetSensitiveText(HWND window, const std::string& text) {
  const int length = MultiByteToWideChar(
      CP_UTF8, 0, text.data(), static_cast<int>(text.size()), nullptr, 0);
  std::wstring wide(length, L'\0');
  MultiByteToWideChar(CP_UTF8, 0, text.data(), static_cast<int>(text.size()),
                      wide.data(), length);

  if (!OpenClipboardSoon(window)) return false;
  EmptyClipboard();
  // 标记先写，标记没写上就不能放密码
  const DWORD no = 0;
  bool ok = true;
  for (const wchar_t* name : {L"ExcludeClipboardContentFromMonitorProcessing",
                              L"CanIncludeInClipboardHistory",
                              L"CanUploadToCloudClipboard"}) {
    ok = ok && PutOnClipboard(RegisterClipboardFormatW(name), &no, sizeof(no));
  }
  ok = ok && PutOnClipboard(CF_UNICODETEXT, wide.c_str(),
                            (wide.size() + 1) * sizeof(wchar_t));
  CloseClipboard();
  SecureZeroMemory(wide.data(), wide.size() * sizeof(wchar_t));
  return ok;
}

// 剪贴板里还是 SetSensitiveText 写的内容就清空。只有它用本窗口清空过剪贴板
// （Flutter 用的是自己的窗口），所有者还是本窗口就说明没有别人写过
void ClearSensitiveText(HWND window) {
  if (GetClipboardOwner() != window || !OpenClipboardSoon(window)) return;
  if (GetClipboardOwner() == window) EmptyClipboard();
  CloseClipboard();
}

// 剪贴板里的内容是不是本程序写的
bool OwnsClipboard() {
  const HWND owner = GetClipboardOwner();
  if (owner == nullptr) return false;
  DWORD process = 0;
  GetWindowThreadProcessId(owner, &process);
  return process == GetCurrentProcessId();
}

// 值是 0 表示不允许；有这个格式但读不出来也按不允许算
bool IsForbidden(const wchar_t* name) {
  const UINT format = RegisterClipboardFormatW(name);
  if (!IsClipboardFormatAvailable(format)) return false;
  const HANDLE memory = GetClipboardData(format);
  if (memory == nullptr || GlobalSize(memory) < sizeof(DWORD)) return true;
  const void* data = GlobalLock(memory);
  if (data == nullptr) return true;
  DWORD allowed = 0;
  memcpy(&allowed, data, sizeof(allowed));
  GlobalUnlock(memory);
  return allowed == 0;
}

// 别的密码管理器标记为隐藏的内容。剪贴板打开着时才能调用
bool IsConcealed() {
  for (const wchar_t* name : {L"ExcludeClipboardContentFromMonitorProcessing",
                              L"Clipboard Viewer Ignore"}) {
    if (IsClipboardFormatAvailable(RegisterClipboardFormatW(name))) return true;
  }
  return IsForbidden(L"CanIncludeInClipboardHistory") ||
         IsForbidden(L"CanUploadToCloudClipboard");
}

// 剪贴板里的文字，没有时是空的。剪贴板打开着时才能调用
std::string ClipboardText() {
  const HANDLE memory = GetClipboardData(CF_UNICODETEXT);
  if (memory == nullptr) return std::string();
  const auto* text = static_cast<const wchar_t*>(GlobalLock(memory));
  if (text == nullptr) return std::string();
  const int length =
      static_cast<int>(wcsnlen(text, GlobalSize(memory) / sizeof(wchar_t)));
  std::string utf8(length == 0 ? 0
                               : WideCharToMultiByte(CP_UTF8, 0, text, length,
                                                     nullptr, 0, nullptr,
                                                     nullptr),
                   '\0');
  if (!utf8.empty()) {
    WideCharToMultiByte(CP_UTF8, 0, text, length, utf8.data(),
                        static_cast<int>(utf8.size()), nullptr, nullptr);
  }
  GlobalUnlock(memory);
  return utf8;
}

}  // namespace

FlutterWindow::FlutterWindow(const flutter::DartProject& project)
    : project_(project) {}

FlutterWindow::~FlutterWindow() {}

bool FlutterWindow::OnCreate() {
  if (!Win32Window::OnCreate()) {
    return false;
  }

  RECT frame = GetClientArea();

  // The size here must match the window dimensions to avoid unnecessary surface
  // creation / destruction in the startup path.
  flutter_controller_ = std::make_unique<flutter::FlutterViewController>(
      frame.right - frame.left, frame.bottom - frame.top, project_);
  // Ensure that basic setup of the controller was successful.
  if (!flutter_controller_->engine() || !flutter_controller_->view()) {
    return false;
  }
  RegisterPlugins(flutter_controller_->engine());
  clipboard_channel_ =
      std::make_unique<flutter::MethodChannel<flutter::EncodableValue>>(
          flutter_controller_->engine()->messenger(),
          "com.sen.password_vault/clipboard",
          &flutter::StandardMethodCodec::GetInstance());
  clipboard_channel_->SetMethodCallHandler(
      [this](const flutter::MethodCall<flutter::EncodableValue>& call,
             std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>>
                 result) { HandleClipboardCall(call, std::move(result)); });
  system_lock_channel_ =
      std::make_unique<flutter::MethodChannel<flutter::EncodableValue>>(
          flutter_controller_->engine()->messenger(),
          "com.sen.password_vault/system_lock",
          &flutter::StandardMethodCodec::GetInstance());
  WTSRegisterSessionNotification(GetHandle(), NOTIFY_FOR_THIS_SESSION);
  // 新式待机的电脑，不登记就收不到睡眠的消息
  suspend_notification_ = RegisterSuspendResumeNotification(
      GetHandle(), DEVICE_NOTIFY_WINDOW_HANDLE);
  SetChildContent(flutter_controller_->view()->GetNativeWindow());

  flutter_controller_->engine()->SetNextFrameCallback([&]() {
    this->Show();
  });

  // Flutter can complete the first frame before the "show window" callback is
  // registered. The following call ensures a frame is pending to ensure the
  // window is shown. It is a no-op if the first frame hasn't completed yet.
  flutter_controller_->ForceRedraw();

  return true;
}

void FlutterWindow::OnDestroy() {
  if (suspend_notification_ != nullptr) {
    UnregisterSuspendResumeNotification(suspend_notification_);
    suspend_notification_ = nullptr;
  }
  system_lock_channel_ = nullptr;
  clipboard_channel_ = nullptr;
  if (flutter_controller_) {
    flutter_controller_ = nullptr;
  }

  Win32Window::OnDestroy();
}

void FlutterWindow::HandleClipboardCall(
    const flutter::MethodCall<flutter::EncodableValue>& call,
    std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>> result) {
  const std::string& method = call.method_name();
  if (method == "setSensitiveText") {
    const auto* arguments =
        std::get_if<flutter::EncodableMap>(call.arguments());
    const std::string* text = nullptr;
    if (arguments != nullptr) {
      auto it = arguments->find(flutter::EncodableValue("text"));
      if (it != arguments->end()) {
        text = std::get_if<std::string>(&it->second);
      }
    }
    result->Success(flutter::EncodableValue(
        text != nullptr && SetSensitiveText(GetHandle(), *text)));
  } else if (method == "start") {
    if (!watching_clipboard_) {
      // 打开之前复制的不算
      clipboard_seen_ = GetClipboardSequenceNumber();
      watching_clipboard_ = AddClipboardFormatListener(GetHandle()) != FALSE;
    }
    if (watching_clipboard_) {
      // Windows 不会拦着不让读
      result->Success(flutter::EncodableValue(false));
    } else {
      result->Error("watch_failed", "Cannot watch the clipboard");
    }
  } else if (method == "stop") {
    if (watching_clipboard_) RemoveClipboardFormatListener(GetHandle());
    watching_clipboard_ = false;
    result->Success();
  } else {
    result->NotImplemented();
  }
}

void FlutterWindow::OnClipboardUpdate(HWND window) {
  // 停下之前排着队的通知可能还会到；连着变几次时，后几次通知看到的是同一份内容
  if (!watching_clipboard_ || !clipboard_channel_ ||
      GetClipboardSequenceNumber() == clipboard_seen_ ||
      !OpenClipboardSoon(window)) {
    return;
  }
  // 打开着的时候别人改不了，所有者、标记和文字是同一次复制的
  const bool own = OwnsClipboard();
  const bool concealed = !own && IsConcealed();
  const std::string text = own ? std::string() : ClipboardText();
  clipboard_seen_ = GetClipboardSequenceNumber();
  CloseClipboard();
  if (text.empty()) return;
  clipboard_channel_->InvokeMethod(
      "copied",
      std::make_unique<flutter::EncodableValue>(flutter::EncodableMap{
          {flutter::EncodableValue("text"), flutter::EncodableValue(text)},
          {flutter::EncodableValue("concealed"),
           flutter::EncodableValue(concealed)},
      }));
}

void FlutterWindow::NotifySystemLock(const char* reason, bool away) {
  if (system_lock_channel_) {
    system_lock_channel_->InvokeMethod(
        reason, std::make_unique<flutter::EncodableValue>(away));
  }
}

LRESULT
FlutterWindow::MessageHandler(HWND hwnd, UINT const message,
                              WPARAM const wparam,
                              LPARAM const lparam) noexcept {
  // 内容区最小 800×600，和 Mac 版一致；系统要的是加上边框和标题栏的大小
  if (message == WM_GETMINMAXINFO) {
    const UINT dpi = GetDpiForWindow(hwnd);
    RECT size = {0, 0, MulDiv(800, dpi, 96), MulDiv(600, dpi, 96)};
    AdjustWindowRectExForDpi(
        &size, static_cast<DWORD>(GetWindowLongPtr(hwnd, GWL_STYLE)), FALSE,
        static_cast<DWORD>(GetWindowLongPtr(hwnd, GWL_EXSTYLE)), dpi);
    auto info = reinterpret_cast<MINMAXINFO*>(lparam);
    info->ptMinTrackSize.x = size.right - size.left;
    info->ptMinTrackSize.y = size.bottom - size.top;
    return 0;
  }

  switch (message) {
    case WM_WTSSESSION_CHANGE:
      switch (wparam) {
        case WTS_SESSION_LOCK:
        case WTS_SESSION_UNLOCK:
          NotifySystemLock("lock", wparam == WTS_SESSION_LOCK);
          break;
        // 切换到别的用户，或者断开远程桌面
        case WTS_CONSOLE_DISCONNECT:
        case WTS_REMOTE_DISCONNECT:
          NotifySystemLock("switched", true);
          break;
        case WTS_CONSOLE_CONNECT:
        case WTS_REMOTE_CONNECT:
          NotifySystemLock("switched", false);
          break;
      }
      break;
    case WM_POWERBROADCAST:
      if (wparam == PBT_APMSUSPEND) {
        NotifySystemLock("sleep", true);
      } else if (wparam == PBT_APMRESUMEAUTOMATIC ||
                 wparam == PBT_APMRESUMESUSPEND) {
        NotifySystemLock("sleep", false);
      }
      break;
    case WM_CLIPBOARDUPDATE:
      OnClipboardUpdate(hwnd);
      break;
    case WM_DESTROY:
      WTSUnRegisterSessionNotification(hwnd);
      if (watching_clipboard_) RemoveClipboardFormatListener(hwnd);
      watching_clipboard_ = false;
      // Dart 端退出前会清（ClipboardService.clearBeforeExit），没清成时这里再清一次：
      // 进程没了就没有计时器来清
      ClearSensitiveText(hwnd);
      break;
  }

  // Give Flutter, including plugins, an opportunity to handle window messages.
  if (flutter_controller_) {
    std::optional<LRESULT> result =
        flutter_controller_->HandleTopLevelWindowProc(hwnd, message, wparam,
                                                      lparam);
    if (result) {
      return *result;
    }
  }

  switch (message) {
    case WM_FONTCHANGE:
      flutter_controller_->engine()->ReloadSystemFonts();
      break;
  }

  return Win32Window::MessageHandler(hwnd, message, wparam, lparam);
}
