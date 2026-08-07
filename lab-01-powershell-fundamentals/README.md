# Lab 01 — PowerShell Fundamentals for Admins

## Scenario
You have just inherited a fleet of Windows 11 workstations and Windows Server 2022 hosts with no documentation. Before automating anything, you need to be fluent in how PowerShell exposes the system as objects so you can inspect processes, services, files, and the registry consistently instead of scraping text.

## What you do
You work through the object pipeline the way a real administrator does: discover what an object is with `Get-Member`, shape results with `Where-Object`, `Select-Object`, and `ForEach-Object`, sort and group data, and navigate the filesystem and registry through PowerShell providers. The included script prints a short, annotated tour so the behavior is reproducible on any host.

## Prerequisites
- Windows 10/11 or Windows Server 2022
- Windows PowerShell 5.1 or PowerShell 7
- Local administrator rights recommended (some providers and processes require elevation)

## Steps
1. Open PowerShell.
2. Run the guided tour script from this folder:
   ```powershell
   .\Invoke-PipelineTour.ps1
   ```
3. Inspect any object type yourself to build the habit:
   ```powershell
   Get-Service | Get-Member
   Get-Process | Where-Object CPU -gt 10 | Select-Object Name, CPU, Id
   Get-ChildItem C:\Windows\System32 -Filter *.dll | Measure-Object
   ```
4. Explore providers (filesystem, registry, environment, certificates):
   ```powershell
   Get-PSProvider
   Get-ChildItem Env: | Sort-Object Name
   Get-ChildItem HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion | Select-Object -First 5
   ```

## Verification
```powershell
# Should return the five processes using the most CPU as objects, not text
Get-Process | Sort-Object CPU -Descending | Select-Object -First 5 Name, Id, CPU
```
Expected output: a formatted table with `Name`, `Id`, and `CPU` columns, sorted highest CPU first. Running `Get-PSProvider` should list at least `FileSystem`, `Registry`, `Environment`, `Alias`, and `Function`.

## Skills demonstrated
- Reasoning about PowerShell's object pipeline instead of parsing text
- Object discovery with `Get-Member`; filtering, projection, and iteration with `Where-Object`/`Select-Object`/`ForEach-Object`
- Sorting, grouping, and aggregating with `Sort-Object`, `Group-Object`, `Measure-Object`
- Navigating FileSystem, Registry, and Environment providers through a common interface
