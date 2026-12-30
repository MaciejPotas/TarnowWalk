# W660C110 - prace w toku

Kod gry na main w [bb1c754](https://github.com/MaciejPotas/TarnowWalk/commit/bb1c7549def5294c075f5ebfb3d73221e6779420). Podstawą był a169747, a następnie e6b06c0, 901a1bc i a00fce1. Bez zmiany gałęzi.

## Odtworzenie

Z rozpakowanej paczki źródłowej uruchomić w PowerShell, Python 3.11 lub nowszy. Do analizy obrazu potrzebny jest Pillow. Do testów renderowania potrzebne są Windows, GPU i sesja graficzna.

```powershell
python -B game/restore660.py
python -B game/build660.py base run
python -B game/qa/check_scopes.py
python -B -m unittest discover -s game/qa
python -B game/qa/engine660.py --mode background run --log-file historic.log --quit-after 3600 -- --qa660 --views=0 --count=14 --revisit --only=D7D1,D64A,D64B,DBAB,D648,DABB,DABA,E7C8,E424,E2B5,E3B3,E3B4,D719,DDC3 --historic --inspect
```

Archiwizować captures, historic.log oraz isolation.json obok siebie, przed kolejnym uruchomieniem. Zestaw porównawczy zachowuje geometrię sprzed C110. Korzysta z identycznego skryptu kamer i logowania parametrów, z pominięciem nowych sond Bimy oraz wejść. Zdjęcia obu serii zapisano w samodzielnym atlasie HTML. W bieżącej wersji test porównuje także oświetlenie dodatkowych kamer. Wcześniejsze serie bez tych danych pozostają wyłącznie poglądowe.

```powershell
python -B game/qa/engine660.py --mode background run --log-file smoke.log --quit-after 5200 -- --qa660 --all-places --diag-test
python -B game/qa/engine660.py --mode background run --log-file startup.log --quit-after 3200 -- --qa-startup
python -B game/qa/engine660.py run --log-file menu.log --fixed-fps 60 --quit-after 6000 -- --qa-startup
python -B game/qa/historic.py --export inventory.json
```

## Weryfikacja z archiwum Windows

- 252 testy jednostkowe. 242 zasoby nadpisujące bazę i kod budujący zweryfikowane. Skróty PCK i paczki w historic_run.json.
- 116 dopasowanych par z 14 obiektów i ich otoczenia. 84 próby wokół Bimy bez przeszkód. 6 elewacji przy Wałowej, 11 badanych wejść wraz z istniejącymi od podwórza, 12 postaci w hali Burku. Wyniki w historic_metrics.json.
- Na RTX 500 Ada 1920 × 1080 w trzech sesjach po rozpakowaniu łącznie 8894 próbki bez przejęcia fokusu. Okno poza ekranem. Początkowa sesja referencyjna sprzed naprawy nie spełniała wymogu potwierdzonego położenia. Brak pomiaru na samym Intel Arc.
- 72/72 kombinacji w trybie bez renderowania. Dodatkowo 3/3 w próbie menu na GPU, 13 startów spaceru w próbie regresji, deskorolka, samochód, 23 warianty C105 i zapis AVI. Wyniki ruchu i czasy uruchomienia w historic_run.json. Przejście testów przełączników nie potwierdza braku migotania.
- W pierwszym uruchomieniu po rozpakowaniu zatrzymanie przy pierwszym rysowaniu świata trwało 19,832 s, w kolejnych próbach maksymalna przerwa wynosiła 963 i 745 ms. Analizować pierwszą klatkę na czystym profilu. Nie usuwać prywatnej pamięci podręcznej gracza. Wydajność spaceru wymaga oddzielnej próby bez limitu FPS narzuconego przez QA.

## Kontynuacja

Sprawdzić aktualny main, historic_state.json, historic_review.md oraz wynik historic.py. Pierwsze otwarte zadanie to wschodnia elewacja D7D1. Uzgodnić położenie czterech blend z dwoma okulusami i doprowadzić cokół do wejścia. Powtórzyć ujęcia boczne oraz piesze. Dla Bimy potrzebne są ślady uszkodzeń, głowice, posadzka, fragment muru i zieleń. Utrzymać dostępne dojścia. Wałowa 29 wymaga odrębnych wnętrz i weryfikacji narożnika, Wałowa 27 pełnego zdjęcia pierzei. Ocenę hali Burku traktować osobno od ocen każdego pawilonu. Dwa dodatkowe obrysy OSM nadal do zbadania. Żaden budynek nie uzyskał jeszcze niezależnego odbioru w tej serii.

Materiały porównawcze w historic_review.md i walowa27.md oraz [Bima](https://upload.wikimedia.org/wikipedia/commons/f/fa/Bima_Starej_Synagogi_w_Tarnowie.jpg) i [portal Ratusza](https://www.it.tarnow.pl/wp-content/uploads/2019/02/TARNOW-Ratusz-03.jpg). Dokumentacja fotograficzna służy wyłącznie jako odniesienie. Rozmiary detali i układ towaru są szacunkowe.

