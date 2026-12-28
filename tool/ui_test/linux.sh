#!/usr/bin/env bash
# 在 dbus-run-session 和 xvfb-run 里面跑：先开一个窗口管理器，再跑界面测试。
set -euo pipefail

export LIBGL_ALWAYS_SOFTWARE=1
# 文件窗口（zenity）是 GTK 4 的，虚拟屏幕上用 CPU 画
export GSK_RENDERER=cairo
# 和真实桌面一样有“下载”文件夹
xdg-user-dirs-update
# 和登录后的真实桌面一样，系统密钥环是解锁的（配对用的密钥存在里面）
printf 'ui-test' | gnome-keyring-daemon --unlock --components=secrets >/dev/null
openbox &
sleep 1
dart tool/ui_test/run.dart "$1" "$2"
