$ErrorActionPreference = "Stop"

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$SkillRoot = Split-Path -Parent $ScriptDir
$PluginsDir = Join-Path $env:USERPROFILE ".gemini\config\plugins"
$UsageMonitorDir = Join-Path $PluginsDir "usage-monitor"
$AutostartSrc = Join-Path $SkillRoot "resources\usage-monitor-autostart"
$AutostartDst = Join-Path $PluginsDir "usage-monitor-autostart"

Write-Host "[1/3] 檢查前置工具 (git, node)..." -ForegroundColor Cyan
if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
    throw "找不到 git，請先安裝 Git (https://git-scm.com/) 後再重試。"
}
if (-not (Get-Command node -ErrorAction SilentlyContinue)) {
    throw "找不到 node，請先安裝 Node.js LTS (https://nodejs.org/) 後再重試。"
}

New-Item -ItemType Directory -Path $PluginsDir -Force | Out-Null

Write-Host "[2/3] 安裝 / 檢查 usage-monitor 外掛..." -ForegroundColor Cyan
if (Test-Path (Join-Path $UsageMonitorDir "plugin.json")) {
    Write-Host "  已安裝 usage-monitor，略過克隆。" -ForegroundColor Green
} else {
    git clone --filter=blob:none --single-branch https://github.com/yuhuan-dev/antigravity-usage-monitor.git $UsageMonitorDir
    Write-Host "  usage-monitor 安裝完成。" -ForegroundColor Green
}

Write-Host "[3/3] 安裝 usage-monitor-autostart 開機自動載入外掛..." -ForegroundColor Cyan
if (Test-Path $AutostartDst) {
    Remove-Item -Path $AutostartDst -Recurse -Force
}
Copy-Item -Path $AutostartSrc -Destination $AutostartDst -Recurse -Force
node --check (Join-Path $AutostartDst "sidecars\autostart\main.mjs")
Write-Host "  usage-monitor-autostart 安裝並驗證完成。" -ForegroundColor Green

$LegacyZhCnDir = Join-Path $PluginsDir "antigravity-localization"
if (Test-Path (Join-Path $LegacyZhCnDir "plugin.json")) {
    Write-Host "提示：偵測到舊版簡體中文外掛 ($LegacyZhCnDir)，建議在 Customizations -> Plugins 停用或移除以避免衝突。" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "全部安裝完成！請開啟 Usage Monitor 面板 -> Controls -> General 將語言與 Antigravity 介面語言設為繁體中文 (zh-TW)，並重啟一次 Antigravity。" -ForegroundColor Green
