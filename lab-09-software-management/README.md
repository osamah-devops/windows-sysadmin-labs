# Lab 09 — Software Management

## Scenario
Security asks for an up-to-date inventory of installed applications across your Windows fleet and wants a repeatable way to install and update a standard toolset (7-Zip, Git, Notepad++) plus a couple of PowerShell modules used by the ops team. You need a scripted, auditable approach rather than clicking through installers.

## What you do
You inventory installed software from the registry uninstall keys (more reliable than `Win32_Product`), use `winget` to install/upgrade a defined package set idempotently, and install PowerShell modules with PowerShellGet / the newer PSResourceGet (`Install-PSResource`/`Install-Module`). Output is a CSV inventory for the security team.

## Prerequisites
- Windows 10/11 or Windows Server 2022
- Windows PowerShell 5.1 or PowerShell 7
- `winget` (App Installer) available for package management
- Internet access to the PowerShell Gallery and winget sources; admin rights for machine-scope installs

## Steps
1. Open an elevated PowerShell session.
2. Export an installed-software inventory:
   ```powershell
   .\Get-InstalledSoftware.ps1 -OutputCsv 'C:\Reports\software-inventory.csv' -Verbose
   ```
3. Install / update the standard toolset via winget:
   ```powershell
   .\Install-StandardTools.ps1 -Verbose
   ```
4. Install the ops PowerShell modules (prefers PSResourceGet, falls back to PowerShellGet):
   ```powershell
   .\Install-OpsModules.ps1 -Modules 'Pester','PSScriptAnalyzer' -Verbose
   ```

## Verification
```powershell
# Inventory produced
Import-Csv 'C:\Reports\software-inventory.csv' | Select-Object -First 5 DisplayName, DisplayVersion, Publisher

# A managed package is present
winget list --id Git.Git

# Modules installed
Get-Module -ListAvailable Pester, PSScriptAnalyzer | Select-Object Name, Version
```
Expected output: the CSV lists installed apps with version/publisher, `winget list` shows Git present, and `Get-Module -ListAvailable` returns the requested modules with version numbers.

## Skills demonstrated
- Reliable software inventory from registry uninstall keys (avoiding slow, side-effecting `Win32_Product`)
- Idempotent package installation and upgrades with `winget install`/`winget upgrade`
- PowerShell module management with PSResourceGet (`Install-PSResource`) and PowerShellGet (`Install-Module`)
- Producing CSV inventory artifacts for security and audit stakeholders
