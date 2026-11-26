# Accumulation / Distribution Density (VD)

Wskaźnik wolumenowy dla TradingView (Pine Script v6), wzorowany na **"Accumulation / Distribution Density" (VD) Mieczysława Siudka** z xStation (XTB). Wyszukuje świece, na których **nieproporcjonalnie duży wolumen wywołał nieproporcjonalnie mały ruch ceny** na świeżym lokalnym ekstremum - klasyczny ślad dużego uczestnika rynku, który buduje (akumulacja) albo pozbywa się (dystrybucja) pozycji.

Plik: [`accumulation-distribution-density.pine`](./accumulation-distribution-density.pine)

Wersja angielska: [`accumulation-distribution-density.md`](./accumulation-distribution-density.md)

---

## 🧠 Idea: gęstość

**Gęstość = wolumen / zakres świecy (high - low)** - "ile obrotu przypada na jednostkę ruchu".

- 🚚 **Dużo wolumenu + mała świeca** = wysoka gęstość. Ktoś duży absorbuje wszystko, co rynek w niego rzuca, więc cena nie może się ruszyć.
- 🪶 Dużo wolumenu + duża świeca = normalnie. Wolumen po prostu przeszedł razem z ceną.

```
   normal candle              density candle
   volume:  ██ 2K             volume:  ████████ 8K
   range:   │ (big)           range:   ▮ (small)
            │
            │                          ▮  ← weszło 8K, cena ledwie drgnęła:
            │                          ▲     ktoś to WCHŁONĄŁ (marker)
```

Gdy taka świeca ustanawia dodatkowo **nowy lokalny dołek**, kupujący absorbowali wyprzedaż → **akumulacja** (marker **pod** świecą). Przy **nowym lokalnym szczycie** sprzedający absorbowali kupowanie → **dystrybucja** (marker **nad** świecą).

```
 cena
   │      ▼  ← dystrybucja: nowy szczyt, ogromny wolumen, mała świeca
   │   ┌──┸──┐
   │  ─┘     └─┐
   │           └──┐        ┌───
   │              └─┐   ┌──┘
   │                └─┰─┘
   │                  ▲  ← akumulacja: nowy dołek, ogromny wolumen, mała świeca
   └────────────────────────── czas
```

---

## ⚙️ Warunki sygnału

Marker pojawia się na świecy tylko wtedy, gdy spełnione są **wszystkie** poniższe warunki:

1. 📉 **Nowe ekstremum** - `low` świecy jest na poziomie lub poniżej najniższego low z poprzednich _Max/Min of_ świec (akumulacja), albo jej `high` jest na poziomie lub powyżej najwyższego high z tych świec (dystrybucja).
2. 🚚 **Wysoka gęstość** - `volume / range >= Density Factor x average density`.
3. 🤏 **Mała świeca** (opcjonalnie, _Spread condition_) - `range <= Spread Factor x average range`.
4. 🎯 **Położenie zamknięcia** (opcjonalnie, _Bar close %_) - przy akumulacji zamknięcie musi leżeć co najmniej X% powyżej low; przy dystrybucji co najmniej X% poniżej high. `0` wyłącza ten filtr.
5. 🔊 `volume > 0` - instrumenty bez danych o wolumenie nigdy nie sygnalizują.

Obie średnie (zakresu i gęstości) używają okna **kończącego się na poprzedniej świecy** - świeca sygnałowa nie zawyża własnego progu.

Domyślnie warunki sprawdzane są dopiero po **zamknięciu** świecy (_Signal on closed candle only_) - marker nigdy nie pojawia się i nie znika na żywej świecy.

---

## 🛠️ Parametry

### Parameters (as in xStation) - parametry jak w xStation

Nazwy parametrów są takie jak w xStation. Trzy długości okien mają domyślnie 10 / 3 / 30 zamiast 5 / 5 / 5 z xStation - patrz "Jakie długości okien działają najlepiej" niżej.

