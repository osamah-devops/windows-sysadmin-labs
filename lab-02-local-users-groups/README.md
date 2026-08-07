# Lab 02 — Local Users & Groups + Password Policy

## Scenario
A standalone application server hosts a line-of-business service that must run under a dedicated local service account, and a contractor needs temporary interactive access. Corporate policy requires a minimum password length and lockout threshold on every non-domain host, so you must provision the accounts and harden the local password policy consistently.

## What you do
You provision a local service account and a contractor account with `New-LocalUser`, add them to the right local groups with `Add-LocalGroupMember`, and enforce a baseline local password and lockout policy with `net accounts`. Everything is scripted for repeatable, auditable provisioning and the script is safe to re-run.

## Prerequisites
- Windows 10/11 or Windows Server 2022
- Windows PowerShell 5.1 or PowerShell 7 (`Microsoft.PowerShell.LocalAccounts` module)
- Local administrator rights
- Not a domain controller (local accounts do not exist on DCs)

## Steps
1. Open an elevated PowerShell session.
2. Provision the accounts and groups (idempotent — skips accounts that already exist):
   ```powershell
   .\New-LocalAccounts.ps1 -Verbose
   ```
3. Apply the local password and lockout baseline:
   ```powershell
   .\Set-LocalPasswordPolicy.ps1 -MinLength 14 -MaxAgeDays 60 -LockoutThreshold 5
   ```
4. Review the resulting accounts and group membership:
   ```powershell
   Get-LocalUser | Select-Object Name, Enabled, PasswordExpires, LastLogon
   Get-LocalGroupMember -Group 'Remote Desktop Users'
   ```

## Verification
```powershell
# Confirm the service account exists and password never expires
Get-LocalUser -Name 'svc-lob' | Select-Object Name, Enabled, PasswordExpires

# Confirm the applied password policy
net accounts
```
Expected output: `svc-lob` shows `Enabled = True` and `PasswordExpires` blank (never expires). `net accounts` reports `Minimum password length: 14`, `Lockout threshold: 5`, and `Maximum password age (days): 60`.

## Skills demonstrated
- Local identity provisioning with `New-LocalUser`, `Set-LocalUser`, `Add-LocalGroupMember`
- Idempotent, re-runnable account automation with existence checks
- Enforcing local password length, age, and account lockout policy via `net accounts`
- Least-privilege service account design (dedicated account, no unnecessary group membership)
