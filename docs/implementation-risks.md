# Implementation and release risks

| Risk | Current control | Remaining action |
| --- | --- | --- |
| Wrong update repository | compile-time repository plus URL/repository validation | inspect final binary and perform real update |
| Partial or mixed release | fixed manifest, checksums, manual workflow, environment tag restriction and delay | verify an actual approval gate and compare the rebuilt candidate before publication |
| Broken update/rollback | staged update, digest validation, local smoke contracts | complete public older-to-newer E2E test |
| Secret leakage | Credential Manager, redaction, `.gitignore`, repository scan | repeat scan on the exact release commit |
| Unsigned binaries | SHA-256 manifest and explicit warning | obtain Authenticode certificate |
| Privilege boundary in user-writable paths | constrained core host and verified inventory | move to signed, machine-protected installation |
| Unsupported platforms mistaken for releases | Windows x64-only workflow and documentation | qualify each platform before advertising it |
| Stale screenshots or private data | screenshot checklist | capture sanitized images from final candidate |

## Windows x64 1.0.2 • Open release decisions

- The local 1.0.2 candidate contains the same Mihomo and Xray executables
  as the published 1.0.1 ZIP. The EasyTier findings below remain open.
  Before publication, complete the dependency review or record a separate
  release-owner decision for 1.0.2. Acceptance for 1.0.1 does not carry over.
  Confirmed critical impact on the public client blocks release.
- The updater still uses zip 6.0.0. Windows builds enable Deflate, without
  AES or legacy compression features. The updater reads entries by index
  and checks paths, duplicate names, links, sizes and checksums. It does
  not call the general extraction or streaming APIs. Review these controls
  against [archive extraction](https://rustsec.org/advisories/RUSTSEC-2026-0368.html),
  [AES](https://rustsec.org/advisories/RUSTSEC-2026-0545.html),
  [legacy codecs](https://rustsec.org/advisories/RUSTSEC-2026-0547.html)
  and [streaming](https://rustsec.org/advisories/RUSTSEC-2026-0548.html)
  advisories whenever the feature set or reader changes. Track a separate
  upgrade with malicious archive, installation and rollback tests.
- Validate both the public and Local Hotfix 1.0.1 to 1.0.2 transitions in an isolated Windows
  environment before rollout. Keep the optional data cleanup task off.
  Check credentials, active profile, route, settings and service startup.
- Public 1.0.1 can still choose the wrong updater for the first hop.
  Keep a verified installer available. Validate the service path from the
  Local Hotfix before changing the update hint.
- No trusted guest entitlement transport is enabled. Keep paid modes
  unconfirmed for unverified subscriptions. Authenticode remains absent.

## Windows x64 1.0.0 • Deferred EasyTier dependency update

The release owner has accepted a temporary, unresolved risk for the EasyTier
module bundled with the pinned Mihomo build. This decision applies to 1.0.0
only. A confirmed critical impact on the public client blocks publication.

- The Windows executable contains a byte-for-byte copy of the
  [EasyTier WebAssembly module](https://github.com/EasyTier/EasyTier/blob/3d0c9c3ca5e2/easytier-go/internal/artifact/provenance.go)
  with SHA-256 `8b82f37d62fba2ffe8e256386096fddf448d4261d51c495d5bd97cd11bbb24a0`.
  It carries version markers for rustls-webpki 0.103.3, rustls 0.23.27 and
  serde_json 1.0.149, and the emSign ECC Root CA - G3 trust anchor. The
  desktop workspace lockfile corrections do not update this separate module.
- EasyTier profiles can use peer discovery. Certificate validation during
  HTTPS discovery and handling of untrusted input warrant further review.
  See [RustSec 0381](https://rustsec.org/advisories/RUSTSEC-2026-0381.html),
  [0382](https://rustsec.org/advisories/RUSTSEC-2026-0382.html) and
  [0650](https://rustsec.org/advisories/RUSTSEC-2026-0650.html).
  The exact enabled features and reachable paths in the embedded build have
  not been fully established. A vulnerable chain or affected JSON path has
  not been demonstrated in the client. Configuration validation alone
  cannot establish safety. Avoid EasyTier profiles pending verification.
- Prioritize follow-up for 1.0.1. Obtain reproducible sources and the target
  dependency graph for a compatible module. Verify TLS trust, JSON handling
  and remaining WASM advisories. Review the rebuilt Mihomo executable,
  corresponding source archive and new pins separately. Recheck EasyTier,
  REALITY, packaging and update compatibility before distributing a change.
  Keep the original core pins and checksum checks in 1.0.0.
