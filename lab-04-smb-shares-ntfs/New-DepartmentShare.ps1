<#
.SYNOPSIS
    Create an SMB share with layered share-level and NTFS permissions.

.DESCRIPTION
    Creates the data folder and SMB share, sets share-level ACLs (Change for the
    full-access group, Read for the read-only group, removes Everyone), then
    applies NTFS permissions with inheritance disabled so effective access is
    the intersection of the two. Idempotent where practical.

.EXAMPLE
    .\New-DepartmentShare.ps1 -ShareName Finance -Path D:\Shares\Finance `
        -FullAccessGroup Finance-Managers -ReadAccessGroup Finance-Auditors
#>

[CmdletBinding(SupportsShouldProcess = $true)]
param(
    [Parameter(Mandatory)][string]$ShareName,
    [Parameter(Mandatory)][string]$Path,
    [Parameter(Mandatory)][string]$FullAccessGroup,
    [Parameter(Mandatory)][string]$ReadAccessGroup
)

Import-Module SmbShare -ErrorAction Stop

# --- Folder --------------------------------------------------------------
if (-not (Test-Path -Path $Path)) {
    if ($PSCmdlet.ShouldProcess($Path, 'Create data folder')) {
        New-Item -Path $Path -ItemType Directory -Force | Out-Null
        Write-Verbose "Created folder '$Path'."
    }
}

# --- SMB share -----------------------------------------------------------
if (-not (Get-SmbShare -Name $ShareName -ErrorAction SilentlyContinue)) {
    if ($PSCmdlet.ShouldProcess($ShareName, 'Create SMB share')) {
        New-SmbShare -Name $ShareName `
                     -Path $Path `
                     -Description "$ShareName departmental share" `
                     -FullAccess $FullAccessGroup `
                     -ReadAccess $ReadAccessGroup `
                     -FolderEnumerationMode AccessBased | Out-Null
        Write-Verbose "Created SMB share '$ShareName'."
    }
} else {
    Write-Verbose "Share '$ShareName' already exists; reconciling share ACLs."
}

# --- Share-level ACL reconciliation --------------------------------------
# Remove the default Everyone grant if present, then grant the intended rights.
Revoke-SmbShareAccess -Name $ShareName -AccountName 'Everyone' -Force -ErrorAction SilentlyContinue | Out-Null
Grant-SmbShareAccess  -Name $ShareName -AccountName $FullAccessGroup -AccessRight Change -Force | Out-Null
Grant-SmbShareAccess  -Name $ShareName -AccountName $ReadAccessGroup -AccessRight Read   -Force | Out-Null

# --- NTFS permissions ----------------------------------------------------
$acl = Get-Acl -Path $Path

# Disable inheritance and drop inherited rules for a clean least-privilege ACL.
$acl.SetAccessRuleProtection($true, $false)

# Ensure SYSTEM and local Administrators retain full control (operational safety).
foreach ($principal in 'NT AUTHORITY\SYSTEM', 'BUILTIN\Administrators') {
    $rule = New-Object System.Security.AccessControl.FileSystemAccessRule(
        $principal, 'FullControl', 'ContainerInherit,ObjectInherit', 'None', 'Allow')
    $acl.AddAccessRule($rule)
}

# Managers: Modify. Auditors: ReadAndExecute.
$managerRule = New-Object System.Security.AccessControl.FileSystemAccessRule(
    $FullAccessGroup, 'Modify', 'ContainerInherit,ObjectInherit', 'None', 'Allow')
$auditorRule = New-Object System.Security.AccessControl.FileSystemAccessRule(
    $ReadAccessGroup, 'ReadAndExecute', 'ContainerInherit,ObjectInherit', 'None', 'Allow')
$acl.AddAccessRule($managerRule)
$acl.AddAccessRule($auditorRule)

if ($PSCmdlet.ShouldProcess($Path, 'Apply NTFS ACL')) {
    Set-Acl -Path $Path -AclObject $acl
    Write-Verbose "Applied NTFS ACL to '$Path'."
}

Write-Host 'Share and permissions configured. Effective access summary:' -ForegroundColor Green
Get-SmbShareAccess -Name $ShareName | Format-Table AccountName, AccessRight, AccessControlType -AutoSize
(Get-Acl -Path $Path).Access |
    Select-Object IdentityReference, FileSystemRights, AccessControlType |
    Format-Table -AutoSize