- **Max/Min of (bars)** (liczba świec do ekstremum) _(domyślnie 10)_ - ile poprzednich świec świeca sygnałowa musi przebić dołkiem / szczytem.
- **Average Spread of (bars)** (okno średniego zakresu) _(domyślnie 3)_ - okno dla średniego zakresu.
- **Average Density of (bars)** (okno średniej gęstości) _(domyślnie 30)_ - okno dla średniej gęstości.
- **Spread condition** (warunek zakresu) _(domyślnie włączone)_ - przełącznik filtra "świeca nie może być za duża".
- **Spread Factor** (mnożnik zakresu) _(domyślnie 1.4)_ - o ile świeca sygnałowa może być większa od średniego zakresu.
- **Density Factor** (mnożnik gęstości) _(domyślnie 2)_ - ile razy średnią gęstość musi osiągnąć świeca.
- **Bar close (%)** (położenie zamknięcia) _(domyślnie 0)_ - opisany wyżej filtr położenia zamknięcia.
- **Signal on closed candle only** (sygnał tylko na zamkniętej świecy) _(domyślnie włączone)_ - sygnały liczone wyłącznie po zamknięciu świecy (brak repaintingu). Wyłącz, aby obserwować sygnały tworzące się na żywej świecy - taki sygnał może zniknąć przed zamknięciem.

### Wygląd (zakładka Styl)

Markery to plotshape'y, więc każdy sygnał ma własny wiersz w zakładce **Styl** ustawień wskaźnika - z checkboxem widoczności, wyborem kształtu markera, listą pozycji (_Ponad świecą_ / _Poniżej świecy_) i kolorem:

- **Accumulation** (akumulacja) _(domyślnie: trójkąt pod świecą)_,
- **Distribution** (dystrybucja) _(domyślnie: trójkąt nad świecą)_.

---

## 🔔 Alerty

- **Accumulation density** - potencjalny sygnał byczy (ciężki wolumen, mały ruch, nowy dołek).
- **Distribution density** - potencjalny sygnał niedźwiedzi (ciężki wolumen, mały ruch, nowy szczyt).

Przy włączonym _Signal on closed candle only_ (domyślnie) alerty odpalają się przy zamknięciu świecy. Jeśli wyłączysz tę opcję, ustaw wyzwalacz alertu na **Once Per Bar Close** - inaczej alert może odpalić się na sygnale z żywej świecy, który później zniknie.

---

## 📤 Wyjście sygnału

Skrypt wystawia ukrytą serię **Signal**: `+1` (akumulacja), `-1` (dystrybucja), `0` (brak). Jest widoczna w oknie danych (Data Window) i może służyć jako **zewnętrzne źródło** w innych wskaźnikach i strategiach (dowolne pole `input.source`) - np. do zbudowania własnej strategii na tych sygnałach.

---

## ✅ Poprawność - zweryfikowana

Implementacja została zweryfikowana empirycznie (2026-08-18): sygnały przeliczono **niezależnie** (Node.js, te same wzory) ze świec OHLCV pobranych z żywego wykresu TradingView (COMEX:GC1!, 60m, 300 świec) i porównano z markerami, które skrypt Pine faktycznie narysował:

- ówczesne parametry domyślne (Max/Min 5, Average Spread 5, Average Density 5) → **1 sygnał, pełna zgodność** (i 299 świec poprawnie bez markera),
- parametry poluzowane (Max/Min 3, Spread Factor 2.5, Density Factor 1.2) → **63 sygnały, pełna zgodność**, zero brakujących, zero nadmiarowych.

Skrypt robi dokładnie to, co opisuje ta notatka.

---

## 🔬 Jakie długości okien działają najlepiej

Badanie z 2026-11-26, przeliczone niezależnie (Node.js, te same wzory) na świecach z TradingView, do 20 000 świec na interwał. Pozostałe parametry domyślne (Spread Factor 1.4, Density Factor 2, Bar close 0).

1. Siatka 768 kombinacji trzech długości (_Max/Min of_ 2-50, _Average Spread of_ 3-50, _Average Density of_ 3-50) na CME_MINI:NQ1! i TVC:UKOIL wskazała zestaw **Max/Min 10, Average Spread 3, Average Density 30**. Od 2026-11-26 jest on domyślny w skrypcie (wcześniej 5 / 5 / 5 jak w xStation).
2. Ten jeden zestaw sprawdzono potem bez zmian na 13 instrumentach i 5 interwałach.

Jak mierzono:

- **Trafność** - odsetek sygnałów, które wypadły na faktycznym dołku lub szczycie (ekstremum z 10 świec w obie strony, z tolerancją jednej świecy).
- **Baza** - ta sama trafność dla każdej świecy, która ustanawia nowe ekstremum z 10 świec, bez warunków gęstości i zakresu. Pokazuje, ile wnosi sama gęstość.
- **Wyścig 1 ATR** - jak często cena po sygnale przeszła 1 ATR(14) w stronę sygnału, zanim przeszła 1 ATR w przeciwną (horyzont 30 świec). 50% to rzut monetą.
- Liczby pochodzą z ostatnich 40% danych każdego interwału; na pierwszych 60% wybierano parametry.

