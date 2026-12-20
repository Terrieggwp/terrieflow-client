# Windows x64 release process

## Safety rules

- Releases use numeric tags: `vMAJOR.MINOR.PATCH`.
- The official update repository is exactly `Terrieggwp/terrieflow-client`.
- The first beta publishes Windows x64 only.
- Release builds run on GitHub-hosted `windows-2022`; no persistent or privileged
  self-hosted runner is part of the release path.
- The reviewed Skia archive is an immutable, versioned Git object under
  `build-support/release-dependencies/skia`. Before compilation, the prepare job
  verifies its filename and SHA-256 against `packaging/windows-x64/versions.json`
  and fails closed on any mismatch.
- Do not change `release.txt` before the complete GitHub Release exists.
- Do not publish, merge a release PR, create a release tag, or change repository
  visibility without explicit owner approval.
- The `terrieflow-release` GitHub environment should require an independent human
  reviewer when a second trusted GitHub participant is available. Do not claim
  independent approval when it is not configured and tested.

## Release workflow architecture

The manually dispatched **Prepare Windows x64 release** workflow accepts a numeric
tag and a `publish` boolean. Select that same tag as the dispatch ref.
The job rejects a branch, a fork or a mismatched tag before checkout.

The `prepare` job has `contents: read` and `actions: read` only. It checks out the
requested tag, verifies that the tag resolves to the checked-out commit, requires
that commit to be contained in `origin/main`, and requires the tag to match the
desktop package version. It then runs the release gate, source tests, strict
Clippy, packaging contracts, pinned Mihomo/Skia builds, portable bundle checks,
packaged-daemon smoke test, installer build/smoke test, license/source preservation,
and release-note checks.

The prepared candidate is a short-lived Actions artifact used only to hand the
verified files to the `publish` job. `CANDIDATE-SHA256SUMS.txt` covers every file in
that handoff. Its digest is passed separately as a prepare job output.
The environment-gated publish job checks out the same SHA, validates the handoff,
and passes the write token only to the publisher. A dispatch with publish=true
builds a fresh candidate. Compare it to the approved dry run **before** allowing
publication. Without a trusted reviewer to hold the job, use publish=false only
until the owner has explicitly reviewed this limitation and the publication gate.
No independent approval is implied by a wait timer.

## Prepare

1. Run the full test suite and secret/history audit on the exact release commit.
2. Confirm `Cargo.toml`, `Cargo.lock`, installer default, tag, and release notes use
   the same numeric version.
3. Complete isolated Windows acceptance and retain sanitized evidence.
   For [the initial 1.0.0 migration](windows-1.0.0-validation.md) use the
   original matrix. For 1.0.2 follow the pre-publication checks below.
4. Merge the reviewed release PR only after owner approval.
5. Create the numeric tag on the approved `main` commit only after separate owner
   approval.
6. Run **Prepare Windows x64 release** with `publish=false`.
7. Download the retained candidate, verify `CANDIDATE-SHA256SUMS.txt` and
   `RELEASE-SHA256SUMS.txt`, inspect the fixed asset list, and compare the installer
   and ZIP with the physically tested candidate. A different binary hash requires
   investigation and may require another physical-machine test.
8. Stop and obtain explicit owner approval before `publish=true`.

## Bootstrap and migration to 1.0.0

Internal 1.1.17 sorts above 1.0.0. Never force a downgrade or change the numeric
comparison. On a disposable Windows x64 snapshot, disconnect and exit 1.1.17,
install 1.0.0 over it in the same scope/path, and confirm the same AppId and
current directory. Test per-user and service installs separately. The 1.0.0
installer excludes the clean-data task and its deletion code. Do not uninstall
or change install mode. Verify the same Windows identity, Credential Manager
session, profiles, route choices, preferences, autostart, tray and Quick Panel.
Test a clean install too. Never use live customer data.

## Windows 1.0.1 to 1.0.2 acceptance

