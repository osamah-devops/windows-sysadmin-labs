@{
    # Module manifest for OpsToolkit.
    RootModule        = 'OpsToolkit.psm1'
    ModuleVersion     = '1.0.0'
    GUID              = 'f3c1a2e4-6b57-4d8a-9c21-7e0d5b4a1c88'
    Author            = 'Osamah Neamah'
    CompanyName       = 'Operations Engineering'
    Copyright         = '(c) Osamah Neamah. All rights reserved.'
    Description       = 'Shared Windows operations helpers: disk-space reporting, service assurance, and log retention.'

    PowerShellVersion = '5.1'

    # Only these functions are part of the supported public surface.
    FunctionsToExport = @('Get-DiskSpaceReport', 'Test-ServiceAssurance', 'Clear-OldLogs')
    CmdletsToExport   = @()
    VariablesToExport = @()
    AliasesToExport   = @()

    PrivateData = @{
        PSData = @{
            Tags         = @('Windows', 'Operations', 'Administration', 'SysAdmin')
            ProjectUri   = 'https://github.com/'
            ReleaseNotes = 'Initial release: disk, service, and log-cleanup helpers.'
        }
    }
}
