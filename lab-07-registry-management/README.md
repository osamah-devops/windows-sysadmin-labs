# Lab 07 — Registry Management

## Scenario
A vendor requires a specific registry value to enable TLS 1.2 for their .NET application, and change control requires that any registry modification be backed up and reversible. You need to export the affected key first, apply the change safely, and be able to prove what changed.

## What you do
You export the target key with `reg export` for a rollback point, read and write values through the PowerShell Registry provider (`HKLM:`/`HKCU:`) using `Get-ItemProperty`/`New-Item`/`Set-ItemProperty`, and confirm the result. Every write is guarded and the script never touches keys outside the intended path.

## Prerequisites
- Windows 10/11 or Windows Server 2022
- Windows PowerShell 5.1 or 7 (Registry provider)
- Local administrator rights for `HKLM` writes

## Steps
1. Open an elevated PowerShell session.
2. Back up the target key and apply the TLS 1.2 client settings:
   ```powershell
   .\Set-RegistryValue.ps1 -BackupDir 'C:\RegBackups' -Verbose
   ```
3. Read the values back through the provider:
   ```powershell
   $base = 'HKLM:\SOFTWARE\Microsoft\.NETFramework\v4.0.30319'
   Get-ItemProperty -Path $base |
       Select-Object SystemDefaultTlsVersions, SchUseStrongCrypto
   ```
4. If you ever need to revert, re-import the backup:
   ```powershell
   reg import 'C:\RegBackups\NETFramework-v4.0.30319-<timestamp>.reg'
   ```

## Verification
```powershell
$base = 'HKLM:\SOFTWARE\Microsoft\.NETFramework\v4.0.30319'
Get-ItemProperty -Path $base |
    Select-Object SystemDefaultTlsVersions, SchUseStrongCrypto
Test-Path 'C:\RegBackups'
```
Expected output: both `SystemDefaultTlsVersions` and `SchUseStrongCrypto` return `1` (DWORD), and a timestamped `.reg` backup file exists under `C:\RegBackups`.

## Skills demonstrated
- Safe, reversible registry changes with export-before-write discipline (`reg export`)
- Reading and writing values through the Registry provider (`Get-ItemProperty`, `New-Item`, `New-ItemProperty`, `Set-ItemProperty`)
- Creating missing keys idempotently and setting correctly typed values (DWORD)
- Change-control-friendly automation with backups and verification
