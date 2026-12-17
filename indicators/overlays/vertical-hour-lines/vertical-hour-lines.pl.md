# Vertical Hour Lines

Nakładka na wykres cenowy dla TradingView (Pine Script v6). **Pionowe linie o wybranych godzinach zegarowych** - do 7 niezależnych slotów, każdy z własnym przełącznikiem, godziną, kolorem i stylem, wszystkie liczone w **wybieralnej strefie czasowej**, opcjonalnie podpisane godziną na dole wykresu.

Plik: [`vertical-hour-lines.pine`](./vertical-hour-lines.pine)

Wersja angielska: [`vertical-hour-lines.md`](./vertical-hour-lines.md)

---

## 🧠 Co pokazuje

Jedna pionowa linia na każdy włączony slot, każdego dnia, na słupku, na którym próg danej godziny został przekroczony po raz pierwszy:

```
  cena
    ┆        ┆              ┆        ┆              ┆
    ┆   ╭╮   ┆  ╭╮          ┆   ╭╮   ┆   ╭╮         ┆
    ┆ ╭╮││ ╭╮┆  ││╭╮  ╭╮    ┆ ╭╮││   ┆╭╮ ││ ╭╮      ┆
    ┆ ││╰╯ ││┆╭╮╰╯││╭╮││    ┆ ││╰╯ ╭╮┆││ ╰╯ ││╭╮    ┆
    ┆ ╰╯   ╰╯┆╰╯  ╰╯╰╯╰╯    ┆ ╰╯   ╰╯┆╰╯    ╰╯╰╯    ┆
    ┆        ┆              ┆        ┆              ┆
  10:30    15:30          20:30    10:30          15:30
    ├───── jeden dzień handlowy ──────┤
```

Każdy włączony slot odpala się **raz dziennie**, na pierwszym słupku, którego czas osiągnął skonfigurowaną godzinę. Godzina pod każdą linią to opcjonalna **etykieta** (domyślnie wyłączona, włącza ją **Show hour labels**): mała plakietka przy dole panelu w kolorze własnej linii, pokazująca sam czas, bez daty. Każda plakietka siedzi dokładnie na tej samej wysokości, więc czytają się jak jedna równa legenda tuż nad osią czasu, i przewijają się razem z wykresem.

---

## ⏱️ Jak dopasowywana jest godzina

Łańcuch godziny (`"10:30"`) jest parsowany na minuty od północy (`630`). Wartość zniekształcona - zły format, godzina spoza `0-23`, minuta spoza `0-59` - daje `na` i taki slot po prostu nic nie rysuje.

Słupek **trafia** w próg, gdy:

```
nowMinutes >= target  AND  (pierwszy słupek dnia OR prevMinutes < target)
```

Dwie konsekwencje, które warto znać:

- **Interwał wykresu nie musi trafiać w pełną godzinę.** Na wykresie 7-minutowym albo 3-godzinnym żaden słupek nie zaczyna się dokładnie o 10:30, więc linia jest rysowana na pierwszym słupku, który ją minął. Linia oznacza "godzina została osiągnięta", a nie "słupek otworzył się dokładnie wtedy".
- **Próg wypadający w przerwie w handlu i tak się odpala.** Reset na początku dnia (`newDay`) sprawia, że jeśli pierwszy słupek sesji jest już za progiem - bo o tej godzinie rynek był zamknięty - linia ląduje na tym pierwszym słupku, zamiast zostać pominięta.

Sama granica dnia jest liczona w wybranej strefie czasowej: `dayofmonth(time, tz) != dayofmonth(time[1], tz)`.

---

## 🌍 Strefa czasowa - część, która naprawdę ma znaczenie

Godziny są liczone w strefie wybranej w **Time zone**, a domyślną jest **Warsaw**, nie giełda. To celowe: oś czasu TradingView zwykle pokazuje _twoją_ strefę czasową, nie giełdy. Gdyby skrypt liczył godziny w strefie giełdy, a oś pokazywała twoją, **linie lądowałyby wyraźnie przesunięte** względem podpisów pod nimi.

Zasada kciuka: **ustaw tu tę samą strefę, którą pokazuje oś czasu wykresu.**

Opcje:

- **Warsaw** - `Europe/Warsaw` (domyślnie)
- **London** - `Europe/London`
- **New York** - `America/New_York`
- **Exchange** - `syminfo.timezone`, własna strefa symbolu
- **UTC**
- **Custom** - używa pola **Custom time zone (IANA)**

Wszystkie nazwane strefy to identyfikatory IANA, więc **czas letni jest obsługiwany automatycznie** - linia ustawiona na 15:00 Warsaw zostaje na 15:00 czasu lokalnego przez marcową i październikową zmianę czasu, mimo że przesunięcie względem UTC się zmienia.

---

## 🛠️ Najważniejsze parametry

### Linie

Siedem identycznych slotów, każdy ułożony w jednym wierszu ustawień (`inline`), w tej kolejności: **Enable**, godzina, kolor, styl.

