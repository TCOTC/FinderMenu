#!/bin/bash
set -euo pipefail

APP_NAME="FinderNewFile"
EXT_ID="local.findernewfile.FinderNewFileExtension"
APP_PATH="/Applications/${APP_NAME}.app"

echo "==> 停用 Finder 扩展"
pluginkit -e ignore -i "$EXT_ID" || true

echo "==> 退出容器 App"
killall "$APP_NAME" 2>/dev/null || true

echo "==> 删除 App（移入废纸篓）"
osascript -e "tell application \"Finder\" to delete POSIX file \"${APP_PATH}\"" 2>/dev/null \
  || rm -rf "$APP_PATH"

echo "==> 重启 Finder"
killall Finder

echo "✅ 卸载完成。"
