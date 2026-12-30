# Windows 上的鼠标、键盘、截图、剪贴板、窗口操作。run.dart 启动它，它连回 $Port，一行一条命令，
# 参数用制表符隔开，文字和路径是 base64；每条命令回一行“OK 结果”或“ERR 原因”，结果也是
# base64。这个文件要带 BOM，不然 Windows 自带的 PowerShell 会读错中文。
param([Parameter(Mandatory)][int]$Port)
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Windows.Forms, System.Drawing
Add-Type -ReferencedAssemblies System.Windows.Forms, System.Drawing -TypeDefinition @'
using System;
using System.Collections.Generic;
using System.Runtime.InteropServices;
using System.Text;
using System.Threading;

public static class Ui {
  [StructLayout(LayoutKind.Sequential)] public struct POINT { public int X, Y; }
  [StructLayout(LayoutKind.Sequential)] public struct RECT { public int L, T, R, B; }
  delegate bool EnumProc(IntPtr h, IntPtr p);
  [DllImport("user32.dll")] static extern bool SetProcessDPIAware();
  [DllImport("user32.dll")] static extern IntPtr SetThreadDpiAwarenessContext(IntPtr context);
  [DllImport("user32.dll")] static extern bool SetCursorPos(int x, int y);
  [DllImport("user32.dll")] static extern void mouse_event(uint f, int x, int y, int data, UIntPtr e);
  [DllImport("user32.dll")] static extern void keybd_event(byte vk, byte scan, uint f, UIntPtr e);
  [DllImport("user32.dll")] static extern uint MapVirtualKey(uint code, uint type);
  [DllImport("user32.dll", CharSet = CharSet.Unicode)] static extern short VkKeyScan(char c);
  [DllImport("user32.dll")] static extern bool EnumWindows(EnumProc f, IntPtr p);
  [DllImport("user32.dll")] static extern bool IsWindowVisible(IntPtr h);
  [DllImport("user32.dll", CharSet = CharSet.Unicode)] static extern int GetWindowText(IntPtr h, StringBuilder s, int n);
  [DllImport("user32.dll", CharSet = CharSet.Unicode)] static extern int GetClassName(IntPtr h, StringBuilder s, int n);
  [DllImport("user32.dll")] static extern uint GetWindowThreadProcessId(IntPtr h, out int pid);
  [DllImport("user32.dll")] static extern bool SetForegroundWindow(IntPtr h);
  [DllImport("user32.dll")] static extern IntPtr GetForegroundWindow();
  [DllImport("user32.dll")] static extern bool ShowWindow(IntPtr h, int cmd);
  [DllImport("user32.dll")] static extern bool IsIconic(IntPtr h);
  [DllImport("user32.dll")] static extern bool GetWindowRect(IntPtr h, out RECT r);
  [DllImport("user32.dll")] static extern bool ClientToScreen(IntPtr h, ref POINT p);
  [DllImport("user32.dll")] static extern bool SetWindowPos(IntPtr h, IntPtr after, int x, int y, int w, int hgt, uint f);

  // -4 是跟着每块屏幕走：开着时换缩放比例，坐标也一直是真实像素
  public static void Init() { SetProcessDPIAware(); SetThreadDpiAwarenessContext(new IntPtr(-4)); }

  // pid 是 0 时不管是哪个进程的
  static IntPtr Find(int pid, string cls) {
    IntPtr found = IntPtr.Zero;
    EnumWindows((h, p) => {
      int owner; GetWindowThreadProcessId(h, out owner);
      var name = new StringBuilder(200); GetClassName(h, name, 200);
      if ((pid == 0 || owner == pid) && IsWindowVisible(h) && name.ToString() == cls) { found = h; return false; }
      return true;
    }, IntPtr.Zero);
    return found;
  }

  // 操作哪个进程的窗口，0 是第一个找到的
  public static int Pid = 0;

  public static IntPtr Window() {
    IntPtr h = Find(Pid, "FLUTTER_RUNNER_WIN32_WINDOW");
    if (h == IntPtr.Zero) throw new Exception("no Keystow window");
    return h;
  }

  // 系统的打开、保存窗口
  public static string Dialog() {
    int pid; GetWindowThreadProcessId(Window(), out pid);
    IntPtr h = Find(pid, "#32770");
    if (h == IntPtr.Zero) return "";
    SetForegroundWindow(h);
    var s = new StringBuilder(300); GetWindowText(h, s, 300);
    return s.Length == 0 ? "?" : s.ToString();
  }

