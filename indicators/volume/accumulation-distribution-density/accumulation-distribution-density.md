# Accumulation / Distribution Density (VD)

A volume indicator for TradingView (Pine Script v6), modeled after **Mieczyslaw Siudek's "Accumulation / Distribution Density" (VD)** from xStation (XTB). It hunts for candles where a **disproportionately large volume produced a disproportionately small price move** at a fresh local extreme - a classic footprint of a big player building (accumulation) or unloading (distribution) a position.

File: [`accumulation-distribution-density.pine`](./accumulation-distribution-density.pine)

Wersja polska: [`accumulation-distribution-density.pl.md`](./accumulation-distribution-density.pl.md)

---

## 🧠 The idea: density

**Density = volume / candle range (high - low)** - "how much turnover per unit of movement".

- 🚚 **A lot of volume + a small candle** = high density. Someone big is absorbing everything the market throws at them, so price cannot move.
- 🪶 A lot of volume + a big candle = normal. The volume simply traveled with the price.

```
   normal candle              density candle
   volume:  ██ 2K             volume:  ████████ 8K
   range:   │ (big)           range:   ▮ (small)
            │
            │                          ▮  ← 8K went in, price barely moved:
            │                          ▲     someone ABSORBED it (marker)
```

When such a candle also sets a **new local low**, buyers were absorbing the sell-off → **accumulation** (marker **below** the candle). At a **new local high**, sellers were absorbing the buying → **distribution** (marker **above** the candle).

```
 price
   │      ▼  ← distribution: new high, huge volume, small candle
   │   ┌──┸──┐
   │  ─┘     └─┐
   │           └──┐        ┌───
   │              └─┐   ┌──┘
   │                └─┰─┘
   │                  ▲  ← accumulation: new low, huge volume, small candle
   └────────────────────────── time
```

---

## ⚙️ Signal conditions

A marker appears on a candle only when **all** of these hold:

1. 📉 **New extreme** - the candle's `low` is at or below the lowest low of the previous _Max/Min of_ candles (accumulation), or its `high` is at or above the highest high of those candles (distribution).
2. 🚚 **High density** - `volume / range >= Density Factor x average density`.
3. 🤏 **Small candle** (optional, _Spread condition_) - `range <= Spread Factor x average range`.
4. 🎯 **Close position** (optional, _Bar close %_) - for accumulation the close must sit at least X% above the low; for distribution at least X% below the high. `0` disables the filter.
5. 🔊 `volume > 0` - instruments without volume data never signal.

Both averages (range and density) use a window **ending at the previous candle** - the signal candle does not inflate its own threshold.

By default the conditions are checked only once the candle **closes** (_Signal on closed candle only_) - a marker never appears and then disappears on the live candle.

---

## 🛠️ Parameters

### Parameters (as in xStation)

Input names follow xStation. The three window lengths default to 10 / 3 / 30 instead of the xStation 5 / 5 / 5 - see "Which window lengths work best" below.

- **Max/Min of (bars)** _(default 10)_ - how many previous candles the signal candle must out-low / out-high.
- **Average Spread of (bars)** _(default 3)_ - window for the average range.
- **Average Density of (bars)** _(default 30)_ - window for the average density.
- **Spread condition** _(default on)_ - toggle for the "candle must not be too big" filter.
- **Spread Factor** _(default 1.4)_ - how much larger than the average range the signal candle may be.
- **Density Factor** _(default 2)_ - how many times the average density the candle must reach.
- **Bar close (%)** _(default 0)_ - the close-position filter described above.
- **Signal on closed candle only** _(default on)_ - evaluate signals only when a candle closes (no repainting). Turn off to watch signals form in real time on the unclosed candle - such a signal may vanish before the close.

### Appearance (Style tab)

Markers are plotshapes, so each signal gets its own row in the **Style** tab of the indicator settings - with a visibility checkbox, a marker-shape picker, a position dropdown (_Above bar_ / _Below bar_), and a color:

