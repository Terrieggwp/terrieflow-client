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
   original matrix. For 1.0.1 follow the pre-publication checks below.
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

The old 1.1.15 hint predated public numbering. The channel now points to
1.0.0. Keep it there throughout 1.0.1 preparation. A manual check queries
the Releases API. A hint can suppress a background request but never
authorizes installation. HTTP 404 means a failed check.

## 1.0.0 to 1.0.1 acceptance

1. Before publication, run updater unit tests with synthetic latest-release JSON,
   loopback HTTP, truncation, corrupt bytes, mismatched tag, architecture and
   wrong repository. Run the offline helper simulation. Never redirect a production
   client to a test host.
2. On a disposable clean Windows runner run the installed-update smoke.
   It installs per-user, substitutes an inert client and checks the helper, startup
   handshake, two mock profiles, preferences, file boundaries and uninstall.
   It cannot certify real authentication, UAC, VPN, UI or GitHub connectivity.
3. Before publication, use disposable Windows x64 snapshots for a clean install
   and for manual installation over public 1.0.0. Test per-user and service
   installations separately. Keep the existing install scope and path. Exit
   the client and leave the optional data cleanup task off. Check session,
   profile, settings, route restoration, tray and daemon versions. Verify
   allowed modes remain selectable after a failed latency probe with VPN on.
4. Verify anonymous discovery of 1.0.0. A network update from the official
   channel requires separate approval and a full public 1.0.1 release. Do not use a draft, prerelease, token or temporary production mirror
   as the public endpoint. A release marked latest can be detected immediately
   even before release.txt changes.
5. After publication, on isolated 1.0.0 verify the manual update offer, size and digest,
   user confirmation, download progress, orderly tunnel shutdown, restart into
   1.0.1 and one-time success message. Verify sign-in, both profiles, theme,
   autostart, service, proxy/TUN, a fresh connection, routes and disconnect.
   Repeat interrupted transfer, damaged ZIP and failed startup with fixtures only.
   Retain sanitized hashes, versions and exit codes. Stop announcements on failure.

## Publish

After separate approval for the exact tag, run publish=true through
`terrieflow-release`. The publisher verifies the existing tag SHA, creates or
resumes a matching draft and checks all five uploaded sizes and API digests
before publishing. An incomplete or conflicting draft needs review. Do not delete
assets or replace a public version. A failed post-publication check may mean that
the release is already live. Inspect the release and latest API before any retry.

Verify anonymous downloads, source archives and hashes independently. Only then
request a separate reviewed PR setting `release.txt` to the bare numeric version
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
