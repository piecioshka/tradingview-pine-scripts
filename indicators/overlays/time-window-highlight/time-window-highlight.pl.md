# Time Window Highlight

Nakładka na wykres dla TradingView (Pine Script v6). **Podświetla to samo okno zegarowe każdego dnia** - jeden prostokąt na całą wysokość panelu, między godziną startu a godziną końca podanymi jako `HH:MM`, liczonymi w **wybranej strefie czasowej**.

Plik: [`time-window-highlight.pine`](./time-window-highlight.pine)

English version: [`time-window-highlight.md`](./time-window-highlight.md)

---

## 🧠 Co pokazuje

Jeden podświetlony prostokąt dziennie, obejmujący świece mieszczące się w oknie:

```
  cena
    ┌────────┐              ┌────────┐
    │   ╭╮   │  ╭╮          │   ╭╮   │   ╭╮
    │ ╭╮││ ╭╮│  ││╭╮  ╭╮    │ ╭╮││   │╭╮ ││ ╭╮
    │ ││╰╯ │││╭╮╰╯││╭╮││    │ ││╰╯ ╭╮│││ ╰╯ ││╭╮
    │ ╰╯   ╰╯│╰╯  ╰╯╰╯╰╯    │ ╰╯   ╰╯│╰╯    ╰╯╰╯
    └────────┘              └────────┘
   09:30  10:30            09:30  10:30
    ├────────── jeden dzień handlowy ─────┤
```

**Kolor mówi o kierunku.** Liczony jest między **minutą otwarcia okna** a ostatnią minutą w jego środku: fiolet, gdy cena urosła, żółty gdy spadła, szary gdy leży dokładnie na poziomie otwarcia. Trwające okno zmienia kolor, gdy cena przecina ten poziom; zamknięte zachowuje swój końcowy stan, więc na pierwszy rzut oka widać, które dni w tym oknie rosły, a które spadały.

