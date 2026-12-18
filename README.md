
# Beside IT - Windows Administration Scripts

## Windows 11 Compatibility Checker

Checks whether a Windows computer meets Windows 11 upgrade requirements.

### Requirements
- Windows 10 or Windows 11
- PowerShell 5.1 or later
- Administrator privileges recommended
- Internet connection

### Method 1 - Direct execution

Open PowerShell as Administrator:

```powershell
irm https://raw.githubusercontent.com/faisalkhanms/Windows-11-Compatibility-Checker-Launcher/main/Run-Windows11-Compatibility.ps1 | iex
```

### Method 2 - Manual execution

```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass

cd "$env:USERPROFILE\Desktop"

.\Check-Windows11-Compatibility.ps1
```

### Output

The compatibility report is saved to the Desktop:

Windows11-Compatibility-Report.csv
