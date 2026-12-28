#!/usr/bin/env bash
# 在各个 Linux 发行版的容器里跑（root）：看发布包缺什么系统库，装上普通桌面都有的
# 组件后启动、截图。用法：distro.sh <解压后的应用目录> <放结果的目录>
set -uo pipefail
app=$1
mkdir -p "$2" && cd "$2"

if command -v apt-get > /dev/null; then
  export DEBIAN_FRONTEND=noninteractive
  install() { apt-get install -yq --no-install-recommends "$@"; }
  apt-get update -q
  desktop=(libgtk-3-0 libgl1-mesa-dri libegl1 libgles2 libgl1 xvfb xauth imagemagick dbus fonts-dejavu-core)
  secret=libsecret-1-0
elif command -v dnf > /dev/null; then
  install() { dnf install -yq --setopt=install_weak_deps=False "$@"; }
  desktop=(gtk3 mesa-dri-drivers mesa-libEGL mesa-libGL libglvnd-gles xorg-x11-server-Xvfb xauth ImageMagick dbus-daemon dejavu-sans-fonts which)
  secret=libsecret
elif command -v pacman > /dev/null; then
  install() { pacman -S --noconfirm --needed "$@"; }
  pacman -Syu --noconfirm
  desktop=(gtk3 mesa xorg-server-xvfb xorg-xauth imagemagick dbus ttf-dejavu which)
  secret=libsecret
else
  install() { zypper -nq install --no-recommends "$@"; }
  zypper -nq refresh
  desktop=(libgtk-3-0 Mesa-dri Mesa-libEGL1 Mesa-libGLESv2-2 Mesa-libGL1 xorg-x11-server-Xvfb xvfb-run xauth ImageMagick dbus-1 dbus-1-daemon dejavu-fonts which)
  secret=libsecret-1-0
fi
{
  install "${desktop[@]}" || exit 90
  . /etc/os-release
  echo "== $PRETTY_NAME，$(ldd --version | head -1)"
  echo "== 只装桌面基本组件时缺的库"
  ldd "$app/keystow" "$app"/lib/*.so 2>&1 | grep 'not found' | grep -v libflutter_linux_gtk | sort -u
  install "$secret" || exit 91
  echo "== 再装 $secret 后缺的库"
  ldd "$app/keystow" "$app"/lib/*.so 2>&1 | grep 'not found' | grep -v libflutter_linux_gtk | sort -u
} > setup.txt 2>&1

dbus-run-session -- xvfb-run -a -s '-screen 0 1280x900x24' \
  "$(dirname "$0")/smoke_linux.sh" "$app/keystow" > run.txt 2>&1
code=$?
echo "$code" > code.txt
exit "$code"
