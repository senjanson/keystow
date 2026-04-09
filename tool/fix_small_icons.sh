#!/bin/bash
set -e
cd "$(dirname "$0")/.."

fix() {
  local name="$1"
  local url="$2"
  curl -sL --max-time 8 "$url" -o /tmp/fix_${name}.ico
  if [ -s /tmp/fix_${name}.ico ]; then
    sips -s format png /tmp/fix_${name}.ico --out assets/icons/brands/${name}.png > /dev/null 2>&1
    echo "  [ok] $name"
  else
    echo "  [fail] $name"
  fi
}

fix abc       "https://www.abchina.com/favicon.ico"
fix boc       "https://www.boc.cn/favicon.ico"
fix citic     "https://www.ecitic.com/favicon.ico"
fix jike      "https://web.okjike.com/favicon.ico"
fix netease   "https://www.163.com/favicon.ico"
fix spdb      "https://www.spdb.com.cn/favicon.ico"
fix xiaohongshu "https://www.xiaohongshu.com/favicon.ico"
