#ifndef RUNNER_FLUTTER_WINDOW_H_
#define RUNNER_FLUTTER_WINDOW_H_

#include <flutter/dart_project.h>
#include <flutter/encodable_value.h>
#include <flutter/flutter_view_controller.h>
#include <flutter/method_channel.h>

#include <memory>

#include "win32_window.h"

// A window that does nothing but host a Flutter view.
class FlutterWindow : public Win32Window {
 public:
  // Creates a new FlutterWindow hosting a Flutter view running |project|.
  explicit FlutterWindow(const flutter::DartProject& project);
  virtual ~FlutterWindow();

 protected:
  // Win32Window:
  bool OnCreate() override;
  void OnDestroy() override;
  LRESULT MessageHandler(HWND window, UINT const message, WPARAM const wparam,
                         LPARAM const lparam) noexcept override;

 private:
  // The project to run.
  flutter::DartProject project_;

  // The Flutter instance hosted by this window.
  std::unique_ptr<flutter::FlutterViewController> flutter_controller_;

  // 写密码到剪贴板；开着剪贴板同步时，别的程序复制了文字就告诉 Dart，
  // 见 lib/core/platform/clipboard_bridge_provider.dart
  void HandleClipboardCall(
      const flutter::MethodCall<flutter::EncodableValue>& call,
      std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>> result);
  void OnClipboardUpdate(HWND window);
  std::unique_ptr<flutter::MethodChannel<flutter::EncodableValue>>
      clipboard_channel_;
  bool watching_clipboard_ = false;
  // 已经看过的那次变化
  DWORD clipboard_seen_ = 0;

  // 睡眠、锁屏、切换用户时告诉 Dart，见 lib/core/desktop/system_lock_host.dart
  void NotifySystemLock(const char* reason, bool away);
  std::unique_ptr<flutter::MethodChannel<flutter::EncodableValue>>
      system_lock_channel_;
  HPOWERNOTIFY suspend_notification_ = nullptr;
};

#endif  // RUNNER_FLUTTER_WINDOW_H_
