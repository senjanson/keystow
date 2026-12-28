#!/usr/bin/env bash
# 在 dbus-run-session 里面跑：开一个没有显示器的 Wayland 桌面（sway），再跑界面测试。
set -euo pipefail

export LIBGL_ALWAYS_SOFTWARE=1 GSK_RENDERER=cairo
export WLR_BACKENDS=headless WLR_RENDERER=pixman WLR_LIBINPUT_NO_DEVICES=1
export XDG_RUNTIME_DIR=$(mktemp -d) XDG_SESSION_TYPE=wayland
unset DISPLAY
xdg-user-dirs-update
printf 'ui-test' | gnome-keyring-daemon --unlock --components=secrets >/dev/null

cat > "$XDG_RUNTIME_DIR/config" <<'C'
xwayland disable
output HEADLESS-1 resolution 1440x900 position 0 0
default_border none
default_floating_border none
for_window [app_id=".*"] floating enable
C
sway -c "$XDG_RUNTIME_DIR/config" > sway.log 2>&1 &
for _ in $(seq 50); do
  sock=$(ls "$XDG_RUNTIME_DIR" | grep -E '^wayland-[0-9]+$' || true)
  [ -n "$sock" ] && break
  sleep .2
done
export WAYLAND_DISPLAY=$sock
export SWAYSOCK=$(ls "$XDG_RUNTIME_DIR"/sway-ipc.*)
wayvnc 127.0.0.1 5900 > wayvnc.log 2>&1 &
sleep 2
code=0
dart tool/ui_test/run.dart "$@" || code=$?
tail -n 20 sway.log wayvnc.log
swaymsg exit || true
exit $code
