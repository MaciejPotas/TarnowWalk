## 2026-12-29 - AT, zamknięcie etapu

[Raport budynków](buildings.html) obejmuje wszystkie 985 wpisów i 972 różne obiekty. Odbiór uzyskało 136 wpisów (134 obiekty). Pozostaje 849 wpisów. Względem AS przybyły trzy odbiory - Katedralna 2, Katedralna 3 i Kaczkowskiego 6. Wersja rozwojowa 6.6.0-dev. Cel pełnej rekonstrukcji miasta pozostaje otwarty.

- Architektura - 205 ocen od 80 punktów, 30 poniżej progu, 750 bez wystarczających zdjęć.
- Wygląd - 200 ocen od 80 punktów, średnia 72,03. Oba progi osiągnęło 171 wpisów. U 35 z nich do pełnego odbioru brakuje potwierdzonych szczegółów lub pomiarów.
- Technika - 949 pozytywnych wyników, 36 do sprawdzenia, 0 jednoznacznych błędów w tej kontroli. W 27 przypadkach brakuje trafień w odcinki ścian. Pozostałe dotyczą kamer, gruntu i wejść.
- Pakiet AT - 5037 kadrów w 17 sektorach i próbie uruchomienia. Zebrano 8357 pomiarów gruntu i 3265 prób ruchu. Część oceny wizualnej wykonano na zestawieniach miniatur. Testy budynków nie zastępują odbioru wszystkich funkcji gry.

Wyniki odnoszą się do dokładnego pakietu AT, przed dołączeniem nowszego testu kamery koła i podświetlenia zegarów z winter. Wariant z obiema zmianami zbudowano i sprawdzono jego zasoby. Nie powtarzano na nim uruchomień silnika. [Opis prób](ITERATIONS.md) i [lista pozostałych prac](NEXT_ACTION.md).

## 2026-12-29 - AS, pełna kontrola

[Otwórz raport](buildings.html). 133 z 985 wpisów przeszły odbiór. Odpowiadają 131 z 972 obiektów. Pozostają 852 wpisy. Względem AR przybyło 7 odbiorów. To Rynek 3, Lwowska twL05, plac Katedralny 6, Koci Zamek, Wałowa 4, Urszulańska 27 i Nowy Świat 3. Wersja robocza, nie wydawać jako finalnej.

Oceny architektury uzyskały 224 wpisy, z czego 197 osiągnęło 80 punktów, a 27 pozostało poniżej progu. Dla 761 nadal brakuje materiału porównawczego. Próg wyglądu osiągnęły 194 wpisy. Oba progi osiągnęło 165. Pozostałe 32 wymagają dalszych dowodów, sprawdzenia pomiarów albo charakterystycznych detali.

Weryfikacja techniczna obejmuje 937 PASS, 47 PENDING i 1 FAIL. Zbyt niskie prawe wejście E01B na skarpie wymaga korekty. Braki w 30 pomiarach ścian i 17 ocenach kadrów lub posadowienia. Podglądy AT nie są podstawą zmiany ocen AS.

## 2026-12-29 - AR, komplet ujęć

[Raport budynków](buildings.html). Wszystkie 985 wpisów, 972 różne obiekty. Pięć nowych ujęć każdego wpisu w jednej wersji gry. Razem 4925 standardowych widoków, 91 dodatkowych i 21 kontrolnych. 922 pozytywnych ocen technicznych, 63 wstrzymane (31 braków pomiaru, 32 problemy z widokami). Wygląd 188 ocen od 80, 797 niższych. Architektura 188 od 80, 25 niższych i 772 bez wystarczających dowodów. Oba progi osiągnęło 157. Po indywidualnym sprawdzeniu 126 wpisów PASS odpowiada 124 budynkom. Brakuje 859 odbiorów. Nie wydawać jako finalnej wersji.

