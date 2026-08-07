<#
.SYNOPSIS
    Provision local service and contractor accounts idempotently.

.DESCRIPTION
    Creates a dedicated local service account (svc-lob) whose password never
    expires and a contractor account (contractor1) added to Remote Desktop
    Users. Existing accounts are left in place, so the script is safe to re-run.

.NOTES
    Requires elevation. Passwords are prompted for and never hard-coded.
#>

[CmdletBinding(SupportsShouldProcess = $true)]
param(
    [string]$ServiceAccountName    = 'svc-lob',
    [string]$ContractorAccountName = 'contractor1'
)

Import-Module Microsoft.PowerShell.LocalAccounts -ErrorAction Stop

function New-ManagedLocalUser {
    param(
        [Parameter(Mandatory)][string]$Name,
        [Parameter(Mandatory)][string]$Description,
        [Parameter(Mandatory)][securestring]$Password,
        [switch]$PasswordNeverExpires
    )

    if (Get-LocalUser -Name $Name -ErrorAction SilentlyContinue) {
        Write-Verbose "Local user '$Name' already exists; skipping creation."
        return
    }

    if ($PSCmdlet.ShouldProcess($Name, 'Create local user')) {
        New-LocalUser -Name $Name `
                      -Password $Password `
                      -Description $Description `
                      -PasswordNeverExpires:$PasswordNeverExpires `
                      -ErrorAction Stop | Out-Null
        Write-Verbose "Created local user '$Name'."
    }
}

# Prompt for passwords rather than embedding them.
$svcPassword        = Read-Host -AsSecureString -Prompt "Password for $ServiceAccountName"
$contractorPassword = Read-Host -AsSecureString -Prompt "Password for $ContractorAccountName"

New-ManagedLocalUser -Name $ServiceAccountName `
                     -Description 'Dedicated service account for the LOB application' `
                     -Password $svcPassword `
                     -PasswordNeverExpires

New-ManagedLocalUser -Name $ContractorAccountName `
                     -Description 'Temporary contractor interactive access' `
                     -Password $contractorPassword

# Contractor needs RDP access; add only if not already a member.
$rdpMembers = Get-LocalGroupMember -Group 'Remote Desktop Users' -ErrorAction SilentlyContinue
if ($rdpMembers.Name -notcontains "$env:COMPUTERNAME\$ContractorAccountName") {
    if ($PSCmdlet.ShouldProcess($ContractorAccountName, 'Add to Remote Desktop Users')) {
        Add-LocalGroupMember -Group 'Remote Desktop Users' -Member $ContractorAccountName -ErrorAction Stop
        Write-Verbose "Added '$ContractorAccountName' to Remote Desktop Users."
    }
}

Write-Host 'Local account provisioning complete.' -ForegroundColor Green
Get-LocalUser -Name $ServiceAccountName, $ContractorAccountName |
    Select-Object Name, Enabled, PasswordExpires |
    Format-Table -AutoSize
