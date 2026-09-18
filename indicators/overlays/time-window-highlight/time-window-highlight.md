# Time Window Highlight

A price overlay for TradingView (Pine Script v6). **Shades the same clock window on every day** - one rectangle spanning the full height of the pane, between a start and an end time given as `HH:MM`, computed in a **selectable time zone**.

File: [`time-window-highlight.pine`](./time-window-highlight.pine)

Wersja polska: [`time-window-highlight.pl.md`](./time-window-highlight.pl.md)

---

## 🧠 What it shows

One shaded rectangle per day, covering the bars that fall inside the window:

```
  price
    ┌────────┐              ┌────────┐
    │   ╭╮   │  ╭╮          │   ╭╮   │   ╭╮
    │ ╭╮││ ╭╮│  ││╭╮  ╭╮    │ ╭╮││   │╭╮ ││ ╭╮
    │ ││╰╯ │││╭╮╰╯││╭╮││    │ ││╰╯ ╭╮│││ ╰╯ ││╭╮
    │ ╰╯   ╰╯│╰╯  ╰╯╰╯╰╯    │ ╰╯   ╰╯│╰╯    ╰╯╰╯
    └────────┘              └────────┘
   09:30  10:30            09:30  10:30
    ├────────── one trading day ──────────┤
```

**The color tells the direction.** It is measured between the **opening minute of the window** and the latest minute inside it: purple when the price has risen, yellow when it has fallen, gray when it sits exactly at the opening level. An ongoing window changes color as the price crosses that opening level; a closed one keeps its final state, so at a glance you see which days rose and which fell inside the window.

Both values come from **1-minute data**, not from the chart's own bars, so the color does not change when you switch timeframes. See [Why the direction uses 1-minute data](#why-the-direction-uses-1-minute-data).

Nothing else is drawn - no levels, no labels, no alerts. The point is orientation: the part of the day you care about is visually separated from the rest, on every day of the loaded history.

---

## ⏱️ How the window is matched

Both times are parsed into minutes from midnight (`"09:30"` → `570`). A malformed value - wrong shape, hour outside `0-23`, minute outside `0-59` - yields `na` and nothing is drawn at all.

A bar is **inside** the window when:

```
nowMinutes >= start  AND  nowMinutes < end
```

**The start is inclusive, the end exclusive.** A bar stamped exactly at the end time already falls outside, so a 09:30-10:30 window on a 5-minute chart covers the bars 09:30 through 10:25 - twelve bars, exactly one hour of trading.

Two consequences worth knowing:

- **The chart timeframe does not have to land on the boundary.** On a 7-minute chart no bar opens exactly at 09:30, so the highlight starts on the first bar that has reached it. The rectangle marks "these bars are in the window", not "a bar opened exactly then".
- **Equal times draw nothing.** A start identical to the end is a zero-length window, and no bar is ever inside it.

### Windows that wrap over midnight

A start **later** than the end wraps the window across midnight, and the condition flips from `AND` to `OR`:

```
nowMinutes >= start  OR  nowMinutes < end
```

So `22:00` → `02:00` covers the last two hours of one day and the first two of the next. This is what you want for overnight futures and the Asian session; on a symbol that is closed at those hours it simply highlights nothing.

---

## 🌍 Time zone - the part that actually matters

Times are computed in the zone chosen in **Time zone**, and the default is **Warsaw**, not the exchange. That is deliberate: TradingView's time axis usually shows _your_ time zone, not the exchange's. If the script computed the window in the exchange zone while the axis displays yours, **the rectangle would land visibly shifted** relative to the hours on the axis.

Rule of thumb: **set this to the same zone the chart's time axis is showing.**

Options:

- **Warsaw** - `Europe/Warsaw` (default)
- **London** - `Europe/London`
- **New York** - `America/New_York`
- **Exchange** - `syminfo.timezone`, the symbol's own zone
- **UTC**
- **Custom** - uses the **Custom time zone (IANA)** field

All named zones are IANA identifiers, so **daylight saving time is handled automatically** - a window set to 09:30 Warsaw stays at 09:30 local across the March and October switches, even though the UTC offset changes.

---

## 🛠️ Key parameters

### Window

- **Start time** _(default `09:30`)_ - `HH:MM` text, inclusive.
- **End time** _(default `10:30`)_ - `HH:MM` text, exclusive. Earlier than the start means the window wraps over midnight.

### General

- **Time zone** _(default Warsaw)_ - described above.
- **Custom time zone (IANA)** _(default `Europe/Warsaw`)_ - used only when `Custom` is selected, e.g. `Europe/Berlin`, `America/Chicago`, `Asia/Tokyo`.

### Appearance