- **Accumulation** _(default: triangle below the bar)_,
- **Distribution** _(default: triangle above the bar)_.

---

## 🔔 Alerts

- **Accumulation density** - potential bullish signal (heavy volume, little movement, new low).
- **Distribution density** - potential bearish signal (heavy volume, little movement, new high).

With _Signal on closed candle only_ on (default) alerts fire at the candle close. If you turn that option off, set the alert trigger to **Once Per Bar Close** - otherwise an alert can fire on a live-candle signal that later vanishes.

---

## 📤 Signal output

The script exposes a hidden **Signal** series: `+1` (accumulation), `-1` (distribution), `0` (none). It is visible in the Data Window and can be used as an **external source** in other indicators and strategies (any `input.source` field) - e.g. to build your own strategy on top of these signals.

---

## ✅ Correctness - verified

The implementation was verified empirically (2026-08-18): signals recomputed **independently** (Node.js, same formulas) from OHLCV bars pulled off a live TradingView chart (COMEX:GC1!, 60m, 300 bars) and compared with the markers the Pine script actually drew:

- the defaults of that time (Max/Min 5, Average Spread 5, Average Density 5) → **1 signal, exact match** (and 299 bars correctly without a marker),
- relaxed parameters (Max/Min 3, Spread Factor 2.5, Density Factor 1.2) → **63 signals, exact match**, zero missing, zero extra.

The script does exactly what this note describes.

---

## 🔬 Which window lengths work best

Study from 2026-11-26, recomputed independently (Node.js, same formulas) on bars from TradingView, up to 20,000 bars per timeframe. All other parameters at defaults (Spread Factor 1.4, Density Factor 2, Bar close 0).

1. A grid of 768 combinations of the three lengths (_Max/Min of_ 2-50, _Average Spread of_ 3-50, _Average Density of_ 3-50) on CME_MINI:NQ1! and TVC:UKOIL pointed to the set **Max/Min 10, Average Spread 3, Average Density 30**. It is the default of the script since 2026-11-26 (before that 5 / 5 / 5 as in xStation).
2. That single set was then checked unchanged on 13 instruments and 5 timeframes.

How it was measured:

- **Hit rate** - share of signals that landed on an actual swing low or high (the extreme of 10 bars on each side, with a one-bar tolerance).
- **Baseline** - the same hit rate for every bar that sets a new 10-bar extreme, with no density or spread condition. It shows how much density itself adds.
- **1 ATR race** - how often price moved 1 ATR(14) in the signal direction before moving 1 ATR against it (30-bar horizon). 50% is a coin flip.
- The numbers come from the last 40% of the data of each timeframe; the first 60% was used to pick the parameters.

Hit rate of the 10 / 3 / 30 set in percent, baseline in parentheses:

| Symbol  | 1 min       | 5 min       | 15 min      | 30 min         | 1 h            |
| ------- | ----------- | ----------- | ----------- | -------------- | -------------- |
| NQ1!    | 29.9 (27.4) | 30.5 (27.3) | 35.5 (26.2) | 29.7 (26.2)    | 32.6 (27.5)    |
| ES1!    | 35.1 (29.6) | 30.2 (28.9) | 28.2 (27.9) | 31.1 (27.2)    | 37.9 (28.8)    |
| NK2251! | 32.4 (30.8) | 28.1 (30.0) | 29.0 (29.4) | 25.2 (30.0)    | 26.5 (29.5)    |
| UKOIL   | 30.1 (31.7) | 33.5 (30.0) | 26.6 (28.0) | 31.3 (30.8)    | 38.1 (30.2)    |
| NG1!    | 27.8 (33.9) | 34.5 (33.8) | 26.3 (30.0) | 32.8 (29.1)    | 37.2 (29.9)    |
| GC1!    | 29.2 (29.4) | 35.5 (29.9) | 31.2 (28.7) | 37.1 (30.2)    | 29.5 (28.1)    |
| SI1!    | 27.5 (29.7) | 40.1 (33.0) | 31.7 (30.2) | 41.8 (31.1)    | 31.3 (28.8)    |
| USDPLN  | 30.7 (27.6) | 23.1 (28.4) | 26.3 (27.8) | 22.5 (28.1)    | 36.6 (29.6)    |
| EURUSD  | 23.5 (31.0) | 29.0 (29.2) | 34.6 (28.5) | 39.5 (28.5) \* | 57.6 (30.5) \* |
| NVDA    | 28.2 (28.3) | 36.6 (30.1) | 38.2 (32.2) | 45.3 (35.3)    | 22.7 (28.2)    |
| SNDK    | 30.5 (27.2) | 25.8 (30.0) | 36.9 (32.0) | 12.5 (37.0) \* | 0.0 (27.6) \*  |
| INTC    | 24.0 (26.9) | 27.7 (29.7) | 50.0 (31.4) | 41.8 (36.1)    | 31.4 (28.5)    |
| BTCUSDT | 35.0 (35.5) | 30.8 (34.2) | 28.8 (34.0) | 26.8 (34.2)    | 30.6 (34.6)    |

1 ATR race, percent of wins:

| Symbol  | 1 min | 5 min | 15 min | 30 min  | 1 h     |
| ------- | ----- | ----- | ------ | ------- | ------- |
| NQ1!    | 52.9  | 50.0  | 52.8   | 47.0    | 45.2    |
| ES1!    | 61.5  | 40.1  | 47.9   | 48.7    | 47.2    |
| NK2251! | 53.8  | 50.7  | 46.6   | 43.3    | 47.7    |
| UKOIL   | 49.0  | 55.2  | 48.1   | 46.6    | 59.7    |
| NG1!    | 48.7  | 54.0  | 50.3   | 47.7    | 48.7    |
| GC1!    | 52.6  | 58.4  | 46.7   | 52.6    | 43.8    |
| SI1!    | 54.0  | 53.0  | 50.2   | 54.4    | 49.1    |
| USDPLN  | 58.4  | 41.0  | 47.3   | 50.0    | 49.3    |
| EURUSD  | 48.1  | 53.2  | 55.8   | 52.6 \* | 57.6 \* |
| NVDA    | 48.7  | 51.5  | 56.2   | 51.6    | 42.7    |
| SNDK    | 57.7  | 44.6  | 36.9   | 16.7 \* | 16.7 \* |
| INTC    | 47.5  | 47.6  | 58.7   | 56.6    | 50.4    |
| BTCUSDT | 52.2  | 51.7  | 43.2   | 50.0    | 52.0    |

\* fewer than 50 signals, not reliable.

Takeaways:

- **Max/Min of (bars)**: in the 768-combination grid, scored with a measure that combines hit rate with the number of extremes caught, 8-13 comes out best on almost every instrument and timeframe; 10 is the safe pick. A value of 5 produces more signals in the middle of a move, values above 20 give a higher hit rate at the cost of fewer signals (see below).
- **Average Spread of (bars)** and **Average Density of (bars)**: a short spread window (3-5) and a long density window (20-50) won most often, but these two are less stable across markets than Max/Min.
- The 10 / 3 / 30 set has a higher hit rate than the former 5 / 5 / 5 in 61 of 65 cases.
- The edge over the baseline is small and not universal: hit rate above the baseline in 38 of 65 cases, 1 ATR race above 50% in 31 of 65, both at once in 23 of 65. Density itself adds little to the information "this is a new 10-bar extreme".
- Best: silver (SI1!) and gold (GC1!) on 5 min and 30 min, NVDA on 5-30 min, INTC on 15-30 min, NQ1! on 15 min, UKOIL on 5 min and 1 h, EURUSD from 15 min up (on few signals).
- Weakest: BTCUSDT (hit rate below the baseline on every timeframe), NK2251!, USDPLN, and SNDK.
- No timeframe is consistently good. A hit-rate edge over the baseline shows up more often on 30 min and 1 h (9 of 13 instruments), while the 1 ATR race is above 50% more often on 1 min and 5 min (8 of 13).
- Outside the table, cocoa (ICEUS:CC1!) and lean hogs (CME:HE1!) were checked too: hit rate at or below the baseline.

