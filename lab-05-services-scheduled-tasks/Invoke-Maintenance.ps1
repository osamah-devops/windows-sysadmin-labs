<#
.SYNOPSIS
    Nightly maintenance: clean temp files and write a run log.

.DESCRIPTION
    Removes files older than a retention window from the Windows temp folders
    and appends a summary to a log under ProgramData. Designed to run
    unattended from a scheduled task; all actions are logged.
#>

[CmdletBinding()]
param(
    [int]$RetentionDays = 7
)

$logDir  = Join-Path $env:ProgramData 'Maintenance'
$logFile = Join-Path $logDir 'maintenance.log'
New-Item -Path $logDir -ItemType Directory -Force | Out-Null

function Write-Log {
    param([string]$Message)
    $line = "{0}  {1}" -f (Get-Date -Format 's'), $Message
    Add-Content -Path $logFile -Value $line
}

$cutoff  = (Get-Date).AddDays(-$RetentionDays)
$targets = @("$env:SystemRoot\Temp", $env:TEMP) | Sort-Object -Unique

Write-Log "=== Maintenance run started (retention $RetentionDays days) ==="
$totalRemoved = 0

foreach ($path in $targets) {
    if (-not (Test-Path $path)) { continue }
    $stale = Get-ChildItem -Path $path -Recurse -File -Force -ErrorAction SilentlyContinue |
             Where-Object { $_.LastWriteTime -lt $cutoff }
    foreach ($file in $stale) {
        try {
            Remove-Item -Path $file.FullName -Force -ErrorAction Stop
            $totalRemoved++
        } catch {
            Write-Log "WARN could not remove $($file.FullName): $($_.Exception.Message)"
        }
    }
    Write-Log "Processed '$path'."
}

Write-Log "=== Maintenance run complete. Removed $totalRemoved stale files. ==="
Write-Host "Maintenance complete. Removed $totalRemoved files. Log: $logFile"
