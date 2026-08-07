<#
.SYNOPSIS
    Apply a baseline local password and account lockout policy.

.DESCRIPTION
    Wraps 'net accounts' to enforce minimum password length, maximum password
    age, and account lockout threshold on a standalone Windows host. On a
    domain member these settings are normally delivered by Group Policy; this
    script targets standalone / workgroup servers.

.EXAMPLE
    .\Set-LocalPasswordPolicy.ps1 -MinLength 14 -MaxAgeDays 60 -LockoutThreshold 5
#>

[CmdletBinding(SupportsShouldProcess = $true)]
param(
    [ValidateRange(0, 128)][int]$MinLength        = 14,
    [ValidateRange(0, 999)][int]$MaxAgeDays       = 60,
    [ValidateRange(0, 999)][int]$LockoutThreshold = 5,
    [ValidateRange(1, 99999)][int]$LockoutDurationMinutes = 15
)

if ($PSCmdlet.ShouldProcess($env:COMPUTERNAME, 'Apply local password policy')) {
    & net accounts "/minpwlen:$MinLength" "/maxpwage:$MaxAgeDays" | Out-Null
    & net accounts "/lockoutthreshold:$LockoutThreshold" | Out-Null
    & net accounts "/lockoutduration:$LockoutDurationMinutes" "/lockoutwindow:$LockoutDurationMinutes" | Out-Null
    Write-Host 'Local password policy applied. Current settings:' -ForegroundColor Green
}

& net accounts
