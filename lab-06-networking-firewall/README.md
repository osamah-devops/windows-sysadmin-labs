# Lab 06 — Windows Networking & Defender Firewall

## Scenario
A newly deployed application server must reach a database on port 1433 and serve HTTPS on 443, but should not accept any inbound traffic that is not explicitly required. Before opening anything you need to document the current IP configuration and confirm outbound connectivity, then add tightly scoped firewall rules.

## What you do
You capture the interface, IP, DNS, and gateway configuration with `Get-NetIPConfiguration`, validate reachability with `Test-NetConnection`, and create least-privilege inbound/outbound rules with `New-NetFirewallRule` from the `NetSecurity` module. A diagnostics script produces a connectivity report you can attach to a change ticket.

## Prerequisites
- Windows 10/11 or Windows Server 2022
- Windows PowerShell 5.1 or 7 (`NetSecurity`, `NetTCPIP` modules)
- Local administrator rights (required to create firewall rules)

## Steps
1. Open an elevated PowerShell session.
2. Produce the connectivity baseline report:
   ```powershell
   .\Get-ConnectivityReport.ps1 -TargetHost 'db01.corp.local' -Ports 1433,443 -Verbose
   ```
3. Create the scoped firewall rules (inbound HTTPS, outbound SQL):
   ```powershell
   .\New-AppFirewallRules.ps1 -Verbose
   ```
4. Review the rules that were created:
   ```powershell
   Get-NetFirewallRule -DisplayName 'App-*' |
       Select-Object DisplayName, Direction, Action, Enabled
   ```

## Verification
```powershell
# Confirm the inbound HTTPS rule and its port filter
Get-NetFirewallRule -DisplayName 'App-Inbound-HTTPS' |
    Get-NetFirewallPortFilter |
    Select-Object Protocol, LocalPort

# Confirm outbound reachability to the database port
Test-NetConnection -ComputerName 'db01.corp.local' -Port 1433 |
    Select-Object ComputerName, RemotePort, TcpTestSucceeded
```
Expected output: the HTTPS rule shows `Protocol = TCP`, `LocalPort = 443`, `Direction = Inbound`, `Action = Allow`. `Test-NetConnection` returns `TcpTestSucceeded = True` when the database is reachable.

## Skills demonstrated
- Documenting host networking with `Get-NetIPConfiguration`, `Get-NetIPAddress`, `Get-DnsClientServerAddress`
- Connectivity and port testing with `Test-NetConnection`
- Least-privilege firewall engineering with `New-NetFirewallRule` (scoped protocol, port, profile, direction)
- Producing change-ready connectivity documentation
