# Vertical Hour Lines

A price overlay for TradingView (Pine Script v6). **Vertical lines at chosen clock hours** - up to 7 independent slots, each with its own toggle, hour, color, and style, all computed in a **selectable time zone**, optionally labelled with the hour at the bottom of the chart.

File: [`vertical-hour-lines.pine`](./vertical-hour-lines.pine)

Wersja polska: [`vertical-hour-lines.pl.md`](./vertical-hour-lines.pl.md)

---

## 🧠 What it shows

One vertical line per enabled slot, per day, on the bar where that hour's threshold is first crossed:

```
  price
    ┆        ┆              ┆        ┆              ┆
    ┆   ╭╮   ┆  ╭╮          ┆   ╭╮   ┆   ╭╮         ┆
    ┆ ╭╮││ ╭╮┆  ││╭╮  ╭╮    ┆ ╭╮││   ┆╭╮ ││ ╭╮      ┆
    ┆ ││╰╯ ││┆╭╮╰╯││╭╮││    ┆ ││╰╯ ╭╮┆││ ╰╯ ││╭╮    ┆
    ┆ ╰╯   ╰╯┆╰╯  ╰╯╰╯╰╯    ┆ ╰╯   ╰╯┆╰╯    ╰╯╰╯    ┆
    ┆        ┆              ┆        ┆              ┆
  10:30    15:30          20:30    10:30          15:30
    ├──────── one trading day ────────┤
```

Every enabled slot fires **once per day**, on the first bar whose time has reached the configured hour. The hour under each line is the optional **label** (off by default, turn it on with **Show hour labels**): a small badge at the bottom of the pane in that line's own color, showing the time only, no date. Every badge sits at exactly the same height, so they read as one level legend just above the time axis, and they scroll with the chart.

---

## ⏱️ How the hour is matched

The hour string (`"10:30"`) is parsed into minutes from midnight (`630`). A malformed value - wrong shape, hour outside `0-23`, minute outside `0-59` - yields `na` and that slot simply draws nothing.

A bar **hits** the threshold when:

```
nowMinutes >= target  AND  (first bar of the day OR prevMinutes < target)
```

Two consequences worth knowing:

- **The chart timeframe does not have to land on the hour.** On a 7-minute or 3-hour chart no bar starts exactly at 10:30, so the line is drawn on the first bar that has passed it. The line marks "the hour has been reached", not "a bar opened exactly then".
- **A threshold inside a trading break still fires.** The start-of-day reset (`newDay`) means that if the first bar of the session is already past the threshold - because the market was closed at that hour - the line lands on that first bar instead of being skipped.

The day boundary itself is evaluated in the selected time zone: `dayofmonth(time, tz) != dayofmonth(time[1], tz)`.

---

## 🌍 Time zone - the part that actually matters

Hours are computed in the zone chosen in **Time zone**, and the default is **Warsaw**, not the exchange. That is deliberate: TradingView's time axis usually shows _your_ time zone, not the exchange's. If the script computed hours in the exchange zone while the axis displays yours, **the lines would land visibly shifted** relative to the labels under them.

Rule of thumb: **set this to the same zone the chart's time axis is showing.**

Options:

- **Warsaw** - `Europe/Warsaw` (default)
- **London** - `Europe/London`
- **New York** - `America/New_York`
- **Exchange** - `syminfo.timezone`, the symbol's own zone
- **UTC**
- **Custom** - uses the **Custom time zone (IANA)** field

All named zones are IANA identifiers, so **daylight saving time is handled automatically** - a line set to 15:00 Warsaw stays at 15:00 local across the March and October switches, even though the UTC offset changes.

---

## 🛠️ Key parameters

### Lines

Seven identical slots, each laid out on a single settings row (`inline`), in this order: **Enable**, hour, color, style.

- **Enable** - slots 2-4 (10:30, 15:30, 20:30) are **on by default**, slots 1 and 5-7 are **off**.
- **Hour** - `HH:MM` text. Slots 1-5 default to the structure of a European trading day, in Warsaw local time to match the default time zone; of these, **08:30** and **23:00** are disabled. The two spare slots default to **09:00** and are disabled too.
- **Color** - slots 1-5 are colored by how much the hour usually matters, so the legend reads as a ranking rather than five arbitrary hues. The spare slots default to a light purple (`#BA8FFF`). All at 70% transparency, which keeps the lines quiet without dulling the badges - those are drawn opaque.

| Hour      | Color               | Default | What it marks                                  |
| --------- | ------------------- | ------- | ---------------------------------------------- |
| **08:30** | gray `#787B86`      | off     | European pre-open, little volume yet           |
| **10:30** | blue `#2196F3`      | on      | European session under way, UK data            |
| **15:30** | red `#F23645`       | on      | the US cash open - the loudest hour of the day |
| **20:30** | orange `#FF9800`    | on      | final hour of the US session                   |
| **23:00** | dark gray `#363A45` | off     | the day winding down                           |

- **Style** _(default Dashed)_ - Solid / Dashed / Dotted.

### General

