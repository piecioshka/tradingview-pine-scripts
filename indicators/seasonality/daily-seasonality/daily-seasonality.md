# Daily Seasonality

A seasonality indicator for TradingView (Pine Script v6). It paints the **chart background with a different color for every day of the week**, which turns the recurring weekly rhythm of a market into something visible at a glance (quiet Fridays versus a moving Monday, for example).

File: [`daily-seasonality.pine`](./daily-seasonality.pine)

Wersja polska: [`daily-seasonality.pl.md`](./daily-seasonality.pl.md)

---

## 🧠 What it shows

The script reads the weekday of the trading day each candle belongs to (`dayofweek(time_tradingday, 'UTC')`) and paints the background with the color assigned to that weekday. Nothing is computed or forecast - it is a pure **time marker** that lets your eyes do the pattern matching.

The 7 default colors deliberately skip red and green, so the background never reads as a bullish or bearish signal. Every color can be changed in the settings:

```
 Mon    Tue    Wed    Thu    Fri    Sat    Sun
 blue  purple orange  cyan  yellow  gray  brown
 ███    ███    ███    ███    ███    ███    ███
 └──────── trading week ───────┘└─ weekend ─┘
```

On an intraday chart every day becomes a vertical band of one color, so a week is a repeating stripe pattern:

```
 price
   │ ███│░░░│▒▒▒│▓▓▓│───│   ███│░░░│▒▒▒│▓▓▓│───│
   │ Mon Tue Wed Thu Fri │   Mon Tue Wed Thu Fri
   │  ↑                  │    ↑
   │  same shade every week - a repeated Monday move stands out
   └──────────────────────────────────────────── time
```

**Works best on intraday and daily charts.** On a daily chart each candle gets exactly one color; on intraday charts the color changes at each day boundary. Above 1D the coloring loses meaning, because a weekly or monthly candle only reports its opening day.

**Trading day, not calendar day:** a bar is labeled with the trading day it belongs to. On forex, futures and CFDs the daily bar opens the evening before (Monday's bar opens on Sunday evening in New York), so it still counts as Monday.

---

## 🛠️ Key parameters

- **Transparency (0-100)** _(default 80)_ - background opacity, step 5. Lower values make the color stronger; 100 makes it invisible.
- **Show legend** _(default on)_ - a small table listing every enabled day with its color swatch, drawn on the last bar.
- **Legend position** _(default Top right)_ - _Top left_, _Top right_, _Bottom left_, _Bottom right_.

### Days of the week

Each of the 7 days has its own on/off switch and a color picker next to it, all enabled by default:

- **Monday**, **Tuesday**, **Wednesday**, **Thursday**, **Friday**, **Saturday**, **Sunday** _(all default on)_.
- **Color** _(defaults: blue, purple, orange, cyan, yellow, gray, brown)_ - the background color of that day. **Transparency** is applied on top of it.

A disabled day gets **no background at all** (`na`) and disappears from the legend. That is handy on markets with no weekend - switch Saturday and Sunday off and the chart stays clean - or when you want to isolate a single weekday and let everything else fade out.

---

## 📈 How to read it

- **Isolate one weekday.** Turn all the others off and scan how price behaves inside that single color, week after week.
- **Compare the bands.** Look for days that consistently open the range, days that drift, and days that only extend what happened earlier in the week.
- **Line it up with the calendar.** Weekly futures inventory reports, macro releases and settlement days always land on the same weekday, so a colored band makes it obvious which candles were event-driven.
- **Context, not a signal.** There is no entry logic here - the background only tells you _which day_ you are looking at.

---

## ⛔ Limitations

- **No statistics.** The indicator does not average returns per weekday or count anything. It colors time; verifying an edge is up to you.
- **Timeframe sensitivity.** Above 1D one candle covers several days and only the opening day's color is used, so the effect disappears.
- **Trading day, not your local day.** The exchange's trading day decides which day a bar belongs to; on intraday charts the evening bars before midnight (e.g. Sunday 23:00) already carry the next day's color.
- The legend is a table drawn on the **last bar only** - it reflects the current input state, not history.

---

## 👨‍👩‍👧 The Seasonality family

- [Monthly Seasonality](../monthly-seasonality/monthly-seasonality.md) - the same mechanic across the year (12 months, with futures contract codes).
- [Hourly Seasonality](../hourly-seasonality/hourly-seasonality.md) - the same mechanic across the day (night → dawn → day → dusk gradient).

---

© Piotr Kowalski "piecioshka". License: Mozilla Public License 2.0.
