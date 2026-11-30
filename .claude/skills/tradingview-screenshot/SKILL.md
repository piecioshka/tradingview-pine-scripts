---
name: tradingview-screenshot
description: Capture clean, consistent screenshots of Pine Script indicators/strategies on a TradingView chart via the `tv` CLI (CDP). Use whenever the user wants to screenshot, capture, or render images of Pine scripts on TradingView - e.g. populating a README with indicator previews, batch-capturing many .pine files, or grabbing a chart image after editing an indicator. Expects the English TradingView UI (other languages via env overrides), hides editor/toolbars via fullscreen, and works around stale-frame capture from the desktop app.
---

# Pine Script Screenshots

Produce clean, uniform chart screenshots of Pine Script indicators/strategies. Each capture loads
one `.pine` file onto the chart and grabs a fullscreen image with no editor, toolbars, or popups.

This drives the `tv` CLI (`tradingview-mcp/src/cli/index.js`; `shoot.sh` locates it, override with
`TV_CLI`), which talks to the **TradingView desktop
app** over Chrome DevTools Protocol (CDP, port 9222). It is not headless - it screenshots the real,
running app window.

## When to use

Reach for this whenever someone wants on-chart images of their Pine scripts: filling a README gallery,
documenting an indicator after a fix, or batch-rendering a folder of `.pine` files on one symbol.

## Fast path (recommended)

The bundled `scripts/shoot.sh` encodes the whole loop. Prefer it over hand-running CLI calls - it
already handles every gotcha below.

```bash
bash .claude/skills/tradingview-screenshot/scripts/shoot.sh --symbol GOLD --tf D \
  --out indicators/overlays --mirror \
  indicators/overlays/1x-ma/1x-ma.pine \
  indicators/overlays/bollinger-bands/bollinger-bands.pine@60   # per-file timeframe with @TF
```

In this repo every screenshot lives next to its script as `<indicator>.png` (see `CONTRIBUTING.md`).
Run one category at a time with `--out indicators/<category> --mirror`, so each PNG lands in its
indicator folder.

- `--symbol` sets the chart once (omit to keep the current one). `--out` is where PNGs land.
- `--tf` is the default TradingView resolution (`1 5 15 60 240 D W M`); override per file with `…pine@60`.
- `--mirror` nests each PNG under `<out>/<source-parent-dir>/` (e.g. `screenshots/indicators/…`).
- The CLI writes PNGs into `<repo>/screenshots/`; the script copies them to `--out`.
- On the daily timeframe the chart is framed to the **last 1 year** before each shot (set in prep,
  before loading the script), for a uniform gallery. Intraday overrides (`…@60`) keep auto-fit.

After it runs, **open a few of the PNGs and actually look at them.** A screenshot can save successfully
yet show the wrong thing (see "Stale frames" below) - visual confirmation is the only real check.

## Preflight

The chart must be live. `scripts/shoot.sh` finds the `tv` CLI automatically; for manual calls,
point at it (typically `$HOME/mcp/tradingview-mcp/src/cli/index.js`, or set `TV_CLI`):

```bash
TV="${TV_CLI:-$HOME/mcp/tradingview-mcp/src/cli/index.js}"
node "$TV" status   # expect cdp_connected:true, api_available:true
```

If it fails, the desktop app isn't open on a chart with CDP enabled (`node "$TV" launch`).

Two more conditions, both on the user's side:

- **A scratch chart layout.** Each shot removes every study from the chart, so never run on a
  layout the user cares about.
- **A new, never-saved script in the Pine Editor** (title "Untitled script"). The source is written
  into whatever script is open, so a saved script would be overwritten. `shoot.sh` checks the title
  before the first change and before every file, and exits with code 3 otherwise. Do not use
  `tv pine new` to fix this: it can report success while writing its template into the open saved
  script. Use the menu under the editor title: Create new > Indicator, and answer "Don't save" if
  TradingView asks.

## The loop, step by step (if doing it by hand)

For each file: set timeframe (+ 1-year view on daily) → clear old studies → load source → add to chart → fullscreen → capture.

```bash
tv() { node "$TV" "$@"; }          # $TV from the preflight above
tv timeframe D
# Standard framing FIRST, then the rest: 1 year of history on the daily timeframe
# (locale-independent unix timestamps; keeps the whole gallery uniform). Daily TF only.
tv range --from "$(date -v-1y +%s 2>/dev/null || date -d '1 year ago' +%s)" --to "$(date +%s)"
for id in $(tv state | jq -r '.studies[].id // empty'); do tv indicator remove "$id"; done
tv ui panel pine-editor open
tv pine set --file path/to/indicator.pine        # retry once if "Could not open Pine Editor"
# add to chart - see "Localized UI" - then verify it landed:
tv state | jq -c '[.studies[].name]'
# capture - see "Fullscreen" and "Stale frames"
```

## Gotchas (these are the whole point of the skill)

### UI language - don't trust `pine compile`

Set the TradingView desktop app to **English**: every label the skill clicks ("Add to chart",
"Save", "Pine Editor", "Maximize panel") is matched in English. For another UI language, pass the
translated labels through `TV_ADD_LABELS`, `TV_TOAST_MATCH` and `TV_IND_MATCH` (see `shoot.sh`).

`tv pine compile` (smartCompile) clicks the add-to-chart button by matching its text. When the
match fails it falls back to a keyboard shortcut, and the study silently never appears - yet
returns success. Click the button directly and confirm via `tv state` that a study was added. Match on
`aria-label`/`title` too, not just `textContent`: when the Pine editor is docked to the **side**
(not the bottom), "Add to chart" renders as an **icon-only** button (empty text, label only) - a
text-only search returns `NOTFOUND` even though the button is right there. A page reload does NOT
fix this; the icon match does.

