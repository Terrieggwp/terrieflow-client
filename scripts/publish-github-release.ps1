[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$Repository,

    [Parameter(Mandatory = $true)]
    [string]$Tag,

    [Parameter(Mandatory = $true)]
    [string]$Target,

    [Parameter(Mandatory = $true)]
    [string]$Title,

    [Parameter(Mandatory = $true)]
    [string]$NotesPath,

    [Parameter(Mandatory = $true)]
    [string]$AssetManifest,

    [string]$Token = $env:GH_TOKEN
)

$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest

$OfficialRepository = 'Terrieggwp/terrieflow-client'
if ($Repository -cne $OfficialRepository) {
    throw "This publisher is restricted to the official repository: $OfficialRepository"
}
if ($Tag -cnotmatch '^v[0-9]+\.[0-9]+\.[0-9]+$') {
    throw 'Release tags must use the numeric vMAJOR.MINOR.PATCH format'
}

if ([string]::IsNullOrWhiteSpace($Token)) {
    throw 'A GitHub release token is required'
}
if (-not (Test-Path -LiteralPath $NotesPath -PathType Leaf)) {
    throw "Release notes do not exist: $NotesPath"
}
if (-not (Test-Path -LiteralPath $AssetManifest -PathType Leaf)) {
    throw "Release asset manifest does not exist: $AssetManifest"
}
$AssetPath = @(Get-Content -LiteralPath $AssetManifest | Where-Object { -not [string]::IsNullOrWhiteSpace($_) })
if ($AssetPath.Count -eq 0) {
    throw 'Release asset manifest is empty'
}
foreach ($asset in $AssetPath) {
    if (-not (Test-Path -LiteralPath $asset -PathType Leaf)) {
        throw "Release asset does not exist: $asset"
    }
}

$headers = @{
    Authorization          = "Bearer $Token"
    Accept                 = 'application/vnd.github+json'
    'X-GitHub-Api-Version' = '2022-11-28'
    'User-Agent'           = 'terrieflow-release-workflow'
}
$apiRoot = "https://api.github.com/repos/$Repository"
$escapedTag = [Uri]::EscapeDataString($Tag)
$resolvedNotesPath = (Resolve-Path -LiteralPath $NotesPath).Path
$notes = [IO.File]::ReadAllText($resolvedNotesPath, [Text.Encoding]::UTF8)

if ($Target -cnotmatch '^[0-9a-f]{40}$') { throw 'Expected an immutable commit SHA' }
if ([string]::IsNullOrWhiteSpace($notes)) { throw 'Empty release notes' }
$names = @('TerrieFlow-Client-Setup-x64.exe', 'TerrieFlow-Client-windows-x64.zip',
    'Xray-core-source.zip', 'mihomo-source.zip', 'RELEASE-SHA256SUMS.txt')
$root = Split-Path -Parent (Resolve-Path -LiteralPath $AssetManifest).Path
$files = @{}
foreach ($path in $AssetPath) {
    $file = Get-Item -LiteralPath $path
    if ($file.DirectoryName -ine $root -or $file.Name -cnotin $names -or
        $files.ContainsKey($file.Name) -or $file.Length -eq 0) { throw 'Invalid release inventory' }
    $files[$file.Name] = @{
        Path = $file.FullName
        Size = $file.Length
        Hash = (Get-FileHash -LiteralPath $file.FullName -Algorithm SHA256).Hash.ToLowerInvariant()
    }
}
if ($files.Count -ne $names.Count) { throw 'Incomplete release inventory' }
$sums = @(Get-Content -LiteralPath $files['RELEASE-SHA256SUMS.txt'].Path)
if ($sums.Count -ne 4) { throw 'Unexpected release checksum count' }
foreach ($name in $names[0..3]) {
    if ("$($files[$name].Hash) *$name" -cnotin $sums) { throw "Invalid release checksum for $name" }
}