Wobec pierwszej oceny 265 przypadków przybyły dwa przy Krakowskiej oraz dwa ujęte odrębnie obrysy OSM na Wałowej i Krakowskiej. Cofnięto twL05 po uzyskaniu fotografii z ośmioma osiami. Nowy bilans zastępuje częściowe oceny poniżej.

## 2026-12-29 - AR, siedem sektorów

[Raport budynków](buildings.html). Kod 27b55ab, walidator 875d6c8. PCK 22c0c7a84b8d8ff285bcf5ce567e0ce7f40aefe8c18cbac91499de9e4cfc8eb6. Zbadano 265 z 985 wpisów na 1437 ujęciach. 123 pełne odbiory, w AQ było 128. Oceny architektury co najmniej 80 ma 185, 5 jest poniżej progu, dla 75 brakuje dowodów. Próg wyglądu osiągnęły 162, oba progi 154. Kontrola techniczna potwierdziła 250, a 15 czeka na dalsze pomiary. Akceptacja E170 po powtórnym sprawdzeniu. Sześć poprzednich odbiorów wstrzymano po nowych ocenach wyglądu (DB93, DDB2, D8AC, E168, 0F78 i osm-1032365483). W AR nie odtworzono błędu kolizji D718. Sam wygląd nadal poniżej progu. Oceny kolejnych 720 budynków trwają.

Gra w run, odtworzenie z base i qa/export-AR.twd. Pliki robocze i wyniki w folderze projektu, bez kopiowania całych wydań po każdym teście.

## 2026-12-29 - AQ

[Raport budynków](buildings.html). Kod 9a4b27a, PCK c6d895eede7b74942d9477a3124aa13a6bdce532f1641de0b6b026f2636c62b5. Pełne odbiory 128/985, poprzednio 126. Ponownie oceniono 265 budynków, 1437 ujęć. Architektura 183 >=80, 6 poniżej i 76 bez wystarczających dowodów. Wizualnie 175 >=80, oba progi 161. Technicznie 249 PASS, 15 PENDING i 1 FAIL. AQ nie nadaje się do wydania. D718 przy powrocie do D717 ma wadliwą kolizję. 720 wpisów wymaga aktualnych ujęć. Wersja lokalna do odtworzenia z qa/export-AQ.twd i bazy.

Wszystkie dziesięć wcześniej zasłoniętych grup kamer na trasie Bema uzyskało techniczne potwierdzenie. Gotowa witryna Bema 20 ma 85 za architekturę i 88 za wygląd. Nie znamy dokładnego położenia witryny w całej elewacji. D64C uzyskał 82 i 89. Przy nr 16 wystarczająco potwierdzona jest tylko lewa oś. Wstrzymano odbiór. Szkoła przy Kopernika 5 ma 88 i 92. Po ponownej ocenie wizualnej DD4F, E170 i DDC1 mają mniej niż 80.

## 2026-12-29 - AN

[Raport budynków](buildings.html). Kod a41174a. Pakiet 237d3b59c9cf7a625400642a6ac2df9d10774106b7b9591a21757b4f5c4dc617. Potwierdzone 126/985 (AM 120). W bieżącej wersji 265 budynków, 1325 kadrów standardowych, 91 dodatkowych i 21 z testów gry. Architektura 179 ocen >=80, 10 niższych i 76 bez podstaw do oceny. Wizualnie 179 >=80. Oba progi osiągnęło 156 modeli. Technicznie 239 PASS i 26 PENDING. Nowa grupa 47 obiektów od pozycji 772 nie ma jeszcze żadnego pełnego odbioru.

Wersje AN i AM można odtworzyć z lokalnego base oraz qa/export-AN.twd i qa/export-AM.twd. Z powodu braku miejsca stare zdjęcia zastąpiono nowszymi zestawami. Lokalny wykaz qa/retired-preAN.csv zawiera obie sumy SHA-256. W historii pozostają też oceny ze starszych wersji. Do porównań używać najnowszego pełnego zestawu. Nie wszystkie historyczne linki do zdjęć są nadal aktywne.

