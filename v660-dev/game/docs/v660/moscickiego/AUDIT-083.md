# Mościckiego · audyt MOS-083 · 1 stycznia 2027

Prace wstrzymano na życzenie użytkownika po przyjęciu lokalnym Wilsona 2. Zakres od poprzedniego zapisu na main obejmuje MOS-057 do MOS-083. Pierwszy audyt przeprowadzono na bazie W660C192 w 548aae5. Po aktualizacji Kapitulnej dołączono W660C194 z 09fa378. Dane o paczce w końcowym manifeście dotyczą W660C194. Roboczy build Windows mos083a powstał ze źródeł MOS-083. PCK ma SHA-256 `5e70cdb9e548457aaa5f4abe78d852bd5c3668f4ba67ae57aaaa92464532e1d2`. Kopie uruchomieniowe, atlas i zdjęcia pozostają poza repozytorium.

## Wyniki kontroli

- `restore660.py` potwierdził 371 zasobów. Przeszły kontrole terenu, 391 testów jednostkowych i kontrola odnośników lokalnych w kartach referencyjnych.
- Niezależna recenzja E0FE obejmowała 50 ostatnich ujęć. Oceny 26 → 75 → 83 → 85. Brak współczesnego potwierdzenia położenia drzwi bocznych i północnych. Szczegóły w [dzienniku](ITERATIONS.md) i [karcie](references/wilsona2.md).
- Inspekcja 985 parceli. Względem mos082a bez zmian liczby bezpośrednich kontaktów, podparcia, zastrzeżeń i niesprawdzonych krawędzi. `convent.py` sprawdził 257 krawędzi, 62 drzwi i 186 próbek dojścia. Przeszły kontrole wejść i sześciu frontów pasażu.
- W trybie headless 84 starty bez błędów. Trzy profile trasy po 1822 próbki bez luk i zgłoszeń. Sześć startów GPU bez błędów i bez przejęcia fokusu, podgląd 30/30/28 kl./s. Podgląd nie stanowi pomiaru wydajności w pełnej rozdzielczości.

## Kontrola po scaleniu z W660C194

Końcowy build mos083b ma SHA-256 PCK `5b32c4eb3b7e3b4063c624f2741cb64305f5c9efcdbe10924f1b4e438e7cbc7b`. Ponownie potwierdzono sumy 371 zasobów, 391 testów, 985 parceli, 62 drzwi, 186 próbek dojścia, 84 starty headless i trzy profile po 1822 próbki. Sześć startów GPU zakończonych bez błędów, podgląd 30/27/27 kl./s. Nie zmieniły się wymienione poniżej odstępstwa.

## Otwarte punkty

- Dodatkowe kontrole na rzeczywistych danych miasta nadal wykazują te same odstępstwa w mos082a i mos083a. `check_grade` wykrywa 842 elewacje plus 5 indywidualnych wobec minimum 858. `check_plan` stwierdza 6 bezpośrednich kontaktów na 7 przy twL02. E7C8 ma 0 z 4 oraz CHECK_COLLIDER i CHECK_WALL_COVERAGE. W całym mieście 23 parcele mają niesprawdzone krawędzie. Kryteria pozostają bez zmian.
- 52 budynki i 13 elementów infrastruktury mają odbiór lokalny. Brak końcowego PASS i ciągłego odbioru ulicy. Pełne przejazdy z ruchem, pogodą i oceną wydajności pozostają otwarte. W tej iteracji nie powtarzano ośmiu długich tras.
- [Wlot Wilsona](references/wlot-wilsona.md) oceniono wstępnie na 32/100. Sprawdzić zachodni łuk, szerokość jezdni, postój, przejście, spadki dojść i bramę przy tylnej ścianie pawilonu. Następnie powtórzyć próby Wilsona 1 i 2 oraz Mościckiego 47. Dalsze karty referencyjne, w tym [nr 75](references/dom75.md), opisują pomiary.
