<#
.SYNOPSIS
    Safely enable .NET Framework strong crypto / TLS 1.2 defaults with backup.

.DESCRIPTION
    Exports the target registry key to a timestamped .reg file for rollback,
    then ensures the key exists and sets SystemDefaultTlsVersions and
    SchUseStrongCrypto (DWORD = 1) for both 64-bit and 32-bit (WOW6432Node)
    .NET Framework v4 paths. All writes go through the Registry provider and
    are idempotent.

.EXAMPLE
    .\Set-RegistryValue.ps1 -BackupDir C:\RegBackups
#>

[CmdletBinding(SupportsShouldProcess = $true)]
param(
    [string]$BackupDir = 'C:\RegBackups'
)

$providerPaths = @(
    'HKLM:\SOFTWARE\Microsoft\.NETFramework\v4.0.30319',
    'HKLM:\SOFTWARE\WOW6432Node\Microsoft\.NETFramework\v4.0.30319'
)

New-Item -Path $BackupDir -ItemType Directory -Force | Out-Null
$timestamp = Get-Date -Format 'yyyyMMdd-HHmmss'

function Backup-RegistryKey {
    param([string]$ProviderPath)
    # Convert 'HKLM:\...' provider path to the reg.exe form 'HKLM\...'.
    $regPath  = $ProviderPath -replace '^HKLM:\\', 'HKLM\'
    $leaf     = ($ProviderPath -split '\\')[-1]
    $safeName = ($regPath -replace '[\\:]', '-')
    $file     = Join-Path $BackupDir "$safeName-$timestamp.reg"

    if (Test-Path $ProviderPath) {
        & reg export $regPath $file /y | Out-Null
        Write-Verbose "Backed up '$regPath' to '$file'."
    } else {
        Write-Verbose "Key '$regPath' does not exist yet; nothing to back up."
    }
}

function Set-DwordValue {
    param(
        [string]$ProviderPath,
        [string]$Name,
        [int]$Value
    )
    if (-not (Test-Path $ProviderPath)) {
        if ($PSCmdlet.ShouldProcess($ProviderPath, 'Create registry key')) {
            New-Item -Path $ProviderPath -Force | Out-Null
            Write-Verbose "Created key '$ProviderPath'."
        }
    }
    if ($PSCmdlet.ShouldProcess("$ProviderPath\$Name", "Set DWORD = $Value")) {
        New-ItemProperty -Path $ProviderPath -Name $Name -Value $Value `
            -PropertyType DWord -Force | Out-Null
        Write-Verbose "Set '$Name' = $Value at '$ProviderPath'."
    }
}

foreach ($path in $providerPaths) {
    Backup-RegistryKey -ProviderPath $path
    Set-DwordValue -ProviderPath $path -Name 'SystemDefaultTlsVersions' -Value 1
    Set-DwordValue -ProviderPath $path -Name 'SchUseStrongCrypto'       -Value 1
}

Write-Host 'Registry changes applied. Current values:' -ForegroundColor Green
foreach ($path in $providerPaths) {
    if (Test-Path $path) {
        Get-ItemProperty -Path $path |
            Select-Object @{ N = 'Path'; E = { $path } }, SystemDefaultTlsVersions, SchUseStrongCrypto |
            Format-List
    }
}
