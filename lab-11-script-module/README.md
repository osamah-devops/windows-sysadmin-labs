# Lab 11 — Reusable Functions & a Script Module

## Scenario
Your team keeps copy-pasting the same helper snippets (disk-space checks, service assurance, log-folder cleanup) into one-off scripts, and the drift is causing inconsistent behavior. You are asked to consolidate them into a proper, versioned PowerShell module with a manifest so the whole team imports one supported toolset.

## What you do
You package a set of well-formed, documented functions into a script module (`.psm1`) with a module manifest (`.psd1`) that controls the version, exported members, and metadata. The module follows the approved Verb-Noun convention, uses comment-based help, and can be imported by name once placed on the module path.

## Prerequisites
- Windows 10/11 or Windows Server 2022
- Windows PowerShell 5.1 or PowerShell 7
- Local administrator rights only for operations that change services (the module itself imports without elevation)

## Steps
1. Import the module directly from this folder to try it:
   ```powershell
   Import-Module .\OpsToolkit\OpsToolkit.psd1 -Force -Verbose
   Get-Command -Module OpsToolkit
   ```
2. Use the exported functions:
   ```powershell
   Get-DiskSpaceReport -Threshold 20
   Test-ServiceAssurance -Name 'Spooler' -DesiredStatus Running -EnsureStartupType Automatic -WhatIf
   Clear-OldLogs -Path 'C:\Logs' -RetentionDays 30 -WhatIf
   ```
3. Install it for the current user so it loads by name anywhere:
   ```powershell
   $dest = Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'PowerShell\Modules\OpsToolkit'
   Copy-Item .\OpsToolkit -Destination $dest -Recurse -Force
   Import-Module OpsToolkit
   ```

## Verification
```powershell
Get-Module -ListAvailable OpsToolkit | Select-Object Name, Version, ExportedCommands
Get-Help Get-DiskSpaceReport -Full | Select-Object -First 20
(Get-Module OpsToolkit).ExportedFunctions.Keys
```
Expected output: `Get-Module -ListAvailable` shows `OpsToolkit` at version `1.0.0` with three exported commands (`Get-DiskSpaceReport`, `Test-ServiceAssurance`, `Clear-OldLogs`). `Get-Help` returns full comment-based help for each function.

## Skills demonstrated
- Packaging reusable logic into a script module (`.psm1`) with a manifest (`.psd1`)
- Controlling versioning and the public surface with `FunctionsToExport` and `ModuleVersion`
- Writing production functions with `[CmdletBinding()]`, comment-based help, and `-WhatIf`/`-Confirm` support
- Following approved Verb-Noun naming and installing a module onto the module path