## 2026-12-29 - AM

[Raport budynków](buildings.html). Kod 9980230. Pakiet 20fdbcb9248577bd4799609f8f3838e32d6f278199897f599845a8986e767961. Potwierdzone 120/985 po kontroli bieżącego eksportu (AL 125). Trzy przeglądy obejmują 218 odrębnych budynków. 170 wyników wizualnych >=80, 178 architektonicznych >=80, oba progi 152. Technicznie 195 PASS i 23 PENDING. Dla 33 budynków wciąż brakuje potwierdzenia architektury. W 767 przypadkach kadry są starsze. Cel otwarty.

Odbiory według tras. Rynek 35, poprawki 38, centrum 11, okolice katedry 7, Krakowska 10, dodatkowa 19. Oceny nie są przenoszone z AL. Gdy dowody pokazują jedynie sąsiedni budynek lub wycinek, wstrzymano odbiór także przy 80 punktach. Ujęcia AM mają tę samą rozdzielczość 1920x1080 i profil najwyższy Forward+, JPEG 0,89 w miejsce 0,94. Porównać jakość na tych samych kadrach. Nie ma podstaw do przypisywania zmiany ocen wyłącznie kompresji.

W archiwum lokalnym qa/export-AM.twd jest odtwarzalna różnica względem base/TarnowWalk.pck. Z folderu TW660 uruchom python -B game/qa/pack_delta.py verify AM, aby sprawdzić pełny SHA-256 przez odtworzenie w pamięci. Polecenie restore AM tworzy nowy plik qa/restored-AM.pck. Potrzeba też qa/probeAM/pck.sha256 i niezmienionego pakietu bazowego. Zachowano wszystkie zaakceptowane zestawy. Wcześniejsze robocze ujęcia bez odbioru zastąpiono po potwierdzeniu pięciu nowszych odpowiedników. Wykaz w archived-retests-AM.txt i qa/superseded-preAM.csv.

## 2026-12-29 - AL

[Raport](buildings.html). Bieżący pakiet 3cf28d17a9fd5a379426e1e5af6fdf54d6e69c981a4630d2feccf7c71e107bf0. Odebrano 125 z 985 wpisów (AK 104). Na 218 budynków 211 osiągnęło 80 punktów wizualnie, 179 architektonicznie, 177 oba progi. Brak wystarczających zdjęć dla 34 budynków. Technicznie 189 PASS i 29 PENDING. Indywidualne decyzje dla 35 budynków w grupie Rynek, 45 w grupie poprawek, 9 w centrum, 10 przy katedrze, 11 na trasie Krakowskiej i 15 na trasie dodatkowej. Pozostałe 767 wpisów ma tylko ujęcia dawniejszych wersji. Na przykład Wałowa 21 ma potwierdzone piętra i zwieńczenie, ale brakuje widoku parteru.

Ukończono 17 scenariuszy gry, 8357 pomiarów gruntu i 3265 przebiegów. Trzy niezależne oceny obejmują 1090 kadrów podstawowych, 91 dodatkowych i 21 kontrolnych. Sprawdzono kompletność mapy i kart wszystkich 985 wpisów w HTML. Całość pozostaje otwarta.

## 2026-12-29 - AK

[Raport](buildings.html). Pakiet bf73e8278639e07497a460c4ae9deac58f73010b008ded8cabd8e109ae9bd252. Odbiór 104/985, poprzednio 68/985. Na 184 odrębne wpisy 168 osiągnęło próg wizualny, 143 architektoniczny i 142 oba progi. Architektura bez wystarczających referencji w 35 przypadkach. Pomiary i przegląd techniczny dały 158 PASS i 26 PENDING. Decyzje indywidualne obejmują [35 na pierwszej trasie](acceptance-RynekAK.json), [42 na drugiej](acceptance-sectorFixAK.json), [8 w centrum](acceptance-sectorCenterAK.json), [9 w rejonie katedry](acceptance-sectorCathedralAK.json) i [10 w grupie Krakowskiej](acceptance-sectorKrakowskaAK.json). 920 ujęć podstawowych, 91 dodatkowych i 21 testowych. Przeszło 27 testów jednostkowych, 17 scenariuszy gry, 8357 pomiarów gruntu oraz 3265 przebiegów. 801 wpisów ma ujęcia wyłącznie w historii, bez przenoszenia ocen na AK.

