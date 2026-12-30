# W660C143 - Zakątna 19 i Brama Pilzneńska 5

[Kod gry](https://github.com/MaciejPotas/TarnowWalk/commit/47ae957b8b22843e65044d5ae47cf1ea17b9a2dc), [pomiary](check143.json), [stan odbioru](historic_state.json), [QA](../../qa/README.md).

## Zmiany i materiały

- [Zakątna 19](checkpoint141.md), [zdjęcia TCI](https://www.it.tarnow.pl/object/aparthotel-zakatna/). Cztery okna i wejście, cztery osie na piętrze i cztery lukarny. Szczyt z napisami i dwiema osiami, pięć donic oraz przeszklony łącznik. Głębokość łącznika, schody i detale napisów przybliżone.
- Brama Pilzneńska 5. [Północna elewacja z lewej strony zdjęcia](https://tarnow.pl/Dla-mieszkancow/Aktualnosci/Miasto/W-punkcie-kasowym-ZDiK-uruchomiono-dziennik-podawczy), [narożnik z okna](https://gabinetytarnow.pl/gabinety/przestrzen-biurowa/31-2/), [szczyt od Szerokiej](https://i.st-nieruchomosci-online.pl/hsfh67l/lokal-tarnow.jpg), [wejście z chodnika przy Szerokiej, s. 3](https://mzb.tarnow.pl/user_files/files/lokuz/ogloszenie_lu_2025_12_03.pdf). Cztery osie od północy, brama, roleta, detal klimatyzacji i płyciny z rozetami pod gzymsem. Wysoki ślepy szczyt z anteną, dach na 41 trójkątach, kominy i rynny. Szyld zegarmistrza z fotografii z 2020 r. Aktualność i numer lokalu niepotwierdzone. Liczba osi od Szerokiej, zawartość witryn, tylne okna i drzwi, wentylacja i proporcje detali przybliżone.
- Niezależny przegląd wypatrzył przerwę między rynnami na narożniku, cokół zachodzący na drzwi, brak mocowania anteny i powtarzalne wystawy. Poprawiono także schodkowy cokół, ościeża, kolanka, spusty i ramy. Do 13 par lokalnych dodano 7 ujęć.
- C142 wstrzymano. Z 18 dodatkowych kadrów E094 jeden pokazywał wnętrze modelu BP4. Obrys tej kamienicy przechowujemy poza parcels.json. Test położenia kamer korzysta teraz również z niego i odrzuca dawną pozycję. Wymagamy także wyższego kontrastu tej serii. W C143 przesunięto kamerę na ulicę, uniesiono antenę nad dachem sąsiada, dodano oba tylne progi i pionowy napis hotelu. Wydanie porównujemy z ostatnim opublikowanym C140.

## Windows

- 366 testów QA i 6 floty, sprawdzenie skrótów 297 źródeł i plików wydania względem manifestu. 75 startów bez błędu, 12 animowanych klientów. Rejestr pomiarów obejmuje 2070 wejść. Na Wałowej 1431 próbek trasy bez przeszkód i 54 punkty przejść. Przy Bimie 1369 pozycji i 84 punkty obwodu.
- Lokalne podglądy hotel i bp5 trwały 17,54 s (19 kadrów w C141) i 12,39 s (20 kadrów w C143). W pełnej scenie 123,42 s i 3690 próbek obserwacji okna, bez zmiany fokusu. Pierwszy zapisany kadr po 75,11 s. Z 429 kadrów 391 ma parę w C140, 38 to nowe ujęcia. Brak wycofanych kamer i zmian parametrów. Dodatkowy kadr pionowego napisu obejrzano w pełnym wydaniu.
- E6DF. 23 otwory, 3 punkty dojścia, 5 punktów progu, 274 pozycje kapsuły. Największa różnica wysokości 12,44 mm. E094. 69 otworów, 6 wejść, 18 punktów dojścia, 30 próbek progów, 582 pozycje kapsuły, z czego 66 na zapleczu. Największa różnica 4,25 mm. Pomiary chodników są statyczne. Sterowanie postacią wymaga osobnego sprawdzenia.

## Niezależny odbiór

- Zakątna 19, E6DF PASS 86/100. Siedem par, dwa dotychczasowe zbliżenia i 18 nowych ujęć. Napis APART i wszystkie litery HOTEL widoczne w upright. Dwie pary okien wokół wejścia, klinowy wzór drzwi, zewnętrzne szyby i szczyt z węższą parą na górze zgodne z TCI. Sprawdzono obejście łącznika i próg. Przybliżone liternictwo, donice, schody, dach i tylna ściana.
- Brama Pilzneńska 5, E094 PASS 87/100. Siedem par i 20 ujęć dodatkowych. Cztery osie, dekoracja gzymsu, kolanko i szyld widoczne od północy. Oba tylne progi bez szczelin. Antena i mocowanie nad dachem Szerokiej 3. Sześć wejść, 18 trafień i 582 próby bez blokady. Uproszczone wnęki i wystawy, zaplecze i część podziałów od Szerokiej przybliżone. Blisko siebie pozostają dwa spusty na styku działek.
- Razem 29 PASS i 281 otwartych, w tym 278 do zbadania, 2 FAIL i jeden do recenzji.

## Do wznowienia

- Zachować pełny zestaw kadrów, bez ponownego --c143-hotel. Nie zmieniać ustawień poprzednich kamer. Widoki nowych obiektów dokładać na końcu. Zacząć od wycinka z samą badaną kamienicą i koniecznymi ścianami sąsiadów.
- DC94, [Brama Pilzneńska 3](https://komunikacja.tarnow.pl/kontakt/). Porównać dwie markizy kasy biletowej, poręcze i sąsiednie drzwi. Spusty E094 i DC36 już są. Dalej Wekslarska 6 (DCF4), połączenie z uliczkami przy Rynku i Bimie. [Witryny lokalu](https://img02.restaurantguru.com/c762-Pyza-Tarnow-design.jpg) i [zimowe ujęcie Wekslarskiej](https://images.hive.blog/DQmTGjT8ijTczTT9XvDrWvWGckmoc3eFZhWhMuLQG4wAGcu/IMG_9294-crop.jpg) pozwalają umieścić dwie pary okiennic i daszek po zachodniej stronie DCF4. Wschodni skraj wymaga dalszych zdjęć. D7D1 wstrzymany. Bez zmian płyty Rynku, Ratusza i kościoła.
