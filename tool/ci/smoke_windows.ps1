# 启动编译好的应用，15 秒后还活着、窗口画出来了才算过，截图放 smoke/。
param([Parameter(Mandatory)][string]$Exe)
$ErrorActionPreference = 'Stop'

New-Item -ItemType Directory -Force smoke | Out-Null
$app = Start-Process $Exe -PassThru -RedirectStandardOutput smoke/out.txt -RedirectStandardError smoke/err.txt
Start-Sleep 15

Add-Type -AssemblyName System.Drawing, System.Windows.Forms
$area = [System.Windows.Forms.Screen]::PrimaryScreen.Bounds
$shot = New-Object System.Drawing.Bitmap $area.Width, $area.Height
[System.Drawing.Graphics]::FromImage($shot).CopyFromScreen(0, 0, 0, 0, $shot.Size)
$shot.Save("$PWD/smoke/window.png")

$app.Refresh()
if ($app.HasExited) { throw "应用启动后退出了，代码 $($app.ExitCode)" }
$title = $app.MainWindowTitle
Stop-Process $app
Get-Content smoke/out.txt, smoke/err.txt
if ($title -ne 'Keystow') { throw "没有看到 Keystow 窗口（标题：'$title'）" }
if (Select-String -Quiet 'Unhandled Exception|MissingPluginException' smoke/out.txt, smoke/err.txt) {
  throw '启动时有没处理的异常'
}
