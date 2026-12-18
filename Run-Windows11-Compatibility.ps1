
# ==========================================
# Windows 11 Compatibility Checker Launcher
# Repository: faisalkhanms
# ==========================================

$ErrorActionPreference = "Stop"

$ScriptUrl = "https://raw.githubusercontent.com/faisalkhanms/Windows-11-Compatibility-Checker-Launcher/main/Check-Windows11-Compatibility.ps1"

$ScriptPath = "$env:TEMP\Check-Windows11-Compatibility.ps1"

try {
    Write-Host "`nDownloading Windows 11 Compatibility Checker..." -ForegroundColor Cyan

    Invoke-WebRequest -Uri $ScriptUrl -OutFile $ScriptPath

    Write-Host "Download completed." -ForegroundColor Green

    Unblock-File -Path $ScriptPath

    Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass -Force

    Write-Host "`nStarting compatibility check..." -ForegroundColor Green

    & $ScriptPath
}
catch {
    Write-Host "ERROR: $($_.Exception.Message)" -ForegroundColor Red
}
