# Stage 3 — Home

The Windows Home view combines the v2 connection card with the existing route
models and the virtualized list. The default 1000 × 620 viewport uses a 304 px
connection column, 16 px column gap and 112 px power control. The 850 × 560
reference uses 268 px, 12 px and 100 px respectively.

## Data used by the view

- The power control calls the existing `press-toggle` path. Connecting,
  disconnecting, connected, error and account expiry use existing UI state.
  The actual exit is used only when the current connection has a resolved
  exit from the controller. Missing metrics use a dash.
- Both typing on the search page and Ctrl+F use the existing search across
  groups. Confirmed bare country labels have a Russian display alias. The
  original provider spelling also remains searchable.
- The route row height is 36 px. The virtualized list and the existing
  primary selection, keyboard navigation and per-route right-click latency
  action remain in place. Signal bars use the existing latency tones.
- Expired account access hides the route list and its route summary. The
  renewal and status-refresh callbacks are unchanged. The grace example uses
  synthetic active access with a warning, without inventing a runtime quota
  or a remaining time for the client's actual subscriptions.

## Dynamic mode tiles

The tile label, icon, selected state and selection ID come from the catalog.
The UI shows up to four groups as tiles. Larger catalogs retain the existing
scrollable group selector with keyboard reveal, and single-list subscriptions
retain their existing presentation. The decorative descriptions, group
latencies, Pro badge and city names in HTML require authoritative data.

To reproduce the four fixed marketing roles, consider an optional,
versioned presentation mapping keyed by the existing opaque group ID. A
future reviewed contract could carry a documented role, optional localized
description and entitlement label. The client would use those fields for
presentation only and retain the group label, icon and selection path for
unmapped IDs or older profiles. This stage adds no such fields to subscription
or API formats.

## Preview comparison

Use `MULTICORE_PREVIEW_ONLY=desktop-v2-home` in the Slint screenshot test.
It captures connected, disconnected, busy, error, pending selection,
expired, grace, empty and search states at both reference sizes for the
selected theme. The connected fixture copies the HTML's sample route and
latency, time, and throughput data. The HTML capture and Slint reference
both use the local Onest and JetBrains Mono binaries.

| Element | 1000 × 620 | 850 × 560 |
| --- | --- | --- |
| Connection column and gutter | 304 px and 16 px in both | 268 px and 12 px in both |
| Power button | 112 px in both | 100 px in both |
| Mode layout in the four-group sample | Four columns | Two columns and two rows |
| Country rows | Virtualized Slint rows at 36 px | Same row height, with vertical scrolling |

The reference uses flat flags and names cities. Slint draws the provider's
flags and displays the actual catalog label. Route update time and quick
latency measurement remain visible where the mockup shows a count or
instruction. The Windows software preview can show a narrow diagonal seam
in the dark background. Check it with the native renderer after approval.

The HTML connection, error and switching examples are standalone cards,
so those states are checked against their components and colors. Stage
counters, cancel, mock recovery shortcuts and grace quotas require runtime
data or behavior beyond this stage. The current UI uses the established
busy, pending, renewal, and account-access states.

Native Windows behavior, live switching of the system theme and the first
isolated Windows build are checked after the visual composition is approved.
