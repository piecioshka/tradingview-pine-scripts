# tradingview-pine-scripts

📊 Indicators in Pine Script® for TradingView.

> 📝 Technical notes and Pine Script cheatsheet: [NOTES.md](NOTES.md)
>
> 📖 Indicators with in-depth documentation (formulas, diagrams, parameters, how to read them) are marked below with a "Full documentation" link - the note lives next to its `.pine` file.

## Table of contents

- [Indicators](#indicators)
  - [Overlays](#overlays)
    - [1x MA](#1x-ma)
    - [2x MA](#2x-ma)
    - [3x MA](#3x-ma)
    - [Bollinger Bands](#bollinger-bands)
    - [Envelopes](#envelopes)
    - [GMMA](#gmma)
    - [Golden / Death Cross](#golden--death-cross)
    - [Implied Volatility Rank (IVR)](#implied-volatility-rank-ivr)
    - [Last Time at Price](#last-time-at-price)
    - [Session Open Line](#session-open-line) - 🚀 [published on TradingView](https://pl.tradingview.com/script/YECX6MR7/)
    - [Time Window Highlight](#time-window-highlight)
    - [Vertical Hour Lines](#vertical-hour-lines)
  - [Seasonality](#seasonality)
    - [Daily Seasonality](#daily-seasonality)
    - [Hourly Seasonality](#hourly-seasonality)
    - [Monthly Seasonality](#monthly-seasonality)
  - [Oscillators](#oscillators)
    - [MA Spread Histogram](#ma-spread-histogram)
    - [MACD](#macd)
    - [ROC](#roc)
    - [RSI](#rsi)
    - [Stochastic Oscillator](#stochastic-oscillator)
  - [Volume](#volume)
    - [Accumulation / Distribution Density (VD)](#accumulation--distribution-density-vd) - 🚀 [published on TradingView](https://pl.tradingview.com/script/olfpEvv8/)
- [Premium](#premium)
  - [Volume](#volume-1)
    - [Delta Footprint Bubble](#delta-footprint-bubble) - uses `request.footprint()`
    - [Naked POC](#naked-poc) - uses `request.footprint()`
    - [Volume Delta Histogram](#volume-delta-histogram) - uses `request.footprint()`
    - [Volume Delta Table](#volume-delta-table) - uses `request.footprint()`
- [Tools](#tools)

## Indicators

### Overlays

#### [1x MA](indicators/overlays/1x-ma/1x-ma.pine)

> 📖 Full documentation: [1x MA](indicators/overlays/1x-ma/1x-ma.md) · [po polsku](indicators/overlays/1x-ma/1x-ma.pl.md)

A single moving average - SMA / EMA / WMA / VWMA / RMA (default 50 EMA). Optional label with the length and type (e.g. "200 EMA") at the end of the line.

![1x MA](indicators/overlays/1x-ma/1x-ma.png)

#### [2x MA](indicators/overlays/2x-ma/2x-ma.pine)

> 📖 Full documentation: [2x MA](indicators/overlays/2x-ma/2x-ma.md) · [po polsku](indicators/overlays/2x-ma/2x-ma.pl.md)

Two moving averages, each with a configurable type (default SMA 50 and 200). Optional labels with the length and type at the line ends, plus signal markers at the crosses (golden / death cross) - marker shape (triangle, arrow, label arrow, circle, diamond) and size are configurable, plus built-in alerts.

![2x MA](indicators/overlays/2x-ma/2x-ma.png)

#### [3x MA](indicators/overlays/3x-ma/3x-ma.pine)

> 📖 Full documentation: [3x MA](indicators/overlays/3x-ma/3x-ma.md) · [po polsku](indicators/overlays/3x-ma/3x-ma.pl.md)

Three moving averages (default SMA 4, 9, and 18). Optional labels with the length and type at the line ends.

![3x MA](indicators/overlays/3x-ma/3x-ma.png)

#### [Bollinger Bands](indicators/overlays/bollinger-bands/bollinger-bands.pine)

> 📖 Full documentation: [Bollinger Bands](indicators/overlays/bollinger-bands/bollinger-bands.md) · [po polsku](indicators/overlays/bollinger-bands/bollinger-bands.pl.md)

Bollinger Bands - SMA (default 20) ± a configurable number of standard deviations (default 2). Optional mean-reversion signal markers (configurable shape and size) when close crosses the lower / upper band, plus built-in alerts.

![Bollinger Bands](indicators/overlays/bollinger-bands/bollinger-bands.png)

#### [Envelopes](indicators/overlays/envelopes/envelopes.pine)

> 📖 Full documentation: [Envelopes](indicators/overlays/envelopes/envelopes.md) · [po polsku](indicators/overlays/envelopes/envelopes.pl.md)

Envelopes around a moving average - upper and lower percentage deviation (default 3% around SMA 21).

![Envelopes](indicators/overlays/envelopes/envelopes.png)

#### [GMMA](indicators/overlays/gmma/gmma.pine)

> 📖 Full documentation: [GMMA](indicators/overlays/gmma/gmma.md) · [po polsku](indicators/overlays/gmma/gmma.pl.md)

Guppy Multiple Moving Average - two EMA groups: short-term (speculators) and long-term (investors).

![GMMA](indicators/overlays/gmma/gmma.png)

#### [Golden / Death Cross](indicators/overlays/golden-death-cross/golden-death-cross.pine)

> 📖 Full documentation: [Golden / Death Cross](indicators/overlays/golden-death-cross/golden-death-cross.md) · [po polsku](indicators/overlays/golden-death-cross/golden-death-cross.pl.md)

Golden Cross and Death Cross - crossings of a fast and a slow average (classically SMA 50 vs SMA 200). Each cross gets a vertical dashed line, a GOLDEN CROSS / DEATH CROSS label, and a marker with a configurable shape and size, plus built-in alerts.

![Golden / Death Cross](indicators/overlays/golden-death-cross/golden-death-cross.png)

#### [Implied Volatility Rank (IVR)](indicators/overlays/implied-volatility-rank/implied-volatility-rank.pine)

> 📖 Full documentation: [Implied Volatility Rank (IVR)](indicators/overlays/implied-volatility-rank/implied-volatility-rank.md) · [po polsku](indicators/overlays/implied-volatility-rank/implied-volatility-rank.pl.md)

Implied volatility drawn on the price chart, without a separate pane. IV comes from the volatility index that matches the symbol (VIX, VXN, RVX, VXD, OVX, GVZ, VXSLV, VXEEM, VDAX, DVOL) or from historical volatility as a fallback. Expected move bands (±1σ / ±2σ / ±3σ) per day, week, month or quarter that do not repaint, a forward projection cone for 1 day, 1 week and 1 month, a background tinted by the IV Rank regime, markers for IVR zone changes, IV spikes and crushes and closes beyond the bands, a table with IV Rank, IV Percentile, HV, the volatility risk premium, expected moves and band hit statistics, plus built-in alerts.

#### [Last Time at Price](indicators/overlays/last-time-at-price/last-time-at-price.pine)

> 📖 Full documentation: [Last Time at Price](indicators/overlays/last-time-at-price/last-time-at-price.md) · [po polsku](indicators/overlays/last-time-at-price/last-time-at-price.pl.md)

A label next to the current price line showing when the market was last at this level - the nearest bar back (up to 5000) whose low-high range covered the current price. Configurable label template (`{date}`, `{bars}` placeholders), date format, time zone (exchange or UTC), text size, colors, and an "ignore last X bars" filter; when no bar in the lookback matches, a gray "No such price" label appears instead.

![Last Time at Price](indicators/overlays/last-time-at-price/last-time-at-price.png)

#### [Session Open Line](indicators/overlays/session-open-line/session-open-line.pine)

> 📖 Full documentation: [Session Open Line](indicators/overlays/session-open-line/session-open-line.md) · [po polsku](indicators/overlays/session-open-line/session-open-line.pl.md) · [release notes](indicators/overlays/session-open-line/release/session-open-line.release.md)
>
> 🚀 Published on TradingView: [Session Open Line](https://pl.tradingview.com/script/YECX6MR7/)

A horizontal line at the session's reference level - the previous session's close (default) or the session open - drawn from the first to the last bar of the session. A label carries the price change during the session (close vs the reference) - as a percent, as a difference in the instrument currency, or both, each behind its own checkbox. With the default reference the change matches the day change quoted against the prior close and the line doubles as the gap-fill level. The "Percent position" dropdown picks where that label sits - "Behind the line" (default) at the reference level, right of the line end, as if continuing it, or "Above the line" / "Below the line" over or under the end of the line - and the choice applies the same way to completed sessions and to the ongoing one. The line and label colors depend on the sign of the change, and the whole session is shaded with that color (on by default). Alerts fire when the price crosses the line, and the reference level plus the session change (%) are exposed as hidden series usable as external sources in other scripts. Works on intraday timeframes - on D and above every bar is its own session, so the indicator only shows a hint.

![Session Open Line](indicators/overlays/session-open-line/session-open-line.png)

#### [Time Window Highlight](indicators/overlays/time-window-highlight/time-window-highlight.pine)

> 📖 Full documentation: [Time Window Highlight](indicators/overlays/time-window-highlight/time-window-highlight.md) · [po polsku](indicators/overlays/time-window-highlight/time-window-highlight.pl.md)

Shades the same clock window on every day - one rectangle across the full height of the pane, between a start and an end time given as `HH:MM` (default 17:30-18:00, start inclusive, end exclusive). A start later than the end wraps the window over midnight, which covers overnight futures and the Asian session. Selectable time zone (Warsaw by default; optionally exchanges, UTC, or a custom IANA zone) - it must match the chart's time-axis zone, otherwise the highlight lands shifted. The color tells the direction: purple when the price has risen inside the window, yellow when it has fallen, gray when it sits exactly at the opening level - measured on 1-minute data, so the result does not change with the chart's timeframe. Optional border around the rectangle.

![Time Window Highlight](indicators/overlays/time-window-highlight/time-window-highlight.png)

#### [Vertical Hour Lines](indicators/overlays/vertical-hour-lines/vertical-hour-lines.pine)

> 📖 Full documentation: [Vertical Hour Lines](indicators/overlays/vertical-hour-lines/vertical-hour-lines.md) · [po polsku](indicators/overlays/vertical-hour-lines/vertical-hour-lines.pl.md)

Vertical lines at the given hours - 7 independent slots, each with its own toggle, hour, color, and style (one settings row per slot), plus one line width shared by all. Enabled by default: 10:30 (blue), 15:30 (red), and 20:30 (orange) as dashed lines with 70% transparency. Optional hour labels at the bottom of the chart (off by default). Selectable time zone (Warsaw by default; optionally exchanges, UTC, or a custom IANA zone) - it must match the chart's time-axis zone, otherwise the lines land shifted.

![Vertical Hour Lines](indicators/overlays/vertical-hour-lines/vertical-hour-lines.png)

### Seasonality

#### [Daily Seasonality](indicators/seasonality/daily-seasonality/daily-seasonality.pine)

> 📖 Full documentation: [Daily Seasonality](indicators/seasonality/daily-seasonality/daily-seasonality.md) · [po polsku](indicators/seasonality/daily-seasonality/daily-seasonality.pl.md)

Chart background colored by day of the week - a rainbow across the week (Monday → Sunday), with the option to disable selected days.

![Daily Seasonality](indicators/seasonality/daily-seasonality/daily-seasonality.png)

#### [Hourly Seasonality](indicators/seasonality/hourly-seasonality/hourly-seasonality.pine)

> 📖 Full documentation: [Hourly Seasonality](indicators/seasonality/hourly-seasonality/hourly-seasonality.md) · [po polsku](indicators/seasonality/hourly-seasonality/hourly-seasonality.pl.md)

Chart background colored by hour - a daily gradient (night → dawn → day → dusk). Active hours selected with a text field, e.g. `"9-16,18,22"`.

![Hourly Seasonality](indicators/seasonality/hourly-seasonality/hourly-seasonality.png)

#### [Monthly Seasonality](indicators/seasonality/monthly-seasonality/monthly-seasonality.pine)

> 📖 Full documentation: [Monthly Seasonality](indicators/seasonality/monthly-seasonality/monthly-seasonality.md) · [po polsku](indicators/seasonality/monthly-seasonality/monthly-seasonality.pl.md)

Chart background colored by month - seasonal patterns become visible (e.g. Lean Hogs). Each of the 12 months can be toggled; the names include futures contract codes (F, G, H, …).

![Monthly Seasonality](indicators/seasonality/monthly-seasonality/monthly-seasonality.png)

### Oscillators

#### [MA Spread Histogram](indicators/oscillators/ma-spread-histogram/ma-spread-histogram.pine)

> 📖 Full documentation: [MA Spread Histogram](indicators/oscillators/ma-spread-histogram/ma-spread-histogram.md) · [po polsku](indicators/oscillators/ma-spread-histogram/ma-spread-histogram.pl.md)

A histogram showing the distance between two moving averages (short minus long), with markers on their crossovers and built-in alerts.

![MA Spread Histogram](indicators/oscillators/ma-spread-histogram/ma-spread-histogram.png)

#### [MACD](indicators/oscillators/macd/macd.pine)

> 📖 Full documentation: [MACD](indicators/oscillators/macd/macd.md) · [po polsku](indicators/oscillators/macd/macd.pl.md)

Moving Average Convergence Divergence - the difference of a fast and a slow average (default EMA 12/26, types configurable) with a signal line (default EMA 9). Histogram of the MACD minus signal difference, optional signal markers (configurable shape and size) on the price panel at crossings, a status table, and built-in alerts.

![MACD](indicators/oscillators/macd/macd.png)

#### [ROC](indicators/oscillators/roc/roc.pine)

> 📖 Full documentation: [ROC](indicators/oscillators/roc/roc.md) · [po polsku](indicators/oscillators/roc/roc.pl.md)

Rate of Change - the percentage price change over a given period. Optional signal markers (configurable shape and size) on the price panel at zero crosses, plus built-in alerts.

![ROC](indicators/oscillators/roc/roc.png)

#### [RSI](indicators/oscillators/rsi/rsi.pine)

> 📖 Full documentation: [RSI](indicators/oscillators/rsi/rsi.md) · [po polsku](indicators/oscillators/rsi/rsi.pl.md)

Relative Strength Index with configurable overbought/oversold levels (default 70/30) and a zone gradient. Optional smoothing MA (also with Bollinger Bands), regular bull/bear divergences, mean-reversion signal markers (configurable shape and size) on the price panel, a status table, and built-in alerts.

![RSI](indicators/oscillators/rsi/rsi.png)

#### [Stochastic Oscillator](indicators/oscillators/stochastic-oscillator/stochastic-oscillator.pine)

> 📖 Full documentation: [Stochastic Oscillator](indicators/oscillators/stochastic-oscillator/stochastic-oscillator.md) · [po polsku](indicators/oscillators/stochastic-oscillator/stochastic-oscillator.pl.md)

Stochastic Oscillator - %K and %D lines with overbought/oversold levels (default 80/20), a zone gradient, optional signal markers (configurable shape and size) on the price panel when %K crosses %D coming out of an extreme zone, a status table, and built-in alerts.

![Stochastic Oscillator](indicators/oscillators/stochastic-oscillator/stochastic-oscillator.png)

### Volume

#### [Accumulation / Distribution Density (VD)](indicators/volume/accumulation-distribution-density/accumulation-distribution-density.pine)

> 📖 Full documentation: [Accumulation / Distribution Density (VD)](indicators/volume/accumulation-distribution-density/accumulation-distribution-density.md) · [po polsku](indicators/volume/accumulation-distribution-density/accumulation-distribution-density.pl.md) · [release notes](indicators/volume/accumulation-distribution-density/release/accumulation-distribution-density.release.md)
>
> 🚀 Published on TradingView: [Accumulation / Distribution Density (VD)](https://pl.tradingview.com/script/olfpEvv8/)

Accumulation / distribution density (VD) - modeled after Mieczyslaw Siudek's indicator from xStation (XTB). Looks for candles whose volume-to-price-movement ratio (**density** = volume per unit of range) is disproportionately high and which set a local extreme - heavy turnover with little movement at a low/high suggests position accumulation/distribution and a potential turning point. **▲ marker** below a candle = accumulation density (potential bullish signal), **▼ marker** above a candle = distribution density (potential bearish signal); the marker shape (triangle, arrow, label arrow, circle, diamond), size, and colors are configurable. Parameters as in xStation: Max/Min of, Average Spread of, Average Density of, Spread Factor (with a toggle), Density Factor, and the Bar close % filter. Built-in `alertcondition` for both signals. Requires an instrument with volume data (TVC CFDs lack it - use e.g. futures contracts).

![Accumulation / Distribution Density (VD)](indicators/volume/accumulation-distribution-density/accumulation-distribution-density.png)

## Premium

Indicators built on `request.footprint()`, which TradingView sells only with the **Premium** plan and above.

> ⚠️ Requires **Premium** (or Ultimate).

### Volume

#### [Delta Footprint Bubble](indicators-premium/volume/delta-footprint-bubble/delta-footprint-bubble.pine)

> 📖 Full documentation: [Delta Footprint Bubble](indicators-premium/volume/delta-footprint-bubble/delta-footprint-bubble.md) · [po polsku](indicators-premium/volume/delta-footprint-bubble/delta-footprint-bubble.pl.md)

Volume delta from real footprint data (`request.footprint()`, available since January 2026) - the difference between aggressive buy volume (at the ask) and sell volume (at the bid) within a candle. The value shown as a **number next to each candle** (green = buy dominance, red = sell; above/below the candle or the POC bubble, or split by the delta sign - green above, red below - with a configurable gap). Each candle's POC as an **optional Bookmap-style bubble** (size ∝ volume, the same power normalization as in the histogram), with an optional **POC trail** (a line connecting the bubbles - a segmented polyline or a smooth, rounded curve). Additionally **Value Area (VAH/VAL)** and a session **CVD** (in the data window). When the candle direction contradicts the delta (rising with negative delta or falling with positive) - the delta number is shown **in bold**.

![Delta Footprint Bubble](indicators-premium/volume/delta-footprint-bubble/delta-footprint-bubble.png)

> ⚠️ Requires a TradingView **Premium** or **Ultimate** account - without it the script does not compile. `request.footprint()` works only for the chart's **current timeframe**.

#### [Naked POC](indicators-premium/volume/naked-poc/naked-poc.pine)

> 📖 Full documentation: [Naked POC](indicators-premium/volume/naked-poc/naked-poc.md) · [po polsku](indicators-premium/volume/naked-poc/naked-poc.pl.md)

The footprint POC of every session (rows of the whole day merged) or of every candle as a line that stays until price trades through it. The ongoing session gets a developing POC - a dashed line that moves with every bar and becomes a naked POC when the day closes. Alerts on new and tested levels. Needs `request.footprint()`.

![Naked POC](indicators-premium/volume/naked-poc/naked-poc.png)

> ⚠️ Requires **Premium / Ultimate**; `request.footprint()` only for the current timeframe.

#### [Volume Delta Histogram](indicators-premium/volume/volume-delta-histogram/volume-delta-histogram.pine)

> 📖 Full documentation: [Volume Delta Histogram](indicators-premium/volume/volume-delta-histogram/volume-delta-histogram.md) · [po polsku](indicators-premium/volume/volume-delta-histogram/volume-delta-histogram.pl.md)

The volume delta (from real footprint data) as a **histogram in a separate panel** (behaves like the built-in Volume indicator): a column = the candle's |delta|, green with buy dominance, red with sell. The real delta as a **number on the column** and in the data window; with the cursor, the legend shows the true value (not the normalized height). The height is **power-normalized** (adjustable strength) and capped at a given % of the panel.

![Volume Delta Histogram](indicators-premium/volume/volume-delta-histogram/volume-delta-histogram.png)

> ⚠️ Requires **Premium / Ultimate**; `request.footprint()` only for the current timeframe.

#### [Volume Delta Table](indicators-premium/volume/volume-delta-table/volume-delta-table.pine)

> 📖 Full documentation: [Volume Delta Table](indicators-premium/volume/volume-delta-table/volume-delta-table.md) · [po polsku](indicators-premium/volume/volume-delta-table/volume-delta-table.pl.md) · [release notes](indicators-premium/volume/volume-delta-table/release/volume-delta-table.release.md)

A standalone **volume delta status table** (volume / buy / sell / delta + % / CVD) in a chart corner. The buy/sell split comes from real footprint data (`request.footprint()`), so the table shows genuine aggressor-side volume, not a close-vs-open approximation. Every row is individually toggleable (by default: Volume, Buy, Sell, Delta; opt-in: session start, bar count, session and 1-hour CVD, Delta %). The header bar shows the **current timeframe** ("Last candle · 1m") and reminds you that buy/sell/delta apply **only to the last candle** (CVD accumulates over the session). Delta-flip alerts and hidden series (Delta, Buy, Sell, CVD) included.

![Volume Delta Table](indicators-premium/volume/volume-delta-table/volume-delta-table.png)

> ⚠️ Requires **Premium / Ultimate**; `request.footprint()` only for the current timeframe.

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md).

## License

[The MIT License](https://piecioshka.mit-license.org) @ 2026
