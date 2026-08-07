# Lab 10 — Local Security Policy Baseline

## Scenario
A standalone Windows Server 2022 host in a DMZ is not joined to Active Directory, so it cannot receive centrally managed Group Policy. Security still requires a hardened baseline: strong password policy, account lockout, and an audit policy for logon events. You need to apply and export the local security policy in a way that is reproducible and reviewable.

## What you do
You export the current local security policy with `secedit /export` as a rollback point, apply a hardened security template (`.inf`) with `secedit /configure`, and enable audit subcategories with `auditpol`. The README also explains how the same settings are delivered by a Group Policy Object (GPO) on domain-joined machines, and where LGPO.exe fits for managing local policy at scale.

## Prerequisites
- Windows 10/11 or Windows Server 2022
- Windows PowerShell 5.1 or 7
- Local administrator rights
- `secedit.exe` and `auditpol.exe` (built in). LGPO.exe (from the Microsoft Security Compliance Toolkit) is optional for managing local policy objects as files.

## Steps
1. Open an elevated PowerShell session.
2. Back up the current policy, then apply the baseline template:
   ```powershell
   .\Apply-SecurityBaseline.ps1 -BackupDir 'C:\SecPolicyBackups' -TemplatePath .\security-baseline.inf -Verbose
   ```
3. Confirm the applied password/lockout settings and audit policy:
   ```powershell
   secedit /export /cfg "$env:TEMP\current.inf" | Out-Null
   Get-Content "$env:TEMP\current.inf" | Select-String 'MinimumPasswordLength|LockoutBadCount'
   auditpol /get /category:'Logon/Logoff'
   ```

### How this scales in a domain
On domain-joined machines you would not run `secedit` on each host. Instead you define these same settings once in a **Group Policy Object** (Computer Configuration -> Windows Settings -> Security Settings), link the GPO to the appropriate OU, and the domain pushes it to every member automatically. `LGPO.exe` bridges the two worlds: it imports/exports the **local** GPO as a backup, letting you version-control a baseline and apply it to non-domain hosts consistently.

## Verification
```powershell
secedit /export /cfg "$env:TEMP\verify.inf" | Out-Null
Get-Content "$env:TEMP\verify.inf" |
    Select-String 'MinimumPasswordLength|LockoutBadCount|PasswordComplexity'
auditpol /get /subcategory:'Logon'
```
Expected output: exported policy shows `MinimumPasswordLength = 14`, `PasswordComplexity = 1`, `LockoutBadCount = 5`. `auditpol` reports `Logon` auditing set to `Success and Failure`.

## Skills demonstrated
- Applying and exporting local security policy with `secedit /export` and `secedit /configure`
- Authoring a security template (`.inf`) for password, lockout, and complexity policy
- Configuring advanced audit policy subcategories with `auditpol`
- Explaining the relationship between local policy, Group Policy Objects, and LGPO.exe for fleet-scale hardening
