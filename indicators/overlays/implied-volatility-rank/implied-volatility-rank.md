# Implied Volatility Rank (IVR)

A price overlay for TradingView (Pine Script v6) that turns implied volatility (IV) into things you can see on the price chart: expected move bands, a forward projection of the priced-in range, an IV regime background, IV event markers and a statistics table. Nothing is drawn in a separate pane.

File: [`implied-volatility-rank.pine`](./implied-volatility-rank.pine)

Wersja polska: [`implied-volatility-rank.pl.md`](./implied-volatility-rank.pl.md)

---

## 🧠 Where the IV comes from

Pine Script has no access to option chains, so the script reads a **volatility index** that matches the chart symbol (option **Auto**):

| Chart symbol                     | IV index           |
| -------------------------------- | ------------------ |
| S&P 500 (SPX, SPY, ES, US500)    | `CBOE:VIX`         |
| Nasdaq 100 (NDX, QQQ, NQ, US100) | `CBOE:VXN`         |
| Russell 2000 (RUT, IWM, RTY)     | `CBOE:RVX`         |
| Dow Jones (DJI, DIA, YM, US30)   | `CBOE:VXD`         |
| Crude oil, WTI and Brent         | `CBOE:OVX`         |
| Gold                             | `CBOE:GVZ`         |
| Silver                           | `CBOE:VXSLV`       |
| Emerging markets (EEM)           | `CBOE:VXEEM`       |
| DAX                              | `INDEX:DV1X`       |
| Bitcoin                          | `COINBASE:DVOL`    |
| Ether                            | `COINBASE:ETHDVOL` |

- **Custom symbol** uses any IV index you pick.
- **Historical volatility** uses the realized volatility of the chart symbol as a stand-in. Auto falls back to it (or to `CBOE:VIX`, configurable) when no index matches.

OVX is computed from options on the USO fund (WTI), so for Brent it is a proxy.

## 📐 Formulas

- **IV Rank** = (IV - lowest IV) / (highest IV - lowest IV) × 100 over the lookback (default 252 daily bars).
- **IV Percentile** = share of days in the lookback with IV at or below today's.
- **Historical volatility** = standard deviation of daily log returns × √(days in year) × 100.
- **Expected move (1σ)** = price × IV / 100 × √(trading days in the period / days in year). Days in year: 252, or 365 for crypto.

## 📊 What it draws

- **Expected move bands** - for each period (Auto: Day on intraday charts, Week on D, Month on W, Quarter on M) a reference line (previous close or period open) with ±1σ, ±2σ and optionally ±3σ. The IV is the last completed daily value, frozen for the whole period, so the bands do not repaint. Price labels for the current levels sit next to the last bar.
- **Forward projection** - from the last price, the 1-day, 1-week and 1-month ranges from the current IV, as a cone or as boxes, with price and percent labels.
- **Regime background** - tint when IVR is above the high threshold (fear, rich option premium) or below the low threshold (calm, cheap options), or a full gradient.
- **Candle colors** (off by default) - gradient by IVR.
- **Markers**
  - IVR enters / leaves the high zone and the low zone.
  - IV spike and IV crush - day-over-day IV change beyond a threshold.
  - First close beyond ±1σ and ±2σ in each period.
  - Price and IV moving the same way (off by default) - a rally with rising fear or a decline without fear.
- **Table** - IV and its daily change, IV Rank, IV Percentile, IV low / average / high, IV against its average, regime, historical volatility, IV - HV (volatility risk premium) and IV/HV, expected moves for 1 day, 1 week and 1 month, the current move in σ against the period reference, how often periods closed inside ±1σ and ±2σ (against the theoretical 68% and 95%) and broke ±1σ, and how long ago IVR was last in the high and low zones.

## 🔔 Alerts

IVR enters / leaves the high zone, IVR enters / leaves the low zone, IV spike, IV crush, close beyond ±1σ, close beyond ±2σ.

## 📖 How to read it

- **High IVR**: the market prices big moves. Option premium is expensive; after spikes IV tends to fall back (IV crush), and the bands are wide.
- **Low IVR**: the market prices calm. Breakouts beyond ±1σ are more surprising and often start a volatility expansion.
- **Closes inside ±1σ well above 68%**: IV has been overstating the real moves (positive risk premium); well below 68%: IV has been too low.
- **IV - HV > 0**: options are priced above the volatility the instrument actually delivers.

The bands on a 1-minute chart span the whole day's expected range, so the candles look small: zoom out or use 15 minutes and above.

## ⚙️ Parameters

| Group                     | Parameter                                   | Default               |
| ------------------------- | ------------------------------------------- | --------------------- |
| Implied volatility source | IV source                                   | Auto                  |
|                           | Custom IV symbol                            | `CBOE:VIX`            |
|                           | When Auto finds no IV index                 | Historical volatility |
|                           | Rank lookback (days)                        | 252                   |
|                           | Historical volatility length (days)         | 20                    |
|                           | High / low IVR threshold                    | 80 / 20               |
| Expected move bands       | Show bands, period, reference price         | on, Auto, prev. close |
|                           | ±2σ, ±3σ, reference line, fill, labels      | on, off, on, on, on   |
| Forward projection        | Show, style, 1 day / 1 week / 1 month, ±2σ  | on, Cone, on/on/off   |
| Regime                    | Background, color candles                   | Extremes only, off    |
| Signals                   | Regime zones, spike ≥ 15%, crush ≤ -15%     | on                    |
|                           | Close beyond ±1σ / ±2σ                      | on                    |
|                           | Price and IV the same way, abs. IV change ≥ | off, 5%               |
| Table                     | Show, position, text size                   | on, top right, small  |
