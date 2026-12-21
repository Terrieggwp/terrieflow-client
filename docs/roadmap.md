# TerrieFlow Client roadmap

## First public beta gate for 1.0.0

- [x] TerrieFlow branding, transparent application icon, and active/inactive tray icons;
- [x] Telegram and email/password authorization;
- [x] automatic account subscription synchronization;
- [x] active, grace-period, and expired-access UI behavior;
- [x] manual-only, Windows x64-only release workflow;
- [x] official update source and TerrieFlow artifact names;
- [x] orange high-latency state distinct from red errors;
- [ ] sanitized current screenshots captured from the final candidate;
- [ ] [clean installation, 1.1.17 migration and uninstall tests](windows-1.0.0-validation.md) in both scopes.
- [ ] installed-update smoke on a disposable machine and offline rollback evidence.
- [ ] Authenticode signing (not required for the first beta, but warning must remain visible);
- [ ] explicit owner approval for the first public release.

## After first publication

- Verify anonymous downloads and release metadata before a separate update hint PR.
- Validate the service update from the 1.0.1 Local Hotfix and the original public
  1.0.1 separately before changing the version hint for 1.0.2.

## After beta

- move remaining compatibility paths and internal names through a tested migration;
- harden the privileged installation boundary and sign every executable/installer;
- add automated accessibility and high-DPI UI checks;
- qualify additional architectures/platforms one at a time;
- publish package-manager manifests only after their exact artifacts are supported.

Items are not promises or dates. Only release notes define what a published version supports.