## 2026-12-29 - AJ

[Raport](buildings.html). Pakiet 1bcb335c6ea248919dc918328d08d4331976b82960cddb6e770c8e531757b368. 68 odebranych wpisów z 985, w tym [34 w centrum](acceptance-RynekAJ.json) i [34 na drugiej trasie](acceptance-sectorFixAJ.json). Oceniono 100 obiektów na 500 ujęciach podstawowych i 91 dodatkowych. 99 spełnia próg wizualny, 94 architektoniczny, 93 oba progi. Technicznie 81 PASS, 18 PENDING i 1 FAIL. Ponadto 21 ujęć testowych i 21 testów jednostkowych, 8357 pomiarów gruntu oraz 3265 przebiegów. Nie przenoszono ocen dawniejszych pakietów do AJ. Pozostałe 885 wpisów mają ujęcia archiwalne.

## 2026-12-29 - AI

[Raport](buildings.html). Pakiet 3c61597a8c9534a6c6e4358782272e9bdd2da9bd60a6e2e3b45d7ed65e353dca. Na 100 budynków 94 osiągnęły próg wizualny, 92 architektoniczny, 89 oba progi. Technicznie 78 PASS, 21 PENDING i 1 FAIL. Odbiór po potwierdzeniu indywidualnych detali ma 63/985 wpisów, w tym [33 centralne](acceptance-RynekAI.json) i [30 na drugiej trasie](acceptance-sectorFixAI.json). 591 kadrów i 21 ujęć testowych. Zaliczone 19 testów, 8357 pomiarów gruntu i 3265 przebiegów. Wszystkie wpisy mają 5 ujęć w historii, pozostałych 885 nie weryfikowano na pakiecie AI.

## 2026-12-29 - AH

[Raport](buildings.html). Pakiet e5ccc67b3124c572bdebb25b27739e4f0e266ff5624afb46e7279b8271d6f298. Spośród 91 budynków na dwóch trasach 86 spełnia próg wizualny, 84 próg architektoniczny, 81 oba minima, 74 otrzymały pozytywną opinię techniczną. Pełny odbiór po sprawdzeniu elementów charakterystycznych ma 55 z 985 wpisów, w tym [33 z trasy centralnej](acceptance-RynekAH.json) oraz [22 z drugiej trasy](acceptance-sectorFixAH.json). Wszystkie 985 wpisów mają po pięć ujęć w historii projektu. Ujęcia z poprzednich pakietów nie potwierdzają stanu AH.

Otwarta weryfikacja prawej części Lwowskiej 14 oraz podziałów lokali na Lwowskiej 1, 2, 5, 6, 8, 10 i 12. D651 ma 72 w audycie architektonicznym. Sześć obiektów bez oceny architektury. Wśród nich D647 jest miejscem po rozbiórce. DD3F ma niepotwierdzone krawędzie 3, 5 i 6.

## 2026-12-29 - AG

[Raport](buildings.html). Pakiet 2ff1f2061f0e86fe2580c186fe9edb78c6ffe26d9724b4d2c424abbcef6102e9. Bieżące ujęcia 91 budynków, 84 z oceną wizualną co najmniej 80, 74 z oboma minimami, 73 z pozytywną kontrolą techniczną, 48 z pełnym odbiorem po rozszerzeniu audytu o 23 obiekty. Szczegóły [Rynek](acceptance-RynekAG.json) i [druga trasa](acceptance-sectorFixAG.json). Zestaw 985 identyfikatorów wymaga dalszej pracy.