Trafność zestawu 10 / 3 / 30 w procentach, w nawiasie baza:

| Symbol  | 1 min       | 5 min       | 15 min      | 30 min         | 1 h            |
| ------- | ----------- | ----------- | ----------- | -------------- | -------------- |
| NQ1!    | 29,9 (27,4) | 30,5 (27,3) | 35,5 (26,2) | 29,7 (26,2)    | 32,6 (27,5)    |
| ES1!    | 35,1 (29,6) | 30,2 (28,9) | 28,2 (27,9) | 31,1 (27,2)    | 37,9 (28,8)    |
| NK2251! | 32,4 (30,8) | 28,1 (30,0) | 29,0 (29,4) | 25,2 (30,0)    | 26,5 (29,5)    |
| UKOIL   | 30,1 (31,7) | 33,5 (30,0) | 26,6 (28,0) | 31,3 (30,8)    | 38,1 (30,2)    |
| NG1!    | 27,8 (33,9) | 34,5 (33,8) | 26,3 (30,0) | 32,8 (29,1)    | 37,2 (29,9)    |
| GC1!    | 29,2 (29,4) | 35,5 (29,9) | 31,2 (28,7) | 37,1 (30,2)    | 29,5 (28,1)    |
| SI1!    | 27,5 (29,7) | 40,1 (33,0) | 31,7 (30,2) | 41,8 (31,1)    | 31,3 (28,8)    |
| USDPLN  | 30,7 (27,6) | 23,1 (28,4) | 26,3 (27,8) | 22,5 (28,1)    | 36,6 (29,6)    |
| EURUSD  | 23,5 (31,0) | 29,0 (29,2) | 34,6 (28,5) | 39,5 (28,5) \* | 57,6 (30,5) \* |
| NVDA    | 28,2 (28,3) | 36,6 (30,1) | 38,2 (32,2) | 45,3 (35,3)    | 22,7 (28,2)    |
| SNDK    | 30,5 (27,2) | 25,8 (30,0) | 36,9 (32,0) | 12,5 (37,0) \* | 0,0 (27,6) \*  |
| INTC    | 24,0 (26,9) | 27,7 (29,7) | 50,0 (31,4) | 41,8 (36,1)    | 31,4 (28,5)    |
| BTCUSDT | 35,0 (35,5) | 30,8 (34,2) | 28,8 (34,0) | 26,8 (34,2)    | 30,6 (34,6)    |

Wyścig 1 ATR, procent wygranych:

| Symbol  | 1 min | 5 min | 15 min | 30 min  | 1 h     |
| ------- | ----- | ----- | ------ | ------- | ------- |
| NQ1!    | 52,9  | 50,0  | 52,8   | 47,0    | 45,2    |
| ES1!    | 61,5  | 40,1  | 47,9   | 48,7    | 47,2    |
| NK2251! | 53,8  | 50,7  | 46,6   | 43,3    | 47,7    |
| UKOIL   | 49,0  | 55,2  | 48,1   | 46,6    | 59,7    |
| NG1!    | 48,7  | 54,0  | 50,3   | 47,7    | 48,7    |
| GC1!    | 52,6  | 58,4  | 46,7   | 52,6    | 43,8    |
| SI1!    | 54,0  | 53,0  | 50,2   | 54,4    | 49,1    |
| USDPLN  | 58,4  | 41,0  | 47,3   | 50,0    | 49,3    |
| EURUSD  | 48,1  | 53,2  | 55,8   | 52,6 \* | 57,6 \* |
| NVDA    | 48,7  | 51,5  | 56,2   | 51,6    | 42,7    |
| SNDK    | 57,7  | 44,6  | 36,9   | 16,7 \* | 16,7 \* |
| INTC    | 47,5  | 47,6  | 58,7   | 56,6    | 50,4    |
| BTCUSDT | 52,2  | 51,7  | 43,2   | 50,0    | 52,0    |

\* mniej niż 50 sygnałów, wynik niewiarygodny.

Wnioski:

- **Max/Min of (bars)**: 8-13 wypada najlepiej na prawie każdym instrumencie i interwale, 10 to bezpieczny wybór. Wartość 5 daje więcej sygnałów w środku ruchu.
- **Average Spread of (bars)** i **Average Density of (bars)**: najczęściej wygrywały krótkie okno zakresu (3-5) i długie okno gęstości (20-50), ale te dwa parametry są mniej stabilne między rynkami niż Max/Min.
- Zestaw 10 / 3 / 30 ma trafność wyższą niż dawne 5 / 5 / 5 w 61 z 65 przypadków.
- Przewaga nad bazą jest mała i nie wszędzie: trafność powyżej bazy w 38 z 65 przypadków, wyścig 1 ATR powyżej 50% w 31 z 65, jedno i drugie naraz w 23 z 65. Sama gęstość dokłada niewiele do informacji "to jest nowe ekstremum z 10 świec".
- Najlepiej wypadły: srebro (SI1!) i złoto (GC1!) na 5 min i 30 min, NVDA na 5-30 min, INTC na 15-30 min, NQ1! na 15 min, UKOIL na 5 min i 1 h, EURUSD od 15 min wzwyż (przy małej liczbie sygnałów).
- Najsłabiej: BTCUSDT (trafność poniżej bazy na każdym interwale), NK2251!, USDPLN i SNDK.
- Żaden interwał nie jest konsekwentnie dobry. Przewaga trafności nad bazą zdarza się częściej na 30 min i 1 h (9 z 13 instrumentów), a wyścig 1 ATR częściej wypada powyżej 50% na 1 min i 5 min (8 z 13).
- Poza tabelą sprawdzono też kakao (ICEUS:CC1!) i lean hogs (CME:HE1!): trafność na poziomie bazy albo poniżej niej.

Zastrzeżenia:

- OANDA:USDPLN i OANDA:EURUSD mają wolumen tikowy, nie giełdowy.
- Interwał 1 min to 2-10 tygodni danych, SNDK ma historię dopiero od 2025-02.
- Jeden okres i jeden zestaw parametrów; na innych rynkach i w innym czasie może wyjść inaczej.

Markery traktuj jako wskazanie miejsca wartego uwagi, nie jako samodzielny sygnał wejścia.

---

## ⚠️ Dlaczego markery różnią się od xStation

Nawet przy identycznych wartościach parametrów markery **nie pokryją się 1:1** z tymi z xStation. To oczekiwane, nie błąd:

1. 📊 **Inne dane.** xStation działa na własnym feedzie CFD XTB; jego wolumen to **wolumen tikowy** XTB (liczba aktualizacji ceny w arkuszu XTB). TradingView pokazuje **prawdziwy wolumen giełdowy** (futures/akcje) albo feed innego dostawcy. Gęstość = wolumen / zakres jest skrajnie czuła na jedno i drugie - inny wolumen **i** inne OHLC (godziny sesji, strefa czasowa, weekendowe świece CFD) przesuwają każdy próg we wzorze.
2. 🔒 **Oryginalny algorytm ma zamknięty kod.** XTB opublikowało tylko opisy parametrów, nie wzory. Niejednoznaczności, które port musiał rozstrzygnąć (każda może przesunąć pojedyncze markery):
   - średnie liczone w oknie **kończącym się na poprzedniej świecy** (oryginał może włączać świecę sygnałową),
   - sprawdzenie nowego ekstremum używa `<=` / `>=` (oryginał może wymagać ścisłego przebicia),
   - świeca o zerowym zakresie (doji) dzieli przez jeden tik zamiast być pomijana,
   - "Bar close %" mierzony od low (akumulacja) / od high (dystrybucja).
3. ⏳ **Zachowanie na żywej świecy.** Przy wyłączonym _Signal on closed candle only_ warunki są liczone na wartościach na żywo, więc marker na niezamkniętej świecy może zniknąć przed jej zamknięciem. Domyślnie (włączone) oceniane są wyłącznie świece zamknięte; jak robi to xStation - nie wiadomo.

**Praktyczny wniosek:** porównuj oba na **tym samym typie danych rynkowych** (np. kontrakty futures na złoto po obu stronach), oczekuj zgodności w _charakterze_ (markery skupiają się w tych samych miejscach), a nie na identycznych świecach.

---

## ⛔ Ograniczenia

- Wymaga instrumentu z **danymi o wolumenie** - wiele CFD TVC (TVC:GOLD, TVC:USOIL) ma zerowy wolumen i nigdy nie sygnalizuje; skrypt pokazuje wtedy ostrzeżenie w prawym górnym rogu wykresu. Sprawdzaj per symbol (np. TVC:UKOIL wolumen _ma_) albo używaj kontraktów futures (np. COMEX:GC1!).
- Sygnał na niezamkniętej świecy może zniknąć przed jej zamknięciem - tylko przy wyłączonym _Signal on closed candle only_ (patrz wyżej).

---

© Piotr Kowalski "piecioshka". Licencja: Mozilla Public License 2.0.
