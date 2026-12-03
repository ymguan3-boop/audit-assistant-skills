# 在 Obsidian 開啟指定筆記並帶到前景
# 用法：
#   powershell -ExecutionPolicy Bypass -File open_in_obsidian.ps1 -Path "資料庫建置及產出/工作底稿/xxx/yyy.md"
#   powershell -ExecutionPolicy Bypass -File open_in_obsidian.ps1 -Path "資料庫建置及產出/工作底稿/xxx/yyy.md" -Vault 2ndbrain
param(
    [Parameter(Mandatory = $true)][string]$Path,
    [string]$Vault = "2ndbrain"
)

$ErrorActionPreference = "Stop"
$exe = "C:\Program Files\Obsidian\Obsidian.exe"

# 去掉 .md、統一斜線
$file = ($Path -replace '\.md$', '') -replace '\\', '/'
$uri = "obsidian://open?vault=" + [uri]::EscapeDataString($Vault) + "&file=" + [uri]::EscapeDataString($file)

if (-not (Get-Process Obsidian -ErrorAction SilentlyContinue)) {
    Start-Process $exe
    Start-Sleep -Seconds 8
}

Start-Process $uri
Start-Sleep -Seconds 4

Add-Type @"
using System;
using System.Runtime.InteropServices;
public class ObsWin {
    [DllImport("user32.dll")] public static extern bool ShowWindowAsync(IntPtr hWnd, int nCmdShow);
    [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr hWnd);
}
"@

$p = Get-Process Obsidian -ErrorAction SilentlyContinue |
    Where-Object { $_.MainWindowHandle -ne 0 } |
    Sort-Object StartTime -Descending |
    Select-Object -First 1

if ($p) {
    [ObsWin]::ShowWindowAsync($p.MainWindowHandle, 3) | Out-Null   # 3 = SW_MAXIMIZE
    [ObsWin]::SetForegroundWindow($p.MainWindowHandle) | Out-Null
    Start-Sleep -Milliseconds 800
    Write-Output ("OPENED: " + $p.MainWindowTitle)
} else {
    Write-Output "OPENED: (找不到 Obsidian 視窗，請確認程式已啟動)"
}
