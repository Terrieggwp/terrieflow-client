[CmdletBinding()]
param([string]$ExpectedVersion)

$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest

$root = Split-Path -Parent $PSScriptRoot
$workflow = Get-Content -Raw -LiteralPath (Join-Path $root '.github\workflows\release.yml')
$ci = Get-Content -Raw -LiteralPath (Join-Path $root '.github\workflows\ci.yml')
$publisher = Get-Content -Raw -LiteralPath (Join-Path $root 'scripts\publish-github-release.ps1')

function Assert-True {
    param([bool]$Condition, [string]$Message)
    if (-not $Condition) { throw "FAIL: $Message" }
}

foreach ($token in @(
    'workflow_dispatch:',
    'tag:',
    'publish:',
    "default: false",
    "^v[0-9]+\.[0-9]+\.[0-9]+$",
    'permissions:',
    'contents: read',
    'runs-on: windows-2022',
    'CARGO_BUILD_JOBS: 1',
    'ref: ${{ github.sha }}',
    '$env:GITHUB_REF -cne "refs/tags/$env:REQUESTED_TAG"',
    '$tagCommit -cne $env:GITHUB_SHA',
    'needs.prepare.outputs.inventory',
    'test-windows-update-candidate.ps1',
    'test-windows-update-offline.py',
    '-UpdateRepository Terrieggwp/terrieflow-client `',
    'TerrieFlow-Client-windows-x64.zip',
    'TerrieFlow-Client-Setup-x64.exe',
    'RELEASE-SHA256SUMS.txt',
    'docs/release-notes-$env:APP_VERSION.md',
    'Xray-core-source.zip',
    'mihomo-source.zip',
    'smoke-test-windows-installed-update.ps1',
    'build-support/release-dependencies/skia',
    'Provisioned Skia archive checksum mismatch',
    'git merge-base --is-ancestor $tagCommit origin/main',
    'Release tag must point to a commit contained in main',
    'CANDIDATE-SHA256SUMS.txt',
    'Verify release candidate handoff',
    'environment: terrieflow-release',
    'if: ${{ inputs.publish }}',
    'contents: write',
    '-Repository Terrieggwp/terrieflow-client `',
    'Require separate review of release.txt'
)) {
    Assert-True ($workflow.Contains($token)) "release workflow is missing: $token"
}

Assert-True (-not ($workflow -match '(?m)^\s*push:\s*$')) 'release must never run from a push or tag automatically'
Assert-True (-not $workflow.Contains("- 'v*'")) 'release must not have a wildcard tag trigger'
Assert-True (-not $workflow.Contains('pull_request_target')) 'release must not run in pull_request_target'
Assert-True (-not $workflow.Contains('runs-on: [self-hosted')) 'release must not use a persistent self-hosted runner'
Assert-True (-not $workflow.Contains('fatyzzz/multicore')) 'official release must not target the upstream repository'
Assert-True (-not $workflow.Contains('multicore-releases')) 'official release must not target a legacy mirror'
Assert-True (-not $workflow.Contains('windows-x86.zip')) 'first beta must not publish Windows x86'
Assert-True (-not $workflow.Contains('windows-arm64.zip')) 'first beta must not publish Windows arm64'
Assert-True (-not $workflow.Contains('AppImage')) 'first beta must not publish Linux packages'
Assert-True (-not $workflow.Contains('GH_TOKEN: ${{ secrets.')) 'release must not require a personal access token'
Assert-True (-not $workflow.Contains('MULTICORE_DAEMON_TOKEN')) 'release must not embed runtime secrets'
Assert-True (-not $workflow.Contains('First supported beta platform: Windows 10/11 x64.')) `
    'release workflow must use reviewed versioned notes instead of an inline placeholder'

$windowsManifest = Get-Content -Raw -LiteralPath (Join-Path $root 'packaging\windows-x64\versions.json') | ConvertFrom-Json
$skiaPin = $windowsManifest.build.skiaBinaries
$skiaArchive = Join-Path $root "build-support\release-dependencies\skia\skia-binaries-$($skiaPin.key).tar.gz"
Assert-True (Test-Path -LiteralPath $skiaArchive -PathType Leaf) `
    'the durable repository-pinned Windows x64 Skia archive must exist'
