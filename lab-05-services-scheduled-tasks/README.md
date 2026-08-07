# Lab 05 — Services & Scheduled Tasks

## Scenario
A monitoring agent service keeps drifting to Manual start after patching, and the operations team wants a nightly maintenance job that cleans temporary files and writes a log. You need to enforce the service startup configuration and register a reliable scheduled task that runs unattended.

## What you do
You audit and correct a service's startup type and state with `Get-Service`/`Set-Service`, then build a scheduled task from explicit trigger, action, principal, and settings objects with `Register-ScheduledTask`. The maintenance script it runs is included and logs its work.

## Prerequisites
- Windows 10/11 or Windows Server 2022
- Windows PowerShell 5.1 or 7 (`ScheduledTasks` module)
- Local administrator rights (required to change services and register tasks in the system scope)

## Steps
1. Open an elevated PowerShell session.
2. Enforce the desired service configuration (example uses the Print Spooler; substitute your agent service):
   ```powershell
   .\Set-ServiceStartup.ps1 -ServiceName 'Spooler' -StartupType Automatic -EnsureRunning -Verbose
   ```
3. Register the nightly maintenance task:
   ```powershell
   .\Register-MaintenanceTask.ps1 -TaskName 'Nightly-Maintenance' -Time '02:30' -Verbose
   ```
4. Trigger it once on demand to confirm it works:
   ```powershell
   Start-ScheduledTask -TaskName 'Nightly-Maintenance'
   Get-Content "$env:ProgramData\Maintenance\maintenance.log" -Tail 10
   ```

## Verification
```powershell
# Service should be Automatic and Running
Get-Service -Name 'Spooler' | Select-Object Name, Status, StartType

# Task should be registered and Ready
Get-ScheduledTask -TaskName 'Nightly-Maintenance' |
    Select-Object TaskName, State
Get-ScheduledTaskInfo -TaskName 'Nightly-Maintenance' |
    Select-Object LastRunTime, LastTaskResult, NextRunTime
```
Expected output: the service reports `StartType = Automatic`, `Status = Running`. The task shows `State = Ready`, and after a manual run `LastTaskResult = 0` (success) with a populated `maintenance.log`.

## Skills demonstrated
- Auditing and enforcing service startup type and state with `Get-Service`/`Set-Service`
- Building scheduled tasks from `New-ScheduledTaskTrigger`, `-Action`, `-Principal`, and `-Settings` objects
- Registering unattended jobs under `SYSTEM` with `Register-ScheduledTask`
- Idempotent task registration and post-run validation with `Get-ScheduledTaskInfo`
