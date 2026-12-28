#include "flutter_window.h"

#include <flutter/standard_method_codec.h>

#include <optional>
#include <string>
#include <utility>
#include <variant>

#include "flutter/generated_plugin_registrant.h"

namespace {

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

  // 别的程序可能正开着剪贴板，等一小会儿
  for (int i = 0; !OpenClipboard(window); i++) {
    if (i == 10) return false;
    Sleep(10);
  }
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
                 result) {
        if (call.method_name() != "setSensitiveText") {
          result->NotImplemented();
          return;
        }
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
      });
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
  clipboard_channel_ = nullptr;
  if (flutter_controller_) {
    flutter_controller_ = nullptr;
  }

  Win32Window::OnDestroy();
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
