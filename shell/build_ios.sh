#!/bin/bash
set -e

# ============================================================
# iOS 打包导出脚本
# Bundle ID: com.asen.password
# Team ID:   从 Signing.local.xcconfig 读，也可以用环境变量 TEAM_ID 指定
#
# 用法：
#   shell/build_ios.sh                          # development 导出
#   shell/build_ios.sh app-store-connect        # 导出上架用的 IPA，不上传
#   shell/build_ios.sh app-store-connect upload # 导出并直接上传到 App Store Connect
# ============================================================

PROJECT_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
APP_NAME="password_vault"
SCHEME="Runner"
WORKSPACE="$PROJECT_ROOT/ios/Runner.xcworkspace"
SIGNING_CONFIG="$PROJECT_ROOT/Signing.local.xcconfig"
if [ -z "${TEAM_ID:-}" ] && [ -f "$SIGNING_CONFIG" ]; then
  TEAM_ID="$(sed -nE 's/^[[:space:]]*DEVELOPMENT_TEAM[[:space:]]*=[[:space:]]*([A-Z0-9]{10}).*/\1/p' "$SIGNING_CONFIG" | tail -1)"
fi
if [ -z "${TEAM_ID:-}" ]; then
  echo "❌ 没有签名团队：把 Signing.example.xcconfig 复制成 Signing.local.xcconfig，填上 Team ID"
  exit 1
fi
BUNDLE_ID="com.asen.password"

# 输出目录
BUILD_DIR="$PROJECT_ROOT/build/ios_export"
ARCHIVE_PATH="$BUILD_DIR/$APP_NAME.xcarchive"
EXPORT_PATH="$BUILD_DIR/ipa"
EXPORT_PLIST="$BUILD_DIR/ExportOptions.plist"

# 导出方式: development | release-testing | app-store-connect | enterprise
# （旧名 ad-hoc、app-store 新版 Xcode 仍认，但已弃用）
EXPORT_METHOD="${1:-development}"
# 第二个参数是 upload 时，导出后直接上传到 App Store Connect（只对 app-store-connect 有效）
EXPORT_DESTINATION="export"
if [ "${2:-}" = "upload" ]; then
  if [ "$EXPORT_METHOD" != "app-store-connect" ]; then
    echo "❌ 只有 app-store-connect 导出方式可以 upload"
    exit 1
  fi
  EXPORT_DESTINATION="upload"
fi

echo "=============================="
echo "  iOS 打包脚本"
echo "  导出方式: $EXPORT_METHOD"
echo "  导出去向: $EXPORT_DESTINATION"
echo "=============================="

# xcodebuild 的完整输出存到日志文件；装了 xcpretty 就美化显示，没装就原样显示。
# 以前直接接到 xcpretty 且吞掉错误，没装时失败原因全部丢失。
run_xcodebuild() {
  local log="$1"
  shift
  set +e
  if command -v xcpretty >/dev/null 2>&1; then
    xcodebuild "$@" 2>&1 | tee "$log" | xcpretty
  else
    xcodebuild "$@" 2>&1 | tee "$log"
  fi
  local status=${PIPESTATUS[0]}
  set -e
  return $status
}

show_failure() {
  local log="$1"
  echo "---- 日志末尾（完整日志：$log）----"
  tail -n 40 "$log"
}

# 1. 清理 & 准备目录
echo ""
echo "▶ 准备输出目录..."
rm -rf "$BUILD_DIR"
mkdir -p "$BUILD_DIR" "$EXPORT_PATH"

# 2. Flutter 构建（生成 release 产物）
echo ""
echo "▶ Flutter build ios --release ..."
cd "$PROJECT_ROOT"
# 本工程固定用 fvm 里的 Flutter 3.44.9；插件还走 CocoaPods，要关掉 Swift Package Manager
FLUTTER_SWIFT_PACKAGE_MANAGER=false fvm flutter build ios --release --no-codesign

