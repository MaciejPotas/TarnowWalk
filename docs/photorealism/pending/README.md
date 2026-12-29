# Zmiany oczekujące na sprawdzenie w grze

Obie poprawki bazują na kodzie WIP64x z rewizji `ed81b29c`. Nie zmieniają uruchamianej wersji do czasu ich zastosowania. W ZIP WIP64x nie ma tych zmian. Pracuj na osobnej kopii źródeł z właściwym pakietem bazowym i geometrią zrzutu. Instrukcja budowania jest w głównym README. Każda poprawka ma odrębny zakres plików. Zachowaj X do porównania.

## Pierwsza próba

```sh
git apply --check docs/photorealism/pending/winter-y.patch
git apply docs/photorealism/pending/winter-y.patch
```

- Śnieg. Odległość od progu Tatrzańskiej uwzględnia oba narożniki. Porównać podejście Batorego, klatki 080-120. W zdjęciach próbnych z pierwszego wariantu w 090 zniknęło ostre odcięcie cienia. Wyższa liczba płatków dotyczy szczegółowego profilu wysokiej jakości z opadem. W 22 oraz podczas ruchu sprawdzić, czy kierunek opadu reaguje prawidłowo na obrót kamery i czy drobne punkty nie migoczą.
- Szyby. Powierzchnie od Batorego i salonu telefonów korzystają ze stałych kierunków płaszczyzn wyznaczonych z modelu. Po drugiej stronie ulicy są trzy witryny Krakowskiej 2, oświetlenie w odbiciu jest przybliżone. W 101 sprawdzić kontakt wycieraczki z posadzką, w 146-147 czy odbicie pozwala odczytać ekrany. W restauracji sprawdzić 29, 47, 48 oraz ruch.
- Przedsionek banku. Zmienione urządzenia, grafiki i ulotki są interpretacją. Sprawdzić 117-119, 135-136, 148-149 i ostatnie sześć próbek na schodach. Zweryfikować jakość odbicia w 148 w dwóch polach x706-740 i x844-878 przy y164-203 w 960 × 540. Ostatni wariant korekty normalnej wymaga rzeczywistego renderu.
- Targowa 2. Zachowano sześć okien piętra i cztery otwory parteru. Dwa kominy mają szacunkowe rozmiary. Sprawdzić 01, 12, 13 i 150-152. Pierwszą kamerę techniczną przesunięto poza obrys sąsiedniego budynku. W 151 i 152 sprawdzić szczególnie trzpień wentylacji i styk połaci.

Po zastosowaniu ustaw odrębny identyfikator testowy w `work/study.gd` przed przebudowaniem PCK. Włącz nowe testy w pełnej serii. Porównaj kadry 148-152 z bazową paczką X używając tego samego zewnętrznego skryptu kamer. Żaden wynik z wcześniejszego wariantu częściowego nie jest zaliczeniem złożonej wersji.

```sh
godot --headless --fixed-fps 60 --main-pack test.pck --script "$PWD/work/tests/plac_targowa2.gd"
godot --headless --fixed-fps 60 --main-pack test.pck --script "$PWD/work/tests/winter.gd"
python work/tests/bank_probe.py frames/static frames/walk-hotel
python work/tests/restaurant_probe.py frames/static frames/walk-side
```

Dla dwóch ostatnich prób najpierw wyrenderuj statykę i obie trasy do podanych katalogów. Parametry gracza po separatorze `--` to odpowiednio `--sobieski-high --hotel-walk` oraz `--sobieski-high --batorego-walk --no-flakes`. Pełna kontrola obejmuje również zwykłą trasę do tramwaju.

## Druga próba

```sh
git apply --check docs/photorealism/pending/planters.patch
git apply docs/photorealism/pending/planters.patch
```

Zmieniono wygięcie końcówek, szerokość liści, zaokrąglenie płatków i sposób liczenia normalnych z gotowych przekrojów. Bez dodatkowych trójkątów i losowań w generatorze bruku. Pierwsza próba zwiększała liczbę błędnych normalnych liści. Wycofano zbyt duże przesunięcia wzdłuż osi i ograniczono falowanie wąskich płatków proporcjonalnie do ich szerokości.

Symulacja pomocnicza w V8 na modelu matematycznym. Ziarno 2712235, rozkłady parametrów rozmiaru, wysokości i skrętu odtworzone z funkcji sprig, własny generator liniowy. Po 20 000 liści i płatków dla obu wersji. Liczony przypadek to trójkąt, dla którego co najmniej jedna normalna wierzchołka miała ujemny iloczyn skalarny z normalną trójkąta. Wersja bazowa dała 20 500 takich trójkątów liści na 560 000 oraz 2284 płatków na 320 000. Po korekcie w tej próbce zero w obu grupach. Minimalny iloczyn wyniósł odpowiednio 0,192 i 0,599. Model pomocniczy nie używa generatora losowego Godota ani kompresji siatki w silniku.

Po zmianie identyfikatora i ponownym zbudowaniu PCK uruchom poniższy test. Sprawdza rzeczywiste wierzchołki obu skrzynek. Nie obniżaj wymagań, jeśli wykryje problem. Porównaj z tej samej kamery 03, 05, 14, 92, 93, 113, 114, przejście przy schodkach, szron i położenie roślin względem desek. Poprawka dotyczy skrzynek. Obrzeże rabaty i kora lipy w 19, 30, 110-112 pozostają osobnym zadaniem.

```sh
godot --headless --fixed-fps 60 --main-pack test.pck --script "$PWD/work/tests/plac_planters.gd"
```

## Stan weryfikacji

Przed połączeniem przerwano dostęp do maszyny testowej. Kod odtworzono z zachowanych zmian względem X. W pamięci sprawdzono 30 fragmentów poprawek, kontekst, liczby wierszy i obecność 152 kolejnych kamer. Ponownie sprawdzić poleceniem git apply, uruchomić Godota, porównać kadry i ocenić ruch. Dopiero wtedy zintegrować pozytywnie zweryfikowane elementy z kodem i usunąć wykorzystane poprawki robocze.
