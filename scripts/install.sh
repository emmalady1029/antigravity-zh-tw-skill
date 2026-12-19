#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILL_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
PLUGINS_DIR="$HOME/.gemini/config/plugins"
USAGE_MONITOR_DIR="$PLUGINS_DIR/usage-monitor"
AUTOSTART_SRC="$SKILL_ROOT/resources/usage-monitor-autostart"
AUTOSTART_DST="$PLUGINS_DIR/usage-monitor-autostart"

echo "[1/3] 檢查前置工具 (git, node)..."
command -v git >/dev/null 2>&1 || { echo "錯誤：找不到 git，請先安裝 Git。" >&2; exit 1; }
command -v node >/dev/null 2>&1 || { echo "錯誤：找不到 node，請先安裝 Node.js LTS。" >&2; exit 1; }

mkdir -p "$PLUGINS_DIR"

echo "[2/3] 安裝 / 檢查 usage-monitor 外掛..."
if [ -f "$USAGE_MONITOR_DIR/plugin.json" ]; then
  echo "  已安裝 usage-monitor，略過克隆。"
else
  git clone --filter=blob:none --single-branch https://github.com/yuhuan-dev/antigravity-usage-monitor.git "$USAGE_MONITOR_DIR"
  echo "  usage-monitor 安裝完成。"
fi

echo "[3/3] 安裝 usage-monitor-autostart 開機自動載入外掛..."
rm -rf "$AUTOSTART_DST"
cp -R "$AUTOSTART_SRC" "$AUTOSTART_DST"
node --check "$AUTOSTART_DST/sidecars/autostart/main.mjs"
echo "  usage-monitor-autostart 安裝並驗證完成。"

if [ -f "$PLUGINS_DIR/antigravity-localization/plugin.json" ]; then
  echo "提示：偵測到舊版簡體中文外掛 ($PLUGINS_DIR/antigravity-localization)，建議在 Customizations -> Plugins 停用或移除以避免衝突。"
fi

echo ""
echo "全部安裝完成！請開啟 Usage Monitor 面板 -> Controls -> General 將語言與 Antigravity 介面語言設為繁體中文 (zh-TW)，並重啟一次 Antigravity。"
