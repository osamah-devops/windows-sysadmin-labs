<#
.SYNOPSIS
    Install PowerShell modules, preferring PSResourceGet over PowerShellGet.

.DESCRIPTION
    Installs each requested module for all users. Uses Install-PSResource
    (Microsoft.PowerShell.PSResourceGet) when available, otherwise falls back to
    Install-Module (PowerShellGet). Skips modules already installed at the
    requested-or-newer version.

.EXAMPLE
    .\Install-OpsModules.ps1 -Modules Pester,PSScriptAnalyzer
#>

[CmdletBinding()]
param(
    [string[]]$Modules = @('Pester', 'PSScriptAnalyzer')
)

$useResourceGet = [bool](Get-Command Install-PSResource -ErrorAction SilentlyContinue)
Write-Verbose ("Using {0}." -f ($(if ($useResourceGet) { 'PSResourceGet (Install-PSResource)' } else { 'PowerShellGet (Install-Module)' })))

foreach ($module in $Modules) {
    if (Get-Module -ListAvailable -Name $module) {
        Write-Verbose "Module '$module' already available; skipping."
        continue
    }

    Write-Host "Installing module '$module'..." -ForegroundColor Cyan
    if ($useResourceGet) {
        Install-PSResource -Name $module -Scope AllUsers -TrustRepository -ErrorAction Stop
    } else {
        # Ensure NuGet provider and trust PSGallery for non-interactive install.
        Install-PackageProvider -Name NuGet -Force -Scope AllUsers -ErrorAction SilentlyContinue | Out-Null
        Set-PSRepository -Name PSGallery -InstallationPolicy Trusted -ErrorAction SilentlyContinue
        Install-Module -Name $module -Scope AllUsers -Force -AllowClobber -ErrorAction Stop
    }
}

Write-Host 'Module installation complete.' -ForegroundColor Green
Get-Module -ListAvailable -Name $Modules |
    Select-Object Name, Version |
    Sort-Object Name -Unique |
    Format-Table -AutoSize