- **Enable** (włącz) - sloty 2-4 (10:30, 15:30, 20:30) są **domyślnie włączone**, sloty 1 i 5-7 są **wyłączone**.
- **Hour** (godzina) - tekst `HH:MM`. Sloty 1-5 odwzorowują strukturę europejskiego dnia handlowego, w czasie warszawskim zgodnie z domyślną strefą; z nich **08:30** i **23:00** są wyłączone. Dwa zapasowe sloty mają domyślnie **09:00** i też są wyłączone.
- **Color** (kolor) - sloty 1-5 są pokolorowane wedle tego, jak bardzo dana godzina zwykle waży, więc legenda czyta się jak ranking, a nie pięć przypadkowych barw. Zapasowe sloty mają domyślnie jasny fiolet (`#BA8FFF`). Wszystkie z przezroczystością 70%, która wycisza linie, nie przygaszając plakietek - te są rysowane bez przezroczystości.

| Godzina   | Kolor                  | Domyślnie | Co oznacza                                                |
| --------- | ---------------------- | --------- | --------------------------------------------------------- |
| **08:30** | szary `#787B86`        | wyłączona | europejski pre-open, wolumenu jeszcze mało                |
| **10:30** | niebieski `#2196F3`    | włączona  | sesja europejska w toku, dane z UK                        |
| **15:30** | czerwony `#F23645`     | włączona  | otwarcie rynku kasowego USA - najgłośniejsza godzina dnia |
| **20:30** | pomarańczowy `#FF9800` | włączona  | ostatnia godzina sesji USA                                |
| **23:00** | ciemnoszary `#363A45`  | wyłączona | wygaszanie dnia                                           |

- **Style** (styl) _(domyślnie Dashed)_ - Solid / Dashed / Dotted.

### Ogólne

- **Line width** (grubość linii) _(domyślnie 1)_ - zakres `1`-`4`, wspólna dla wszystkich linii.
- **Time zone** (strefa czasowa) _(domyślnie Warsaw)_ - opisana wyżej.
- **Custom time zone (IANA)** (własna strefa czasowa IANA) _(domyślnie `Europe/Warsaw`)_ - używana tylko przy wybranym `Custom`, np. `Europe/Berlin`, `America/Chicago`, `Asia/Tokyo`.
- **Extend** (rozciągnięcie) _(domyślnie Whole chart)_ - jak daleko linia sięga w pionie:
  - **Whole chart** - `extend.both`, cała wysokość panelu,
  - **Only up** - `extend.right`, w górę od słupka,
  - **Only down** - `extend.left`, w dół od słupka.

Każda linia jest zakotwiczona między `low` a `high` słupka i stamtąd rozciągana.

### Etykiety

- **Show hour labels** (pokaż etykiety godzin) _(domyślnie wyłączone)_ - wypisuje godzinę slotu przy dole panelu, pod linią. Gdy jest wyłączone, rysowane są same linie, a ustawienia poniżej nic nie zmieniają.
- **Label text color** (kolor tekstu etykiety) _(domyślnie Auto)_ - **Auto** dobiera czarny albo biały osobno dla każdej plakietki, zależnie od tego, który lepiej kontrastuje z kolorem jej linii; **White** i **Black** wymuszają jeden kolor dla wszystkich.
- **Label background transparency** (przezroczystość tła etykiety) _(domyślnie 30)_ - jedna wartość dla wszystkich plakietek, `0`-`100`: 0 to pełne krycie, 100 to pełna niewidoczność. Domyślna wartość przepuszcza delikatnie świece i siatkę, więc legenda siedzi na wykresie, a nie na nim nałożona.
- **Label size** (rozmiar etykiety) _(domyślnie Small)_ - Tiny / Small / Normal / Large.

**Plakietka bierze kolor własnej linii** - slot pomarańczowy dostaje pomarańczową plakietkę, więc legenda jest jednocześnie kluczem do tego, która linia jest która. Nie ma osobnego ustawienia koloru tła.

Przezroczystość plakietki jest za to **własnym, jednym ustawieniem**, wspólnym dla wszystkich plakietek i niezależnym od przezroczystości linii. Ten rozdział jest celowy: linie mają domyślnie 70% przezroczystości, żeby nie przeszkadzać, a plakietka dziedzicząca tę wartość byłaby nieczytelna. Suwak **zastępuje** przezroczystość linii, a nie dodaje się do niej, więc domyślne `30` daje lekko prześwitującą plakietkę nawet na linii z 70%.

