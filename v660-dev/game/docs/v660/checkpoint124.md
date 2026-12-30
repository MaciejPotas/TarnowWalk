# W660C124 - Wałowa 47 i Brama Pilzneńska 4

[Kod gry](https://github.com/MaciejPotas/TarnowWalk/commit/305feca1950db776de0a2a11c1a0c9b197a8a9ef), [pomiary](check124.json), [stan](historic_state.json), [materiały](references124.md), [próby szczytów](checkpoint123.md), [poprzednie wydanie](checkpoint122.md).

## Odbiór

- Wałowa 47, E093, PASS 86/100 po porównaniu 18 par. Zachowane witryny, stopnie i dolny otwór. Szczyty, maszt, okapy, rynny i stolarka od ulicy po poprawkach. Układ pięter 4+4, prawe wejście i otwory od podwórza szacunkowe. Nie ma podstaw do przywracania szyldu ani dokładania komina. Wyposażenie placu wymaga oddzielnej oceny.
- Brama Pilzneńska 4, BP4, wstępnie 84/100. Zbudowano brakującą kamienicę z zegarem, lukarnami i wejściem, dwa ogrodzenia, bramę w łuku oraz połączenie nawierzchni w stronę Lwowskiej na istniejącym terenie. Oryginalny import 985 pozycji nie obejmował tej posesji. Nowa pozycja w rejestrze historycznym daje łącznie 14 PASS i 296 otwartych.
- Trzy pary ujęć BP4 pokazują otoczenie przed wstawieniem i po wstawieniu kamienicy. Siedem dodatkowych widoków nie ma jeszcze par. Zegar jest dekoracyjny. Pozycja otwarcia w płocie od północy pozostaje hipotezą. Budynek nieodebrany.

## Sprawdzenia

- Windows x64, 281 zasobów, 357 testów QA i 6 floty, 75 prób startu bez błędów. Ruch 12 osób na Burku potwierdzony w menu.log tej samej paczki. Test GPU nie dostarczył próbki animacji. Nie oceniano migotania w ruchu.
- Wałowa od Rybnej prosto w kierunku Lwowskiej, 1431 próbek bez przeszkód, największa różnica wysokości 1,59 cm. 54 próbki przejść, 6 trafień przy zieleni i szczycie E093, 209 gałązek. 84 próbki wokół Bimy.
- BP4. Próg sprawdzony z trzech odległości, kontakt ze skrzydłami na głębokości 20,5 cm. Przejście od ulicy, dojścia do E092 i E093 oraz odcinek Żydowska - Lwowska, 219 pozycji kapsuły, maksymalna różnica 2,16 cm. Pomiar 345 promieni rozróżnia obie ściany przy wcięciu NW.
- [QA](../../qa/README.md). Podglądy lokalne roof47, bp4 i bp4join trwały odpowiednio 13,48 s, 8,62 s i 14,21 s od uruchomienia procesu. Ostatni krok obejmował tylko trzy posesje. Jedyne pełne uruchomienie GPU po tych zmianach trwało 95,39 s, pierwszy kadr po 71,89 s, prawy ekran, brak przejęcia fokusu.
- 177 ujęć, z tego 134 zgodne pary z C122. Archiwalna kamera twL02-junction znalazła się w obrysie nowej kamienicy. Zastępuje ją twL02-junction-east. Razem z sześcioma zestawami po siedem widoków daje to 43 nowe kadry. Atlas przechowuje także wycofane ujęcie.

## Wznowienie

1. BP4. [Widok zachodni](https://gabinetytarnow.pl/wp-content/uploads/2025/04/Kamienica-z17.jpg) sugeruje załamanie ślepej ściany i naczółek. Sprawdzić od zachodu. Poprawić detal skrzynek, dachówek, lica muru i iluminację. Control oraz pedestrian pokazują głównie płot i E093, detail ucina próg. Zachować stare ujęcia do porównania, dodać widok progu i kamienicy z poziomu przechodnia. Nie zaliczać zmienionych kamer jako par. Powiązać błędną próbę BP4 z kodem wyjścia testu.
2. E092, Żydowska 22. Sprawdzić dach oryginalnego modelu oraz ściany 4, 5 i 6. W C124 za murem widoczny nadmiernie wysoki klin. E094 wymaga sprawdzenia wejść od Szerokiej.
3. Tyły DB72, D7A6, DB73 i DB74 przy Wąskiej oraz zagospodarowanie przy Bimie. Zarejestrowane w C124 standardowe kadry trzech pierwszych obejmują przede wszystkim Wałową. Przed zmianami zebrać dodatkowe ujęcia od Bimy. Dalej Żydowska i pozostałe uliczki. D7D1 wstrzymane przez użytkownika. Nie zmieniano kościoła, Ratusza ani płyty Rynku.