Caveats:

- OANDA:USDPLN and OANDA:EURUSD carry tick volume, not exchange volume.
- The 1 min timeframe is 2-10 weeks of data, and SNDK has history only since 2025-02.
- One period and one parameter set; other markets and other times may behave differently.

Treat the markers as a pointer to a spot worth attention, not as a standalone entry signal.

### Parameters tuned per timeframe

Second run of 2026-11-26: the full grid of every value 1-35 for each of the three lengths (42,875 combinations) on 15 instruments and 5 timeframes. The best set is the centre of the region with the highest hit rate: hit rate pooled with the neighbours (±2 on each parameter), at least 100 signals, whole sample.

Best set (_Max/Min of_ / _Average Spread of_ / _Average Density of_):

| Symbol  | 1 min        | 5 min        | 15 min       | 30 min       | 1 h          |
| ------- | ------------ | ------------ | ------------ | ------------ | ------------ |
| NQ1!    | 35 / 1 / 16  | 16 / 1 / 9   | 10 / 35 / 7  | 35 / 2 / 5   | 19 / 1 / 21  |
| ES1!    | 34 / 35 / 28 | 23 / 2 / 5   | 13 / 21 / 1  | 34 / 10 / 4  | 24 / 6 / 23  |
| NK2251! | 35 / 5 / 8   | 34 / 20 / 12 | 28 / 1 / 6   | 23 / 35 / 1  | 12 / 33 / 6  |
| UKOIL   | 34 / 6 / 24  | 35 / 28 / 14 | 35 / 1 / 1   | 35 / 2 / 35  | 35 / 4 / 21  |
| NG1!    | 35 / 1 / 3   | 20 / 14 / 3  | 26 / 35 / 1  | 35 / 13 / 34 | 24 / 11 / 19 |
| GC1!    | 16 / 17 / 1  | 35 / 18 / 27 | 26 / 13 / 35 | 32 / 3 / 35  | 35 / 1 / 18  |
| SI1!    | 35 / 35 / 32 | 35 / 1 / 14  | 35 / 8 / 30  | 35 / 1 / 4   | 30 / 1 / 16  |
| CC1!    | 28 / 1 / 31  | 11 / 1 / 11  | 31 / 13 / 1  | 33 / 8 / 6   | 22 / 1 / 12  |
| HE1!    | 28 / 16 / 1  | 35 / 4 / 27  | 35 / 19 / 9  | 30 / 5 / 4   | 21 / 9 / 1   |
| USDPLN  | 31 / 1 / 15  | 20 / 4 / 5   | 17 / 5 / 28  | 30 / 15 / 29 | 35 / 5 / 27  |
| EURUSD  | 35 / 7 / 13  | 31 / 35 / 2  | 25 / 1 / 23  | 35 / 25 / 1  | 11 / 2 / 16  |
| NVDA    | 35 / 34 / 30 | 22 / 1 / 13  | 10 / 28 / 23 | 11 / 24 / 10 | 27 / 28 / 5  |
| SNDK    | 13 / 27 / 22 | 35 / 14 / 9  | 11 / 30 / 25 | 10 / 33 / 2  | 4 / 1 / 1 \* |
| INTC    | 20 / 15 / 1  | 30 / 1 / 6   | 11 / 27 / 26 | 11 / 22 / 14 | 11 / 4 / 15  |
| BTCUSDT | 35 / 1 / 31  | 35 / 1 / 22  | 20 / 35 / 31 | 32 / 1 / 1   | 22 / 30 / 1  |

