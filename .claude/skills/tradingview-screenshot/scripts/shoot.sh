#!/usr/bin/env bash
# shoot.sh - load Pine scripts onto the TradingView chart and capture clean screenshots.
#
# Drives the `tv` CLI (tradingview-mcp) over CDP. One screenshot per .pine file:
#   set timeframe -> clear studies -> load source -> add to chart -> fullscreen -> capture.
#
# Usage:
#   shoot.sh --symbol UKOIL --out ./screenshots --tf D file1.pine file2.pine ...
#   shoot.sh --symbol GOLD  --out ./shots a.pine b.pine@60 c.pine     # per-file TF with @TF
#
# Flags:
#   --symbol <SYM>   chart symbol to set once before the loop (optional; keeps current if omitted)
#   --out <DIR>      destination directory for the PNGs (required)
#   --tf <TF>        default timeframe (TradingView resolution: 1,5,15,60,240,D,W,M). Default: D
#   --mirror         put each PNG under <out>/<source-parent-dir>/ instead of flat in <out>
#
# Localization: the defaults match the English TradingView UI. For another UI language, set
# these env vars to the translated labels:
#   TV_ADD_LABELS   '|'-separated button substrings (default: Add to chart|Update on chart)
#   TV_TOAST_MATCH  regex for the fullscreen toast text
#   TV_IND_MATCH    regex for the "Indicators" toolbar button (used to detect fullscreen)
#   TV_APP_NAME     desktop app name for window activation (default: TradingView)
#   TV_UNTITLED_MATCH regex for the title of a new, never-saved script in the Pine Editor
#                   (default: ^Untitled script$). Any other title aborts the run.
set -uo pipefail

# --- locate the tv CLI (works whether this skill lives inside tradingview-mcp or elsewhere,
#     e.g. copied into a dotfiles repo). Override with TV_CLI=/path/to/src/cli/index.js ---
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CLI="${TV_CLI:-}"
if [ -z "$CLI" ]; then
  for c in "$SCRIPT_DIR/../../../src/cli/index.js" \
           "$HOME/mcp/tradingview-mcp/src/cli/index.js" \
           "$HOME/tradingview-mcp/src/cli/index.js"; do
    [ -f "$c" ] && { CLI="$c"; break; }
  done
fi
if [ -z "$CLI" ] || [ ! -f "$CLI" ]; then
  echo "ERROR: tv CLI not found. Set TV_CLI=/path/to/tradingview-mcp/src/cli/index.js"; exit 2
fi
CLI="$(cd "$(dirname "$CLI")" && pwd)/$(basename "$CLI")"   # absolutize
tv() { node "$CLI" "$@"; }

# CDP captures the desktop app's compositor surface - if the window is occluded the frame is STALE.
# Button and toast labels default to the English UI (see Localization above).
TV_ADD_LABELS="${TV_ADD_LABELS:-Add to chart|Update on chart}"
TV_TOAST_MATCH="${TV_TOAST_MATCH:-Panels hidden|hidden. Press}"
TV_IND_MATCH="${TV_IND_MATCH:-Indicators}"
TV_APP_NAME="${TV_APP_NAME:-TradingView}"
TV_UNTITLED_MATCH="${TV_UNTITLED_MATCH:-^Untitled script$}"

OUT=""; SYMBOL=""; DEF_TF="D"; MIRROR=0; FILES=()
while [ $# -gt 0 ]; do
  case "$1" in
    --symbol) SYMBOL="$2"; shift 2;;
    --out)    OUT="$2"; shift 2;;
    --tf)     DEF_TF="$2"; shift 2;;
    --mirror) MIRROR=1; shift;;
    *)        FILES+=("$1"); shift;;
  esac
