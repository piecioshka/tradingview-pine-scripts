# Implied Volatility Rank (IVR)

Nakładka na wykres ceny dla TradingView (Pine Script v6), która zamienia zmienność implikowaną (IV) na rzeczy widoczne bezpośrednio na wykresie: pasma oczekiwanego ruchu, projekcję wycenianego zakresu w przyszłość, tło reżimu IV, znaczniki zdarzeń IV i tabelę statystyk. Nic nie jest rysowane w osobnym panelu.

Plik: [`implied-volatility-rank.pine`](./implied-volatility-rank.pine)

English version: [`implied-volatility-rank.md`](./implied-volatility-rank.md)

---

## 🧠 Skąd bierze się IV

Pine Script nie ma dostępu do łańcuchów opcji, więc skrypt czyta **indeks zmienności** pasujący do symbolu wykresu (opcja **Auto**):

| Symbol wykresu                   | Indeks IV          |
| -------------------------------- | ------------------ |
| S&P 500 (SPX, SPY, ES, US500)    | `CBOE:VIX`         |
| Nasdaq 100 (NDX, QQQ, NQ, US100) | `CBOE:VXN`         |
| Russell 2000 (RUT, IWM, RTY)     | `CBOE:RVX`         |
| Dow Jones (DJI, DIA, YM, US30)   | `CBOE:VXD`         |
| Ropa, WTI i Brent                | `CBOE:OVX`         |
| Złoto                            | `CBOE:GVZ`         |
| Srebro                           | `CBOE:VXSLV`       |
| Rynki wschodzące (EEM)           | `CBOE:VXEEM`       |
| DAX                              | `INDEX:DV1X`       |
| Bitcoin                          | `COINBASE:DVOL`    |
| Ether                            | `COINBASE:ETHDVOL` |

- **Custom symbol** używa dowolnego wskazanego indeksu IV.
- **Historical volatility** używa zmienności zrealizowanej symbolu wykresu jako zastępstwa. Auto przechodzi na nią (albo na `CBOE:VIX`, do wyboru), gdy żaden indeks nie pasuje.

OVX liczony jest z opcji na fundusz USO (WTI), więc dla Brenta to przybliżenie.

## 📐 Wzory

- **IV Rank** = (IV - najniższe IV) / (najwyższe IV - najniższe IV) × 100 w oknie (domyślnie 252 świece dzienne).
- **IV Percentile** = odsetek dni w oknie z IV nie wyższym niż dzisiejsze.
- **Zmienność historyczna** = odchylenie standardowe dziennych logarytmicznych stóp zwrotu × √(dni w roku) × 100.
- **Oczekiwany ruch (1σ)** = cena × IV / 100 × √(dni sesyjne w okresie / dni w roku). Dni w roku: 252, dla krypto 365.

## 📊 Co rysuje

- **Pasma oczekiwanego ruchu** - dla każdego okresu (Auto: dzień na interwałach śróddziennych, tydzień na D, miesiąc na W, kwartał na M) linia odniesienia (poprzednie zamknięcie albo otwarcie okresu) z ±1σ, ±2σ i opcjonalnie ±3σ. IV to ostatnia zamknięta wartość dzienna, zamrożona na cały okres, więc pasma się nie przemalowują. Etykiety z cenami bieżących poziomów stoją przy ostatniej świecy.
- **Projekcja w przód** - od ostatniej ceny zakresy na 1 dzień, 1 tydzień i 1 miesiąc z bieżącego IV, jako stożek albo prostokąty, z etykietami ceny i procentu.
- **Tło reżimu** - zabarwienie, gdy IVR jest nad progiem wysokim (strach, drogie opcje) albo pod progiem niskim (spokój, tanie opcje), albo pełny gradient.
- **Kolory świec** (domyślnie wyłączone) - gradient według IVR.
- **Znaczniki**
  - IVR wchodzi do strefy wysokiej i niskiej oraz z nich wychodzi.
  - Skok IV i zjazd IV (IV crush) - zmiana IV dzień do dnia powyżej progu.
  - Pierwsze zamknięcie poza ±1σ i ±2σ w każdym okresie.
  - Cena i IV w tę samą stronę (domyślnie wyłączone) - wzrost przy rosnącym strachu albo spadek bez strachu.
- **Tabela** - IV i jego zmiana dzienna, IV Rank, IV Percentile, IV minimum / średnia / maksimum, IV względem średniej, reżim, zmienność historyczna, IV - HV (premia za ryzyko zmienności) i IV/HV, oczekiwany ruch na 1 dzień, 1 tydzień i 1 miesiąc, bieżący ruch w σ względem odniesienia okresu, jak często okresy zamykały się w ±1σ i ±2σ (wobec teoretycznych 68% i 95%) oraz przebijały ±1σ, a także ile dni temu IVR był ostatnio w strefie wysokiej i niskiej.

## 🔔 Alerty

IVR wchodzi do strefy wysokiej / z niej wychodzi, IVR wchodzi do strefy niskiej / z niej wychodzi, skok IV, zjazd IV, zamknięcie poza ±1σ, zamknięcie poza ±2σ.

## 📖 Jak czytać

- **Wysoki IVR**: rynek wycenia duże ruchy. Opcje są drogie, po skokach IV zwykle opada (IV crush), a pasma są szerokie.
- **Niski IVR**: rynek wycenia spokój. Wybicia poza ±1σ bardziej zaskakują i często zaczynają wzrost zmienności.
- **Zamknięcia w ±1σ wyraźnie powyżej 68%**: IV zawyżało realne ruchy (dodatnia premia za ryzyko); wyraźnie poniżej 68%: IV było za niskie.
- **IV - HV > 0**: opcje są wyceniane powyżej zmienności, którą instrument faktycznie daje.

Na wykresie 1-minutowym pasma obejmują cały oczekiwany zakres dnia, więc świece wyglądają na małe: oddal wykres albo użyj interwału 15 minut i wyżej.

## ⚙️ Parametry

| Grupa                     | Parametr                                           | Domyślnie                    |
| ------------------------- | -------------------------------------------------- | ---------------------------- |
| Implied volatility source | IV source                                          | Auto                         |
|                           | Custom IV symbol                                   | `CBOE:VIX`                   |
|                           | When Auto finds no IV index                        | Historical volatility        |
|                           | Rank lookback (days)                               | 252                          |
|                           | Historical volatility length (days)                | 20                           |
|                           | High / low IVR threshold                           | 80 / 20                      |
| Expected move bands       | Pasma, okres, cena odniesienia                     | wł., Auto, poprz. zamknięcie |
|                           | ±2σ, ±3σ, linia odniesienia, wypełnienie, etykiety | wł., wył., wł., wł., wł.     |
| Forward projection        | Pokaż, styl, 1 dzień / 1 tydzień / 1 miesiąc, ±2σ  | wł., Cone, wł./wł./wył.      |
| Regime                    | Tło, kolory świec                                  | Extremes only, wył.          |
| Signals                   | Strefy reżimu, skok ≥ 15%, zjazd ≤ -15%            | wł.                          |
|                           | Zamknięcie poza ±1σ / ±2σ                          | wł.                          |
|                           | Cena i IV w tę samą stronę, moduł zmiany IV ≥      | wył., 5%                     |
| Table                     | Pokaż, pozycja, rozmiar tekstu                     | wł., prawy górny, mały       |
