<#
.SYNOPSIS
    Produce a read-only networking and connectivity baseline report.

.DESCRIPTION
    Captures IP configuration, DNS servers, and default gateway for active
    interfaces, then tests TCP reachability to a target host on the requested
    ports. Output is suitable for attaching to a change record.

.EXAMPLE
    .\Get-ConnectivityReport.ps1 -TargetHost db01.corp.local -Ports 1433,443
#>

[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$TargetHost,
    [int[]]$Ports = @(443)
)

Write-Host '==== IP Configuration ====' -ForegroundColor Cyan
Get-NetIPConfiguration |
    Where-Object { $_.NetAdapter.Status -eq 'Up' } |
    Select-Object InterfaceAlias,
                  @{ Name = 'IPv4'; Expression = { $_.IPv4Address.IPAddress } },
                  @{ Name = 'Gateway'; Expression = { $_.IPv4DefaultGateway.NextHop } },
                  @{ Name = 'DNS'; Expression = { ($_.DNSServer | Where-Object AddressFamily -eq 2).ServerAddresses -join ', ' } } |
    Format-Table -AutoSize

Write-Host '==== DNS Resolution ====' -ForegroundColor Cyan
try {
    Resolve-DnsName -Name $TargetHost -ErrorAction Stop |
        Where-Object QueryType -in 'A', 'AAAA' |
        Select-Object Name, Type, IPAddress |
        Format-Table -AutoSize
} catch {
    Write-Warning "DNS resolution failed for '$TargetHost': $($_.Exception.Message)"
}

Write-Host '==== TCP Port Reachability ====' -ForegroundColor Cyan
foreach ($port in $Ports) {
    $result = Test-NetConnection -ComputerName $TargetHost -Port $port -WarningAction SilentlyContinue
    [pscustomobject]@{
        Target           = $TargetHost
        Port             = $port
        TcpTestSucceeded = $result.TcpTestSucceeded
        RemoteAddress    = $result.RemoteAddress
    }
} | Format-Table -AutoSize
