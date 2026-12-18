
# ==========================================================
# Windows 11 Compatibility Checker
# Repository: faisalkhanms
# Compatible: Windows PowerShell 5.1
# ==========================================================

$ErrorActionPreference = "SilentlyContinue"
$Results = @()

function Add-Check {
    param($Component, $Detected, $Requirement, $Status)

    $script:Results += [PSCustomObject]@{
        Component   = $Component
        Detected    = $Detected
        Requirement = $Requirement
        Status      = $Status
    }
}

Write-Host "`n============================================" -ForegroundColor Cyan
Write-Host "       WINDOWS 11 COMPATIBILITY CHECK" -ForegroundColor Cyan
Write-Host "============================================" -ForegroundColor Cyan

# 1. Operating System
$OS = Get-CimInstance Win32_OperatingSystem
$Build = [int]$OS.BuildNumber

if ($Build -ge 22000) {
    $OSStatus = "PASS"
    $OSDetails = "Already running Windows 11"
}
elseif ($OS.ProductType -eq 1 -and $Build -ge 19041) {
    $OSStatus = "PASS"
    $OSDetails = "Windows 10 - upgrade assessment"
}
else {
    $OSStatus = "FAIL"
    $OSDetails = "Unsupported or older Windows version"
}

Add-Check "Operating System" `
    "$($OS.Caption), Version $($OS.Version), Build $Build" `
    "Supported upgrade source" $OSStatus

# 2. Processor
$CPU = Get-CimInstance Win32_Processor | Select-Object -First 1

$CPUDetails = "$($CPU.Name), $($CPU.NumberOfCores) cores, $($CPU.MaxClockSpeed) MHz"

if ($CPU.AddressWidth -eq 64 -and
    $CPU.NumberOfCores -ge 2 -and
    $CPU.MaxClockSpeed -ge 1000) {
    $CPUStatus = "CHECK REQUIRED"
}
else {
    $CPUStatus = "FAIL"
}

Add-Check "Processor" $CPUDetails `
    "64-bit, 1 GHz+, 2+ cores, approved CPU model" $CPUStatus

# 3. RAM
$RAMGB = [math]::Round($OS.TotalVisibleMemorySize / 1MB, 2)
$RAMStatus = if ($RAMGB -ge 4) { "PASS" } else { "FAIL" }

Add-Check "RAM" "$RAMGB GB" "Minimum 4 GB" $RAMStatus

# 4. System Disk
$SystemDrive = $env:SystemDrive.TrimEnd(':')
$Partition = Get-Partition -DriveLetter $SystemDrive
$Disk = Get-Disk -Number $Partition.DiskNumber

$DiskGB = [math]::Round($Disk.Size / 1GB, 2)
$DiskStatus = if ($DiskGB -ge 64) { "PASS" } else { "FAIL" }

Add-Check "System Disk" "$DiskGB GB, $($Disk.PartitionStyle)" `
    "Minimum 64 GB storage device" $DiskStatus

# 5. TPM
$TPM = Get-CimInstance `
    -Namespace "root\CIMV2\Security\MicrosoftTpm" `
    -ClassName Win32_Tpm

if ($TPM -and $TPM.SpecVersion -match '2\.0') {
    $TPMStatus = "PASS"
    $TPMDetails = "TPM 2.0, $($TPM.SpecVersion)"
}
elseif ($TPM) {
    $TPMStatus = "FAIL"
    $TPMDetails = "TPM detected: $($TPM.SpecVersion)"
}
else {
    $TPMStatus = "FAIL"
    $TPMDetails = "TPM not detected"
}

Add-Check "TPM" $TPMDetails "TPM 2.0 required" $TPMStatus

# 6. UEFI Firmware
$Firmware = (Get-ItemProperty `
    "HKLM:\SYSTEM\CurrentControlSet\Control").PEFirmwareType

if ($Firmware -eq 2) {
    $FirmwareStatus = "PASS"
    $FirmwareDetails = "UEFI"
}
elseif ($Firmware -eq 1) {
    $FirmwareStatus = "FAIL"
    $FirmwareDetails = "Legacy BIOS"
}
else {
    $FirmwareStatus = "CHECK REQUIRED"
    $FirmwareDetails = "Unknown"
}

Add-Check "Firmware" $FirmwareDetails "UEFI required" $FirmwareStatus

# 7. Secure Boot
try {
    $SecureBoot = Confirm-SecureBootUEFI -ErrorAction Stop

    if ($SecureBoot) {
        $SecureBootStatus = "PASS"
        $SecureBootDetails = "Enabled"
    }
    else {
        $SecureBootStatus = "CHECK REQUIRED"
        $SecureBootDetails = "Disabled - check UEFI Secure Boot capability"
    }
}
catch {
    $SecureBootStatus = "CHECK REQUIRED"
    $SecureBootDetails = "Unable to verify"
}

Add-Check "Secure Boot" $SecureBootDetails `
    "UEFI Secure Boot capable" $SecureBootStatus

# 8. Architecture
$Architecture = $OS.OSArchitecture
$ArchStatus = if ($Architecture -match "64") { "PASS" } else { "FAIL" }

Add-Check "Architecture" $Architecture "64-bit" $ArchStatus

# 9. Graphics
$GPU = Get-CimInstance Win32_VideoController |
    Select-Object -First 1

Add-Check "Graphics" "$($GPU.Name), Driver $($GPU.DriverVersion)" `
    "DirectX 12 and WDDM 2.0" "CHECK REQUIRED"

# 10. Report
Write-Host "`n========== COMPATIBILITY RESULTS ==========" -ForegroundColor Cyan

$Results | Format-Table Component, Detected, Requirement, Status -AutoSize -Wrap

# Detect actual Desktop location
$DesktopPath = [Environment]::GetFolderPath("Desktop")

# Fallback if Desktop folder is unavailable
if ([string]::IsNullOrWhiteSpace($DesktopPath) -or
    !(Test-Path $DesktopPath)) {
    $DesktopPath = $env:TEMP
}

$ReportPath = Join-Path $DesktopPath "Windows11-Compatibility-Report.csv"

$Results | Export-Csv -Path $ReportPath -NoTypeInformation -Encoding UTF8

$Failed = @($Results | Where-Object { $_.Status -eq "FAIL" }).Count
$Unknown = @($Results | Where-Object { $_.Status -eq "CHECK REQUIRED" }).Count

Write-Host "`nFailed checks: $Failed"
Write-Host "Checks requiring verification: $Unknown"

if ($Failed -gt 0) {
    Write-Host "`nRESULT: REQUIREMENTS FAILED" -ForegroundColor Red
}
elseif ($Unknown -gt 0) {
    Write-Host "`nRESULT: FURTHER VERIFICATION REQUIRED" -ForegroundColor Yellow
}
else {
    Write-Host "`nRESULT: PRELIMINARY HARDWARE CHECKS PASSED" -ForegroundColor Green
}

Write-Host "`nReport saved: $ReportPath" -ForegroundColor Green
Write-Host "`n============================================"
