# Lab 12 — PowerShell Remoting (WinRM)

## Scenario
You manage a small group of Windows Server 2022 hosts and need to collect uptime and pending-reboot status, then apply a configuration change across all of them without logging into each box. You will stand up WinRM remoting and run commands and scripts fan-out style from your admin workstation.

## What you do
You enable PowerShell Remoting with `Enable-PSRemoting`, run one-to-many commands with `Invoke-Command -ComputerName`, and use persistent sessions (`New-PSSession`) for multi-step work. A reporting script collects an inventory across all targets in parallel, and the README covers trusted-hosts configuration for non-domain scenarios.

## Prerequisites
- Windows 10/11 or Windows Server 2022 on both the admin host and targets
- Windows PowerShell 5.1 or PowerShell 7
- Local administrator rights on the targets; network reachability on TCP 5985 (HTTP) / 5986 (HTTPS)
- Domain membership (Kerberos) or, for workgroup hosts, TrustedHosts configured (shown below)

## Steps
1. On each target server, enable remoting once (run elevated):
   ```powershell
   Enable-PSRemoting -Force
   ```
2. For non-domain targets, on the admin host add them to TrustedHosts (domain hosts skip this):
   ```powershell
   Set-Item WSMan:\localhost\Client\TrustedHosts -Value 'srv01,srv02,srv03' -Force
   Restart-Service WinRM
   ```
3. Run an ad-hoc command against all servers:
   ```powershell
   Invoke-Command -ComputerName srv01,srv02,srv03 -ScriptBlock { $env:COMPUTERNAME; (Get-Uptime) }
   ```
4. Collect a fan-out inventory report with the included script:
   ```powershell
   .\Invoke-RemoteInventory.ps1 -ComputerName srv01,srv02,srv03 -Verbose
   ```

## Verification
```powershell
# Remoting is listening
Test-WSMan -ComputerName srv01

# One-to-many returns per-host objects tagged with PSComputerName
Invoke-Command -ComputerName srv01,srv02 -ScriptBlock { Get-Service WinRM } |
    Select-Object PSComputerName, Name, Status
```
Expected output: `Test-WSMan` returns product/version info (no error). The `Invoke-Command` call returns one `WinRM` service object per host, each stamped with its originating `PSComputerName` and `Status = Running`.

## Skills demonstrated
- Enabling and validating WinRM with `Enable-PSRemoting` and `Test-WSMan`
- One-to-many execution with `Invoke-Command -ComputerName` and persistent `New-PSSession`
- Configuring `TrustedHosts` for workgroup/non-domain remoting
- Fan-out inventory collection and result correlation via `PSComputerName`
