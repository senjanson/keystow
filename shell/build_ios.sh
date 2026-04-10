#!/bin/bash
set -e

# ============================================================
# iOS 打包导出脚本
# Bundle ID: com.sen.passwordVault
# Team ID:   YOURTEAMID
# ============================================================

PROJECT_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
APP_NAME="password_vault"
SCHEME="Runner"
WORKSPACE="$PROJECT_ROOT/ios/Runner.xcworkspace"
TEAM_ID="YOURTEAMID"
BUNDLE_ID="com.sen.passwordVault"

# 输出目录
BUILD_DIR="$PROJECT_ROOT/build/ios_export"
ARCHIVE_PATH="$BUILD_DIR/$APP_NAME.xcarchive"
EXPORT_PATH="$BUILD_DIR/ipa"
EXPORT_PLIST="$BUILD_DIR/ExportOptions.plist"

# 导出方式: development | ad-hoc | app-store | enterprise
# 个人账号（Personal Team）只支持 development
EXPORT_METHOD="${1:-development}"

echo "=============================="
echo "  iOS 打包脚本"
echo "  导出方式: $EXPORT_METHOD"
echo "=============================="

# 1. 清理 & 准备目录
echo ""
echo "▶ 准备输出目录..."
rm -rf "$BUILD_DIR"
mkdir -p "$BUILD_DIR" "$EXPORT_PATH"

# 2. Flutter 构建（生成 release 产物）
echo ""
echo "▶ Flutter build ios --release ..."
cd "$PROJECT_ROOT"
flutter build ios --release --no-codesign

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
xcodebuild archive \
  -workspace "$WORKSPACE" \
  -scheme "$SCHEME" \
  -configuration Release \
  -archivePath "$ARCHIVE_PATH" \
  -destination "generic/platform=iOS" \
  -allowProvisioningUpdates \
  CODE_SIGN_STYLE=Automatic \
  DEVELOPMENT_TEAM="$TEAM_ID" \
  | xcpretty 2>/dev/null || true

# 验证 archive 生成成功
if [ ! -d "$ARCHIVE_PATH" ]; then
  echo "❌ Archive 失败，请检查 Xcode 签名配置"
  exit 1
fi

# 5. xcodebuild exportArchive（导出 IPA）
echo ""
echo "▶ 导出 IPA ($EXPORT_METHOD)..."
xcodebuild -exportArchive \
  -archivePath "$ARCHIVE_PATH" \
  -exportPath "$EXPORT_PATH" \
  -exportOptionsPlist "$EXPORT_PLIST" \
  | xcpretty 2>/dev/null || true

# 6. 结果
IPA_FILE=$(find "$EXPORT_PATH" -name "*.ipa" | head -1)
if [ -n "$IPA_FILE" ]; then
  echo ""
  echo "=============================="
  echo "✅ 打包成功！"
  echo "   IPA: $IPA_FILE"
  echo "   Archive: $ARCHIVE_PATH"
  echo "=============================="
  open "$EXPORT_PATH"
else
  echo ""
  echo "=============================="
  echo "⚠️  Archive 已生成，但未找到 IPA"
  echo "   Archive: $ARCHIVE_PATH"
  echo "   可手动在 Xcode → Organizer 中导出"
  echo "=============================="
  open "$(dirname "$ARCHIVE_PATH")"
fi
