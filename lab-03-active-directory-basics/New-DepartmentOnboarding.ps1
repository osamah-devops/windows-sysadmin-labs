<#
.SYNOPSIS
    Onboard a department in Active Directory: OU, security group, and users.

.DESCRIPTION
    Creates (idempotently) an organizational unit for the department, a global
    security group scoped to it, and user accounts imported from a CSV. New
    users are created enabled with a random initial password and are required
    to change it at first logon. Re-running skips objects that already exist.

.PARAMETER DepartmentName
    Friendly department name used to build the OU and group names.

.PARAMETER CsvPath
    CSV with columns: GivenName, Surname, SamAccountName, Title.

.EXAMPLE
    .\New-DepartmentOnboarding.ps1 -DepartmentName 'Logistics' -CsvPath .\new-hires.csv
#>

[CmdletBinding(SupportsShouldProcess = $true)]
param(
    [Parameter(Mandatory)][string]$DepartmentName,
    [Parameter(Mandatory)][string]$CsvPath
)

Import-Module ActiveDirectory -ErrorAction Stop

$domain      = Get-ADDomain
$domainDN    = $domain.DistinguishedName
$upnSuffix   = $domain.DNSRoot
$ouName      = $DepartmentName
$ouPath      = "OU=$ouName,$domainDN"
$groupName   = "SG-$DepartmentName-Staff"

# --- Organizational Unit -------------------------------------------------
if (-not (Get-ADOrganizationalUnit -Filter "Name -eq '$ouName'" -SearchBase $domainDN -ErrorAction SilentlyContinue)) {
    if ($PSCmdlet.ShouldProcess($ouPath, 'Create OU')) {
        New-ADOrganizationalUnit -Name $ouName -Path $domainDN -ProtectedFromAccidentalDeletion $true
        Write-Verbose "Created OU '$ouPath'."
    }
} else {
    Write-Verbose "OU '$ouName' already exists."
}

# --- Security Group ------------------------------------------------------
if (-not (Get-ADGroup -Filter "Name -eq '$groupName'" -ErrorAction SilentlyContinue)) {
    if ($PSCmdlet.ShouldProcess($groupName, 'Create security group')) {
        New-ADGroup -Name $groupName `
                    -GroupScope Global `
                    -GroupCategory Security `
                    -Path $ouPath `
                    -Description "Staff of the $DepartmentName department"
        Write-Verbose "Created group '$groupName'."
    }
} else {
    Write-Verbose "Group '$groupName' already exists."
}

# --- Users ---------------------------------------------------------------
$hires = Import-Csv -Path $CsvPath
foreach ($hire in $hires) {
    $sam = $hire.SamAccountName
    if (Get-ADUser -Filter "SamAccountName -eq '$sam'" -ErrorAction SilentlyContinue) {
        Write-Verbose "User '$sam' already exists; skipping."
        continue
    }

    # Generate a random initial password (16 chars) the user must change.
    Add-Type -AssemblyName System.Web
    $initialPassword = [System.Web.Security.Membership]::GeneratePassword(16, 4)
    $securePassword  = ConvertTo-SecureString $initialPassword -AsPlainText -Force

    if ($PSCmdlet.ShouldProcess($sam, 'Create AD user')) {
        New-ADUser -Name "$($hire.GivenName) $($hire.Surname)" `
                   -GivenName $hire.GivenName `
                   -Surname $hire.Surname `
                   -SamAccountName $sam `
                   -UserPrincipalName "$sam@$upnSuffix" `
                   -Title $hire.Title `
                   -Path $ouPath `
                   -AccountPassword $securePassword `
                   -ChangePasswordAtLogon $true `
                   -Enabled $true

        Add-ADGroupMember -Identity $groupName -Members $sam
        Write-Verbose "Created '$sam' and added to '$groupName' (initial password issued out-of-band)."
    }
}

Write-Host "Onboarding for '$DepartmentName' complete." -ForegroundColor Green
