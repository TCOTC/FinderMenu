#!/bin/bash
set -euo pipefail

cd "$(dirname "$0")"

APP_NAME="FinderNewFile"
EXT_NAME="FinderNewFileExtension"
APP_PATH="/Applications/${APP_NAME}.app"
EXT_ID="local.findernewfile.${EXT_NAME}"

# 签名身份：默认自动选择本机的 Apple Development 证书，没有则退回 ad-hoc（仅本机使用）
IDENT="${CODE_SIGN_IDENTITY:-}"
if [ -z "$IDENT" ]; then
  IDENT="$(security find-identity -v -p codesigning 2>/dev/null | \
    grep 'Apple Development' | head -1 | \
    awk '{print $2}')"
fi
IDENT="${IDENT:--}"

if ! command -v xcodegen >/dev/null 2>&1; then
  echo "未找到 xcodegen，请先安装：brew install xcodegen"
  exit 1
fi

echo "==> 生成 Xcode 工程"
xcodegen generate

echo "==> 构建（签名身份：${IDENT}）"
xcodebuild -project FinderNewFile.xcodeproj \
  -scheme FinderNewFile \
  -configuration Release \
  -derivedDataPath build \
  CODE_SIGN_IDENTITY="$IDENT" \
  build

APP_BUILD="build/Build/Products/Release/${APP_NAME}.app"

echo "==> 重新签名"
codesign --force --sign "$IDENT" \
  --entitlements FinderNewFileExtension/${EXT_NAME}.entitlements \
  --timestamp=none \
  "${APP_BUILD}/Contents/PlugIns/${EXT_NAME}.appex"
codesign --force --sign "$IDENT" \
  --entitlements FinderNewFile/FinderNewFile.entitlements \
  --timestamp=none \
  "${APP_BUILD}"

echo "==> 安装到 /Applications"
killall "$APP_NAME" 2>/dev/null || true
ditto "${APP_BUILD}" "$APP_PATH"

echo "==> 注册并启用 Finder 扩展"
LSREGISTER="/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister"
"$LSREGISTER" -f "$APP_PATH"
pluginkit -a "${APP_PATH}/Contents/PlugIns/${EXT_NAME}.appex" || true
pluginkit -e use -i "$EXT_ID" || true

echo "==> 重启 Finder"
killall Finder

echo ""
echo "✅ 安装完成！"
echo "   若右键菜单没有出现，请在 系统设置 → 通用 → 登录项与扩展 → Finder 扩展 中确认 FinderNewFileExtension 已启用，然后重启 Finder。"