- **Line width** _(default 1)_ - range `1`-`4`, shared by all lines.
- **Time zone** _(default Warsaw)_ - described above.
- **Custom time zone (IANA)** _(default `Europe/Warsaw`)_ - used only when `Custom` is selected, e.g. `Europe/Berlin`, `America/Chicago`, `Asia/Tokyo`.
- **Extend** _(default Whole chart)_ - how far the line stretches vertically:
  - **Whole chart** - `extend.both`, the full height of the pane,
  - **Only up** - `extend.right`, upward from the bar,
  - **Only down** - `extend.left`, downward from the bar.

Each line is anchored between the bar's `low` and `high` and then extended from there.

### Labels

- **Show hour labels** _(default off)_ - prints the slot's hour at the bottom of the pane, under the line. While it is off, only the bare lines are drawn and the settings below have no effect.
- **Label text color** _(default Auto)_ - **Auto** picks black or white per badge, whichever contrasts better with that line's color; **White** and **Black** force one for every badge.
- **Label background transparency** _(default 30)_ - one value for every badge, `0`-`100`: 0 is solid, 100 fully invisible. The default lets the candles and gridlines show through faintly, so the legend sits on the chart rather than on top of it.
- **Label size** _(default Small)_ - Tiny / Small / Normal / Large.

**The badge takes the color of its own line** - so a slot colored orange gets an orange badge, and the legend doubles as the key to which line is which. There is no separate background color.

The badge's transparency, however, is **its own single setting**, shared by all badges and independent of the transparency on the lines. That separation is deliberate: the lines default to 70% transparency to stay out of the way, and a badge inheriting that would be unreadable. Setting the slider replaces the line's transparency rather than adding to it, so the default `30` gives a lightly translucent badge even on a line that is 70% transparent.

On **Auto**, the text color is computed from the line's **opaque** color - the transparency slider does not enter into it, so moving the slider never flips black text to white behind your back. The downside is the obvious one: at very high transparency the badge is mostly whatever is behind it, and the automatic choice can stop being the readable one. Force **White** or **Black** there. The computation uses relative luminance as defined by WCAG: the sRGB components are linearized and weighted 0.2126 / 0.7152 / 0.0722, and black text is used above a luminance of 0.1791 - the point where the two contrast ratios meet. Every color in TradingView's palette clears WCAG AA (4.5:1) this way, the tightest being gray at 4.98:1. The cheaper trick of thresholding a weighted average of the raw components gets this wrong on mid-tone hues: on TradingView's own teal and red it picks white where black contrasts roughly twice as well.

The label repeats whatever you typed into the slot, so `"10:30"` shows as `10:30` - the time only, never a date.

**Where the labels sit.** Pine cannot write on the chart's time axis - that strip belongs to TradingView itself, which is why the manual _Vertical Line_ drawing tool has a "Time label" checkbox and a script has no equivalent. The labels therefore sit inside the pane, just above the axis, at a height taken from the low of the last **300 bars** minus 6% of that window's range.

Three things had to be measured to get this right, all on Brent. Anchoring to the low of the _whole_ loaded history puts the legend at 69 against a price of 103 - a third of the way below the visible area, where nothing renders. Freezing the height early in the history has the same effect once the price moves away from it (92.26 against a scale showing 101-106). Creating all the labels in one pass on the last bar also fails: at 308 labels the script exceeds its execution budget and dies with a runtime error before drawing anything, lines included. So each label is created as the script runs and then **moved to the final height in a single sweep on the last bar** - moving labels is cheap, creating them in bulk is not.

---

## 📈 How to read it

- **Session opens and closes** are the obvious use: futures and index open, cash open, the European or US close.
- **Scheduled events** - macro releases, daily settlement, rollover - become visible without redrawing anything by hand.
- **Repeating intraday behavior** is easier to spot when the same hours are marked on every day: liquidity gaps, the lunch lull, the last-hour push.
- Give different hours **different colors** when several slots are enabled, otherwise a busy chart turns into a picket fence.

---

## ⛔ Limitations

- **Intraday only in practice.** The logic works on hour and minute of the bar time; on D and above there is one bar per day and the concept has no meaning.
- Drawing objects are capped at **500** lines (`max_lines_count=500`) and **500** labels (`max_labels_count=500`) - with the three slots enabled by default that is roughly 165 days of history before older lines and labels drop off.
- A slot with a malformed hour is **silently ignored** - nothing is drawn and no error appears.
- If the chart's time-axis zone differs from the selected zone, every line is shifted by the offset between them. This is the single most common source of "the lines are in the wrong place".
- Labels are **not** on the time axis and cannot be - see the Labels section. They sit inside the pane, above it.
- The label height follows the low of the last 300 bars, so it **drifts with the price** instead of being pinned to the pane's bottom edge. On a strongly zoomed-out view, where the visible range is far wider than those 300 bars, the legend can fall outside the frame.
- At high **Label background transparency** the Auto text color can be the wrong choice, because it is computed from the opaque hue and ignores the slider - see the Labels section.
- With many slots enabled on a tight timeframe, labels of nearby hours **overlap**. Shrink them to Tiny, or turn labels off and tell the hours apart by color.
- The indicator produces **no alerts**.

---

## 🔗 Related

- [Session Open Line](../session-open-line/session-open-line.md) - marks the session's reference _price_ and its percent change, where this indicator marks reference _times_ inside the session.

---

© Piotr Kowalski "piecioshka". License: Mozilla Public License 2.0.