Keep `release.txt` at 1.0.1 through the real service update. A manual check
uses the Releases API. The hint can suppress a background request but never
authorizes installation. A public release marked latest may be offered before
the hint changes. A draft or prerelease does not exercise that path.

1. Before publication run the full regression, service and installer contracts,
   corrupt archive and rollback fixtures, and verify all four application EXEs
   and Setup report 1.0.2. Compare the pinned cores and Skia with 1.0.1.
   The client is prepared for verified guest permissions, but no guest
   entitlement service is connected. Unknown plans cannot grant paid modes.
2. Keep two independent, restorable Windows x64 snapshots with the service:
   the verified 1.0.1 Local Hotfix and the original public 1.0.1.
   Record the four file hashes to distinguish them. Keep separate per-user
   coverage. Verify sign-in, active profile, route, preferences, TUN, startup
   and a real VPN request. Avoid logging credentials, URLs or addresses.
3. On the Local Hotfix, a manual update check must log a fresh
   `route=Some(Service)` even if the last daemon probe was negative.
   A failed service request must stop and allow retry. Test failures using
   fixtures. This route check alone does not demonstrate a network upgrade.
4. Only after explicit publication approval and a stable release, verify
   anonymous downloads, latest API metadata and SHA-256. Run the update
   as a standard user from the Local Hotfix. Verify service staging, approval
   of the restart, tunnel shutdown, privileged apply, service restart and
   relaunch in the user session. Check 1.0.2 hashes, startup confirmation,
   one daemon, preserved state, new VPN traffic and no repeat offer.
5. Repeat from public 1.0.1. This first hop uses the older updater.
   If denied, record the failure separately and test the verified installer
   in the same scope and directory with data cleanup off. A manual install
   does not count as a successful automatic upgrade.
6. Stop rollout on loss of state, service failure, incorrect hashes or a
   local fallback on the Hotfix. After successful E2E and separate approval,
   use a protected PR for the version hint and verify background checks.

## Publish

After separate approval for the exact tag, run publish=true through
`terrieflow-release`. The publisher verifies the existing tag SHA, creates or
resumes a matching draft and checks all five uploaded sizes and API digests
before publishing. An incomplete or conflicting draft needs review. Do not delete
assets or replace a public version. A failed post-publication check may mean that
the release is already live. Inspect the release and latest API before any retry.

Verify anonymous downloads, source archives and hashes independently. Complete
the real update checks above before requesting a separate reviewed PR setting `release.txt` to the bare numeric version
with a trailing newline. Require normal protected-main checks and approval.
Recheck the raw hint after cache expiry. Never push directly to main.
For any failure stop, preserve evidence and plan a reviewed forward fix.

## Pre-publication checklist

- the default branch contains the reviewed commit and no experimental/private-only
  branch was merged accidentally;
- the complete Git history was audited for credentials, certificates, private
  infrastructure, production addresses, and confidential configuration;
- branch protection requires pull requests, strict `windows` and `linux` checks,
  resolved conversations, and blocks force-push/deletion and bypass where available;
- `terrieflow-release` restricts release tags and its actual approval behavior has
  been tested;
- Dependency Graph, Dependabot alerts, Security Advisories, and private vulnerability
  reporting are enabled where available;
- Actions have read-only `GITHUB_TOKEN` by default and cannot create or approve pull
  requests; untrusted pull-request code cannot reach publish permissions;
- GPL-3.0, BSD-3-Clause, all third-party notices, and corresponding source archives
  are present and anonymously accessible;
- About text: `Official Windows client for TerrieFlow — account sign-in, automatic subscription sync, Xray/Mihomo routing and verified updates.`;
- suggested topics: `terrieflow`, `vpn-client`, `windows`, `xray`, `mihomo`, `rust`,
  `slint`;
- README and TerrieFlow links work anonymously;
- no release, visibility, About, topics, or protection setting is changed without
  explicit owner approval.
