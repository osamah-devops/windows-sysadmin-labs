# Lab 08 — Event Logs & Monitoring

## Scenario
Users report intermittent slowness and a couple of unexpected reboots on a Windows Server 2022 host. Before escalating, you need to pull the relevant events efficiently (unexpected shutdowns, service failures, disk warnings, failed logons) and turn them into a concise health report for the incident ticket.

## What you do
You query the event logs with `Get-WinEvent` using `-FilterHashtable` (the fast, server-side filter) rather than piping everything through `Where-Object`, correlate the key event IDs, and generate an HTML/console health report. The report script is parameterized by lookback window.

## Prerequisites
- Windows 10/11 or Windows Server 2022
- Windows PowerShell 5.1 or 7 (`Microsoft.PowerShell.Diagnostics` module)
- Local administrator rights (Security log requires elevation)

## Steps
1. Open an elevated PowerShell session.
2. Generate a 24-hour health report:
   ```powershell
   .\Get-HealthReport.ps1 -Hours 24 -OutputPath 'C:\Reports\health.html' -Verbose
   ```
3. Spot-check a single category directly with an efficient filter:
   ```powershell
   Get-WinEvent -FilterHashtable @{
       LogName   = 'System'
       Id        = 6008          # unexpected shutdown
       StartTime = (Get-Date).AddDays(-7)
   } | Select-Object TimeCreated, Id, Message
   ```
4. Open the generated report:
   ```powershell
   Invoke-Item 'C:\Reports\health.html'
   ```

## Verification
```powershell
# Report file exists and non-empty
Get-Item 'C:\Reports\health.html' | Select-Object Name, Length

# Efficient server-side filtering returns typed event records
Get-WinEvent -FilterHashtable @{ LogName='System'; Level=2; StartTime=(Get-Date).AddHours(-24) } -MaxEvents 5 |
    Select-Object TimeCreated, Id, ProviderName
```
Expected output: `health.html` exists with `Length` greater than 0, and the ad-hoc `Get-WinEvent` query returns up to five Level 2 (Error) `System` events as objects with `TimeCreated`, `Id`, and `ProviderName`.

## Skills demonstrated
- Efficient event querying with `Get-WinEvent -FilterHashtable` (server-side filtering, not `Where-Object`)
- Correlating diagnostic event IDs (6008 unexpected shutdown, 7034/7031 service crash, 4625 failed logon, disk warnings)
- Turning raw events into a structured HTML/console health report
- Time-windowed, parameterized monitoring automation
