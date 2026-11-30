# AI Workshop Transport Orders

Przykładowe rozszerzenie Business Central do warsztatu "AI w programowaniu AL". Kod działa, ale jest celowo niedoskonały. To materiał do ćwiczeń z refactoringu, code review i testów.

## Co robi rozszerzenie

Zlecenia transportowe: nagłówek z klientem, typem transportu i dystansem, linie z towarami i wagą. Zwolnienie zlecenia sprawdza dane, liczy wagę i koszt frachtu, wyznacza planowaną datę dostawy i zapisuje wpis w logu. Zwolnione zlecenie można wysłać do przewoźnika przez API.

Obiekty mają prefiks `WS` i numery 50100 do 50149.

## Wymagania

- Sandbox Business Central 27 lub nowszy (w `TransportOrders/app.json` jest platform 27.0 i runtime 16.0, zmień je, jeśli pracujesz na innej wersji)
- VS Code z rozszerzeniem AL Language
- Własny plik `.vscode/launch.json` (nie jest w repozytorium)

## Uruchomienie

1. Sklonuj repozytorium i otwórz plik `al.code-workspace` w VS Code.
2. Pobierz symbole: `AL: Download symbols`.
3. Opublikuj: `Ctrl+F5`.
4. Otwórz stronę **Transport Setup** i wpisz stawki. Bez nich fracht wyjdzie zero.
5. Otwórz **Transport Orders** i załóż pierwsze zlecenie.

## Pięć scenariuszy refactoringu

Miejsca do zmiany są oznaczone w kodzie komentarzem `REFACTOR 1` do `REFACTOR 5`.

### 1. Rozbicie długiej procedury

Plik: `TransportOrders/src/TransportOrderMgt.Codeunit.al`, procedura `ReleaseOrder`.

Jedna procedura sprawdza nagłówek, sprawdza linie, liczy wagę, pilnuje reguł biznesowych, liczy fracht, zmienia status, pisze log i pokazuje komunikat. Podziel ją na mniejsze procedury o jednej odpowiedzialności.

Gotowe, gdy: `ReleaseOrder` czyta się jak lista kroków, a zachowanie się nie zmieniło.

### 2. Case na enum z interfejsem

Plik: `TransportOrders/src/FreightCalculation.Codeunit.al`.

Dwie instrukcje `case` przełączają po tym samym enumie `WS Transport Type`. Wprowadź interfejs (na przykład `WS IFreightCalculator`) i zaimplementuj go przez wartości enuma.

Gotowe, gdy: dodanie nowego typu transportu nie wymaga edycji istniejących procedur.

### 3. Wydajność

Plik: `TransportOrders/src/TransportStatistics.Codeunit.al`.

Cztery procedury zwracają poprawny wynik i czytają za dużo danych: sumowanie w pętli, `Count` zamiast `IsEmpty`, pełny rekord tam, gdzie wystarczy jedno pole, zagnieżdżone pętle.

Gotowe, gdy: każda procedura czyta tylko to, czego potrzebuje (`CalcSums`, `IsEmpty`, `SetLoadFields`, filtr albo zapytanie).

### 4. Porządki techniczne

Pliki: `TransportOrders/src/TransportOrder.Page.al`, `TransportOrders/src/TransportOrder.Table.al`, `TransportOrders/src/TransportOrderMgt.Codeunit.al`, `TransportOrders/app.json`, wszystkie pliki `.al`.

- Strona karty korzysta z niejawnego `with`. Dodaj prefiks `Rec.` i włącz `"features": ["NoImplicitWith"]` w `TransportOrders/app.json`.
- Żaden obiekt nie ma przestrzeni nazw. Dodaj ją.
- Pole `Legacy Priority` i procedura `Release(OrderNo)` są przestarzałe. Wycofaj je przez `ObsoleteState` i atrybut `[Obsolete]`.

Gotowe, gdy: projekt buduje się z `NoImplicitWith`, a przestarzałe elementy dają ostrzeżenie przy użyciu.

### 5. Text na SecretText

Pliki: `TransportOrders/src/CarrierAPI.Codeunit.al`, `TransportOrders/src/TransportSetup.Table.al`, `TransportOrders/src/TransportSetup.Page.al`.

Klucz API przewoźnika leży w zwykłym polu tabeli ustawień i przechodzi przez kod jako `Text`. Przenieś go do isolated storage i używaj `SecretText` na całej drodze do nagłówka HTTP.

Gotowe, gdy: klucza nie da się odczytać z tabeli ani w debuggerze.

## Metoda pracy

1. Przed zmianą napisz testy charakteryzujące, które utrwalają obecne zachowanie.
2. Zmieniaj małymi krokami, każdy w osobnym commicie.
3. Po każdym kroku build i testy.
4. Na koniec otwórz pull request z opisem zmiany.

## Dla bloku o code review

Kod ma też inne słabe miejsca, których scenariusze nie wymieniają: teksty błędów bez etykiet, brak tooltipów, brak telemetrii, `case` bez gałęzi `else` na rozszerzalnym enumie. To materiał dla analizatorów i AI review.
