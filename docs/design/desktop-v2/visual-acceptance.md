# Visual acceptance criteria

## Capture matrix

Each completed screen is captured in dark and light themes at:

- 1000 × 620 logical px, scale 1.0;
- 850 × 560 logical px, scale 1.0;
- 1000 × 620 logical px, scale 1.25 as a pixel-alignment check.

The offscreen Slint renderer writes deterministic PNGs under
`artifacts/screenshots/<set>`. The approved HTML reference is captured at the
same viewport and browser scale. Dynamic motion and timestamps must be frozen.

Run `scripts/capture-desktop-v2-reference.cjs` with Node and Playwright to
capture the first full Windows mockup and the compact mockup at scale 1.0.
The script supplies the locally embedded Onest and JetBrains Mono in place
of the remote CSS and verifies that both faces load.

For the Slint comparison, run the ignored `render_ui_previews` test with
`--features preview-render`, specifying `MULTICORE_PREVIEW_THEME=dark` or
`light` and a separate `MULTICORE_PREVIEW_SET` for each theme.
Select `desktop-v2-primitives,home-connected-reference,home-connected-compact-reference`
with `MULTICORE_PREVIEW_ONLY`. The compact Slint capture is offscreen. The
stage 1 baseline had a 700 × 620 native minimum. Stage 2 keeps the 700 px
minimum width and reduces the minimum height to 560 logical px.

## Comparison

1. Compare the whole image with a perceptual diff.
2. Exclude only documented renderer differences (font hinting and OS window
   controls), never functional content.
3. Review overlays for structure before accepting a numeric score.
4. Treat missing controls, changed composition, clipping, wrong scroll
   behaviour and keyboard-focus loss as failures regardless of pixel score.

Target after fonts and screen composition are migrated:

- no unexplained region larger than 4 × 4 px;
- mean per-channel difference below 2.5%;
- no token-color mismatch;
- all text visible without overlap at both reference sizes;
- focus ring, hover, pressed, disabled, loading, connected, disconnected,
  expired and error states reviewed where applicable.

## Stage 1 boundary

Stage 1 validates token values, theme switching, persistence and the reusable
card/button/pill/toggle primitives. It does not claim whole-screen pixel parity:
the current screen layout and remaining hard-coded legacy colors are migrated
in later approved stages.

At stage 1, the rendered window, card and primary button colors matched the
reference tokens in both palettes at both sizes. The connected Home captures
still have the original horizontal connection strip, compact rail and route
tabs. The reference uses a sidebar profile card, a left-hand connection card
and a right-hand search and mode grid. Compare these structures again when
their respective stages are implemented. The fixtures exercise real UI
bindings using synthetic routes, so route labels and values vary from the HTML.
