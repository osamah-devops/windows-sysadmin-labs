<#
.SYNOPSIS
    Enforce a service's startup type and optionally ensure it is running.

.DESCRIPTION
    Audits the current configuration of a Windows service and corrects the
    startup type if it has drifted. With -EnsureRunning the service is started
    if stopped. Reports before/after state.

.EXAMPLE
    .\Set-ServiceStartup.ps1 -ServiceName Spooler -StartupType Automatic -EnsureRunning
#>

[CmdletBinding(SupportsShouldProcess = $true)]
param(
    [Parameter(Mandatory)][string]$ServiceName,
    [ValidateSet('Automatic', 'Manual', 'Disabled')][string]$StartupType = 'Automatic',
    [switch]$EnsureRunning
)

$service = Get-Service -Name $ServiceName -ErrorAction Stop
Write-Verbose "Current: $($service.Name) Status=$($service.Status) StartType=$($service.StartType)"

if ($service.StartType -ne $StartupType) {
    if ($PSCmdlet.ShouldProcess($ServiceName, "Set startup type to $StartupType")) {
        Set-Service -Name $ServiceName -StartupType $StartupType
        Write-Verbose "Startup type set to $StartupType."
    }
} else {
    Write-Verbose "Startup type already $StartupType; no change."
}

if ($EnsureRunning -and $service.Status -ne 'Running') {
    if ($PSCmdlet.ShouldProcess($ServiceName, 'Start service')) {
        Start-Service -Name $ServiceName
        Write-Verbose "Service started."
    }
}

Get-Service -Name $ServiceName | Select-Object Name, Status, StartType | Format-Table -AutoSize
