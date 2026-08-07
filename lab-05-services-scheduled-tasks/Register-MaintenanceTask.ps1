<#
.SYNOPSIS
    Register a nightly maintenance scheduled task running as SYSTEM.

.DESCRIPTION
    Builds trigger, action, principal, and settings objects and registers (or
    re-registers) a daily scheduled task that invokes Invoke-Maintenance.ps1.
    Runs whether or not a user is logged on, with restart-on-failure settings.

.EXAMPLE
    .\Register-MaintenanceTask.ps1 -TaskName Nightly-Maintenance -Time 02:30
#>

[CmdletBinding(SupportsShouldProcess = $true)]
param(
    [string]$TaskName = 'Nightly-Maintenance',
    [string]$Time     = '02:30'
)

Import-Module ScheduledTasks -ErrorAction Stop

$scriptPath = Join-Path $PSScriptRoot 'Invoke-Maintenance.ps1'
if (-not (Test-Path $scriptPath)) {
    throw "Maintenance script not found at '$scriptPath'."
}

$action = New-ScheduledTaskAction -Execute 'powershell.exe' `
    -Argument "-NoProfile -ExecutionPolicy Bypass -File `"$scriptPath`""

$trigger = New-ScheduledTaskTrigger -Daily -At $Time

# Run as SYSTEM with highest privileges, no interactive session required.
$principal = New-ScheduledTaskPrincipal -UserId 'SYSTEM' -LogonType ServiceAccount -RunLevel Highest

$settings = New-ScheduledTaskSettingsSet `
    -StartWhenAvailable `
    -RestartCount 3 `
    -RestartInterval (New-TimeSpan -Minutes 5) `
    -ExecutionTimeLimit (New-TimeSpan -Hours 1) `
    -DontStopOnIdleEnd

# Re-register cleanly so settings changes always take effect.
if (Get-ScheduledTask -TaskName $TaskName -ErrorAction SilentlyContinue) {
    if ($PSCmdlet.ShouldProcess($TaskName, 'Unregister existing task')) {
        Unregister-ScheduledTask -TaskName $TaskName -Confirm:$false
    }
}

if ($PSCmdlet.ShouldProcess($TaskName, 'Register scheduled task')) {
    Register-ScheduledTask -TaskName $TaskName `
        -Action $action `
        -Trigger $trigger `
        -Principal $principal `
        -Settings $settings `
        -Description 'Nightly temp-file cleanup and logging.' | Out-Null
    Write-Host "Registered scheduled task '$TaskName' at $Time daily." -ForegroundColor Green
}

Get-ScheduledTask -TaskName $TaskName | Select-Object TaskName, State | Format-Table -AutoSize
