# Stage 2 — Windows shell

Visual scope: window chrome, navigation rail and connected-account card.
Page contents and existing actions use the current client implementation.

| Element | Full window | Compact window |
| --- | ---: | ---: |
| Preview dimensions | 1000 × 620 | 850 × 560 |
| Title bar | 40 px | 40 px |
| Expanded rail | 176 px | 168 px |
| Navigation row | 36 px | 36 px |

The first launch defaults to a labeled rail. Existing saved preferences and
the icon-only mode are supported. The existing resize, drag, window controls,
subscription selection and refresh, provider notices and account callbacks
remain attached to the shell. The visible frame and the native resize hit
area have independent dimensions.

## Review

Render `MULTICORE_PREVIEW_ONLY=desktop-v2-shell` with the existing
`render_ui_previews` test in each theme. Compare `desktop-v2-shell-home`
and `desktop-v2-shell-compact` against the corresponding captures from
`scripts/capture-desktop-v2-reference.cjs`. The other scenarios cover the
icon-only mode, subscription menu and sign-in entry point.

At scale 1.0, sampled pixels for the top bar, rail and both dividers matched
the HTML captures in both themes and at both sizes. The shell-only review
excludes the contents of the Home pane, which still use the stage 1 layout.

Differences to account for during review:

- The title uses the production TerrieFlow symbol. The HTML uses a placeholder.
- The account shortcut, collapse toggle and live quota details are part of the
  working client. The small meter is shown only for the account's selected
  profile when it has a finite traffic allowance.
- The bell represents an actual provider notice. The refresh slot retains its
  existing edit-source action for a locally imported subscription.
- The expanded rail can put the title chip to the left of the content
  pane. In that case the subscription menu opens at the pane's inner edge
  so its contents and hit targets remain fully visible.
- Main-page composition and font packaging are scheduled for the stage 3
  visual checkpoint. Live system theme and native Windows behavior are
  checked at the end of that stage.
