# Distribution scope

The first official TerrieFlow release (1.0.0) publishes only these Windows x64 artifacts:

- `TerrieFlow-Client-Setup-x64.exe`;
- `TerrieFlow-Client-windows-x64.zip`;
- `RELEASE-SHA256SUMS.txt`;
- `Xray-core-source.zip`;
- `mihomo-source.zip`.

All assets belong to one numeric GitHub release in `Terrieggwp/terrieflow-client`. The client is compiled with that same repository as its update source. No legacy mirror or personal access token is required.

The source tree still contains Linux, winget, AUR, Windows x86, and Windows ARM64 packaging work inherited from MultiCore. It is retained for future development, but those packages are not generated, advertised, or uploaded by the official first-beta workflow. Re-enable a platform only after its installation, update, rollback, and signing story is independently verified.

The published checksums cover the four binary/source assets. The separate
Actions handoff manifest also covers the checksum file, notes and asset list.
Neither manifest replaces the updater's SHA-256 and size checks against the
official release API. The ZIP carries the internal file manifest, license texts
and third-party notices. The setup payload comes from the same package.

Nothing is submitted automatically to package managers.
