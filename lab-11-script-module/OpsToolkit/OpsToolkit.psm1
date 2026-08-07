<#
    OpsToolkit - shared operations helper functions.
    Exported members are controlled by the manifest (OpsToolkit.psd1).
#>

function Get-DiskSpaceReport {
    <#
    .SYNOPSIS
        Report fixed-disk free space and flag volumes below a threshold.
    .DESCRIPTION
        Returns one object per fixed logical disk with size, free space, and a
        Low flag when the free percentage falls below the threshold.
    .PARAMETER Threshold
        Free-space percentage below which a volume is flagged as Low.
    .EXAMPLE
        Get-DiskSpaceReport -Threshold 15
    #>
    [CmdletBinding()]
    param(
        [ValidateRange(1, 99)][int]$Threshold = 15
    )

    Get-CimInstance -ClassName Win32_LogicalDisk -Filter 'DriveType = 3' |
        ForEach-Object {
            $freePct = if ($_.Size -gt 0) { [math]::Round(($_.FreeSpace / $_.Size) * 100, 1) } else { 0 }
            [pscustomobject]@{
                Drive     = $_.DeviceID
                SizeGB    = [math]::Round($_.Size / 1GB, 1)
                FreeGB    = [math]::Round($_.FreeSpace / 1GB, 1)
                FreePct   = $freePct
                Low       = $freePct -lt $Threshold
            }
        }
}

function Test-ServiceAssurance {
    <#
    .SYNOPSIS
        Ensure a service has the desired status and startup type.
    .DESCRIPTION
        Checks a service and, if it has drifted, corrects the startup type and/or
        starts it. Supports -WhatIf and -Confirm because it changes system state.
    .EXAMPLE
        Test-ServiceAssurance -Name Spooler -DesiredStatus Running -EnsureStartupType Automatic
    #>
    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'Medium')]
    param(
        [Parameter(Mandatory)][string]$Name,
        [ValidateSet('Running', 'Stopped')][string]$DesiredStatus = 'Running',
        [ValidateSet('Automatic', 'Manual', 'Disabled')][string]$EnsureStartupType
    )

    $svc = Get-Service -Name $Name -ErrorAction Stop

    if ($EnsureStartupType -and $svc.StartType -ne $EnsureStartupType) {
        if ($PSCmdlet.ShouldProcess($Name, "Set startup type $EnsureStartupType")) {
            Set-Service -Name $Name -StartupType $EnsureStartupType
        }
    }

    if ($DesiredStatus -eq 'Running' -and $svc.Status -ne 'Running') {
        if ($PSCmdlet.ShouldProcess($Name, 'Start service')) { Start-Service -Name $Name }
    } elseif ($DesiredStatus -eq 'Stopped' -and $svc.Status -ne 'Stopped') {
        if ($PSCmdlet.ShouldProcess($Name, 'Stop service')) { Stop-Service -Name $Name }
    }

    Get-Service -Name $Name | Select-Object Name, Status, StartType
}

function Clear-OldLogs {
    <#
    .SYNOPSIS
        Remove log files older than a retention window.
    .DESCRIPTION
        Deletes files under a path whose LastWriteTime is older than the
        retention window. Destructive, so it supports -WhatIf and -Confirm.
    .EXAMPLE
        Clear-OldLogs -Path C:\Logs -RetentionDays 30 -WhatIf
    #>
    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param(
        [Parameter(Mandatory)][string]$Path,
        [ValidateRange(1, 3650)][int]$RetentionDays = 30,
        [string]$Filter = '*.log'
    )

    if (-not (Test-Path $Path)) { throw "Path '$Path' does not exist." }
    $cutoff  = (Get-Date).AddDays(-$RetentionDays)
    $removed = 0

    Get-ChildItem -Path $Path -Filter $Filter -Recurse -File -ErrorAction SilentlyContinue |
        Where-Object { $_.LastWriteTime -lt $cutoff } |
        ForEach-Object {
            if ($PSCmdlet.ShouldProcess($_.FullName, 'Remove file')) {
                Remove-Item -Path $_.FullName -Force
                $removed++
            }
        }

    [pscustomobject]@{ Path = $Path; RetentionDays = $RetentionDays; FilesRemoved = $removed }
}

Export-ModuleMember -Function Get-DiskSpaceReport, Test-ServiceAssurance, Clear-OldLogs
