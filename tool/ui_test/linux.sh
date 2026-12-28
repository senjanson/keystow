#!/usr/bin/env bash
# 在 dbus-run-session 和 xvfb-run 里面跑：先开一个窗口管理器，再跑界面测试。
set -euo pipefail

export LIBGL_ALWAYS_SOFTWARE=1
# 文件窗口（zenity）是 GTK 4 的，虚拟屏幕上用 CPU 画
export GSK_RENDERER=cairo
# 和真实桌面一样有“下载”文件夹
xdg-user-dirs-update
openbox &
sleep 1
dart tool/ui_test/run.dart "$1" "$2"