function Assert-ReleaseTag {
    $ref = Invoke-RestMethod -Method Get -Uri "$apiRoot/git/ref/tags/$escapedTag" -Headers $headers
    if ($ref.ref -cne "refs/tags/$Tag") { throw 'Unexpected release ref' }
    $object = $ref.object
    if ($object.type -ceq 'tag' -and $object.sha -cmatch '^[0-9a-f]{40}$') {
        $annotated = Invoke-RestMethod -Method Get -Uri "$apiRoot/git/tags/$($object.sha)" -Headers $headers
        $object = $annotated.object
    }
    if ($object.type -cne 'commit' -or $object.sha -cne $Target) { throw 'Release tag missing or moved' }
}

function Assert-UploadedAsset($Asset, $Name) {
    if ($Name -cnotin $names -or $Asset.name -cne $Name -or $Asset.state -cne 'uploaded' -or
        $Asset.size -ne $files[$Name].Size -or $Asset.digest -cne "sha256:$($files[$Name].Hash)") {
        throw "Remote asset verification failed: $Name"
    }
}

function Assert-ReleaseInventory($Release, [bool]$Draft) {
    if ($Release.tag_name -cne $Tag -or $Release.draft -ne $Draft -or $Release.prerelease -or
        $Release.id -ne $releaseId -or @($Release.assets).Count -ne $names.Count) {
        throw 'Release identity, visibility or file count mismatch'
    }
    foreach ($name in $names) {
        $items = @($Release.assets | Where-Object { $_.name -ceq $name })
        if ($items.Count -ne 1) { throw "Missing or duplicate remote asset: $name" }
        Assert-UploadedAsset $items[0] $name
    }
}

Assert-ReleaseTag
# Authenticated listing includes drafts. Never delete or overwrite a public asset.
$existing = @(Invoke-RestMethod -Method Get -Uri "$apiRoot/releases?per_page=100" -Headers $headers |
    ForEach-Object { $_ } | Where-Object { $_.tag_name -ceq $Tag })
if ($existing.Count -gt 1) { throw 'Ambiguous release tag' }
if ($existing.Count -eq 1) {
    $release = $existing[0]
    if (-not $release.draft -or $release.prerelease -or $release.name -cne $Title -or
        $release.body.Replace("`r`n","`n") -cne $notes.Replace("`r`n","`n")) {
        throw 'Existing release is public or differs from the reviewed draft'
    }
} else {
    $releaseBodyJson = @{
        tag_name = $Tag
        target_commitish = $Target
        name = $Title
        body = $notes
        draft = $true
        prerelease = $false
    } | ConvertTo-Json -Compress
    $release = Invoke-RestMethod -Method Post -Uri "$apiRoot/releases" -Headers $headers `
        -ContentType 'application/json; charset=utf-8' -Body ([Text.Encoding]::UTF8.GetBytes($releaseBodyJson))
}
$releaseId = [long]$release.id
if (-not $release.draft -or $release.tag_name -cne $Tag -or $releaseId -le 0) { throw 'Expected a private draft' }
$releaseUri = "$apiRoot/releases/$releaseId"
foreach ($asset in $release.assets) { Assert-UploadedAsset $asset $asset.name }
foreach ($name in $names) {
    if (@($release.assets | Where-Object { $_.name -ceq $name }).Count -gt 0) { continue }
    $uploadUri = "https://uploads.github.com/repos/$Repository/releases/$releaseId/assets?name=$name"
    $uploaded = Invoke-RestMethod -Method Post -Uri $uploadUri -Headers $headers `
        -ContentType 'application/octet-stream' -InFile $files[$name].Path
    Assert-UploadedAsset $uploaded $name
}
Assert-ReleaseInventory (Invoke-RestMethod -Method Get -Uri $releaseUri -Headers $headers) $true
Assert-ReleaseTag
$publishBody = [Text.Encoding]::UTF8.GetBytes('{"draft":false,"make_latest":"true"}')
$published = Invoke-RestMethod -Method Patch -Uri $releaseUri -Headers $headers `
    -ContentType 'application/json; charset=utf-8' -Body $publishBody
Assert-ReleaseInventory $published $false
Assert-ReleaseInventory (Invoke-RestMethod -Method Get -Uri "$apiRoot/releases/latest" -Headers $headers) $false
Write-Host "Published and verified $Tag at $($published.html_url)"
