<#
.SYNOPSIS
    Install or upgrade a standard toolset via winget, idempotently.

.DESCRIPTION
    Ensures each package in the standard set is installed at the latest version.
    winget install is a no-op when the package is already current, so the script
    is safe to re-run. Uses exact IDs and machine scope where supported.

.EXAMPLE
    .\Install-StandardTools.ps1
#>

[CmdletBinding()]
param(
    [string[]]$PackageIds = @('7zip.7zip', 'Git.Git', 'Notepad++.Notepad++')
)

if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
    throw 'winget (App Installer) is not available on this host.'
}

foreach ($id in $PackageIds) {
    Write-Host "Ensuring '$id' is installed and current..." -ForegroundColor Cyan
    winget install --id $id --exact --silent `
        --accept-package-agreements --accept-source-agreements `
        --scope machine 2>$null

    # If already installed, ensure it is upgraded to the latest version.
    winget upgrade --id $id --exact --silent `
        --accept-package-agreements --accept-source-agreements 2>$null
}

Write-Host 'Standard toolset reconciled.' -ForegroundColor Green
winget list --source winget | Select-String -Pattern ($PackageIds -join '|')
