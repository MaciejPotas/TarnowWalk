# W660C146 - Wekslarska 4 i 6, Brama Pilzneńska 3

[Kod gry](https://github.com/MaciejPotas/TarnowWalk/commit/895eb7fefe85717b98cba7686777ab477dcbfd09), [pomiary](check146.json), [stan odbioru](historic_state.json), [QA](../../qa/README.md), [opis kasy](checkpoint144.md), [opis Pyzy](checkpoint145.md).

## Wekslarska 4

[Widok od wschodu](https://commons.wikimedia.org/wiki/File:PL_Tarn%C3%B3w_Wekslarska.JPG), [ujęcie od Rynku](https://3.bp.blogspot.com/-cgLg8OkZkLo/VQ8o_wp4ZDI/AAAAAAAAD3Q/1mjYhGX4OK4/s1600/0.JPG), [parter](https://abyfind.pl/ogloszenie/224920-wynajme-lokal-uzytkowy-przy-ul-wekslarskiej-4-w-tarnowie), [widok zimowy](https://images.hive.blog/DQmTGjT8ijTczTT9XvDrWvWGckmoc3eFZhWhMuLQG4wAGcu/IMG_9294-crop.jpg).

- DCF5. Pięć osi piętra z profilowanymi nadokiennikami. Na parterze dwie skrajne witryny, przeszklone wejście i półkoliste nadświetle, ciemna brama w jodełkę i drzwi w kamiennym portalu. Odrębne wnęki, wentylacja przy cokole i wysięgnik. Ścięty narożnik przy Starej i powrót do Zakątka Bibi Sary. Dach nad podwórzem na 30 trójkątach z pomiaru, zachowany obrys i kolizja. Brama zamknięta. Lustrzany układ prawego skrzydła, okna od Starej, oficyna, kominy i szczegóły stolarki są przybliżeniami.
- Po ocenie poprawiono kierunek ścian szczytu i podwórza, prześwit, mocowania rur, zagłębienie drzwi i bramy, progi na spadku, podwójne parapety oraz detal przy bramie. Zestaw weks4 to 10 par i 5 dodatkowych kadrów. We wspólnej scenie weks46 12 widoków, 69 otworów, zero na ścianie granicznej, 9 wejść, 27 trafień, 45 próbek progów i 1329 pozycji kapsuły. Ostatni podgląd trwał 14,98 s. Są to próby statyczne.

## Wydanie Windows i dalsza praca

- 368 testów QA i 6 testów floty, 75 prób startowych bez błędów. Trasa 1431 próbek bez przeszkód, 54 pozycje przejść, 2072 wpisy wejść. Nowe obiekty DC94, DCF4, DCF5 mają łącznie 12 wejść i 1547 pozycji kapsuły. Burek potwierdzony w logu menu z tego samego PCK.
- Podgląd na prawym monitorze trwał 133,51 s, pierwszy kadr po 74,90 s. Brak fokusu w 3952 próbkach. 429 zgodnych par z C143, bez braków i zmiany kamer. Do tego 47 szczegółów i 49 widoków siedmiu obiektów. Niezależna kontrola 96 nowych klatek potwierdza użyteczność bazy. Uzupełnić detal DC37 przy przebudowie, zostawić wcześniejszy kadr z tynkiem.
- Przed oceną DCF4 poprawić oficynę z galerią od Krętej według [zdjęcia na stronie 51](https://www.rpo.malopolska.pl/download/program-regionalny/rewitalizacja/038_Miasto-Tarnow_zalacznik_nr_2.pdf#page=51). Sprawdzić skos ze środka przejścia, ścianę z małymi oknami, kraty oraz galerię z łukiem. Obecne ujęcia pokazują tylko fragment skrzydła.

- Wspólny przebieg dla trzech zmienionych posesji i nowych kamer na przeciwległej pierzei. Odbiór wymaga zgodnych par. Nie zaliczać zdjęć wyjściowych do ocen. Pozostaje 29 PASS i 281 otwartych.
- Dalej D9A4, zachodni fragment od południowej strony Wekslarskiej (nr 9). Potem DC39, DC38 i DC37, w tym wylot Zakątnej. Sprawdzić adresy z obu stron. Nie ponawiać odebranych budynków bez regresji. Zachować każdą z 525 kamer i w kolejnym wydaniu wykorzystać pary DC94, DCF4 i DCF5 do niezależnego odbioru. Płyta Rynku i Ratusz bez zmian.