- **Up color** _(default `#BA8FFF` at 90% transparency)_ - a light purple, used when the price has risen inside the window. Faint enough to read candles through it.
- **Down color** _(default `#FDD835` at 90% transparency)_ - a yellow, used when the price has fallen inside the window.
- **Unchanged color** _(default `#787B86` at 90% transparency)_ - a neutral gray, used when the close sits exactly at the opening level.
- **Show border** _(default off)_ - draws the outline of the rectangle. The left and right edges then mark the exact bars the window starts and ends on.
- **Border up color** _(default `#BA8FFF` at 40% transparency)_.
- **Border down color** _(default `#FDD835` at 40% transparency)_.
- **Border unchanged color** _(default `#787B86` at 40% transparency)_.
- **Border style** _(default Dashed)_ - Solid / Dashed / Dotted.
- **Border width** _(default 1)_ - range `1`-`4`.

---

## 🔍 Implementation notes

### Why the direction uses 1-minute data

The obvious way to measure the move is to take the open of the first chart bar inside the window and compare it to the latest close. That is wrong, because **chart bars do not have to line up with the window**:

- On a **7-minute** chart no bar opens exactly at 09:30, so "the first bar inside the window" starts a minute or two late.
- On a **1-hour** chart a single bar can swallow the whole window - the bar covering 10:00-11:00 holds only the last half of a 09:30-10:30 window, and its open is the price at 10:00, not at 09:30.

The result is that the same window on the same day reports a different move on every timeframe. Measured on UKOIL for a 09:30-10:30 window that actually moved **+0.95**:

| Chart timeframe | From chart bars | From 1-minute data |
| --------------- | --------------- | ------------------ |
| 1m              | +0.95           | +0.95              |
| 5m              | +0.95           | +0.95              |
| 7m              | **+0.94**       | +0.95              |
| 60m             | **+0.19**       | +0.95              |

So the indicator pulls the minutes with `request.security_lower_tf(syminfo.tickerid, '1', ...)` and picks two of them: the **open of the minute equal to the start time** as the reference, and the **close of the latest minute still inside the window** as the current value. Both are carried in `var` variables, because one chart bar only contains the minutes that fall inside it - the opening minute and the current one usually sit in different bars.

Two consequences:

- **Below one minute the indicator cannot see.** A window starting at a time that has no 1-minute bar (a trading break, an illiquid symbol) leaves the reference undefined, and the box stays in the neutral color.
- It costs **one extra data request**, which is what `request.security_lower_tf` does.

### Why the box is placed by timestamp, not by bar index

A box drawn from `bar_index` to `bar_index` has **zero width**. That is not a problem while the window spans several bars, but a window does not have to:

| Chart timeframe | Bars inside a 09:30-10:30 window | Box |
| --------------- | -------------------------------- | --- |
| 5m              | 12                               | 11 bars wide |
| 30m             | 2                                | 1 bar wide |
| 60m             | **1**                            | **zero width - invisible** |
| 180m            | **0**                            | **never created** |

On a 1-hour chart the whole window sits inside a single bar, so the box was created, reported by the API, and never appeared on screen. `bgcolor()` kept painting the same bars correctly, which is what made the case confusing: the window was detected, only its rectangle had nothing to span.

The fix is to place the box with `xloc.bar_time` and the window's own timestamps - midnight of the bar's day in the selected zone, plus the start and end minutes. The box then carries the window's real duration (an hour stays an hour) regardless of how many bars that is.

### Boxes instead of `bgcolor()`

`bgcolor()` paints one bar at a time and cannot be revisited later. This indicator draws a **box per window** instead: created on the first bar inside the window, stretched to the right on every subsequent bar, and abandoned when the window closes. That keeps one object per day - readable in the object tree and cheap against the 500-box limit.

### Why the vertical bounds are not a huge constant

A box has to be told its top and bottom, and "the whole pane" is not a value Pine can express. The obvious hack - `1e17` - **does not work**: TradingView silently skips boxes whose bounds lie extremely far from the price scale. Measured on an instrument trading near 85, bounds of `±1.67e8` still render and `±1.67e9` do not, with no error and no warning; the box exists in the object tree and is simply never painted.

So the bounds follow the data instead. The indicator tracks the highest high and lowest low of the loaded history and pads that range by **100x** in both directions - far beyond any realistic zoom, far inside the renderer's limits.

Boxes created early in the history were built when less data was loaded, so their bounds are narrower than the final ones. On the last bar the indicator sweeps `box.all` and brings every box to the current bounds; the sweep runs only when the bounds actually change.

### Intraday only

On D and above, one bar is one or more whole days, so a window of minutes cannot be resolved. The indicator then draws no boxes and shows a one-cell table in the top right corner saying so.