Przy **Auto** kolor tekstu liczy się z **nieprzezroczystego** koloru linii - suwak przezroczystości do tego nie wchodzi, więc jego ruszanie nigdy nie przestawi czarnego tekstu na biały za twoimi plecami. Wada jest oczywista: przy bardzo wysokiej przezroczystości plakietka to głównie to, co za nią, i automatyczny wybór może przestać być tym czytelnym. Wtedy wymuś **White** albo **Black**. Sama liczba to luminancja względna wedle definicji WCAG: składowe sRGB są linearyzowane i ważone 0,2126 / 0,7152 / 0,0722, a czarny tekst wchodzi powyżej luminancji 0,1791 - w punkcie, w którym oba kontrasty się zrównują. Każdy kolor z palety TradingView przechodzi tak WCAG AA (4,5:1), najciaśniej szary z wynikiem 4,98:1. Tańsza sztuczka z progiem na ważonej średniej surowych składowych myli się na barwach półtonowych: na firmowym teal i czerwieni TradingView wybiera biały tam, gdzie czarny kontrastuje mniej więcej dwa razy lepiej.

Etykieta powtarza to, co wpisałeś w slocie, więc `"10:30"` wyświetli się jako `10:30` - sam czas, nigdy data.

**Gdzie siedzą etykiety.** Pine nie potrafi pisać po osi czasu wykresu - ten pasek należy do samego TradingView i dlatego ręczne narzędzie _Vertical Line_ ma checkbox "Time label", a skrypt nie ma odpowiednika. Etykiety siedzą więc wewnątrz panelu, tuż nad osią, na wysokości wziętej z minimum ostatnich **300 słupków** minus 6% zakresu tego okna.

Trzeba było to zmierzyć na trzy sposoby, wszystkie na Brencie. Zakotwiczenie do minimum _całej_ załadowanej historii stawia legendę na 69 przy cenie 103 - o jedną trzecią poniżej widocznego obszaru, gdzie nic się nie renderuje. Zamrożenie wysokości wcześnie w historii daje ten sam efekt, gdy cena od niej odjedzie (92,26 przy skali pokazującej 101-106). Utworzenie wszystkich etykiet w jednym przebiegu na ostatnim słupku też zawodzi: przy 308 etykietach skrypt przekracza budżet wykonania i pada z błędem runtime, zanim narysuje cokolwiek, łącznie z liniami. Dlatego każda etykieta powstaje na bieżąco, a potem **jednym przebiegiem na ostatnim słupku jest przesuwana na docelową wysokość** - przesuwanie etykiet jest tanie, hurtowe tworzenie nie.

---

## 📈 Jak to czytać

- **Otwarcia i zamknięcia sesji** to oczywiste zastosowanie: otwarcie futures i indeksów, otwarcie rynku kasowego, zamknięcie w Europie albo w USA.
- **Zaplanowane zdarzenia** - publikacje makro, dzienne rozliczenie, rolowanie - stają się widoczne bez ręcznego dorysowywania czegokolwiek.
- **Powtarzalne zachowanie intraday** łatwiej wypatrzyć, gdy te same godziny są zaznaczone każdego dnia: luki płynności, zastój w porze lunchu, ruch w ostatniej godzinie.
- Daj różnym godzinom **różne kolory**, gdy włączasz kilka slotów, inaczej zatłoczony wykres zamieni się w sztachetowy płot.

---

## ⛔ Ograniczenia

- **W praktyce tylko intraday.** Logika działa na godzinie i minucie czasu słupka; na D i wyższych jest jeden słupek na dzień i to pojęcie traci sens.
- Obiekty rysunkowe są ograniczone do **500** linii (`max_lines_count=500`) i **500** etykiet (`max_labels_count=500`) - przy trzech domyślnie włączonych slotach to mniej więcej 165 dni historii, zanim starsze linie i etykiety zaczną wypadać.
- Slot ze zniekształconą godziną jest **po cichu ignorowany** - nic nie jest rysowane i nie pojawia się żaden błąd.
- Jeśli strefa osi czasu wykresu różni się od wybranej strefy, każda linia jest przesunięta o różnicę między nimi. To najczęstsze pojedyncze źródło problemu "linie są w złym miejscu".
- Etykiety **nie są** na osi czasu i być nie mogą - patrz sekcja Etykiety. Siedzą wewnątrz panelu, nad nią.
- Wysokość etykiet idzie za minimum ostatnich 300 słupków, więc **dryfuje razem z ceną**, zamiast być przypięta do dolnej krawędzi panelu. Przy mocno oddalonym widoku, gdzie widoczny zakres jest znacznie szerszy niż te 300 słupków, legenda może wypaść poza kadr.
- Przy wysokiej **Label background transparency** automatyczny kolor tekstu może być złym wyborem, bo liczy się z nieprzezroczystej barwy i ignoruje suwak - patrz sekcja Etykiety.
- Przy wielu włączonych slotach na ciasnym interwale etykiety bliskich godzin **nachodzą na siebie**. Zmniejsz je do Tiny albo wyłącz etykiety i rozpoznawaj godziny po kolorze.
- Wskaźnik **nie generuje alertów**.

---

## 🔗 Powiązane

- [Session Open Line](../session-open-line/session-open-line.pl.md) - zaznacza _cenę_ odniesienia sesji i jej zmianę procentową, podczas gdy ten wskaźnik zaznacza _czasy_ odniesienia wewnątrz sesji.

---

© Piotr Kowalski "piecioshka". Licencja: Mozilla Public License 2.0.