```bash
tv ui eval 'var L=["Add to chart","Update on chart"];var b=Array.from(document.querySelectorAll("button,[role=button]")).find(function(x){var t=(x.textContent||"")+" "+(x.getAttribute("aria-label")||"")+" "+(x.getAttribute("title")||"");return x.offsetParent!==null && L.some(function(s){return t.indexOf(s)>=0})});if(b){b.click();"clicked"}else{"NOTFOUND"}'
```

### Fullscreen for a clean frame - and don't close the editor

Entering TradingView fullscreen (`tv ui fullscreen`) hides the Pine editor, side toolbars, and
watchlist - exactly what you want out of the shot. Do **not** close the editor panel to clean up
instead: closing it with unsaved source pops a "Save script?" dialog that blocks the capture.
Leaving the editor open and just going fullscreen sidesteps that entirely.

Detect fullscreen state by the visibility of the **Indicators** toolbar button - TradingView's
fullscreen is a CSS mode, so `document.fullscreenElement` is always false and useless here.

A "Panels hidden - press ESC" toast appears on entering fullscreen and lingers over the chart
(often over an oscillator's pane). You can't press ESC (that exits fullscreen), so hide the toast's
DOM node right before capturing. `shoot.sh`'s `hide_toast` does this (label set by `TV_TOAST_MATCH`).

### Stale frames - activate the window before capturing

This is the subtle one. CDP `Page.captureScreenshot` grabs the desktop app's **compositor surface**.
When the app window is occluded or unfocused (e.g. the user clicked into another app), macOS stops
updating that surface and CDP returns a **stale frame** - the screenshot shows an old chart while
`tv state` correctly reports the new one. The capture "succeeds" but the image is wrong.

Fix: bring the app forward right before the shot. On macOS:

```bash
osascript -e 'tell application "TradingView" to activate'
```

Tell the user not to touch the keyboard/mouse during a batch run, since clicking away re-occludes it.

### Region

In fullscreen, `tv screenshot -r full` captures all panes - price for overlays, and price + the
sub-pane for oscillators - so one region works for everything.

### Strategies - chart + MAXIMIZED tester, captured separately and combined

A `.pine` that declares `strategy(...)` must show its **Strategy Tester** (PnL, equity curve,
win-rate, profit factor) - that's the point of the shot. Two catches: **fullscreen HIDES the tester**
(so the normal path yields a chart with no performance - looks "broken" though it ran fine), and one
~694px window can't fit the chart **plus** the full tester report at readable size. So capture the two
parts separately and stack them - `shoot.sh`'s `is_strategy` branch does this:

1. **Close the Pine editor** so the maximized tester fills the window. The **side-docked** editor
   ignores `ui panel pine-editor close` - click the **X in its "Pine Editor" header** (`close_pine_editor`).
   Strategy already on the chart ⇒ no "save script?" dialog.
2. **Chart part:** fullscreen + `hide_toast` + `tv screenshot` → a clean, chrome-free chart.
3. **Tester part:** exit fullscreen, `tv ui panel strategy-tester open`, then click the tester's
   **"Maximize panel"** button (`click_label`) so it fills the window with the
   full report (stats + whole equity curve + return-detail tabs); screenshot. Restore afterwards with
   "Minimize panel"/"Restore panel".
4. **Combine** (`combine_strategy`, needs ImageMagick): crop the chart's bottom range-bar and the
   tester's left/right/top chrome, resize both to a common width, `-append` vertically → a tall
   portrait chart-over-tester image, like TradingView's own strategy snapshot.

Dead ends ruled out: `-r strategy_tester` / `-r full` (cdp) both capture the whole window regardless;
`--method api` just triggers TradingView's own snapshot UI (saves no file). Maximize-then-combine is
the only reliable way to get the full effectiveness into one file via cdp.

### Async data - wait for real values, not just the loader

Most indicators are ready the instant the legend loader (spinner next to the study name) clears.
**Footprint scripts are not:** `request.footprint()` fetches order-flow data ASYNCHRONOUSLY _after_
the script compiles, so the legend loader clears ~4s before the data exists (it returns `na` until
then) - capture on loader-gone alone and you get an empty indicator. `shoot.sh` handles this in
`wait_loaded`: always wait for the loader (`loader_gone`, bounded ~20s), and for scripts that call
`request.footprint` (`is_footprint`) additionally poll for a real value - `tv values` exposes a
non-empty `Delta` for plotting studies, `tv data tables` a non-`-` metric cell for a table-only
study (`footprint_data_ready`) - bounded by `TV_DATA_MAX` (default 180s) + a render grace. So warm
data captures in ~0s and a cold fetch waits exactly as long as needed, no blind fixed delay.

### Indicator bugs surface here

Screenshots expose rendering bugs. A common one: an `overlay=false` oscillator that draws on price
coordinates (`line.new(bar_index, high, …, low, …)`) without `force_overlay=true` blows out the
pane's auto-scale (0-100 RSI squished to a sliver). If a capture looks broken, suspect the script,
not the tooling - and offer to fix the `.pine`.

## Output naming

`name` = the `.pine` basename, so `rsi.pine` → `rsi.png`. This pairs naturally with README image
links. Keep symbol/timeframe consistent across a set so the gallery looks uniform.
