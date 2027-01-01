# W660C169 - Odbiór Wekslarskiej 7, 5, 3 i 1 wraz z Zakątną

[Kod gry](https://github.com/MaciejPotas/TarnowWalk/commit/bba84d9a0722ffc871610a46d567ac870b398d8a), [pomiary](check169.json), [stan](historic_state.json), [QA](../../qa/README.md).

## Windows

- 84 starty bez błędów. 383 testy QA i 6 floty. W logu 2072 dojścia. Wałowa bez przeszkód w 1431 próbach, przejścia 54/54, obwód Bimy 84/84. Przy czterech posesjach 63 trasy i 3641 pozycji kapsuły, maksymalny skok 9,30 mm.
- 169,63 s w małym podglądzie po prawej. Zero zmian fokusu w 5175 próbkach. Wszystkie 776 kamer [C164](checkpoint164.md) zachowały parametry. 54 nowe ujęcia, razem 830. Niezależny audyt obejrzał 144 pary, w tym 94 dotychczasowe widoki czterech adresów i kontrolę placu, oraz wszystkie 54 nowe kadry. Bez regresji płyty Rynku i Ratusza.
- Dwie grupy TW_Z8_FOOT zweryfikowane osobno. Zakątna 8 ma pięć tras i 371 pozycji, Żydowska 8 ma 13 tras i 575 pozycji. Rozpoznanie wymaga zgodności całego układu próbek. Duplikaty i uszkodzone grupy są odrzucane.

## Odbiory

- [Wekslarska 7 / Zakątna 8](checkpoint165.md) 89/100. Z poziomu ulicy widać przyporę, szczyt i mały taras. Usunięto dawną pozycję wejścia pod balustradą. Wymiary tarasu przybliżone.
- [Wekslarska 5 / Zakątna 6](checkpoint166.md) 90/100. Balkon i konsole podparte. Zamiast niepotwierdzonego wejścia ściana z instalacjami. Przybliżone położenie drzwi balkonowych.
- [Wekslarska 3 / Zakątna 4](checkpoint167.md) 82/100. Dwa niskie ujęcia potwierdzają osadzenie progu. Brak zdjęcia potwierdzającego obecną stolarkę wejścia.
- [Wekslarska 1 / Zakątna 2](checkpoint168.md) 86/100. Wykończone ścięcie narożnika i ściana z klimatyzatorem. Najmniejszy prześwit pod kratkami 45,82 mm. Dalsze osie okienne przybliżone.
- W DCF1-eave4 i DCF2-roof2 widoczna schodkowa granica śniegu. Brak prześwitu w pokryciu. Zachować te kadry przy korekcie materiałów.

## Do wznowienia

40 PASS, 270 otwartych. Kolejno D828 (Żydowska 9), DCFA (Kręta 2 / Żydowska 11) i DCF9 (Kręta 4 / Żydowska 13). Sprawdzać od strony Bimy i od zapleczy. Porównać istniejącą zabudowę w kreta.gd przed zmianami. Zachować 830 kamer. Odebrane fragmenty weryfikować tylko w zakresie regresji. Mościckiego pozostaje wstrzymana. Płyta Rynku i Ratusz bez zmian.
