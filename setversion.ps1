<#
.SYNOPSIS
Set a consistent major.minor.patch version across assemblies and WiX projects.
.COPYRIGHT
Copyright © 2016 Steven M Cohn. All rights reserved.
#>
[CmdletBinding(SupportsShouldProcess = $true)]
param(
    [Parameter(Mandatory = $true)]
    [ValidatePattern('^\d+\.\d+\.\d+$')]
    [string] $Version,
    [string] $RepositoryRoot = $PSScriptRoot
)

$ErrorActionPreference = 'Stop'
$updates = @()
$projects = @('OneMore', 'OneMoreCalendar', 'OneMoreCli', 'OneMoreProtocolHandler', 'OneMoreSetupActions', 'OneMoreTray')
$files = @($projects | ForEach-Object { "$_\Properties\AssemblyInfo.cs" }) +
    @('OneMoreSetup\OneMoreSetup.wixproj', 'OneMoreBundle\OneMoreBundle.wixproj')
foreach ($file in $files) {
    $path = Join-Path $RepositoryRoot $file
    $bytes = [IO.File]::ReadAllBytes($path)
    $hasBom = $bytes.Length -ge 3 -and $bytes[0] -eq 239 -and $bytes[1] -eq 187 -and $bytes[2] -eq 191
    $content = [IO.File]::ReadAllText($path)
    $pattern = if ($file.EndsWith('.cs')) {
        '(Version = ")\d+\.\d+\.\d+(";)'
    } else {
        '(<ProductVersion[^>]*>)\d+\.\d+\.\d+(</ProductVersion>)'
    }
    if ([regex]::Matches($content, $pattern).Count -ne 1) {
        throw "Expected one version declaration in $file"
    }
    $replacement = '${1}' + $Version + '${2}'
    $updates += [pscustomobject]@{
        Path = $path
        Content = [regex]::Replace($content, $pattern, $replacement)
        Encoding = [Text.UTF8Encoding]::new($hasBom)
    }
}
# Validate every input before writing; preserve existing BOMs and line endings.
foreach ($update in $updates) {
    if ($PSCmdlet.ShouldProcess($update.Path, "Set version to $Version")) {
        [IO.File]::WriteAllText($update.Path, $update.Content, $update.Encoding)
    }
}
