#!/usr/bin/env bash
# 启动编译好的应用，15 秒后还活着、日志里没有未处理的异常才算过，截图放 smoke/。
# 在 dbus-run-session 和 xvfb-run 里面跑。
set -euo pipefail

mkdir -p smoke
export LIBGL_ALWAYS_SOFTWARE=1
"$1" > smoke/log.txt 2>&1 &
pid=$!
sleep 15

import -window root smoke/window.png
cat smoke/log.txt
if ! kill -0 "$pid" 2>/dev/null; then
  echo '::error::应用启动后退出了'
  exit 1
fi
kill "$pid"
# libsecret：启动时不该碰钥匙环，锁着的话会弹窗要密码
if grep -qE 'Unhandled Exception|MissingPluginException|libsecret' smoke/log.txt; then
  echo '::error::启动时有异常，或者访问了钥匙环'
  exit 1
fi
if [ "$(identify -format '%k' smoke/window.png)" -lt 20 ]; then
  echo '::error::界面没画出来'
  exit 1
fi
