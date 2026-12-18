# Desktop UI v2 design tokens

The canonical values are the `:root` blocks in the two approved HTML files.
`apps/multicore-desktop/ui/theme.slint` mirrors them as semantic Slint
properties and provides compatibility aliases for screens not migrated yet.

| Role | Dark | Light | Slint token |
| --- | --- | --- | --- |
| Window | `#060b14` | `#f8fafc` | `Theme.window` |
| Chrome | `#0a121e` | `#eef2f7` | `Theme.chrome` |
| Panel | `#0c1624` | `#ffffff` | `Theme.panel` |
| Rail | `#070e19` | `#f2f5f9` | `Theme.rail` |
| Control surface | `#12223a` | `#edf2f8` | `Theme.control-surface` |
| Selected surface | `#16304f` | `#dbeafb` | `Theme.selected-surface` |
| Border | `#1b2b42` | `#dde5ee` | `Theme.line` |
| Strong border | `#24395a` | `#c9d5e3` | `Theme.line-strong` |
| Primary text | `#e6eef8` | `#0d1a2b` | `Theme.foreground` |
| Secondary text | `#c4d1e2` | `#34465b` | `Theme.text-secondary` |
| Muted text | `#8fa1b8` | `#55677c` | `Theme.text-muted` |
| Accent | `#2fa8ff` | `#1a7fd1` | `Theme.accent` |
| Success | `#2ed69a` | `#0e8a5f` | `Theme.success` |
| Warning | `#f0b54a` | `#a8670a` | `Theme.warning` |
| Error | `#ff6b6b` | `#c93030` | `Theme.error` |

Geometry follows the HTML constants:

- card radius: 14 px;
- control radius: 10 px;
- layout gap: 12 px;
- base spacing scale: 4, 8, 12, 16, 24, 32 px;
- compact Windows title bar: 40 px;
- reference windows: 1000 × 620 and 850 × 560 logical pixels.

Typography:

- UI: Onest 400/500/600/700;
- numeric and diagnostic values: JetBrains Mono 400/500;
- emoji fallback: bundled Twemoji Mozilla.

Stage 3 embeds Onest and JetBrains Mono from Google Fonts revision
`5bd87dfc525c8a0d1d8529d3684716e00c3fc59a`. The font files and their OFL
licenses are in `apps/multicore-desktop/assets/fonts`; distribution notices
also carry both license texts. The browser capture uses these same binaries.

Theme preference values are `system`, `dark` and `light`. System mode uses
Slint/winit's live OS color scheme. Explicit modes also switch Slint's Fluent
palette. The preference is stored atomically in `ui-theme.json` using the
existing preference store, so 1.1.17 can still load `preferences.json` on rollback.
