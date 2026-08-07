# Lab 04 — SMB File Shares & NTFS Permissions

## Scenario
The finance team needs a departmental file share on a Windows Server 2022 file server. Managers require read/write, auditors require read-only, and no one else should see the data. You need to create the share and lock down both the share-level and NTFS permissions so the effective (most restrictive) access is correct.

## What you do
You create the folder and SMB share with `New-SmbShare`, then set NTFS ACLs with `Get-Acl`/`Set-Acl` so effective access is the intersection of share and NTFS rights. The script disables inheritance on the data folder, grants explicit group access, and reports the resulting effective permissions.

## Prerequisites
- Windows 10/11 or Windows Server 2022 (Server role recommended for real shares)
- Windows PowerShell 5.1 or 7 (`SmbShare` module + `Get-Acl`/`Set-Acl`)
- Local administrator rights
- Security groups (here local groups are used; substitute AD groups on a domain)

## Steps
1. Open an elevated PowerShell session.
2. Create the demonstration groups (or map to your AD groups):
   ```powershell
   New-LocalGroup -Name 'Finance-Managers' -ErrorAction SilentlyContinue
   New-LocalGroup -Name 'Finance-Auditors' -ErrorAction SilentlyContinue
   ```
3. Create the share and apply layered permissions:
   ```powershell
   .\New-DepartmentShare.ps1 -ShareName 'Finance' -Path 'D:\Shares\Finance' `
       -FullAccessGroup 'Finance-Managers' -ReadAccessGroup 'Finance-Auditors' -Verbose
   ```
4. Inspect the results:
   ```powershell
   Get-SmbShare -Name 'Finance' | Format-List Name, Path, Description
   Get-SmbShareAccess -Name 'Finance'
   (Get-Acl 'D:\Shares\Finance').Access | Format-Table IdentityReference, FileSystemRights, AccessControlType
   ```

## Verification
```powershell
# Share-level ACL: managers Change, auditors Read, no Everyone
Get-SmbShareAccess -Name 'Finance'

# NTFS effective access for the auditors group should be read-only
Get-Acl 'D:\Shares\Finance' | Select-Object -ExpandProperty Access |
    Where-Object IdentityReference -match 'Finance-Auditors'
```
Expected output: `Get-SmbShareAccess` shows `Finance-Managers = Change`, `Finance-Auditors = Read`, and no `Everyone` entry. NTFS ACL shows `Finance-Auditors` with `ReadAndExecute` and `Finance-Managers` with `Modify`.

## Skills demonstrated
- Provisioning SMB shares with `New-SmbShare` and share-level ACLs via `Grant-SmbShareAccess`/`Revoke-SmbShareAccess`
- Managing NTFS DACLs with `Get-Acl`/`Set-Acl` and `System.Security.AccessControl` rule objects
- Reasoning about effective access as the intersection of share and NTFS permissions
- Disabling ACL inheritance to enforce least privilege on sensitive data
