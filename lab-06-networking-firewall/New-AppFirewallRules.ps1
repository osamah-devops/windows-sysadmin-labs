<#
.SYNOPSIS
    Create least-privilege Defender Firewall rules for an application server.

.DESCRIPTION
    Adds an inbound Allow rule for HTTPS (TCP 443) on Domain/Private profiles
    and an outbound Allow rule for SQL (TCP 1433). Rules are created only if a
    rule of the same DisplayName does not already exist, so the script is
    idempotent.

.EXAMPLE
    .\New-AppFirewallRules.ps1
#>

[CmdletBinding(SupportsShouldProcess = $true)]
param(
    [int]$HttpsPort = 443,
    [int]$SqlPort   = 1433
)

Import-Module NetSecurity -ErrorAction Stop

function New-ScopedRule {
    param(
        [Parameter(Mandatory)][string]$DisplayName,
        [Parameter(Mandatory)][ValidateSet('Inbound', 'Outbound')][string]$Direction,
        [Parameter(Mandatory)][int]$LocalOrRemotePort,
        [Parameter(Mandatory)][hashtable]$PortParam
    )

    if (Get-NetFirewallRule -DisplayName $DisplayName -ErrorAction SilentlyContinue) {
        Write-Verbose "Rule '$DisplayName' already exists; skipping."
        return
    }
    if ($PSCmdlet.ShouldProcess($DisplayName, 'Create firewall rule')) {
        New-NetFirewallRule -DisplayName $DisplayName `
                            -Direction $Direction `
                            -Action Allow `
                            -Protocol TCP `
                            -Profile Domain, Private `
                            -Enabled True `
                            @PortParam | Out-Null
        Write-Verbose "Created rule '$DisplayName'."
    }
}

# Inbound HTTPS: filter on the local (listening) port.
New-ScopedRule -DisplayName 'App-Inbound-HTTPS' -Direction Inbound `
    -LocalOrRemotePort $HttpsPort -PortParam @{ LocalPort = $HttpsPort }

# Outbound SQL: filter on the remote (destination) port.
New-ScopedRule -DisplayName 'App-Outbound-SQL' -Direction Outbound `
    -LocalOrRemotePort $SqlPort -PortParam @{ RemotePort = $SqlPort }

Write-Host 'Firewall rules reconciled.' -ForegroundColor Green
Get-NetFirewallRule -DisplayName 'App-*' |
    Select-Object DisplayName, Direction, Action, Enabled |
    Format-Table -AutoSize
