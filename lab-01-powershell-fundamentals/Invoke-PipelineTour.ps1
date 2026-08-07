<#
.SYNOPSIS
    Guided, read-only tour of the PowerShell object pipeline and providers.

.DESCRIPTION
    Demonstrates the core administrative building blocks: object discovery,
    filtering, projection, iteration, aggregation, and provider navigation.
    Every command is read-only and safe to run on any Windows host.

.EXAMPLE
    .\Invoke-PipelineTour.ps1
#>

[CmdletBinding()]
param()

function Write-Section {
    param([string]$Title)
    Write-Host ''
    Write-Host "==== $Title ====" -ForegroundColor Cyan
}

Write-Section 'Objects, not text: Get-Member on a service'
Get-Service -Name 'Spooler' -ErrorAction SilentlyContinue |
    Get-Member -MemberType Property |
    Select-Object -First 8 Name, Definition |
    Format-Table -AutoSize

Write-Section 'Filtering with Where-Object'
Get-Service |
    Where-Object { $_.Status -eq 'Running' } |
    Select-Object -First 5 Name, Status |
    Format-Table -AutoSize

Write-Section 'Projection with Select-Object'
Get-Process |
    Sort-Object -Property WorkingSet -Descending |
    Select-Object -First 5 Name, Id, @{ Name = 'MemoryMB'; Expression = { [math]::Round($_.WorkingSet / 1MB, 1) } } |
    Format-Table -AutoSize

Write-Section 'Iteration with ForEach-Object'
1..3 | ForEach-Object { "Iteration $_ squared is $($_ * $_)" }

Write-Section 'Aggregation with Group-Object and Measure-Object'
Get-Service |
    Group-Object -Property Status |
    Select-Object Name, Count |
    Format-Table -AutoSize

Write-Section 'Providers available on this host'
Get-PSProvider | Select-Object Name, Drives | Format-Table -AutoSize

Write-Section 'FileSystem provider: largest files in System32'
Get-ChildItem -Path "$env:SystemRoot\System32" -Filter *.exe -ErrorAction SilentlyContinue |
    Sort-Object Length -Descending |
    Select-Object -First 5 Name, @{ Name = 'SizeMB'; Expression = { [math]::Round($_.Length / 1MB, 2) } } |
    Format-Table -AutoSize

Write-Section 'Registry provider: read-only enumeration'
Get-ChildItem -Path 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion' -ErrorAction SilentlyContinue |
    Select-Object -First 5 PSChildName |
    Format-Table -AutoSize

Write-Host ''
Write-Host 'Tour complete. Every command above returned objects you can pipe further.' -ForegroundColor Green