Postęp od AF obejmuje cztery nowe przyjęte elewacje Sowińskiego i Bema, odzyskanie pomiarów szkoły przy Kościuszki 9 i odbiór Targowej 12. Nowe ujęcia Żydowskiej 2 uzyskały 78, więc poprzedni odbiór nie przechodzi na AG. Oceniono 455 ujęć oraz 91 dodatkowych. Otwarte m.in. trzy odcinki DD3F, stopień DECF, szyldy i brama na E0D4 oraz napisy E4C0.

## 2026-12-29 - AF

[Raport budynków](buildings.html). Pakiet 4effe4924d73b70432137f758e717d31bd97f9859404f51dcca33425c12388e3. Ponownie sfotografowano 91 z 985 identyfikatorów. 83 osiągnęły minimum wizualne, 49 oba minima, 69 przeszło kontrolę techniczną. Po indywidualnym sprawdzeniu [17 na pierwszej trasie](acceptance-RynekAF.json) i [9 na drugiej](acceptance-sectorFixAF.json) ma odbiór. Ocen z poprzednich pakietów nie dodajemy do tej liczby.

Kościuszki 9 uzyskała 88 i 89, lecz od północy dwa promienie przebiegają ponad niską przybudówką. Sprawdzić grunt. Poprawić DD3F i E9B7. Nie zaliczać wieżowców na Głowackiego do czasu pozyskania zdjęć.

## 2026-12-29 - AE

[Raport budynków](buildings.html). Wszystkie 985 identyfikatorów (972 obrysy po scaleniach) mają historycznie po pięć ujęć na dysku. Dotyczy to różnych pakietów, także odrzuconych. Zestawy sprzed bieżącej wersji mają wyłącznie wartość porównawczą. AE a9745588abcc799730926fd4bec3fc86da66608b2867bdcf494dc3c64960a98a obejmuje 332 identyfikatory i ma 26 pełnych odbiorów. 189 uzyskało minimum wizualne, 286 pozytywny wynik techniczny. Wymagania nadal otwarte.

Zestawy decyzji i skróty ich źródeł zawierają [Rynek](acceptance-RynekAE.json) i [druga seria](acceptance-sectorFixAE.json). Najnowszy pomiar E193 przeszedł. Przy Krótkiej 3 usunięto dwie iglice gruntu. Starsze powtarzające się obrazy RynekAD, smokeAD i yardAE0 zastąpiono indeksami SHA256 po sprawdzeniu kompletu zdjęć w AE.

## 2026-12-29 - AC3 i AD

AC3 ma 22 indywidualne odbiory. AD odrzucono w teście Krasińskiego 4. Raport roboczy [budynków](buildings.html) oznacza odrębnie wyniki poprzednich pakietów. Zdjęcia AD służą do wykrywania błędów. Wersja nie jest gotowa do wydania.

## 2026-12-29 - AB

[Raport](buildings.html) obejmuje 346 identyfikatorów z co najmniej jedną serią zdjęć w historii. W AB są 1040 ujęć 208 budynków oraz 91 dodatkowych ujęć kontrolnych. [Kontrola](evidence-RynekAB.json) potwierdza 985 rekordów, 8357 pomiarów gruntu i 17 prób eksportu. [Wejście Oskara](oskar-AB.json) zostało sprawdzone na trzech torach. Wszystkie dziewięć stopni jest odsłoniętych, podparcie zachowane przez 975 taktów. Nie ma jeszcze pełnego odbioru.

## 2026-12-29 - Z2

295 identyfikatorów ma udokumentowaną serię pięciu ujęć w jednej z dotychczasowych wersji. Bieżące ujęcia i historia są rozdzielone w [raporcie](buildings.html). [Kontrola](evidence-RynekZ2.json) potwierdza 985 rekordów, 8357 pomiarów gruntu i 17 prób działania eksportu. Targowa 12 uzyskała 82 punkty za architekturę i 87 za wygląd. Taras 5 uzyskał 81 i 83, a Taras 5a uzyskał 84 i 82. Brak pełnego odbioru technicznego. W Y2 oceniono wizualnie 206 budynków, z czego 149 uzyskało co najmniej 80. Oceny nie są przenoszone na nową paczkę.