Hit rate in percent on the whole sample: tuned set / default 10 / 3 / 30:

| Symbol  | 1 min       | 5 min       | 15 min      | 30 min      | 1 h            |
| ------- | ----------- | ----------- | ----------- | ----------- | -------------- |
| NQ1!    | 28.4 / 24.5 | 32.0 / 27.6 | 36.4 / 31.4 | 32.4 / 29.5 | 36.3 / 35.4    |
| ES1!    | 36.0 / 31.9 | 32.8 / 29.9 | 30.7 / 27.9 | 37.9 / 29.9 | 38.8 / 35.8    |
| NK2251! | 33.3 / 31.3 | 34.3 / 29.4 | 32.6 / 27.6 | 31.0 / 28.4 | 35.1 / 28.9    |
| UKOIL   | 32.6 / 30.7 | 34.5 / 27.3 | 34.0 / 26.6 | 34.2 / 29.6 | 38.8 / 37.4    |
| NG1!    | 33.1 / 31.2 | 35.0 / 32.5 | 33.6 / 28.1 | 34.7 / 33.1 | 41.1 / 37.5    |
| GC1!    | 30.1 / 27.8 | 32.8 / 30.4 | 34.9 / 30.9 | 35.2 / 32.8 | 41.7 / 36.5    |
| SI1!    | 32.0 / 31.0 | 39.7 / 35.5 | 39.0 / 35.9 | 37.3 / 34.8 | 43.0 / 38.5    |
| CC1!    | 40.6 / 34.8 | 32.7 / 32.8 | 35.1 / 28.9 | 34.6 / 27.9 | 33.1 / 26.6    |
| HE1!    | 40.4 / 32.1 | 36.3 / 32.8 | 28.7 / 25.5 | 26.5 / 21.3 | 33.0 / 28.9    |
| USDPLN  | 32.7 / 28.7 | 30.1 / 23.0 | 29.8 / 26.7 | 34.0 / 26.3 | 40.6 / 30.5    |
| EURUSD  | 33.1 / 21.3 | 36.6 / 26.3 | 33.0 / 27.7 | 35.9 / 28.1 | 42.0 / 49.2    |
| NVDA    | 29.7 / 25.4 | 38.4 / 32.8 | 41.0 / 38.5 | 39.9 / 36.8 | 32.2 / 29.0    |
| SNDK    | 30.4 / 27.9 | 32.5 / 26.2 | 41.4 / 36.3 | 36.1 / 31.6 | 13.9 / 14.3 \* |
| INTC    | 28.9 / 26.2 | 33.8 / 30.0 | 45.3 / 43.6 | 45.0 / 39.0 | 35.2 / 33.8    |
| BTCUSDT | 37.5 / 33.7 | 37.7 / 28.7 | 38.5 / 32.7 | 29.7 / 25.0 | 33.9 / 26.9    |

\* the default set produced fewer than 50 signals, the comparison is unreliable.

On the same data it was picked on, the tuned set averages a 34.9% hit rate against 30.6% for 10 / 3 / 30 (the former 5 / 5 / 5: 23.9%), so the defaults are worse by 4.3 percentage points on average. The tuned set also gives fewer signals (319 on average instead of 507), because in 38 of 75 cases its _Max/Min of_ is 30 or more.

That advantage does not carry forward. When the set was picked with the same method on the first 60% of the data only and checked on the last 40%, the hit rate difference against 10 / 3 / 30 (in percentage points) was:

