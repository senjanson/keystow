#include <flutter/dart_project.h>
#include <flutter/flutter_view_controller.h>
#include <windows.h>

#include "flutter_window.h"
#include "utils.h"

namespace {

// 主窗口上的标记。调试版的窗口类名和标题都一样，靠它区分
constexpr const wchar_t kPrimaryWindowProp[] = L"KeystowPrimaryWindow";

HWND FindPrimaryWindow() {
  HWND window = nullptr;
  while ((window = ::FindWindowExW(nullptr, window, nullptr, L"Keystow")) !=
         nullptr) {
    // 还没画出第一帧的窗口不算，它自己马上会显示
    if (::GetPropW(window, kPrimaryWindowProp) != nullptr &&
        ::IsWindowVisible(window)) {
      return window;
    }
  }
  return nullptr;
}

// 同一个密码库只能由一个实例打开：设置文件在每个实例里各有一份缓存，后写的会盖掉
// 先写的。已经有一个在运行时把它的窗口切到前面，返回 false。
bool BecomeOnlyInstance() {
  // 不用关句柄，进程结束时系统会放掉
  HANDLE mutex =
      ::CreateMutexW(nullptr, FALSE, L"Local\\com.asen.password.instance");
  // 建不了就照常启动，不能因此打不开
  if (mutex == nullptr) return true;

  // 前一个可能刚关掉窗口还在收尾，也可能刚启动还没有窗口，所以等一会儿
  for (int i = 0; i < 50; i++) {
    // 前一个是崩溃退出的，返回的是 WAIT_ABANDONED
    if (::WaitForSingleObject(mutex, 100) != WAIT_TIMEOUT) return true;
    HWND window = FindPrimaryWindow();
    if (window != nullptr) {
      if (::IsIconic(window)) ::ShowWindowAsync(window, SW_RESTORE);
      ::SetForegroundWindow(window);
      return false;
    }
  }
  return false;
}

}  // namespace

int APIENTRY wWinMain(_In_ HINSTANCE instance, _In_opt_ HINSTANCE prev,
                      _In_ wchar_t *command_line, _In_ int show_command) {
  // 不能加 const：调试版的值固定，下面的 if 会报 C4127，警告按错误处理，编译不过
#ifdef _DEBUG
  bool single = false;
#else
  // 界面测试里的“另一台电脑”（tool/ui_test/peer.dart）是同一个程序，密码库在内存里
  bool single =
      ::GetEnvironmentVariableW(L"KEYSTOW_UI_PEER", nullptr, 0) == 0;
#endif
  if (single && !BecomeOnlyInstance()) return EXIT_SUCCESS;

  // Attach to console when present (e.g., 'flutter run') or create a
  // new console when running with a debugger.
  if (!::AttachConsole(ATTACH_PARENT_PROCESS) && ::IsDebuggerPresent()) {
    CreateAndAttachConsole();
  }

  // Initialize COM, so that it is available for use in the library and/or
  // plugins.
  ::CoInitializeEx(nullptr, COINIT_APARTMENTTHREADED);

  flutter::DartProject project(L"data");

  std::vector<std::string> command_line_arguments =
      GetCommandLineArguments();

  project.set_dart_entrypoint_arguments(std::move(command_line_arguments));

  FlutterWindow window(project);
  Win32Window::Point origin(10, 10);
  Win32Window::Size size(1080, 740);
  if (!window.Create(L"Keystow", origin, size)) {
    return EXIT_FAILURE;
  }
  window.SetQuitOnClose(true);
  if (single) {
    ::SetPropW(window.GetHandle(), kPrimaryWindowProp,
               reinterpret_cast<HANDLE>(1));
  }

  ::MSG msg;
  while (::GetMessage(&msg, nullptr, 0, 0)) {
    ::TranslateMessage(&msg);
    ::DispatchMessage(&msg);
  }

  ::CoUninitialize();
  return EXIT_SUCCESS;
}