## 2026-12-29 - Y2

[Sprawdzenie paczki](evidence-RynekY2.json) i [testy wejść przy Wielkich Schodach](grand-Y2.json). Wyniki architektoniczne dla nowych fasad wynoszą 87 przy Krótkiej 6 i kolejno 81, 88, 89 i 88 przy Żydowskiej 2, 3, 4 i 5. Na podstawie porównania z fotografiami stwierdzono zbyt wysoką zabudowę przy Targowej 12. Budynek zasłania obie kamienice przy Tarasie. Zestaw X2 zakończył się wynikiem 92/105 ocen wizualnych od 80, 9/21 ocenionych dwiema metodami uzyskało co najmniej 80 w obu kategoriach.

## 2026-12-29 - X2

Poprzednia seria W uzyskała 109/155 ocen wizualnych od 80. W X2 wykonano 525 ujęć podstawowych oraz 91 dodatkowych. [Pomiary](evidence-RynekX2.json) potwierdzają 8357 trafień z 8357, 17 prób funkcjonalnych, 3265 testów ruchu przy elewacjach oraz niezależne testy E191, DECF, DF82 i Rynku 22. Wielkie Schody 1 i 3 uzyskały 85 i 86 wizualnie, Krótka 4 uzyskała 86. Nadal otwarte są [uwagi z pomiaru wejść](grand-X2.md). Pełny odbiór 985 rekordów jest otwarty.

## 2026-12-29 - W

W T zbadano wizualnie 193 rekordy. Próg 80 osiągnęło 147, w tym 28 z 49 na kolejnych ulicach. Trzy kamienice przy Kopernika przekroczyły oba progi. [Dokumentacja zdjęć i ograniczeń](architecture-streetsT.md).

W serii W na 49 porównywalnych obiektów próg wizualny osiągnęło 35. Dodatkowo powstało 250 ujęć kolejnych 50 obiektów. Łącznie serie T i W obejmują 243 różne identyfikatory, a bieżący eksport W ma odrębne wyniki dla 155. [Kontrola](evidence-RynekW.json) obejmuje także wspólną ścianę E190 i E191. Zweryfikowano 90 trafień w obie strony i 18 trafień w niższy fundament oraz odrębny test 108 ściennych i 279 dachowych promieni E191. [Raport](buildings.html) pokazuje historię pod każdym obiektem.

## 2026-12-29 - T

[Raport budynków](buildings.html) obejmuje wszystkie 985 rekordów. Zestaw T ma 193 obiekty po 5 ujęć oraz 91 dodatkowych kadrów. [Wyniki pomiarów](evidence-RynekT.json) i [testy Rynek 22](stairs22-T.json) potwierdzają 6 wejść bez skoku po obu stronach domu, 72 kontrole wysokości, 12 prób poręczy kapsułą oraz 17 prób funkcjonalnych. Wersja R uzyskała 119 ze 144 ocen wizualnych od 80. W T przy Kopernika 4, 6, 8 uzyskano odpowiednio 85, 87 i 86 punktów wizualnych. Wszystkie trzy bryły mają wymiary zgodne z rekordami źródłowymi i kontakt ze ścianą w 27 punktach. Zgodność z pomiarem cyfrowym nie określa dokładności mapy w terenie.

[Zdjęcia i zakres potwierdzenia](streets-references.csv). Nie przenosimy ocen automatycznie na kolejne eksporty. W szczególności wynik ogólnych prób nie przesądza o braku przenikania detali ani o kompletności tekstur.

## 2026-12-29 - R