# 3. 生成 ExportOptions.plist
echo ""
echo "▶ 生成 ExportOptions.plist ($EXPORT_METHOD)..."
cat > "$EXPORT_PLIST" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN"
  "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>method</key>
    <string>${EXPORT_METHOD}</string>
    <key>destination</key>
    <string>${EXPORT_DESTINATION}</string>
    <key>manageAppVersionAndBuildNumber</key>
    <false/>
    <key>teamID</key>
    <string>${TEAM_ID}</string>
    <key>bundleID</key>
    <string>${BUNDLE_ID}</string>
    <key>signingStyle</key>
    <string>automatic</string>
    <key>stripSwiftSymbols</key>
    <true/>
    <key>uploadBitcode</key>
    <false/>
    <key>compileBitcode</key>
    <false/>
    <key>thinning</key>
    <string>&lt;none&gt;</string>
</dict>
</plist>
PLIST

# 4. xcodebuild archive
echo ""
echo "▶ xcodebuild archive..."
ARCHIVE_LOG="$BUILD_DIR/archive.log"
run_xcodebuild "$ARCHIVE_LOG" archive \
  -workspace "$WORKSPACE" \
  -scheme "$SCHEME" \
  -configuration Release \
  -archivePath "$ARCHIVE_PATH" \
  -destination "generic/platform=iOS" \
  -allowProvisioningUpdates \
  CODE_SIGN_STYLE=Automatic \
  DEVELOPMENT_TEAM="$TEAM_ID" || ARCHIVE_STATUS=$?

# 验证 archive 生成成功
if [ -n "${ARCHIVE_STATUS:-}" ] || [ ! -d "$ARCHIVE_PATH" ]; then
  echo "❌ Archive 失败"
  show_failure "$ARCHIVE_LOG"
  exit 1
fi

# 5. xcodebuild exportArchive（导出 IPA）
echo ""
echo "▶ 导出 IPA ($EXPORT_METHOD)..."
EXPORT_LOG="$BUILD_DIR/export.log"
run_xcodebuild "$EXPORT_LOG" -exportArchive \
  -archivePath "$ARCHIVE_PATH" \
  -exportPath "$EXPORT_PATH" \
  -exportOptionsPlist "$EXPORT_PLIST" \
  -allowProvisioningUpdates || EXPORT_STATUS=$?

# 6. 结果
if [ "$EXPORT_DESTINATION" = "upload" ]; then
  if [ -n "${EXPORT_STATUS:-}" ]; then
    echo "❌ 上传失败"
    show_failure "$EXPORT_LOG"
    exit 1
  fi
  echo ""
  echo "=============================="
  echo "✅ 已上传到 App Store Connect，处理完成后会出现在 TestFlight 的构建列表里"
  echo "   Archive: $ARCHIVE_PATH"
  echo "=============================="
  exit 0
fi
if [ -n "${EXPORT_STATUS:-}" ]; then
  echo "❌ 导出 IPA 失败"
  show_failure "$EXPORT_LOG"
  echo "Archive 已生成，可在 Xcode → Organizer 中手动导出：$ARCHIVE_PATH"
  exit 1
fi

IPA_FILE=$(find "$EXPORT_PATH" -name "*.ipa" | head -1)
if [ -n "$IPA_FILE" ]; then
  echo ""
  echo "=============================="
  echo "✅ 打包成功！"
  echo "   IPA: $IPA_FILE"
  echo "   Archive: $ARCHIVE_PATH"
  echo "=============================="
  if [ -z "${NO_OPEN:-}" ]; then open "$EXPORT_PATH"; fi
else
  echo ""
  echo "=============================="
  echo "⚠️  Archive 已生成，但未找到 IPA"
  echo "   Archive: $ARCHIVE_PATH"
  echo "   可手动在 Xcode → Organizer 中导出"
  echo "=============================="
  if [ -z "${NO_OPEN:-}" ]; then open "$(dirname "$ARCHIVE_PATH")"; fi
  exit 1
fi
