---
name: antigravity-zh-tw
description: >-
  Install and configure Traditional Chinese (zh-TW) UI localization and the
  top-right quota & context monitor for Google Antigravity Desktop (with
  auto-start on launch so users do not need to open the panel manually).
  Use when the user asks to install Antigravity Traditional Chinese mode,
  繁體中文模式, 繁體中文化, or quota/context monitoring.
---

# Antigravity 繁體中文模式安裝指引（`antigravity-zh-tw`）

本 Skill 會為學員安裝以下兩個零侵入（不修改 `app.asar`）的原生外掛：
1. **`usage-monitor`**（`yuhuan-dev/antigravity-usage-monitor`）：內建 5,700+ 筆詞條的 **Antigravity 宿主介面繁體中文（`zh-TW`）翻譯包**，並在右上角標題列顯示**剩餘額度、上下文用量與重置倒數**。
2. **`usage-monitor-autostart`**（本 Skill 隨附於 [resources/usage-monitor-autostart](./resources/usage-monitor-autostart)）：以無介面背景服務（`has_web_ui: false`）在 Antigravity 啟動時立即喚起 `usage-monitor` 背景橋接，讓**每次重開 Antigravity 都自動變繁體中文並掛載右上角膠囊**，無需手動點開面板；開啟面板時自動讓位，不重複佔資源。

## 執行步驟

### 步驟 1：偵測作業系統與前置工具
確認使用者為 Windows、macOS 或 Linux，並確認本機已安裝 `git` 與 `node`。若缺少其中之一，先引導使用者安裝。

### 步驟 2：執行對應平台的安裝腳本
從本 Skill 目錄執行對應腳本（若沙箱限制網路或寫入 `~/.gemini/config/plugins`，請僅針對安裝步驟申請權限）：

- **Windows（PowerShell）**：
  ```powershell
  powershell -ExecutionPolicy Bypass -File "./scripts/install.ps1"
  ```
- **macOS / Linux（Bash）**：
  ```bash
  bash "./scripts/install.sh"
  ```

腳本會自動完成：
1. 若 `~/.gemini/config/plugins/usage-monitor` 尚未安裝，則從 GitHub 克隆 `yuhuan-dev/antigravity-usage-monitor`（若已存在則略過或保持現狀）。
2. 將隨附的 [resources/usage-monitor-autostart](./resources/usage-monitor-autostart) 複製到 `~/.gemini/config/plugins/usage-monitor-autostart`。
3. 若偵測到舊版簡體中文外掛目錄 `~/.gemini/config/plugins/antigravity-localization`，提醒使用者可於外掛頁停用或移除，避免與繁體中文衝突。

### 步驟 3：驗證安裝結果
1. 執行 `node --check` 確認 `~/.gemini/config/plugins/usage-monitor-autostart/sidecars/autostart/main.mjs` 語法正確。
2. 確認 `~/.gemini/config/plugins/usage-monitor/plugin.json` 與 `~/.gemini/config/plugins/usage-monitor-autostart/plugin.json` 皆存在且可正常解析。

### 步驟 4：引導學員完成首次繁體中文切換（只需做一次）
安裝完成後，請用**繁體中文**回覆學員並提供以下兩個可點擊連結：
- `[Usage Monitor](sidecar://usage-monitor/panel/)`
- `[Usage Monitor 開機自動載入](customization://usage-monitor-autostart)`

並明確指引學員完成首次設定：
1. 點擊 `[Usage Monitor](sidecar://usage-monitor/panel/)`（或右上角監控膠囊）打開面板。
2. 切換到 **Controls（控制中心）→ General（一般）**：
   - **Language（面板語言）** → 選 **繁體中文（`zh-TW`）**
   - **Antigravity UI Language / Host UI Language（Antigravity 介面語言）** → 選 **繁體中文（`zh-TW`）**（可選「淺度」保留英文工程術語，或「深度」全翻譯）
3. **重啟一次 Antigravity**：首次重啟會啟用本機回環除錯埠與自動載入外掛；之後每次開啟 Antigravity 都會自動呈現繁體中文介面與右上角監控膠囊，不需再手動打開面板。
