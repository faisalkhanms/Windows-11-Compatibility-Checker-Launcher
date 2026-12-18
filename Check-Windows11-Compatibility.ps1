
# ==========================================
# Windows 11 Compatibility Checker Launcher
# Beside IT Scripts
# ==========================================

$ErrorActionPreference = "Stop"

$ScriptUrl = "https://raw.githubusercontent.com/YOUR-USERNAME/Beside-IT-Scripts/main/Windows-11/Check-Windows11-Compatibility.ps1"

$ScriptPath = "$env:TEMP\Check-Windows11-Compatibility.ps1"

Write-Host "`nDownloading Windows 11 Compatibility Checker..." -ForegroundColor Cyan

try {
    Invoke-WebRequest -Uri $ScriptUrl -OutFile $ScriptPath

    Write-Host "Download completed." -ForegroundColor Green

    # Allow script execution in this PowerShell process only
    Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass -Force

    # Execute downloaded script
    & $ScriptPath
}
catch {
    Write-Host "ERROR: $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host "`nPress any key to exit..."
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
