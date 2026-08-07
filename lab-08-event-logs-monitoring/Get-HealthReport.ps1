<#
.SYNOPSIS
    Build a Windows host health report from the event logs.

.DESCRIPTION
    Uses Get-WinEvent with FilterHashtable for efficient server-side filtering
    across System, Application, and Security logs. Summarizes unexpected
    shutdowns, service failures, error-level events, and failed logons within
    a lookback window, then writes an HTML report and prints a console summary.

.EXAMPLE
    .\Get-HealthReport.ps1 -Hours 24 -OutputPath C:\Reports\health.html
#>

[CmdletBinding()]
param(
    [int]$Hours = 24,
    [string]$OutputPath = (Join-Path $env:TEMP 'health.html')
)

$start = (Get-Date).AddHours(-$Hours)

function Get-EventsSafe {
    param([hashtable]$Filter, [int]$Max = 200)
    # No-matches raises a terminating error; treat as empty.
    try {
        Get-WinEvent -FilterHashtable $Filter -MaxEvents $Max -ErrorAction Stop
    } catch [System.Exception] {
        @()
    }
}

Write-Verbose "Collecting events since $start ..."

$unexpectedShutdowns = Get-EventsSafe -Filter @{ LogName = 'System'; Id = 6008; StartTime = $start }
$serviceFailures     = Get-EventsSafe -Filter @{ LogName = 'System'; Id = 7031, 7034; StartTime = $start }
$systemErrors        = Get-EventsSafe -Filter @{ LogName = 'System'; Level = 2; StartTime = $start }
$appErrors           = Get-EventsSafe -Filter @{ LogName = 'Application'; Level = 2; StartTime = $start }
$failedLogons        = Get-EventsSafe -Filter @{ LogName = 'Security'; Id = 4625; StartTime = $start }
$diskWarnings        = Get-EventsSafe -Filter @{ LogName = 'System'; ProviderName = 'disk', 'Ntfs'; Level = 2, 3; StartTime = $start }

$summary = [pscustomobject]@{
    HostName            = $env:COMPUTERNAME
    WindowHours         = $Hours
    Generated           = Get-Date
    UnexpectedShutdowns = $unexpectedShutdowns.Count
    ServiceFailures     = $serviceFailures.Count
    SystemErrors        = $systemErrors.Count
    ApplicationErrors   = $appErrors.Count
    FailedLogons        = $failedLogons.Count
    DiskWarnings        = $diskWarnings.Count
}

# --- Console summary -----------------------------------------------------
Write-Host "==== Health Report: $($summary.HostName) (last $Hours h) ====" -ForegroundColor Cyan
$summary | Format-List

# --- HTML report ---------------------------------------------------------
$style = @'
<style>
 body { font-family: Segoe UI, Arial, sans-serif; margin: 24px; }
 h1 { color: #1f3a5f; } h2 { color: #2a5d84; margin-top: 24px; }
 table { border-collapse: collapse; width: 100%; }
 th, td { border: 1px solid #ccc; padding: 6px 10px; text-align: left; font-size: 13px; }
 th { background: #eef3f8; }
</style>
'@

$sections = @()
$sections += $summary | ConvertTo-Html -As List -PreContent '<h1>Host Health Summary</h1>' -Fragment

function Add-DetailTable {
    param($Events, [string]$Title)
    if ($Events.Count -eq 0) { return "<h2>$Title</h2><p>None in window.</p>" }
    $Events |
        Select-Object TimeCreated, Id, ProviderName, LevelDisplayName,
                      @{ N = 'Message'; E = { ($_.Message -split "`n")[0] } } |
        Sort-Object TimeCreated -Descending |
        ConvertTo-Html -PreContent "<h2>$Title</h2>" -Fragment
}

$sections += Add-DetailTable -Events $unexpectedShutdowns -Title 'Unexpected Shutdowns (6008)'
$sections += Add-DetailTable -Events $serviceFailures     -Title 'Service Failures (7031/7034)'
$sections += Add-DetailTable -Events $failedLogons        -Title 'Failed Logons (4625)'
$sections += Add-DetailTable -Events $diskWarnings        -Title 'Disk / NTFS Warnings'

$html = ConvertTo-Html -Head $style -Body ($sections -join "`n") `
    -Title "Health Report - $($summary.HostName)"

$reportDir = Split-Path -Path $OutputPath -Parent
if ($reportDir -and -not (Test-Path $reportDir)) {
    New-Item -Path $reportDir -ItemType Directory -Force | Out-Null
}
$html | Out-File -FilePath $OutputPath -Encoding UTF8
Write-Host "HTML report written to $OutputPath" -ForegroundColor Green
