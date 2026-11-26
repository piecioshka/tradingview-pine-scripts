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

Badanie z 2026-11-26: siatka 768 kombinacji trzech długości (_Max/Min of_ 2-50, _Average Spread of_ 3-50, _Average Density of_ 3-50) przeliczona niezależnie (Node.js, te same wzory) na 20 000 świec na interwał dla CME_MINI:NQ1! i TVC:UKOIL. Pozostałe parametry domyślne (Spread Factor 1.4, Density Factor 2, Bar close 0).

Jak mierzono:

- **Trafność** - odsetek sygnałów, które wypadły na faktycznym dołku lub szczycie (ekstremum z 10 świec w obie strony, z tolerancją jednej świecy).
- **Baza** - ta sama trafność dla każdej świecy, która ustanawia nowe ekstremum z _Max/Min of_ świec, bez warunków gęstości i zakresu. Pokazuje, ile wnosi sama gęstość.
- **Wyścig 1 ATR** - jak często cena po sygnale przeszła 1 ATR(14) w stronę sygnału, zanim przeszła 1 ATR w przeciwną (horyzont 30 świec). 50% to rzut monetą.
- Parametry wybierano na pierwszych 60% danych, liczby poniżej pochodzą z ostatnich 40%.

Wynik dla jednego zestawu **Max/Min 10, Average Spread 3, Average Density 30** na tle domyślnego w xStation 5 / 5 / 5. Od 2026-11-26 ten zestaw jest domyślny w skrypcie:

| Symbol | Interwał | Sygnały 5/5/5 | Trafność 5/5/5 | Sygnały 10/3/30 | Trafność 10/3/30 | Baza  | Wyścig 1 ATR 10/3/30 |
| ------ | -------- | ------------- | -------------- | --------------- | ---------------- | ----- | -------------------- |
| NQ1!   | 1 min    | 150           | 27,3%          | 157             | 29,9%            | 27,4% | 52,9%                |
| NQ1!   | 5 min    | 85            | 32,9%          | 164             | 30,5%            | 27,3% | 50,0%                |
| NQ1!   | 15 min   | 91            | 36,3%          | 301             | 35,5%            | 26,2% | 52,8%                |
| NQ1!   | 30 min   | 150           | 26,7%          | 471             | 29,7%            | 26,2% | 47,0%                |
| NQ1!   | 1 h      | 194           | 29,4%          | 396             | 32,6%            | 27,5% | 45,2%                |
| UKOIL  | 1 min    | 146           | 25,3%          | 143             | 30,1%            | 31,7% | 49,0%                |
| UKOIL  | 5 min    | 123           | 27,6%          | 155             | 33,5%            | 30,0% | 55,2%                |
| UKOIL  | 15 min   | 164           | 19,5%          | 297             | 26,6%            | 28,0% | 48,1%                |
| UKOIL  | 30 min   | 221           | 20,4%          | 352             | 31,3%            | 30,8% | 46,6%                |
| UKOIL  | 1 h      | 238           | 22,7%          | 181             | 38,1%            | 30,2% | 59,7%                |

Wnioski:

- **Max/Min of (bars)**: 8-13 wypada najlepiej na każdym interwale i obu instrumentach, 10 to bezpieczny wybór. Domyślne w xStation 5 daje więcej sygnałów w środku ruchu.
- **Average Spread of (bars)**: 3-5 od 5 min wzwyż. Na 1 min długość tego okna nie ma znaczenia.
- **Average Density of (bars)**: 20-50. Dłuższa średnia daje więcej sygnałów przy podobnej trafności. Na 1 h dla UKOIL lepsze było 20 (trafność 40,7%, wyścig 58,4%, 231 sygnałów).
- Zestaw 10 / 3 / 30 ma trafność wyższą niż 5 / 5 / 5 w 8 z 10 przypadków i zwykle daje 2-3 razy więcej sygnałów.
- Przewaga nad bazą jest mała: zwykle 2-9 punktów procentowych, a na UKOIL 1 min i 15 min jej nie ma. Sama gęstość dokłada niewiele do informacji "to jest nowe ekstremum z 10 świec".
- Wyraźny wynik w obu miarach dały tylko UKOIL 1 h, UKOIL 5 min i NQ1! 15 min. Wyścig 1 ATR przekroczył 50% w 4 z 10 przypadków.
- Interwał 1 min opiera się na 3 tygodniach danych i jest najmniej wiarygodny.

Markery traktuj jako wskazanie miejsca wartego uwagi, nie jako samodzielny sygnał wejścia. Wyniki dotyczą dwóch instrumentów i jednego okresu, na innych rynkach mogą wyjść inaczej.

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
