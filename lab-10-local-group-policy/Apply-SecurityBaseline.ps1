<#
.SYNOPSIS
    Back up and apply a local security policy baseline on a standalone host.

.DESCRIPTION
    Exports the current local security policy for rollback, applies a hardened
    security template with secedit, and enables logon/logoff audit subcategories
    with auditpol. Intended for non-domain hosts; domain members receive these
    settings via Group Policy instead.

.EXAMPLE
    .\Apply-SecurityBaseline.ps1 -BackupDir C:\SecPolicyBackups -TemplatePath .\security-baseline.inf
#>

[CmdletBinding(SupportsShouldProcess = $true)]
param(
    [string]$BackupDir    = 'C:\SecPolicyBackups',
    [string]$TemplatePath = (Join-Path $PSScriptRoot 'security-baseline.inf')
)

if (-not (Test-Path $TemplatePath)) {
    throw "Security template not found at '$TemplatePath'."
}

New-Item -Path $BackupDir -ItemType Directory -Force | Out-Null
$timestamp  = Get-Date -Format 'yyyyMMdd-HHmmss'
$backupFile = Join-Path $BackupDir "local-secpol-$timestamp.inf"

# --- Backup ---------------------------------------------------------------
if ($PSCmdlet.ShouldProcess($backupFile, 'Export current local security policy')) {
    & secedit /export /cfg $backupFile | Out-Null
    Write-Verbose "Current policy exported to '$backupFile'."
}

# --- Apply ----------------------------------------------------------------
if ($PSCmdlet.ShouldProcess($TemplatePath, 'Apply security baseline')) {
    $db  = Join-Path $env:TEMP 'baseline.sdb'
    $log = Join-Path $BackupDir "apply-$timestamp.log"
    & secedit /configure /db $db /cfg $TemplatePath /log $log /quiet
    Write-Verbose "Applied baseline; secedit log at '$log'."
}

# --- Audit policy ---------------------------------------------------------
if ($PSCmdlet.ShouldProcess('Logon/Logoff auditing', 'Enable Success and Failure')) {
    & auditpol /set /subcategory:'Logon'  /success:enable /failure:enable | Out-Null
    & auditpol /set /subcategory:'Logoff' /success:enable /failure:enable | Out-Null
    Write-Verbose 'Enabled Logon/Logoff auditing (Success and Failure).'
}

Write-Host 'Security baseline applied. Current effective settings:' -ForegroundColor Green
$verify = Join-Path $env:TEMP "verify-$timestamp.inf"
& secedit /export /cfg $verify | Out-Null
Get-Content $verify | Select-String 'MinimumPasswordLength|PasswordComplexity|LockoutBadCount'
& auditpol /get /subcategory:'Logon'
