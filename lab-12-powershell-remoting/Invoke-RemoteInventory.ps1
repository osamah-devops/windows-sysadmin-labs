<#
.SYNOPSIS
    Collect a health/inventory report from multiple hosts over WinRM.

.DESCRIPTION
    Opens persistent PSSessions to the target computers, runs a single script
    block on each to gather uptime, OS, free space, and pending-reboot status,
    and returns one correlated object per host. Sessions are always cleaned up.

.PARAMETER ComputerName
    One or more target hostnames reachable over WinRM.

.PARAMETER Credential
    Optional credential for non-domain / cross-domain targets.

.EXAMPLE
    .\Invoke-RemoteInventory.ps1 -ComputerName srv01,srv02,srv03
#>

[CmdletBinding()]
param(
    [Parameter(Mandatory)][string[]]$ComputerName,
    [System.Management.Automation.PSCredential]$Credential
)

$sessionParams = @{ ComputerName = $ComputerName; ErrorAction = 'Continue' }
if ($Credential) { $sessionParams.Credential = $Credential }

Write-Verbose "Opening sessions to: $($ComputerName -join ', ')"
$sessions = New-PSSession @sessionParams

if (-not $sessions) { throw 'No sessions could be established.' }

try {
    $inventory = Invoke-Command -Session $sessions -ScriptBlock {
        $os   = Get-CimInstance -ClassName Win32_OperatingSystem
        $sys  = Get-CimInstance -ClassName Win32_ComputerSystem
        $disk = Get-CimInstance -ClassName Win32_LogicalDisk -Filter 'DeviceID = "C:"'

        # Pending-reboot heuristic: common flag locations.
        $pendingReboot = (Test-Path 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Component Based Servicing\RebootPending') -or
                         (Test-Path 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\WindowsUpdate\Auto Update\RebootRequired')

        [pscustomobject]@{
            OS            = $os.Caption
            UptimeHours   = [math]::Round(((Get-Date) - $os.LastBootUpTime).TotalHours, 1)
            MemoryGB      = [math]::Round($sys.TotalPhysicalMemory / 1GB, 1)
            CFreeGB       = [math]::Round($disk.FreeSpace / 1GB, 1)
            PendingReboot = $pendingReboot
        }
    }

    $inventory |
        Select-Object PSComputerName, OS, UptimeHours, MemoryGB, CFreeGB, PendingReboot |
        Sort-Object PSComputerName |
        Format-Table -AutoSize

    return $inventory
}
finally {
    if ($sessions) {
        Remove-PSSession -Session $sessions
        Write-Verbose 'Sessions closed.'
    }
}
