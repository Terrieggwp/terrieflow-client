# TerrieFlow Desktop UI v2

This directory is the implementation contract for the approved Windows redesign.
The working client remains the source of truth for behaviour; the HTML files are
the source of truth for appearance.

## References

- `references/terrieflow-desktop-dark-v2.html`
- `references/terrieflow-desktop-light-v2.html`
- Original archive SHA-256:
  `e3da22abb093b225cf0a163581bdf60e904cc1a3d8e849b596bd23a78fdf8815`

The checked-in HTML is text-normalized by Git. No layout, CSS, copy or demo
state was edited. macOS examples stay in the references for a future project;
they are not an implementation target for this branch.

## Scope rule

Visual work must not replace VPN, account, subscription, updater, diagnostics,
search, keyboard navigation or virtual-list behaviour. Demo controls in the
HTML are not proof that the production client supports the corresponding
function.

Stage 1 establishes tokens, runtime themes and reusable primitives only.
Screen composition starts only after stage 1 is approved.

## Baseline

The branch starts from `5990343674829c2d806c165de0bd42289508ed07` (the merged
1.1.17 client). Use the offscreen preview with synthetic data to reproduce the
baseline at that revision. The existing default window is 840 × 720 and its
native minimum is 700 × 620 logical pixels. No user profiles or services are
required for these captures.