  public static string State() {
    IntPtr h = GetForegroundWindow();
    int owner; GetWindowThreadProcessId(h, out owner);
    var name = new StringBuilder(200); GetClassName(h, name, 200);
    var title = new StringBuilder(200); GetWindowText(h, title, 200);
    var p = System.Windows.Forms.Cursor.Position;
    return title + " [" + name + "] pid " + owner + " mouse " + p.X + "," + p.Y;
  }

  public static string Origin() {
    var p = new POINT();
    if (!ClientToScreen(Window(), ref p)) throw new Exception("ClientToScreen failed");
    return p.X + "," + p.Y;
  }

  public static void Minimize() { ShowWindow(Window(), 6); }

  public static void Front() {
    IntPtr h = Window();
    if (IsIconic(h)) ShowWindow(h, 9);
    if (GetForegroundWindow() == h) return;
    // 后台程序不能随便抢前台，按一下 Alt 系统就放行
    keybd_event(0x12, 0x38, 0, UIntPtr.Zero); keybd_event(0x12, 0x38, 2, UIntPtr.Zero);
    SetForegroundWindow(h);
  }

  // 主屏幕的缩放比例换到第几档（0 是 100%，2 是 150%），马上生效，不用注销
  [DllImport("user32.dll")] static extern bool SystemParametersInfo(uint action, int p, IntPtr v, uint f);
  public static void Dpi(int step) {
    if (!SystemParametersInfo(0x9F, step, IntPtr.Zero, 1)) throw new Exception("cannot change scale");
  }

  public static string Resize(int w, int hgt) {
    IntPtr h = Window();
    ShowWindow(h, 9);
    SetWindowPos(h, IntPtr.Zero, 40, 20, w, hgt, 0x4);
    Thread.Sleep(400);
    RECT r; GetWindowRect(h, out r);
    return (r.R - r.L) + "," + (r.B - r.T);
  }

  // 窗口超出可用区域（屏幕去掉任务栏）多少像素，没超出是 0
  [DllImport("user32.dll", EntryPoint = "SystemParametersInfoW")] static extern bool GetWorkArea(uint action, int p, out RECT r, uint f);
  public static int Overflow() {
    RECT r, area;
    GetWindowRect(Window(), out r);
    if (!GetWorkArea(0x30, 0, out area, 0)) throw new Exception("no work area");
    return Math.Max(0, Math.Max(r.R - area.R, r.B - area.B));
  }

  // 系统锁屏、睡眠时发给每个窗口的消息
  [DllImport("user32.dll")] static extern IntPtr SendMessage(IntPtr h, uint m, IntPtr w, IntPtr l);
  public static void SystemEvent(string name, bool begin) {
    if (name == "lock") SendMessage(Window(), 0x2B1, new IntPtr(begin ? 7 : 8), IntPtr.Zero);
    else SendMessage(Window(), 0x218, new IntPtr(begin ? 4 : 0x12), IntPtr.Zero);
  }

  public static void Maximize() { ShowWindow(Window(), 3); }

  public static void Move(int x, int y) { SetCursorPos(x, y); }

  public static void Click(int x, int y, bool right) {
    SetCursorPos(x, y); Thread.Sleep(60);
    mouse_event(right ? 0x8u : 0x2u, 0, 0, 0, UIntPtr.Zero); Thread.Sleep(50);
    mouse_event(right ? 0x10u : 0x4u, 0, 0, 0, UIntPtr.Zero);
  }

  public static void Drag(int x, int y, int x2, int y2) {
    SetCursorPos(x, y); Thread.Sleep(60);
    mouse_event(0x2, 0, 0, 0, UIntPtr.Zero);
    for (int i = 1; i <= 12; i++) { Thread.Sleep(20); SetCursorPos(x + (x2 - x) * i / 12, y + (y2 - y) * i / 12); }
    Thread.Sleep(60); mouse_event(0x4, 0, 0, 0, UIntPtr.Zero);
  }

  public static void Wheel(int notches) { mouse_event(0x800, 0, 0, -120 * notches, UIntPtr.Zero); }

  static readonly Dictionary<string, byte> Named = new Dictionary<string, byte> {
    {"ctrl", 0x11}, {"shift", 0x10}, {"alt", 0x12}, {"Return", 0x0D}, {"Escape", 0x1B}, {"Tab", 0x09},
    {"Delete", 0x2E}, {"BackSpace", 0x08}, {"Up", 0x26}, {"Down", 0x28}, {"F4", 0x73} };