done
[ -z "$OUT" ] && { echo "ERROR: --out <DIR> is required"; exit 2; }
[ ${#FILES[@]} -eq 0 ] && { echo "ERROR: pass at least one .pine file"; exit 2; }

# Screenshots are written by the CLI into <repo>/screenshots (two dirs up from src/cli/index.js);
# we copy them to --out. Override with TV_SHOTS if your build writes elsewhere.
MCP_SHOTS="${TV_SHOTS:-$(cd "$(dirname "$CLI")/../.." && pwd)/screenshots}"

jqr() { jq -r "$1" 2>/dev/null; }

# Bring the desktop app forward so CDP captures a fresh frame (macOS only; harmless elsewhere).
activate_tv() {
  [ "$(uname)" = "Darwin" ] || return 0
  # Only activate if already running - `activate` would otherwise try to LAUNCH the app and hang.
  [ "$(osascript -e "application \"$TV_APP_NAME\" is running" 2>/dev/null)" = "true" ] || return 0
  osascript -e "tell application \"$TV_APP_NAME\" to activate" >/dev/null 2>&1
  sleep 0.6
}

clear_studies() {
  for id in $(tv state 2>/dev/null | jq -r '.studies[].id // empty'); do
    tv indicator remove "$id" >/dev/null 2>&1
  done
}

# Standard framing: ~1 year of bars on the daily timeframe so every gallery shot is
# consistent. Unix timestamps are locale-independent (unlike the "1Y"/"1R" date-range
# buttons). Applied only on the daily TF; intraday overrides keep TradingView's auto-fit.
set_year_view() {
  local now ago
  now=$(date +%s)
  ago=$(date -v-1y +%s 2>/dev/null || date -d '1 year ago' +%s)
  tv range --from "$ago" --to "$now" >/dev/null 2>&1
}

# Click the chart's add/update button by label. tv pine compile (smartCompile) only matches
# button text and silently fails when the match misses - we click directly instead.
# Do NOT require visibility (offsetParent): in a narrow window the editor's button can be
# clipped out of the visible box yet still clickable. scrollIntoView + click handles that.
add_to_chart() {
  # Match textContent AND aria-label/title: when the editor is docked to the SIDE (not bottom),
  # "Add to chart" renders as an ICON-only button (empty text, label only) - a text-only match misses it.
  local res
  res=$(tv ui eval "var L=\"$TV_ADD_LABELS\".split('|');var b=Array.from(document.querySelectorAll('button,[role=button]')).find(function(x){var t=(x.textContent||'')+' '+(x.getAttribute('aria-label')||'')+' '+(x.getAttribute('title')||'');return L.some(function(s){return t.indexOf(s)>=0})});if(b){try{b.scrollIntoView()}catch(e){}b.click();'clicked'}else{'NOTFOUND'}" 2>/dev/null | jqr '.result // "ERR"')
  # Once the editor draft has EVER been saved, adding with unsaved changes pops a
  # "Save this script before adding?" dialog instead of adding (a never-saved draft
  # adds silently). Confirm it - the editor holds the source we just wrote.
  sleep 1.5
  local dlg
  dlg=$(tv ui eval "var z=Array.from(document.querySelectorAll('button')).find(function(x){return x.offsetParent!==null&&/^Save$/.test((x.textContent||'').trim())});if(z){z.click();'saved'}else{'nodialog'}" 2>/dev/null | jqr '.result // "ERR"')
  echo "$res+$dlg"
}

# Fullscreen detection: TradingView's fullscreen is a CSS mode, NOT the browser Fullscreen API,
# so document.fullscreenElement is useless. The Indicators toolbar button is hidden in fullscreen.
is_windowed() {
  local v; v=$(tv ui eval "var r=new RegExp(\"$TV_IND_MATCH\");var i=Array.from(document.querySelectorAll('button')).find(function(b){return r.test(b.textContent||'')});i?(i.offsetParent!==null?1:0):1" 2>/dev/null | jqr '.result')
  [ "$v" = "1" ]
}
enter_fs() { is_windowed && { tv ui fullscreen >/dev/null 2>&1; sleep 1.2; }; is_windowed && { tv ui fullscreen >/dev/null 2>&1; sleep 1.2; }; }
exit_fs()  { is_windowed || { tv ui fullscreen >/dev/null 2>&1; sleep 0.8; }; is_windowed || { tv ui fullscreen >/dev/null 2>&1; sleep 0.8; }; }

# The "panels hidden, press ESC" toast appears in fullscreen and doesn't auto-fade fast enough.
# We can't press ESC (that exits fullscreen), so hide its container by walking up from the text.
hide_toast() {
  tv ui eval "(function(){var R=new RegExp(\"$TV_TOAST_MATCH\");var hit=Array.from(document.querySelectorAll('div,span,p')).filter(function(e){var t=(e.textContent||'').trim();return t.length<80 && R.test(t)});if(!hit.length)return 'none';var leaf=hit[hit.length-1],c=leaf;for(var i=0;i<7&&c&&c.tagName!=='BODY';i++){if(/container-|informer/.test((c.className||'').toString())){c.style.setProperty('display','none','important');return 'hid'}c=c.parentElement}var p=leaf;for(var j=0;j<4&&p;j++)p=p.parentElement;if(p)p.style.setProperty('display','none','important');return 'hid'})()" >/dev/null 2>&1
}

# A .pine is a STRATEGY (not an indicator) if it declares strategy(...). Strategies need the
# Strategy Tester panel shown (PnL/equity/stats = the "effectiveness"); see shoot_one's strategy branch.
is_strategy() { grep -qE '(^|[^A-Za-z])strategy[[:space:]]*\(' "$1" 2>/dev/null; }

# A .pine is a FOOTPRINT script if it calls request.footprint(): that order-flow data loads
# ASYNCHRONOUSLY after the script compiles, so the legend loader clears ~4s before the data is
# actually present (request.footprint() returns na until then). For these we additionally wait for
# a real value to appear; for every other indicator, loader-gone + a short settle is enough.
is_footprint() { grep -q 'request\.footprint' "$1" 2>/dev/null; }

# Is the legend-item loader (spinner next to the study name, top-left) gone? CSS-module hashes are
# build-specific, so match [class*="loader-"], skip hidden ones, and restrict to the legend region
# (top-left) to avoid the centered pane spinner.
loader_gone() {
  local v; v=$(tv ui eval '(function(){var ls=Array.from(document.querySelectorAll("[class*=\"loader-\"]"));return ls.some(function(e){var c=(e.className||"").toString();if(/blockHidden/.test(c))return false;if(e.offsetParent===null)return false;var r=e.getBoundingClientRect();if(!r.width||!r.height)return false;return r.top<240&&r.left<460})?0:1})()' 2>/dev/null | jqr '.result')
  [ "$v" = "1" ]
}

# Footprint data actually present? Plotting studies expose it via `tv values` (non-empty "Delta");
# a table-only study (table.new, no plots) via `tv data tables` (a metric cell that isn't "-").
footprint_data_ready() {
  local v t
  v=$(tv values 2>/dev/null | jq -r '[.studies[].values.Delta // ""] | map(select(. != "")) | length' 2>/dev/null)
  { [ -n "$v" ] && [ "$v" -gt 0 ]; } 2>/dev/null && return 0
  t=$(tv data tables 2>/dev/null | jq -r '[.studies[].tables[].rows[] | select(test("Buy|Sell|Delta|POC|CVD")) | select(test("-")|not)] | length' 2>/dev/null)
  { [ -n "$t" ] && [ "$t" -gt 0 ]; } 2>/dev/null && return 0
  return 1
}

# Wait until the freshly-added study is loaded: loader clears (bounded ~20s); for footprint scripts
# also until real data arrives (bounded TV_DATA_MAX, default 180s); then a small render grace.
wait_loaded() {
  local w=0
  while ! loader_gone && [ "$w" -lt 20 ]; do sleep 1; w=$((w+1)); done
  if is_footprint "$1"; then
    local max=${TV_DATA_MAX:-180} d=0
    while [ "$d" -lt "$max" ]; do footprint_data_ready && break; sleep 2; d=$((d+2)); done
  fi
  sleep 1.5
}

# Title of the script open in the Pine Editor: start at the "Pine Editor" panel header and walk up
# to the closest ancestor that holds a visible <h2> - that <h2> is the script title.
editor_title() {
  tv ui eval "(function(){var h=Array.from(document.querySelectorAll('*')).find(function(e){return e.children.length===0&&e.offsetParent!==null&&(e.textContent||'').trim()==='Pine Editor'});for(var p=h;p&&p!==document.body;p=p.parentElement){var t=Array.from(p.querySelectorAll('h2')).find(function(x){return x.offsetParent!==null});if(t)return t.textContent.trim()}return ''})()" 2>/dev/null | jqr '.result // ""'
}

# Guard: `tv pine set` writes into whatever script is open. If that is a SAVED script, the source
# replaces its content and the "Save before adding?" confirmation in add_to_chart would store the
# test indicator as a new version of that script. Only ever write into a new, never-saved script.
require_untitled_script() {
  tv ui panel pine-editor open >/dev/null 2>&1; sleep 0.5
  local title; title="$(editor_title)"
  if ! printf '%s' "$title" | grep -qE "$TV_UNTITLED_MATCH"; then
    echo "ERROR: the Pine Editor has \"${title:-<no title found>}\" open, not a new script."
    echo "  Writing into it would overwrite a saved script. In the editor, open the menu under the"
    echo "  title, choose Create new > Indicator (answer \"Don't save\" if asked), then run again."
    exit 3
  fi
}

# The SIDE-docked Pine editor ignores `ui panel pine-editor close`; click the X in its header.
close_pine_editor() {
  tv ui panel pine-editor close >/dev/null 2>&1
  tv ui eval "(function(){var L=['Pine Editor'];var h=Array.from(document.querySelectorAll('*')).find(function(e){return L.indexOf((e.textContent||'').trim())>=0});if(!h)return 'no-editor';var box=h.parentElement;for(var i=0;i<5&&box;i++){var b=Array.from(box.querySelectorAll('button')).reverse().find(function(x){var r=x.getBoundingClientRect();return x.offsetParent!==null&&r.top<70&&r.width>0&&r.width<44});if(b){b.click();return 'closed'}box=box.parentElement}return 'no-x'})()" >/dev/null 2>&1
  sleep 0.6
}

# Click a button by exact aria-label/title text (e.g. the tester's "Maximize panel").
click_label() {
  tv ui eval "var t='$1';var b=Array.from(document.querySelectorAll('button,[role=button]')).find(function(x){return (x.getAttribute('aria-label')||x.getAttribute('title')||'')===t});if(b){b.click();'ok'}else{'NF'}" >/dev/null 2>&1
}

# Stack the chart capture above the MAXIMIZED-tester capture into $3 (needs ImageMagick; both inputs are
# same-size windowed PNGs). Crops the chart's bottom range-bar and the tester's left/right/top chrome,
# resizes both to a common width, then appends vertically -> a tall portrait chart+tester image.
combine_strategy() {
  local chart="$1" tester="$2" out="$3" cv dim w h
  cv=$(command -v magick || command -v convert) || return 1
  dim=$("$cv" identify -format '%w %h' "$chart" 2>/dev/null) || return 1
  w=${dim% *}; h=${dim#* }
  "$cv" "$chart"  -crop "${w}x$((h-44))+0+0"        +repage "${chart}.c.png"  2>/dev/null
  "$cv" "$tester" -crop "$((w-98))x$((h-48))+52+48" +repage "${tester}.c.png" 2>/dev/null
  "$cv" \( "${chart}.c.png" -resize 1000x \) \( "${tester}.c.png" -resize 1000x \) -append "$out" 2>/dev/null
  rm -f "${chart}.c.png" "${tester}.c.png"
}

shoot_one() {
  local file="$1" tf="$2"
  local name; name="$(basename "$file" .pine)"
  local dest="$OUT"
  if [ "$MIRROR" = "1" ]; then dest="$OUT/$(basename "$(dirname "$file")")"; fi
  mkdir -p "$dest"
  echo "----- $name (tf=$tf) -----"

  exit_fs
  tv timeframe "$tf" >/dev/null 2>&1
  [ "$tf" = "D" ] && set_year_view      # 1 year of history on daily (consistent framing) - done before the rest
  clear_studies
  require_untitled_script

  local setok; setok=$(tv pine set --file "$file" | jqr '.success // false')
  [ "$setok" != "true" ] && { tv ui panel pine-editor open >/dev/null 2>&1; sleep 0.7; setok=$(tv pine set --file "$file" | jqr '.success // false'); }
  local added; added=$(add_to_chart); wait_loaded "$file"
  echo "  set=$setok add=$added studies=$(tv state | jq -c '[.studies[].name]')"

  if is_strategy "$file"; then
    # Strategy: stack the price chart over the MAXIMIZED Strategy Tester (full PnL/equity/stats).
    # Fullscreen hides the tester, and one 694px window can't fit both readably - so capture each
    # separately and combine. Close the editor first so the maximized tester fills the whole window.
    close_pine_editor
    # 1) chart - fullscreen (clean, no chrome)
    activate_tv; enter_fs; sleep 0.6; hide_toast; sleep 0.3
    tv screenshot -r full -o "${name}__chart" >/dev/null 2>&1
    exit_fs
    # 2) tester - maximized
    tv ui panel strategy-tester open >/dev/null 2>&1; sleep 0.8
    click_label "Maximize panel"; sleep 1.2
    tv ui keyboard Escape >/dev/null 2>&1
    activate_tv; sleep 0.6
    tv screenshot -r full -o "${name}__tester" >/dev/null 2>&1
    click_label "Minimize panel"; click_label "Restore panel"   # un-maximize
    # 3) combine -> dest (chart on top, tester below)
    if combine_strategy "$MCP_SHOTS/${name}__chart.png" "$MCP_SHOTS/${name}__tester.png" "$dest/$name.png"; then
      echo "  -> $dest/$name.png (strategy: chart + maximized tester, combined)"
    else
      cp -f "$MCP_SHOTS/${name}__chart.png" "$dest/$name.png"
      echo "  -> $dest/$name.png (ImageMagick missing - chart only; install it for chart+tester)"
    fi
    rm -f "$MCP_SHOTS/${name}__chart.png" "$MCP_SHOTS/${name}__tester.png"
  else
    activate_tv                       # window forward -> fresh CDP frame (critical)
    enter_fs; sleep 0.6
    # Re-apply the 1-year frame AFTER fullscreen: entering fullscreen widens the
    # chart and TradingView keeps bar spacing (not the range), stretching the view.
    [ "$tf" = "D" ] && set_year_view; sleep 0.4
    hide_toast; sleep 0.3
    tv screenshot -r full -o "$name" >/dev/null 2>&1
    exit_fs
    cp -f "$MCP_SHOTS/$name.png" "$dest/$name.png" && echo "  -> $dest/$name.png"
  fi
}

# Preflight: confirm CDP is connected before we waste time looping.
if ! tv status 2>/dev/null | jq -e '.cdp_connected==true and .api_available==true' >/dev/null; then
  echo "ERROR: TradingView CDP not ready. Open the app/chart and check: node $CLI status"; exit 1
fi
require_untitled_script   # fail before touching the chart
[ -n "$SYMBOL" ] && { tv symbol "$SYMBOL" >/dev/null 2>&1; sleep 1; }

for spec in "${FILES[@]}"; do
  f="${spec%@*}"; tf="$DEF_TF"
  case "$spec" in *@*) tf="${spec##*@}";; esac
  [ -f "$f" ] || { echo "SKIP (not found): $f"; continue; }
  shoot_one "$f" "$tf"
done
echo "DONE: ${#FILES[@]} file(s) -> $OUT"