Seria P po komplecie ocen wizualnych ma 107 ze 144 wyników od 80. Badanie architektoniczne objęło 61 obiektów. Łącznie 48 obiektów osiągnęło oba progi. Odbiór techniczny pozostaje otwarty.

R - wykonano 811 ujęć dla 144 obiektów i ich otoczenia. [Pomiary](evidence-RynekR.json) i [testy Rynek 22](stairs22-R.json) pokazują różnicę między ogólnymi próbami przy fasadzie i szczegółową weryfikacją. Na schodach działają 3 wejścia oraz wszystkie 54 punkty wysokości. Brak kontaktu na dwóch poziomych odcinkach poręczy przy podeście. Trzeba uzupełnić kolizje przed odbiorem.

## 2026-12-29 - Seria lokalna P

[Raport](buildings.html) rozdziela wyniki dla bieżącego eksportu od historii w visual_scores.csv. W N po ocenie trzeciej grupy 43 ze 144 obiektów uzyskały obie oceny od 80. W P wykonano 720 ujęć tych samych 144 obiektów i 91 dodatkowych ujęć kontrolnych. [Testy P](evidence-RynekP.json) obejmują 985 rekordów, 8357 pomiarów gruntu, 17 prób funkcjonalnych, 3265 przebiegów, 9795 testów siatki, 10 przejść i 7 prób kontrolnych przy elewacjach. E191, DECF i DF82 przeszły odrębne testy. Stan odbioru całego miasta pozostaje otwarty.

## 2026-12-29 - Seria lokalna M, N i O

[Raport budynków](buildings.html) pokazuje pomiary i bieżące oceny dla jednego PCK. Wersja N miała 720 podstawowych ujęć dla 144 obiektów i 88 dodatkowych kadrów. Próg wizualny osiągnęło 96 ze 144. W dwóch pierwszych grupach 33 z 88 obiektów osiągnęły obie oceny od 80. Ocena techniczna całego miasta pozostaje otwarta.
Wersja O obejmuje 985 pomiarów obiektów, 8357 punktów gruntu, 17 testów funkcjonalnych, 3265 przebiegów przy elewacjach, 279 prób dachu E191, 108 prób jego ścian i 24 próby DECF. Testy DF82 potwierdzają usunięcie zakłóceń siatki pod schodami. Szczegóły w [wynikach](evidence-RynekO.json). W validation_results.json pole local_building_campaign dotyczy serii lokalnej, a wcześniejsze pola dotyczą historycznej publikacji.
Ujęcia RynekO i districtO obejmują 88 obiektów oraz 91 dodatkowych kadrów. Pracę należy kontynuować na gałęzi work/v660 w projekcie TW660. Wszystkie polecenia wykonujemy z TW660.

## 2026-12-29 - RynekH i RynekL

W H obie oceny osiągnęły 80 dla 24 budynków. W L jest ich 29. Architektura 30/30, wizualnie 53/56. Trzy defekty dotyczą progów E191, wykuszu DAC2 w kadrze kontrolnym i schodów DF82. Dla 26 z 56 brak werdyktu architektonicznego. Obok tego zestawu trwa oddzielna ocena 32 obiektów dzielnicy. Nie przenosić wyników pomiędzy eksportami.
[Weryfikacja L](evidence-RynekL.json) - 985 rekordów, 8357 pomiarów, 17 tras, 3265 prób ruchu, 9795 kontroli siatki. [E191](E191-L.json) - dach i ściany, [DECF](DECF-L.json) - dach. 150 obiektów wymaga rozpoznania w siatkach zbiorczych. Pełny cel pozostaje otwarty.

## 2026-12-29 - RynekG

