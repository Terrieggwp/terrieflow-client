# Offline contract. All requests made by the child script resolve to this local function.
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
$publisher = Join-Path $PSScriptRoot 'publish-github-release.ps1'
$work = Join-Path ([IO.Path]::GetTempPath()) ("tf-publisher-" + [guid]::NewGuid().ToString('N'))
$commit = 'a' * 40
$mock = @{ release = $null; uploads = 0; published = 0; mode = 'moved' }

function Invoke-RestMethod {
    param($Method, $Uri, $Headers, $ContentType, $Body, $InFile)
    if ($Headers.Authorization -cne 'Bearer synthetic') { throw 'Unexpected authorization' }
    if ($Method -eq 'Get' -and $Uri.EndsWith('/git/ref/tags/v1.0.0')) {
        $obj = @{type = 'commit'; sha = $commit}
        if ($mock.mode -eq 'moved') { $obj.sha = 'b' * 40 }
        if ($mock.mode -eq 'retry') { $obj = @{type = 'tag'; sha = 'c' * 40} }
        return @{ref = 'refs/tags/v1.0.0'; object = $obj}
    }
    if ($Method -eq 'Get' -and $Uri.EndsWith('/git/tags/' + ('c' * 40))) {
        return @{object = @{type = 'commit'; sha = $commit}}
    }
    if ($Method -eq 'Get' -and $Uri.EndsWith('/releases?per_page=100')) {
        if ($mock.release) { return ,@($mock.release) }
        return ,@()
    }
    if ($Method -eq 'Post' -and $Uri.EndsWith('/releases')) {
        $draft = [Text.Encoding]::UTF8.GetString($Body) | ConvertFrom-Json
        if (-not $draft.draft -or $draft.target_commitish -cne $commit) { throw 'Unsafe draft' }
        $mock.release = @{ id = 42; tag_name = $draft.tag_name; draft = $true; prerelease = $false
            assets = @(); body = $draft.body; name = $draft.name; html_url = 'offline' }
        return $mock.release
    }
    if ($Method -eq 'Post' -and $Uri.Contains('/releases/42/assets?name=')) {
        if ($mock.mode -eq 'partial' -and $mock.uploads -eq 2) { throw 'Interrupted' }
        $file = Get-Item -LiteralPath $InFile
        $asset = @{ name = $file.Name; state = 'uploaded'; size = $file.Length
            digest = 'sha256:' + (Get-FileHash -LiteralPath $InFile).Hash.ToLowerInvariant() }
        $mock.uploads++
        $mock.release.assets += $asset
        return $asset
    }
    if ($Method -eq 'Get' -and ($Uri.EndsWith('/releases/42') -or $Uri.EndsWith('/releases/latest'))) {
        return $mock.release
    }
    if ($Method -eq 'Patch' -and $Uri.EndsWith('/releases/42')) {
        $patch = [Text.Encoding]::UTF8.GetString($Body) | ConvertFrom-Json
        if ($patch.draft -or $patch.make_latest -cne 'true' -or $mock.uploads -ne 5) { throw 'Early publication' }
        $mock.published++
        $mock.release.draft = $false
        return $mock.release
    }
    throw "Unexpected mock request: $Method $Uri"
}

function Assert-PublishFailure([string]$Expected) {
    try { & $publisher @params } catch {
        if ($_.Exception.Message.Contains($Expected)) { return }
        throw
    }
    throw "Expected a rejection: $Expected"
}

New-Item -ItemType Directory -Path $work | Out-Null
try {
    $params = @{ Repository = 'Terrieggwp/terrieflow-client'; Target = $commit; Tag = 'v1.0.0'
        Token = 'synthetic'; Title = 'Fixture'; NotesPath = (Join-Path $work 'notes.md')
        AssetManifest = (Join-Path $work 'files.txt') }
    Set-Content -LiteralPath $params.NotesPath -Value 'Offline fixture' -Encoding utf8
    $sums = Join-Path $work 'RELEASE-SHA256SUMS.txt'
    foreach ($name in @('TerrieFlow-Client-Setup-x64.exe', 'TerrieFlow-Client-windows-x64.zip',
            'Xray-core-source.zip', 'mihomo-source.zip')) {
        $file = Join-Path $work $name
        Set-Content -LiteralPath $file -Value $name
        Add-Content -LiteralPath $sums -Value "$((Get-FileHash $file).Hash.ToLowerInvariant()) *$name"
        Add-Content -LiteralPath $params.AssetManifest -Value $file -Encoding utf8
    }
    Add-Content -LiteralPath $params.AssetManifest -Value $sums -Encoding utf8
    Assert-PublishFailure 'tag missing or moved'
    $mock.mode = 'partial'
    Assert-PublishFailure 'Interrupted'
    $digest = $mock.release.assets[0].digest
    $mock.release.assets[0].digest = 'bad'
    Assert-PublishFailure 'Remote asset verification failed'
    if ($mock.published -ne 0) { throw 'Published an incomplete draft' }
    $mock.release.assets[0].digest = $digest
    $mock.mode = 'retry'
    & $publisher @params 6>$null
    Assert-PublishFailure 'Existing release is public'
    if ($mock.published -ne 1 -or $mock.uploads -ne 5) { throw 'Unexpected repeat upload or publication' }
    Write-Output 'PASS: offline release publisher'
} finally {
    # Only the flat synthetic files created above belong to this test.
    Get-ChildItem -LiteralPath $work -File | ForEach-Object { Remove-Item -LiteralPath $_.FullName }
    Remove-Item -LiteralPath $work
}