  static void Send(byte vk, bool up) {
    uint f = up ? 2u : 0u;
    if (vk == 0x2E || vk == 0x26 || vk == 0x28) f |= 1;
    keybd_event(vk, (byte)MapVirtualKey(vk, 0), f, UIntPtr.Zero);
  }

  public static void Key(string combo) {
    var keys = new List<byte>();
    foreach (string k in combo.Split('+')) {
      byte vk;
      keys.Add(Named.TryGetValue(k, out vk) ? vk : (byte)char.ToUpperInvariant(k[0]));
    }
    foreach (byte k in keys) { Send(k, false); Thread.Sleep(15); }
    keys.Reverse();
    foreach (byte k in keys) { Send(k, true); Thread.Sleep(15); }
  }

  public static void Type(string text, int delay) {
    foreach (char c in text) {
      short code = VkKeyScan(c);
      if (code == -1) throw new Exception("no key for " + c);
      bool shift = (code & 0x100) != 0;
      if (shift) Send(0x10, false);
      Send((byte)(code & 0xff), false); Thread.Sleep(6); Send((byte)(code & 0xff), true);
      if (shift) Send(0x10, true);
      Thread.Sleep(delay);
    }
  }
}
'@
[Ui]::Init()

function Decode($text) { [Text.Encoding]::UTF8.GetString([Convert]::FromBase64String($text)) }

# 别的程序正开着剪贴板时会失败，过一会儿再试
function Use-Clipboard($action) {
  for ($i = 0; ; $i++) {
    try { return & $action } catch { if ($i -ge 20) { throw } Start-Sleep -Milliseconds 100 }
  }
}

function Save-Screen($path) {
  $area = [System.Windows.Forms.SystemInformation]::VirtualScreen
  $shot = New-Object System.Drawing.Bitmap $area.Width, $area.Height
  $canvas = [System.Drawing.Graphics]::FromImage($shot)
  $canvas.CopyFromScreen(0, 0, 0, 0, $shot.Size)
  $shot.Save($path)
  $canvas.Dispose(); $shot.Dispose()
}

$socket = New-Object System.Net.Sockets.TcpClient '127.0.0.1', $Port
$stream = $socket.GetStream()
$reader = New-Object System.IO.StreamReader $stream
$writer = New-Object System.IO.StreamWriter $stream
$writer.AutoFlush = $true
while ($null -ne ($line = $reader.ReadLine())) {
  $a = $line.Split("`t")
  try {
    $out = switch ($a[0]) {
      'click' { [Ui]::Click($a[1], $a[2], $false) }
      'rightclick' { [Ui]::Click($a[1], $a[2], $true) }
      'move' { [Ui]::Move($a[1], $a[2]) }
      'drag' { [Ui]::Drag($a[1], $a[2], $a[3], $a[4]) }
      'wheel' { [Ui]::Wheel($a[1]) }
      'key' { [Ui]::Key($a[1]) }
      'type' { [Ui]::Type((Decode $a[1]), $a[2]) }
      'shot' { Save-Screen (Decode $a[1]) }
      'front' { [Ui]::Front() }
      'pid' { [Ui]::Pid = $a[1] }
      'dpi' { [Ui]::Dpi($a[1]) }
      'paste' { Use-Clipboard { [System.Windows.Forms.Clipboard]::SetText((Decode $a[1])) } }
      'origin' { [Ui]::Origin() }
      'dialog' { [Ui]::Dialog() }
      'resize' { [Ui]::Resize($a[1], $a[2]) }
      'overflow' { [Ui]::Overflow() }
      'system' { [Ui]::SystemEvent($a[1], $a[2] -eq '1') }
      'state' { [Ui]::State() }
      'maximize' { [Ui]::Maximize() }
      'minimize' { [Ui]::Minimize() }
      'clip' { Use-Clipboard { [System.Windows.Forms.Clipboard]::GetText() } }
      'formats' { Use-Clipboard { [System.Windows.Forms.Clipboard]::GetDataObject().GetFormats() -join ',' } }
      default { throw "unknown command $($a[0])" }
    }
    $writer.WriteLine('OK ' + [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes("$out")))
  } catch {
    $writer.WriteLine('ERR ' + [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes("$_")))
  }
}