[Kontrola techniczna](evidence-RynekG.json) obejmuje nowy dach DECF, D8DC i DC6E, TCK, Rynek 3 oraz wystawy na Wałowej, Szerokiej, Wekslarskiej i Goldhammera. Wszystkie 3265 prób ruchu, 17 testów uruchomienia i 8357 pomiarów gruntu bez błędu. Brak flag w pojedynczym przebiegu nie zamyka audytu. E191 wymaga dodatkowego sprawdzenia, ponieważ w oddzielnej próbie DECF brakowało dopasowania jego obrysu.
Weryfikacja przez `python game/qa/buildings.py G 1798530241303929500 52 69`.
Nie przenosić ocen E na nowy eksport. Naprawić kamery w uliczkach przy Rynku 6 i DC6E. Zebrać opinie dla kolejnego eksportu.
Wykorzystane fotografie [TCK](https://tarnow.pl/var/ezwebin_site/storage/images/5/6/1/2/1932165-2-pol-PL/TCK_budynek%20Rynek%205_2022.jpg), [Plac Rybny](https://upload.wikimedia.org/wikipedia/commons/0/01/Tarnow_III.JPG) oraz źródła w [ocenie E](architecture-RynekE.csv).

## 2026-12-29 - lokalna seria RynekE

Bieżące wyniki tej serii znajdują się w [evidence-RynekE.json](evidence-RynekE.json).
Zmieniono pierzeje Rynku, elewacje narożne, Ratusz, oświetlenie witryn, faktury i kolizje.
Eksport odtworzony poleceniem `python game/build660.py base run` z katalogu TW660.
Dane prób są obok repozytorium w qa/RynekE, qa/probeE, qa/smokeE i qa/frontage.
Weryfikacja pakietu i wyników przez `python game/qa/buildings.py E 1798529518838437400 52 62`.
Test fasad używa osobnego eksportu z sondą. Ocena 80 w obu kategoriach nie daje automatycznej akceptacji technicznej.
W kolejnej iteracji sprawdzić DECF, narożnik przy placu Rybnym, wejście do TCK, Rynek 3 i dziewięć niskich ocen obrazu.

## Wcześniejsza kampania - dane historyczne

# Tarnów Walk 3D 6.6.0-dev

Cel aktywny. Brak akceptacji wydania.

- Rejestr roboczy obejmuje 985 obrysów (13 par pokrywa się w obu źródłach) i 318 odcinków. W osobnym pliku pozostają obrysy OSM możliwe do połączenia z budynkami GUGiK.
- Budynki z czterema lub większą liczbą zapisanych kadrów w kampanii 985/985. To liczba plików, bez oceny ich zawartości.
- W badanym eksporcie jest 985 obrysów. Niezależny PASS powiązany z tym eksportem ma 0/985. We wszystkich sprawdzonych wersjach potwierdzono 62 różnych obiektów.
- Test uruchomienia i wyboru lokalizacji w profilu wysokim PASS, 17/17. NVIDIA RTX 500 Ada Generation Laptop GPU forward_plus.
- Grafika w badanym eksporcie. Zaliczone kategorie 0/26. Zarejestrowano 0 ocen z tego pakietu.
- Brak raportu sterowania dla tej wersji źródeł.
- Testy kontrolera na osobnych kompilacjach. Niezależne asercje zaliczone 468, błędne 0. Deweloperskie zaliczone 1206, błędne 0.
- Macierz punktów wejścia i trybów 0/39. Kontrole miejsc postojowych 0/10. Ostatnie wyniki zarejestrowano oddzielnie dla każdej próby.
- Próby tras z ruchem gracza na źródłach pakietu 1798511041449511400 (RUNNING). Zaliczone 97/1482, błędne 0, bez wyniku 1385. Zaliczone w zakończonych przebiegach dla wybranej rewizji 0. Wartości historyczne nie stanowią odbioru bieżącego eksportu.
- Przejścia bez ponownego ustawienia postaci 0/18. Niezależnie ocenionych odcinków 125/318. Zapisano 980 ujęć wzdłuż ulic.
- Geometria badanych odcinków odpowiada trasom w rejestrze.
- Weryfikacja granic kadru, pełny zakres testów i niezależny odbiór końcowy są otwarte.
