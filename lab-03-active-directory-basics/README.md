# Lab 03 — Active Directory Basics

## Scenario
A new department is onboarding and needs its own organizational unit, a security group for shared resource access, and user accounts provisioned from an HR spreadsheet. You are asked to build this in Active Directory in a repeatable way so the next department can be onboarded from the same tooling.

## What you do
Using the `ActiveDirectory` module (from RSAT), you create a dedicated OU, a security group scoped to that OU, and bulk-provision user accounts from a CSV. Accounts are created disabled-safe with a forced password change at first logon and are added to the department group. The script is idempotent so re-running it does not duplicate objects.

## Prerequisites
- Windows 10/11 or Windows Server 2022 joined to an Active Directory domain
- RSAT: Active Directory PowerShell module installed (`Add-WindowsCapability -Online -Name Rsat.ActiveDirectory.DS-LDS.Tools~~~~0.0.1.0`)
- Delegated rights to create OUs, groups, and users (Domain Admins or equivalent delegation)
- PowerShell 5.1 or 7

## Steps
1. On a domain-joined admin workstation, open an elevated PowerShell session.
2. Confirm the module is available:
   ```powershell
   Import-Module ActiveDirectory
   Get-ADDomain | Select-Object DNSRoot, DistinguishedName
   ```
3. Provision the OU, group, and users from the sample CSV:
   ```powershell
   .\New-DepartmentOnboarding.ps1 -DepartmentName 'Logistics' -CsvPath .\new-hires.csv -Verbose
   ```
4. Review what was created:
   ```powershell
   Get-ADOrganizationalUnit -Filter "Name -eq 'Logistics'"
   Get-ADGroupMember -Identity 'SG-Logistics-Staff'
   ```

## Verification
```powershell
# Users should exist inside the department OU and be members of the group
$ou = (Get-ADOrganizationalUnit -Filter "Name -eq 'Logistics'").DistinguishedName
Get-ADUser -SearchBase $ou -Filter * | Select-Object Name, Enabled, SamAccountName
Get-ADGroupMember -Identity 'SG-Logistics-Staff' | Select-Object Name
```
Expected output: each hire from the CSV appears as an enabled `ADUser` inside `OU=Logistics,...` and as a member of `SG-Logistics-Staff`.

## Skills demonstrated
- Active Directory object provisioning with `New-ADOrganizationalUnit`, `New-ADGroup`, `New-ADUser`
- Bulk, CSV-driven user onboarding with `Import-Csv` and idempotency checks
- Security-group scoping and membership management with `Add-ADGroupMember`
- Safe account provisioning (force password change at first logon, protected-from-deletion OU)
