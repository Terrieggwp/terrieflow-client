# Windows 11 x64 acceptance for TerrieFlow Desktop 1.0.0

This is a test procedure. A passing package contract does not certify an installation.
Use separate disposable Windows 11 x64 snapshots. Never run these tests on a workstation
with personal profiles, a shared VPN service or a real customer account. Keep Windows
security controls enabled. Stop and record a policy block if Windows refuses execution.

## Matrix

| Snapshot | Before | Install mode | Expected service |
| --- | --- | --- | --- |
| A | Clean | Current user | Absent |
| B | Clean | All users | MultiCore running automatically |
| C | Internal 1.1.17 current user | Same user and directory | Absent |
| D | Internal 1.1.17 all users | Same scope and directory | MultiCore running automatically |

1. Record OS build, installation language, account type, file versions, source commit
   if available and both SHA-256 values. Compare with the independently approved
   candidate inventory. Use `Get-FileHash -Algorithm SHA256` for the installer and ZIP.
   Check the ZIP entries against `SHA256SUMS.txt`. Keep the ZIP outside the install
   directory. ZIP and installed client share state. Never run them together.
2. On a clean snapshot check that both uninstall keys below, the MultiCore service
   and `%LOCALAPPDATA%\MultiCore` are absent. Save a snapshot. For C/D install the
   previously verified internal 1.1.17 in the selected scope first.
3. For C/D use synthetic profiles, a dedicated authorized test identity and a test
   endpoint only. Record the selected profile of two, country or mode, theme,
   language, launch preference, service state and whether the session is present.
   Capture no account names, tokens, links, private configuration or credential values.
   If a test identity or endpoint is unavailable mark that part unverified.
   Exit the tunnel and quit from the tray. Snapshot the VM before migration.
4. Run `TerrieFlow-Client-Setup-x64.exe` manually as the same signed-in Windows user.
   Select the scope in the matrix. Check UAC for service mode. On C/D preserve
   the path and startup task state. Stop on any request to remove the existing
   application, switch scope or clear data. There should be no clean-data task.
5. Confirm one installed entry, version 1.0.0 and shortcuts pointing to
   `<install>\current\TerrieFlow.exe`. Check the expected hive only owns the
   registration. Use a 64-bit PowerShell session inside the guest.

```powershell
$key = 'SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\{D95AB954-248C-44C9-9E3A-952398802A2D}_is1'
foreach ($hive in 'HKCU:', 'HKLM:') {
    Get-ItemProperty "$hive\$key" -ErrorAction SilentlyContinue |
        Select-Object DisplayName, DisplayVersion, InstallLocation, UninstallString
    (Get-Item "$hive\Software\Classes\multicore\shell\open\command" -ErrorAction SilentlyContinue) |
        ForEach-Object { $_.GetValue('') }
}
Get-CimInstance Win32_Service -Filter "Name='MultiCore'" |
    Select-Object State, StartMode, PathName, StartName
```

6. Check the quoted protocol command refers to the current desktop and one quoted
   argument. For B/D verify `Running`, `Auto`, `LocalSystem` and the installed
   `current\runtime\multicore-core-host.exe` with `--service`. For A/C verify no
   service was added. Check the files in the installed current directory against
   the matching portable inventory. Investigate any differences before proceeding.
7. Launch once, then reboot. Verify tray, Quick Panel and main window agree, no
   duplicate client or service appears and startup preference is honored. For A/B
   create the same test state as in step 3 before reboot. In all four cases verify
   retained authorization without reading Credential Manager secrets, two profiles,
   selection, route, language, theme, settings and a clean disconnect. Check proxy
   and TUN only on the approved isolated network. Record any UAC refusal separately.
8. Check for updates manually. Before publication an unavailable latest release
   must not offer 1.1.15 or report a verified current version. Save a snapshot.
   Uninstall through Installed Apps. Decline deletion of user data. Check app,
   shortcuts, protocol, automatic launch and service registration are gone after
   reboot. Verify the retained test profiles and preferences by reinstalling in
   the same scope. Record session behavior separately. Revert to the clean snapshot.
9. Record pass, failure or unverified per step and snapshot. Retain sanitized
   results only. Treat data loss, unexpected privilege escalation, an incorrect
   registered path or a service left running after removal as blockers.

## Separate update fixture

On a fifth clean disposable snapshot only, put the candidate assets in the working
directory and extract the ZIP to an empty `payload` folder. Use the reviewed repo
checkout and run from its root with the correct paths.

```powershell
powershell.exe -NoProfile -File scripts/smoke-test-windows-installed-update.ps1 `
  -InstallerPath .\TerrieFlow-Client-Setup-x64.exe -PackagePath .\payload
```

This fixture installs, replaces a test client and uninstalls it. Require a zero
exit code, verify cleanup and revert the snapshot. It does not exercise the real
service update path or a public release. Follow the [release process](release-process.md)
for later live testing.