$skiaHash = (Get-FileHash -LiteralPath $skiaArchive -Algorithm SHA256).Hash.ToLowerInvariant()
Assert-True ($skiaHash -ceq [string]$skiaPin.sha256) `
    'the durable repository-pinned Windows x64 Skia archive must match the manifest SHA-256'

$publishIndex = $workflow.IndexOf('Publish release to official update channel', [StringComparison]::Ordinal)
$channelIndex = $workflow.IndexOf('Require separate review of release.txt', [StringComparison]::Ordinal)
Assert-True ($publishIndex -ge 0 -and $channelIndex -gt $publishIndex) `
    'release.txt must only move after the GitHub release is published'

foreach ($action in @('actions/checkout@', 'actions/upload-artifact@', 'actions/download-artifact@')) {
    $matches = [regex]::Matches($workflow, [regex]::Escape($action) + '([0-9a-f]{40})')
    Assert-True ($matches.Count -gt 0) "$action must be used"
    foreach ($match in $matches) {
        Assert-True ($match.Groups[1].Value.Length -eq 40) "$action must be pinned to a commit"
    }
}

Assert-True ($publisher.Contains("`$OfficialRepository = 'Terrieggwp/terrieflow-client'")) `
    'publisher must be restricted to the official repository'
Assert-True ($publisher.Contains("'User-Agent'           = 'terrieflow-release-workflow'")) `
    'publisher must identify TerrieFlow'
Assert-True ($publisher.Contains('[Text.Encoding]::UTF8.GetBytes')) `
    'release metadata must be encoded as UTF-8 bytes'
Assert-True ($publisher.Contains('application/json; charset=utf-8')) `
    'release API requests must declare UTF-8 JSON'

Assert-True ($ci.Contains("- 'codex/**'")) 'CI must run for Codex development branches'
Assert-True ($ci.Contains('runs-on: windows-2022')) 'Windows CI must use the pinned GitHub-hosted image'
Assert-True ($ci.Contains('runs-on: ubuntu-24.04')) 'Linux CI must use the pinned GitHub-hosted image'
Assert-True ($ci.Contains('CARGO_BUILD_JOBS: 1')) 'hosted CI must limit Cargo parallelism'
Assert-True ($ci.Contains('cancel-in-progress: true')) 'CI must cancel obsolete branch and pull-request runs'
Assert-True (-not $ci.Contains('Recover host workspace ownership')) 'hosted CI must not mutate runner workspace ownership'
Assert-True (-not ([regex]::IsMatch($ci, '(?m)^  linux-packages:\s*$'))) `
    'normal CI must not create unsupported Linux release artifacts'
Assert-True ($ci.Contains('test-release-workflow-contract.ps1')) 'normal CI must verify the release contract'

Assert-True (-not $workflow.Contains('/contents/release.txt')) 'protected main requires a separate pointer PR'
Assert-True (-not $publisher.Contains('-Method Delete')) 'never replace public assets'
& (Join-Path $PSScriptRoot 'test-publish-github-release.ps1')

if (-not $ExpectedVersion) {
    $cargo = Get-Content -Raw -LiteralPath (Join-Path $root 'apps/multicore-desktop/Cargo.toml')
    $ExpectedVersion = [regex]::Match($cargo, '(?m)^version = "([0-9.]+)"').Groups[1].Value
    Assert-True ([bool]$ExpectedVersion) 'missing desktop version'
}
if ($ExpectedVersion) {
    $lock = Get-Content -Raw -LiteralPath (Join-Path $root 'Cargo.lock')
    Assert-True ($lock.Replace("`r","").Contains("name = `"multicore-desktop`"`nversion = `"$ExpectedVersion`"")) 'lockfile version mismatch'
    Assert-True (Test-Path -LiteralPath (Join-Path $root "docs/release-notes-$ExpectedVersion.md")) 'missing versioned notes'
    $manifest = Get-Content -Raw -LiteralPath (Join-Path $root 'apps\multicore-desktop\Cargo.toml')
    $installer = Get-Content -Raw -LiteralPath (Join-Path $root 'scripts\build-windows-installer.ps1')
    $ui = Get-Content -Raw -LiteralPath (Join-Path $root 'apps\multicore-desktop\ui\app.slint')
    Assert-True ([regex]::IsMatch($manifest, ('(?m)^version\s*=\s*"{0}"\s*$' -f [regex]::Escape($ExpectedVersion)))) `
        'desktop manifest must match the expected version'
    Assert-True ($installer.Contains(("[string]`$AppVersion = '{0}'" -f $ExpectedVersion))) `
        'installer default must match the expected version'
    Assert-True ($ui.Contains(('update-status: "TerrieFlow {0}";' -f $ExpectedVersion))) `
        'desktop fallback version must match the expected version'
}

Write-Output 'PASS: TerrieFlow Windows x64 release workflow contract'
