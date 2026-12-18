[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)][string]$PackagePath,
    [Parameter(Mandatory = $true)][string]$InstallerPath,
    [Parameter(Mandatory = $true)][string]$Version
)
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest

$client = Join-Path $PackagePath 'TerrieFlow.exe'
$paths = @($client, $InstallerPath)
foreach ($name in @('daemon', 'updater', 'core-host')) {
    $paths += Join-Path $PackagePath "runtime/multicore-$name.exe"
}
foreach ($path in $paths) {
    $info = (Get-Item -LiteralPath $path).VersionInfo
    if ("$($info.FileMajorPart).$($info.FileMinorPart).$($info.FileBuildPart)" -cne $Version -or
        "$($info.ProductMajorPart).$($info.ProductMinorPart).$($info.ProductBuildPart)" -cne $Version -or
        $info.FilePrivatePart -ne 0 -or $info.ProductPrivatePart -ne 0) {
        throw "Unexpected Windows version in $path"
    }
}
# Scan every application binary, including the service that independently downloads updates.
$token = '(?:gh[pousr]_[A-Za-z0-9]{36,}|github_pat_[A-Za-z0-9_]{60,})'
foreach ($path in $paths) {
    $bytes = [IO.File]::ReadAllBytes((Resolve-Path -LiteralPath $path).Path)
    $ascii = [Text.Encoding]::ASCII.GetString($bytes)
    if ([IO.Path]::GetFileName($path) -in @('TerrieFlow.exe','multicore-core-host.exe') -and
        -not $ascii.Contains('Terrieggwp/terrieflow-client')) {
        throw "Official update repository missing from $path"
    }
    if ($ascii -cmatch $token -or [Text.Encoding]::Unicode.GetString($bytes) -cmatch $token -or
        [Text.Encoding]::Unicode.GetString($bytes, 1, $bytes.Length - 1) -cmatch $token) {
        throw "Possible GitHub credential in $path"
    }
}
Write-Output "PASS: Windows metadata $Version, official repository and token pattern scan"
