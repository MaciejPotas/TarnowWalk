# W660C119 - Wałowa przy placu Węgierskim i Lwowskiej

[Kod](https://github.com/MaciejPotas/TarnowWalk/commit/d6e16bd5aa716719bb4bfba1aac1f8f6ed091e72) po scaleniu kościoła a64297f1. [Wyniki](check119.json), [uwagi i źródła zdjęć](historic_state.json), [procedura QA](../../qa/README.md), [poprzedni etap](checkpoint118.md). Stan roboczy. Odbiór 10 obiektów, 299 otwartych pozycji. Bez zmian płyty Rynku i Ratusza.

## Oceny po pełnej próbie

- DB74, PASS 87/100. Szyld, dwa zielone pola drzwi, okładzina i detale od Fortecznej. Zachować. Rozkład środkowych osi i wschodnia połać są przybliżone.
- twL02, FAIL 79/100. Jedno okno i plakat od placu. Poprawiona długa pierzeja Wałowej z pięcioma dostępnymi wejściami. Dwie końcowe osie szacunkowe. Następna praca dotyczy [Lwowskiej](https://commons.wikimedia.org/wiki/File:Ulica_Lwowska_w_Tarnowie.jpg). Wąskie lewe drzwi, kuta tablica, cofnięta brama, wąska witryna i szerszy sklep z markizą. Zachować pięć okien i płyciny.
- E093, FAIL 71/100. Szczyt domknięty do 18,65 m, obróbka, autorska ilustracja zastępcza, szpaler i tabliczka placu. Brakuje wiarygodnego rozkładu otworów od ulicy. Sprawdzić okapy, komin, niski mur i otoczenie pomnika. Nie odtwarzać starej wierzby bez nowszego potwierdzenia.

## Dowody

Najpierw minimalne sceny. Ostatnie wspólne sprawdzenie narożnika i placu wymagało sześciu brył. Pierwsze ujęcie po 10,10 s, ostatnie z 19 po 10,65 s. Pełne miasto potrzebne do odbioru pierzei, przejść, ruchu i testu Windows po scaleniu kościoła. Pierwszy kadr po 79,67 s. Oba czasy od startu gry, bez budowania PCK. Wykorzystano 113 istniejących kadrów C118. W C119 zgodne wszystkie pary, zero braków, żadnego przejęcia fokusu. Bez osobnej oceny wizualnej wnętrza kościoła.

Testy jak w C118 z tą samą listą sześciu celów. Dodatkowo uruchom `python -B qa/test_walowa119.py LOG_C119 LOG_C118`. Bez zmian 38 wpisów okien, pięć nowych dojść od Wałowej. Pliki historic.log i isolation.json skopiuj do captures. W serii GPU brak wpisu ruchu na Burku. Potwierdzenie ruchu 12 osób z osobnego testu 75 startów Windows z tego samego katalogu unpacked, przy identycznych pomiarach sceny i zgodnych skrótach obu plików. Użyto historic_check.py z --startup-market. Nie zastępuj nieudanego wyniku ani nie edytuj logów. 342 testy QA z kolejką z c0dd7406, 6 testów floty, 276 plików źródłowych gry. Do dalszych prób GPU używaj aktualnej kolejki.

## Kolejność

Dokończ Wałową od Rybnej do Lwowskiej. Sprawdź również DBAB i DAC2. Potem wszystkie uliczki przy Rynku i otoczenie dawnej synagogi. [Kierunki badań](references119.md). Bez skrętu do Bastei. Zachowaj pozytywne odbiory i wstrzymanie D7D1.