| Symbol  | 1 min | 5 min | 15 min | 30 min | 1 h   |
| ------- | ----- | ----- | ------ | ------ | ----- |
| NQ1!    | -7.4  | +0.1  | +6.6   | -8.8   | -3.2  |
| ES1!    | -3.8  | -1.0  | -9.7   | -6.7   | -2.8  |
| NK2251! | +2.9  | +3.3  | +3.6   | -0.9   | +8.8  |
| UKOIL   | -0.2  | +4.3  | +1.4   | +2.1   | -7.7  |
| NG1!    | +0.6  | +2.6  | -3.0   | -1.2   | +0.4  |
| GC1!    | -1.1  | -1.2  | -1.8   | +0.6   | +1.2  |
| SI1!    | -2.5  | +6.0  | +3.7   | -5.6   | -1.7  |
| CC1!    | +8.5  | -2.5  | +6.5   | +3.9   | +0.1  |
| HE1!    | +5.8  | -2.3  | +1.0   | -3.6   | +2.0  |
| USDPLN  | -9.0  | +1.5  | +3.9   | +2.5   | +8.8  |
| EURUSD  | +4.5  | +3.6  | -10.1  | -1.4   | -17.2 |
| NVDA    | -3.7  | -5.6  | -1.8   | +3.0   | +1.9  |
| SNDK    | -0.4  | +1.6  | +3.7   | 0.0    | -     |
| INTC    | -1.7  | +2.6  | -2.6   | +2.5   | -5.8  |
| BTCUSDT | +6.2  | +0.7  | +2.3   | -1.4   | -0.3  |

- Mean hit rate on the last 40% of the data: tuned set 31.3%, default 10 / 3 / 30 31.5%.
- The tuned set was better in 38 cases, worse in 35, equal in 1 (SNDK on 1 h skipped, too few signals).
- 1 ATR race: 49.1% for the tuned set, 49.8% for the default.

What follows:

- The table of best sets describes the past. As a forecast it is no better than the single 10 / 3 / 30 set for everything.
- The optimal _Average Spread of_ and _Average Density of_ land somewhere else for every market and timeframe (anywhere from 1 to 35) and change between the first and the second part of the data, so they are mostly noise.
- The only repeatable direction is a longer _Max/Min of_: fewer signals and a higher hit rate. The baseline rises with it though (31.6% on average for the tuned sets, 30.6% at 10), so density itself adds no more.

---

## ⚠️ Why markers differ from xStation

Even with identical parameter values, markers **will not land 1:1** on xStation's. This is expected, not a bug:

1. 📊 **Different data.** xStation runs on XTB's own CFD feed; its volume is XTB **tick volume** (count of price updates in XTB's book). TradingView shows **real exchange volume** (futures/stocks) or another provider's feed. Density = volume / range is extremely sensitive to both - different volume **and** different OHLC (session hours, timezone, weekend CFD candles) shift every threshold in the formula.
2. 🔒 **The original algorithm is closed source.** XTB only published parameter descriptions, not formulas. Ambiguities the port had to decide (each can move single markers):
   - averages computed over the window **ending at the previous candle** (the original may include the signal candle),
   - new-extreme check uses `<=` / `>=` (the original may require a strict break),
   - a zero-range candle (doji) divides by one tick instead of being skipped,
   - "Bar close %" measured from the low (accumulation) / from the high (distribution).
3. ⏳ **Live-candle behavior.** With _Signal on closed candle only_ turned off, conditions are evaluated on live values, so a marker on an unclosed candle can disappear before the close. The default (on) evaluates only closed candles; xStation's behavior here is unknown.

**Practical takeaway:** compare the two on the **same market data type** (e.g. gold futures on both), expect agreement in _character_ (markers cluster in the same spots), not in identical candles.

---

## ⛔ Limitations

- Requires an instrument with **volume data** - many TVC CFDs (TVC:GOLD, TVC:USOIL) have zero volume and never signal; the script then shows a warning in the top-right corner of the chart. Check per symbol (e.g. TVC:UKOIL _does_ have volume) or use futures (e.g. COMEX:GC1!).
- A signal on an unclosed candle may vanish before the close - only with _Signal on closed candle only_ turned off (see above).

---

© Piotr Kowalski "piecioshka". License: Mozilla Public License 2.0.
