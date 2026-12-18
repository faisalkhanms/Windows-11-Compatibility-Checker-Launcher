
# Windows 11 Compatibility Checker Launcher

$ErrorActionPreference = "Stop"

$ScriptUrl = "https://raw.githubusercontent.com/faisalkhanms/Windows-11-Compatibility-Checker-Launcher/main/Windows-11/Check-Windows11-Compatibility.ps1"

$ScriptPath = "$env:TEMP\Check-Windows11-Compatibility.ps1"

try {
    Write-Host "Downloading Windows 11 Compatibility Checker..." -ForegroundColor Cyan

    Invoke-WebRequest -Uri $ScriptUrl -OutFile $ScriptPath

    Unblock-File -Path $ScriptPath

    Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass -Force

    Write-Host "Starting compatibility check..." -ForegroundColor Green

    & $ScriptPath
}
catch {
    Write-Host "Error: $($_.Exception.Message)" -ForegroundColor Red
}