Obie wartości pochodzą z **danych 1-minutowych**, a nie ze świec wykresu, więc kolor nie zmienia się przy przełączaniu interwału. Zobacz [Dlaczego kierunek liczony jest z danych 1-minutowych](#dlaczego-kierunek-liczony-jest-z-danych-1-minutowych).

Nic poza tym - żadnych poziomów, etykiet ani alertów. Chodzi o orientację: fragment dnia, który Cię interesuje, jest wizualnie oddzielony od reszty, i to na każdym dniu załadowanej historii.

---

## ⏱️ Jak dopasowywane jest okno

Obie godziny są parsowane na minuty od północy (`"09:30"` → `570`). Błędna wartość - zły format, godzina spoza `0-23`, minuta spoza `0-59` - daje `na` i wtedy nie rysuje się nic.

Świeca jest **wewnątrz** okna, gdy:

```
nowMinutes >= start  ORAZ  nowMinutes < end
```

**Start jest włącznie, koniec wyłącznie.** Świeca ostemplowana dokładnie godziną końca leży już poza oknem, więc okno 09:30-10:30 na wykresie 5-minutowym obejmuje świece od 09:30 do 10:25 - dwanaście świec, dokładnie godzina handlu.

Dwie konsekwencje warte zapamiętania:

- **Interwał wykresu nie musi trafiać w granicę.** Na wykresie 7-minutowym żadna świeca nie otwiera się dokładnie o 09:30, więc podświetlenie zaczyna się na pierwszej świecy, która tę godzinę osiągnęła. Prostokąt oznacza „te świece są w oknie", a nie „świeca otworzyła się dokładnie wtedy".
- **Równe godziny nie rysują nic.** Start identyczny z końcem to okno o zerowej długości i żadna świeca się w nim nie mieści.

### Okna przechodzące przez północ

Start **późniejszy** niż koniec zawija okno przez północ, a warunek zmienia się z `ORAZ` na `LUB`:

```
nowMinutes >= start  LUB  nowMinutes < end
```

Czyli `22:00` → `02:00` obejmuje dwie ostatnie godziny jednego dnia i dwie pierwsze następnego. To jest tryb dla futures handlowanych w nocy i dla sesji azjatyckiej; na instrumencie zamkniętym o tych godzinach po prostu nic się nie podświetli.

---

## 🌍 Strefa czasowa - rzecz, która naprawdę ma znaczenie

Godziny są liczone w strefie wybranej w polu **Time zone**, a domyślna to **Warsaw**, nie giełda. To celowe: oś czasu na TradingView zwykle pokazuje _Twoją_ strefę, nie giełdową. Gdyby skrypt liczył okno w strefie giełdy, a oś wyświetlała Twoją, **prostokąt lądowałby widocznie przesunięty** względem godzin na osi.

Zasada: **ustaw tę samą strefę, którą pokazuje oś czasu wykresu.**

Opcje:

- **Warsaw** - `Europe/Warsaw` (domyślnie)
- **London** - `Europe/London`
- **New York** - `America/New_York`
- **Exchange** - `syminfo.timezone`, własna strefa instrumentu
- **UTC**
- **Custom** - używa pola **Custom time zone (IANA)**

Wszystkie nazwane strefy to identyfikatory IANA, więc **czas letni obsługiwany jest automatycznie** - okno ustawione na 09:30 czasu warszawskiego zostaje o 09:30 lokalnie także po zmianach w marcu i październiku, mimo że przesunięcie względem UTC się zmienia.

---

## 🛠️ Najważniejsze parametry

### Window

- **Start time** _(domyślnie `09:30`)_ - tekst `HH:MM`, włącznie.
- **End time** _(domyślnie `10:30`)_ - tekst `HH:MM`, wyłącznie. Wcześniejsza niż start oznacza okno przechodzące przez północ.

### General

- **Time zone** _(domyślnie Warsaw)_ - opisane wyżej.
- **Custom time zone (IANA)** _(domyślnie `Europe/Warsaw`)_ - używane tylko przy wyborze `Custom`, np. `Europe/Berlin`, `America/Chicago`, `Asia/Tokyo`.

### Appearance

- **Up color** _(domyślnie `#BA8FFF` przy 90% przezroczystości)_ - jasny fiolet, używany gdy cena w oknie urosła. Na tyle blady, że świece pozostają czytelne.
- **Down color** _(domyślnie `#FDD835` przy 90% przezroczystości)_ - żółty, używany gdy cena w oknie spadła.
- **Unchanged color** _(domyślnie `#787B86` przy 90% przezroczystości)_ - neutralny szary, używany gdy cena leży dokładnie na poziomie otwarcia okna albo gdy nie da się go ustalić z danych minutowych.
- **Show border** _(domyślnie wyłączone)_ - rysuje obrys prostokąta. Lewa i prawa krawędź zaznaczają wtedy dokładnie te świece, na których okno się zaczyna i kończy.
- **Border up color** _(domyślnie `#BA8FFF` przy 40% przezroczystości)_.
- **Border down color** _(domyślnie `#FDD835` przy 40% przezroczystości)_.
- **Border unchanged color** _(domyślnie `#787B86` przy 40% przezroczystości)_.
- **Border style** _(domyślnie Dashed)_ - Solid / Dashed / Dotted.
- **Border width** _(domyślnie 1)_ - zakres `1`-`4`.

---

## 🔍 Uwagi implementacyjne

### Dlaczego kierunek liczony jest z danych 1-minutowych

Narzucające się rozwiązanie to wziąć otwarcie pierwszej świecy wykresu w oknie i porównać je z ostatnim zamknięciem. To błąd, bo **świece wykresu nie muszą pokrywać się z oknem**:

- Na wykresie **7-minutowym** żadna świeca nie otwiera się dokładnie o 09:30, więc „pierwsza świeca w oknie" startuje minutę lub dwie za późno.
- Na wykresie **godzinowym** jedna świeca potrafi objąć całe okno - świeca 10:00-11:00 zawiera tylko drugą połowę okna 09:30-10:30, a jej otwarcie to cena z 10:00, nie z 09:30.

Efekt jest taki, że to samo okno tego samego dnia pokazuje inny ruch na każdym interwale. Zmierzone na UKOIL dla okna 09:30-10:30, które faktycznie przesunęło się o **+0,95**:

| Interwał wykresu | Ze świec wykresu | Z danych 1-minutowych |
| ---------------- | ---------------- | --------------------- |
| 1m               | +0,95            | +0,95                 |
| 5m               | +0,95            | +0,95                 |
| 7m               | **+0,94**        | +0,95                 |
| 60m              | **+0,19**        | +0,95                 |

Dlatego wskaźnik pobiera minuty przez `request.security_lower_tf(syminfo.tickerid, '1', ...)` i wybiera z nich dwie: **otwarcie minuty równej godzinie startu** jako poziom odniesienia oraz **zamknięcie ostatniej minuty wciąż mieszczącej się w oknie** jako wartość bieżącą. Obie trzymane są w zmiennych `var`, bo jedna świeca wykresu zawiera tylko te minuty, które się w niej mieszczą - minuta otwarcia i bieżąca zwykle leżą w różnych świecach.

Dwie konsekwencje:

- **Poniżej jednej minuty wskaźnik nie widzi.** Okno zaczynające się o godzinie, dla której nie ma świecy 1-minutowej (przerwa w handlu, mało płynny instrument), zostawia poziom odniesienia nieokreślony, a box zostaje w kolorze neutralnym.
- Kosztuje to **jedno dodatkowe zapytanie o dane**, bo tak działa `request.security_lower_tf`.

### Dlaczego box umieszczany jest po czasie, a nie po indeksie świecy

Box narysowany od `bar_index` do `bar_index` ma **zerową szerokość**. Dopóki okno obejmuje kilka świec, nie ma problemu - ale nie musi ich obejmować:

| Interwał wykresu | Świec w oknie 09:30-10:30 | Box |
| ---------------- | ------------------------- | --- |
| 5m               | 12                        | szerokość 11 świec |
| 30m              | 2                         | szerokość 1 świecy |
| 60m              | **1**                     | **zerowa szerokość - niewidoczny** |
| 180m             | **0**                     | **w ogóle nie powstaje** |

Na wykresie godzinowym całe okno mieści się w jednej świecy, więc box powstawał, API go raportowało, a na ekranie nie pojawiał się nigdy. `bgcolor()` malował te same świece poprawnie i to właśnie myliło: okno było wykrywane, tylko jego prostokąt nie miał czego objąć.

Rozwiązaniem jest umieszczenie boxa przez `xloc.bar_time` i własne znaczniki czasu okna - północ dnia danej świecy w wybranej strefie plus minuty startu i końca. Box niesie wtedy prawdziwy czas trwania okna (godzina zostaje godziną) niezależnie od tego, ile to świec.

### Boxy zamiast `bgcolor()`

`bgcolor()` maluje jedną świecę naraz i nie da się do niej wrócić później. Ten wskaźnik rysuje zamiast tego **jeden box na okno**: tworzony na pierwszej świecy wewnątrz okna, rozciągany w prawo na każdej kolejnej i porzucany, gdy okno się zamyka. Dzięki temu na dzień przypada jeden obiekt - czytelny w drzewie obiektów i tani wobec limitu 500 boxów.

### Dlaczego pionowe granice to nie wielka stała

Boxowi trzeba podać górę i dół, a „cały panel" nie jest wartością, którą Pine potrafi wyrazić. Oczywisty trik - `1e17` - **nie działa**: TradingView cicho pomija boxy, których granice leżą bardzo daleko od skali ceny. Zmierzone na instrumencie w okolicy 85: granice `±1,67e8` jeszcze się rysują, `±1,67e9` już nie, bez błędu i bez ostrzeżenia; box istnieje w drzewie obiektów i po prostu nigdy nie zostaje narysowany.

Dlatego granice idą za danymi. Wskaźnik śledzi najwyższy szczyt i najniższy dołek załadowanej historii, po czym dokłada **100-krotność** tego zakresu w górę i w dół - daleko poza realny zoom, daleko wewnątrz limitów renderera.

Boxy utworzone na początku historii powstawały przy mniejszej ilości załadowanych danych, więc ich granice są węższe od finalnych. Na ostatniej świecy wskaźnik przechodzi po `box.all` i ustawia wszystkim aktualne granice; przebieg odpala się tylko wtedy, gdy granice faktycznie się zmieniły.

### Tylko interwały intraday

Na D i wyżej jedna świeca to cały dzień lub więcej, więc okna liczonego w minutach nie da się rozstrzygnąć. Wskaźnik nie rysuje wtedy żadnych boxów i pokazuje jednokomórkową tabelkę w prawym górnym rogu z informacją o tym.
