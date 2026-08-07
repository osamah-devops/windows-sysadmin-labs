<#
.SYNOPSIS
    Inventory installed software from the registry uninstall keys.

.DESCRIPTION
    Enumerates 64-bit and 32-bit uninstall registry keys (and per-user) to build
    a reliable installed-software list, deduplicates it, and optionally exports
    to CSV. This is faster and safer than Win32_Product, which can trigger MSI
    self-repair.

.EXAMPLE
    .\Get-InstalledSoftware.ps1 -OutputCsv C:\Reports\software-inventory.csv
#>

[CmdletBinding()]
param(
    [string]$OutputCsv
)

$uninstallPaths = @(
    'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*',
    'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*',
    'HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*'
)

$software = foreach ($path in $uninstallPaths) {
    Get-ItemProperty -Path $path -ErrorAction SilentlyContinue |
        Where-Object { $_.DisplayName -and -not $_.SystemComponent } |
        Select-Object @{ N = 'DisplayName';    E = { $_.DisplayName } },
                      @{ N = 'DisplayVersion'; E = { $_.DisplayVersion } },
                      @{ N = 'Publisher';      E = { $_.Publisher } },
                      @{ N = 'InstallDate';    E = { $_.InstallDate } }
}

$inventory = $software |
    Sort-Object DisplayName, DisplayVersion -Unique |
    Sort-Object DisplayName

Write-Host "Found $($inventory.Count) installed applications." -ForegroundColor Green
$inventory | Select-Object -First 15 | Format-Table -AutoSize

if ($OutputCsv) {
    $dir = Split-Path -Path $OutputCsv -Parent
    if ($dir -and -not (Test-Path $dir)) { New-Item -Path $dir -ItemType Directory -Force | Out-Null }
    $inventory | Export-Csv -Path $OutputCsv -NoTypeInformation -Encoding UTF8
    Write-Host "Inventory exported to $OutputCsv" -ForegroundColor Green
}
