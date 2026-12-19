# Antigravity 繁體中文模式 Skill（含右上角額度與上下文監控）

專為 **Google Antigravity Desktop** 設計的課程用 **Antigravity Skill**，讓學員能快速一鍵安裝：

- **完整繁體中文介面（`zh-TW`）**：採用原生外掛與內建繁中翻譯包（5,700+ 筆詞條），**不修改 `app.asar`**、不影響程式碼區塊與 AI 回覆、官方更新後持續生效。
- **右上角額度與上下文監控**：即時顯示剩餘額度、上下文窗口用量、重置倒數與生成速度。
- **開機自動套用（免開面板）**：隨附 `usage-monitor-autostart` 輕量背景外掛，解決每次重啟都需要手動打開 Usage Monitor 面板才會變中文的問題。

---

## 學員安裝方式（上課用）

### 步驟 1：安裝本 Skill 到 Antigravity

> 請將下方指令中的 `emmalady1029` 替換成實際的 GitHub 帳號名稱。

**Windows（PowerShell）：**
```powershell
New-Item -ItemType Directory -Path "$env:USERPROFILE\.gemini\config\skills" -Force | Out-Null
git clone https://github.com/emmalady1029/antigravity-zh-tw-skill.git "$env:USERPROFILE\.gemini\config\skills\antigravity-zh-tw"
```

**macOS / Linux（終端機）：**
```bash
mkdir -p ~/.gemini/config/skills
git clone https://github.com/emmalady1029/antigravity-zh-tw-skill.git ~/.gemini/config/skills/antigravity-zh-tw
```

### 步驟 2：在 Antigravity 對話框輸入指令

打開 Antigravity，直接輸入：

```text
幫我安裝 Antigravity 繁體中文模式
```

AI 會自動讀取本 Skill 並完成外掛部署。

### 步驟 3：首次切換繁體中文（只需操作一次）

1. 點擊 AI 回覆中的 **Usage Monitor** 按鈕（或右側邊欄 / 右上角膠囊）開啟面板。
2. 進入 **Controls → General**：
   - **Language** → 選擇 **繁體中文（`zh-TW`）**
   - **Antigravity UI Language / Host UI Language** → 選擇 **繁體中文（`zh-TW`）**
3. **重啟一次 Antigravity**。之後每次開啟都會自動變成繁體中文並在右上角顯示額度與上下文監控！

---

## 進階：手動執行一鍵安裝腳本

如果學員想直接用終端機安裝，不需要透過 AI：

- **Windows（PowerShell）**：
  ```powershell
  powershell -ExecutionPolicy Bypass -File "$env:USERPROFILE\.gemini\config\skills\antigravity-zh-tw\scripts\install.ps1"
  ```
- **macOS / Linux**：
  ```bash
  bash ~/.gemini/config/skills/antigravity-zh-tw/scripts/install.sh
  ```

---

## 移除方式

若想還原回原始英文介面：
1. 在 Antigravity 左側 **Customizations → Plugins** 中停用或移除 `usage-monitor-autostart` 與 `usage-monitor`（或只將 `Usage Monitor` 內的介面語言改回「原始語言」）。
2. 如需刪除本 Skill，移除 `~/.gemini/config/skills/antigravity-zh-tw` 目錄即可。

---

## 致謝與授權

- 監控與繁體中文翻譯核心使用開源專案 [yuhuan-dev/antigravity-usage-monitor](https://github.com/yuhuan-dev/antigravity-usage-monitor)。
- 本 Skill 與自動載入外掛以 [MIT License](LICENSE) 授權發布。
