# Dziennik prób Mościckiego

## MOS-001 • 60ebc65

Pomiary bazowe i granice opisuje [metryka](REFERENCES.md). Odcinek od Nowego Światu do ul. Krasińskiego ma priorytet. Dalej sektory 2–7 kończą się na węzłach X −612, −819, −1154, −1475, −1797 i przy obu wlotach Hodowlanej. 221 kandydatów, w tym 83 rozpoznane w starych danych. Po dopasowaniu BDOT10k i OSM 204 mają liczbę kondygnacji.

## MOS-002 • 4ba15f4

Próbnik mosjoin buduje cztery bryły przy X −880, moswest pięć przy Hodowlanej. Każdy osobno na lokalnych kaflach. Zastosowano wspólną kolejkę preview z prawym oknem. Niezależny audyt pierwszych 7 kadrów mos-join1 i mos-west1 wykazał brak torów, zachodniego wylotu i niewystarczający test granicy. Seria mos-join2 po naprawie ma 17 punktów fizyki na osi i chodnikach, 3 kadry w 4,758 s. Mos-west2, mos-west3 i mos-west4 korygują wloty, oznakowanie, przejazd i artefakty w śniegu. Ostatnie 4 ujęcia do 7,903 s i 22 pomiary. Recenzent potwierdził szew, do poprawy prześwit słupa przystanku, skrajnia przejazdu, wyspa i oznakowanie. Nie ma odbioru.

Kontrola NumPy obejmuje 3605 próbek, min. zapas na osi 2,317 m, maks. spadek 14,72% w istniejącej części. Zachowano oryginalną bazę terenu i osobne poprawki. Szacowane nachylenie pochodzi z otoczenia budynków, wymagany NMT. D6AD jest istniejącą bryłą, dane GML w shells.json służą tylko lokalnej próbie. DC72 należy do panoramy. 109 nowych brył LoD2 to etap pomiaru ścian i dachów, nie odbiór elewacji.

349 testów QA. Integracja Windows headless mos002, 75 startów i 23 455 węzłów przed zmianami podglądu. Po TW_START END błąd material_get_instance_shader_parameters w sterowniku dummy. Próba niezaliczona jako całość.

## MOS-003 • początek ulicy

Prywatne próby w v660-dev/qa/spot. Recenzent audyt. Pierwsze zdjęcie i długość procesu w sekundach. Osiem ujęć w mos-9b, po siedem w pozostałych. Podejście na osi mierzone w odległościach 0,45, 0,85 i 1,3 m, z kontrolą trafienia w collider drzwi. Kolejność kategorii zgodna z rubryką MOS.

|Próba|Obiekt|Pierwsze / proces|Ocena|Wynik|
|---|---|---|---|---|
|mos-9a|D6AD|8,566 / 9,725|75 (19/15/12/8/7/6/3/2/3)|REWORK. Cokół przecinał drzwi. Poprawić płyciny, rury i fryz.|
|mos-9b|D6AD|5,765 / 6,745|80 (19/16/13/8/8/7/3/2/4)|LOCAL_ACCEPTED. Usunięta kolizja wizualna, podejście 6,45 mm. Do integracji herb, skrzynki i sąsiedztwo.|
|mos-7a|D7D7|8,266 / 10,054|73 (17/15/12/8/7/6/3/2/3)|REWORK. Fałszywe czwarte piętro i boczne drzwi, zanik cokołu. Podejście 11,84 mm.|
|mos-10a|E0D3|5,494 / 6,462|70 (17/14/11/7/7/7/3/2/2)|REWORK. Boczne okna, przeszklony szczyt, styk dachu, oznakowanie i kolizja szyb. Podejście 7,32 mm.|

## MOS-004 i MOS-005 • ponowna kontrola lokalna

Włączono 8357750 z main, zachowując obie grupy próbników. 351 testów Python OK. Na tych samych kadrach z dodatkowymi detalami i osobną grupą sąsiadów sprawdzono 31 obrazów. PCK d9189554. Audytor audyt.

|Próba|Obiekt|Pierwsze / proces|Ocena|Wynik|
|---|---|---|---|---|
|mos-9c|D6AD|6,384 / 7,189|82 (19/16/13/8/8/7/4/3/4)|LOCAL_ACCEPTED. Tarcza i skrzynki poprawione. Sprawdzić ogród, lunetę, treść tablicy i migotanie.|
|mos-7b|D7D7|6,001 / 6,778|82 (19/16/13/9/8/7/3/3/4)|LOCAL_ACCEPTED. Skasowano dodatkową kondygnację, drzwi i okna szczytowe. Do kontroli skrajna krata, antena, rury i schodki na cokole.|
|mos-10b|E0D3|8,719 / 9,709|78 (19/16/11/8/8/7/3/3/3)|REWORK. Przesunięty szczyt i wejście, podział 4+7, fizyczne osłony szyb, boczne ściany, tablice. Dolny napis wychodzi poza ramkę.|
|mos-block1|D7D6, D7D7, D6AD, E0D3|5,411 / 6,217|bez oceny|Siedem kadrów. Sprawdzić sąsiadujące rury na styku pałacu i nr 7, pięć próbek jezdni nie obejmuje progów.|

## MOS-006 • NMT, Hodowlana i nr 10

Wprowadzono wysokości NMT, dwie różne szerokości jezdni Hodowlanej i oddzielny przejazd rowerowy. Próbnik sprawdza także liczby próbek fizyki w obu logach i odrzuca utratę potwierdzenia progu. 351 testów Python OK. Mos-west5 ma 71 próbek i pięć kadrów w 6,692 s, mos-join3 ma 17 i trzy w 6,697 s. Mos-10c ma dziewięć kadrów w 7,885 s. Dolna tablica mieści tekst, poprawiono godła, wymiary, wykończenie ścian i ostatni segment poręczy. Audytor audyt obejrzał całość i sprawdził sumy logów.

E0D3 osiągnął lokalnie 81 (19/16/13/7/8/7/4/3/4). Do poprawy okna połaciowe, plac i odbicia. Szew 86, Hodowlana 72, przejście piesze 82, rowerowe 76, przejazd kolejowy 64. Dla infrastruktury recenzent zastosował roboczą rubrykę po 20 za lokalizację, geometrię, powiązania, oznakowanie z nawierzchnią i testy techniczne. Szczegóły w reviews.json.

## MOS-007 • trzy starty, drzewa i połączenie z miastem

Mos-west6, pięć kadrów w 11,933 s, 71 próbek wysokości i 270 prób prześwitu kapsuły w obu kierunkach na dwóch chodnikach po odsunięciu rogatki i masztu. Nadal wymaga ponownej oceny. Na podstawie nalotu i OSM dodano [78 drzew](references/drzewa.md).

W pierwszej integracji mos007 cztery punkty E0CF/3/3 naruszały chroniony profil. Zawężenie placu PSSE i nowa kontrola przed Godotem odtworzyły zgodność 69 punktów. W mos007b po ostatnim starcie wystąpił błąd zwalniania materiału także na GPU. W mos007c ograniczono zmianę materiału starszych kafli do obszaru przecięcia, zdjęto nadpisanie przed zwalnianiem i zastosowano osobny materiał tynku. Oba procesy zakończyły się bez błędów. Windows EXE d34d36f3be1a6c49c56525ae86469b92e4f417ddf0b43cf00dd80c385c4b0562, PCK 96db2be2b8df2b5a5c67bbe95695247cc8c13c40c4611a317d624a1b736f5595. Drugie zbudowanie z tych samych źródeł dało identyczne pliki. 352 testy Python.

Headless sprawdził 84 starty. Próba trzech linii po 1822 punkty bez braku podłoża i przeszkód na wys. 0,76 m. Jest to pomiar promieniami, wymagane przejazdy kontrolerami. GPU 6 startów, 15/15 pieszych i 2/2 auta w symulacji centrum. Gotowość po 65,588 s wobec bazowych 55,327 s. 23 957 węzłów przed zmianami podglądu wobec 22 307. Proces 76,069 s, dodatkowo kolejka 20,437 s, 674 próbki prawego okna, bez fokusu. Pomiar chwilowy w menu, wartości pamięci statycznej silnika zwróciły zero. Wymagany osobny pomiar RAM i stabilny przebieg wydajnościowy.

|Start|FPS|Czas procesu klatki ms|Wywołania rysowania|Prymitywy|VRAM w bajtach|
|---|---:|---:|---:|---:|---:|
|25|30|59,327|2623|4360311|2883130256|
|26|30|59,327|602|448567|2883349280|
|27|28|57,181|114|120146|2883349280|

Brak przyznanych końcowych PASS. Kontrola widoku wschodniego z auta przy Hodowlanej ujawnia puste ściany i brak wyposażenia działek. Wymagana rekonstrukcja indywidualna.

## MOS-009 • ruch lokalny

Pierwszy kadr mos-life1 pokazał osobę bez podłoża przy granicy próby. Przed przyjściem na przejście piesi oczekują teraz na wysokości chodnika. W mos-life2 audyt potwierdził ruch i oparcie pięciu aktorów, ale wskazał skok szerokości chodnika, kierunek osoby na zebrze i zbyt krótką próbę. W mos-life3 dodano płynne przejścia szerokości, ograniczenie przemieszczenia, test odległości od podłoża do 4 cm i korektę kierunku. Wykrywanie nadjeżdżającego auta gracza zależy od prędkości i wektora ruchu. Każda próba ma cztery kadry. Przygotowana lokalnie scena mos-cross1 to węzeł 42, pasy z OSM i trzy kamery. Headless przez 1620 kroków po 1/60 s, jedno przejście, 195 ograniczeń prędkości w krokach symulacji, odstęp minimalny 1,681 m od prostokąta pojazdu, zatrzymanie i ponowne ruszenie. Kadry po 285 krokach. W mos009b przez 27 s zwykłej symulacji przy starcie 26 ruszyły obie grupy pieszych i obie kolejki aut. Jedna osoba czekała przy przystanku, ukończono dwa przejścia, bez wymuszenia hamowania. 84 starty headless i trzy linie po 1822 próbki.

Ponowny audyt mos-west6 wykazał usunięcie kolizji na południowym chodniku. PKP 76 (20/16/12/11/17) REWORK. Bez zmian dla pozostałych trzech elementów skrzyżowania. Nowy materiał porównawczy w [karcie przejazdu](references/skrzyzowania.md).

## MOS-010 • przejazd 115 i próby ruchu

Ostatnia pełna integracja mos009b. Windows GPU uzyskał 6 startów, gotowość 57,102 s wobec bazowych 55,327 s. Kolejka 44,297 s poza procesem 66,936 s. Starty 25–27 dały 30/26/26 FPS, 2680/631/126 wywołań rysowania i 4432115/450565/162204 prymitywów. To krótkie pomiary startowe. Trzeba jeszcze zbadać całą trasę.

Po mos-cross1 poprawiono szerokość wlotu Pułaskiego zgodnie z ortofotomapą GUGiK (EPSG:2180, 641306.71,240024.35 do 641426.71,240144.35). Dodano trzeci pas i skos, oznakowanie oraz próby obu kierunków oddzielnie. W mos-cross2 przez 1620 kroków oba auta zatrzymały się przed pasami i ruszyły po przejściu pieszego. Najmniejszy zapas do zebry w bezruchu 0,632 m. Pieszy miał minimum 2,651 m do obrysu pojazdu. 163 kroki ograniczania prędkości. Trzy zdjęcia po 405 krokach, gdy oba auta stały. W mos-life4 cztery kadry po korekcie chodnika.

Audyt mos-rail1 i mos-west7 znalazł rogatkę w osi drzwi (79, urządzenia 74, przejazd 77, płyty 85). W mos-rail2 i mos-west8 poprawiono powłokę drzwi i przesunięto napęd o 85 cm. Dodano sworznie i szacowany przebieg przewodów. Zweryfikowano 8 + 5 ujęć, PCK 20d244c4. Przesunięcie kapsuły o promieniu 38 cm na odcinku od 0,50 do 4,70 m od drzwi, 28 próbek. Różnica wysokości przy podejściu do 109 mm. 270 prób na chodnikach oraz 71 próbek terenu. Audyt przyznał budynkowi 84, urządzeniom 81, płytom 85 i przejazdowi 82, wyłącznie lokalnie. Brakuje izolatorów i pełnego otoczenia. Widoczność przewodów do sprawdzenia w ruchu. Historia i uwagi szczegółowe w reviews.json. Przeszły 352 testy i 3605 próbek profilu.

## MOS-011 • zgodność z W660C122

Włączono f61fd76 do gałęzi Mościckiego, obie sceny używają build_rows dla obiektów z tej samej ewidencji. Poprawne 292 zasoby, 357 testów, 3605 próbek i powtórzony test geometrii E0D3 mos-10d. Wszystkie publiczne sumy plików dystrybucji wciąż opisują wersję główną W660C122. Audyt b0e94dd przyznał przejściu Pułaskiego 82 lokalnie, przystankowi 02 tylko 62. Do odtworzenia [wiata](https://www.openstreetmap.org/way/1523677710) i [wyposażenie](https://www.openstreetmap.org/node/4958532749). Należy poprawić zatrzymanie przed linią również w kolejce. Po poszerzeniu jezdni kontrolować szerokość testowego chodnika.

## MOS-012 • KANA, Mościckiego 12

W mos-12b audyt wykrył trzeci rząd okien na zachodnim szczycie i asfalt sięgający ściany. E0CF 76. W mos-12c po korekcie 83, a w mos-12d 84. Połączenie lokalne z D6AD, D7D7 i E0D3 sprawdzono w mos-group2 oraz ponownie w mos-group4. Pierwsza próba ujawniła skarpę z dawnego modelu miasta nachodzącą na drzwi. Zastosowano NMT i zachowano oryginalną weryfikację wejść przed zmianą rzędnych. Po korekcie progu E0CF/3/3 oraz dodaniu ogrodzenia mos-12f i mos-group5 z tym samym PCK f24bda60 przeszły próby 7 ścian, 80 przesunięć kapsuły przed fasadami, 160 na trasie podwórzem od ulicy i 15 promieni przy wejściu. Maksymalna różnica 59,5 mm. Audyt mos-12f potwierdził 86 i lokalne połączenie w mos-group5. Każda próba budynku ma 8 renderów, grupy 7. Kontrola danych obejmuje 82 dodatkowe punkty na kostce i rzędne dziedzińca. 357 testów poprawnych. Ujęcie grupy nie obejmuje całego kwartału. Pozostaje weryfikacja historycznego wejścia, tablic, połaci i parkingu.

Próby techniczne bez renderów. mos-12a i mos-group1 ujawniły błędną przewidywaną liczbę próbek osi. mos-group3 wywołał walidację nasypu przy hotelu poza lokalną sceną. Ograniczono scenę do korekty NMT z potwierdzeniem pełnego pokrycia obu progów, pełna gra wykonuje też kontrolę nasypu. mos-12e to dodatkowa weryfikacja geometrii przed testem drogi dojścia.

## MOS-013 • W660C123

Włączono 889cb18 ze zmianami Wałowej 47 i dodatkowymi testami szczytów. Wspólny runner zachowuje wszystkie lokalne próby. Przeszło 357 testów, 3605 próbek i powtórka geometrii KANY mos-12g.

## MOS-014 • przystanki Mościckiego 02 i 03

Przy Pułaskiego po 62 w mos-life4 odtworzono [wiatę 4,30 × 1,42 m](https://www.openstreetmap.org/way/1523677710) i [wyposażenie](https://www.openstreetmap.org/node/4958532749). Kolorystyka 02 szacowana. Rolnicza, T44, osobny wpis wg [relacji IKC i pomiarów](references/ulica.md). W obu przypadkach szyby, rama, ławka, gablota, łukowy dach, pole ostrzegawcze i betonowa zatoka. Układ graficzny rozkładu jest przybliżony. Dwie kolejne serie po 7 ujęć na przystanek. Oceny mos-life5 78, mos-03a 74. W drugim przebiegu skorygowano kontrast, usunięto wystające pręty i fałszywy krawężnik przy zatoce. Audyt przyznał w mos-life6 85, mos-03b 87, oba lokalnie. Wspólne PCK 365d7c46, źródła 7130d7fe.

Przy każdej z dwóch wiat zweryfikowano kapsułą dwa odcinki po 10 m przed i za konstrukcją, 200 przesunięć na rzeczywistych torach pieszych i jedno miejsce oczekującej osoby. Przez 75 kroków pieszy nr 0 przemieścił się o 1,273 i 1,338 m, auto nr 0 o 4,336 i 4,339 m. Kontrola Python sprawdza ciągłość jezdni w 33 przekrojach. Przeszło 357 testów. Wymagane dalsze badania mijania, dojścia do rozkładu i ruchu gracza, szczególnie po zmianie przebiegu chodników w pobliżu zatok i wlotu Pułaskiego. Otwarte lampa i drzewo, linie zatok, trawniki i detal gablot.

## MOS-015 • Pułaskiego i próby kontrolerów

Próby mos-cross3 i mos-back1, po trzy kadry i 1620 kroków fizyki. Oba auta ustąpiły w każdej próbie i ruszyły po zejściu pieszego. Najmniejszy odstęp od krawędzi zebry 1,717 m oraz 1,865 m. Pieszy względem obrysów aut co najmniej 3,805 i 2,923 m. N9249063048 lokalnie 84/100. N1838930836 pozostaje otwarte. [Ortofotomapa](https://mapy.geoportal.gov.pl/wss/service/PZGIK/ORTO/WMS/StandardResolution?SERVICE=WMS&VERSION=1.1.1&REQUEST=GetMap&LAYERS=Raster&STYLES=&SRS=EPSG:2180&BBOX=641357.71,240069.35,641392.71,240104.35&WIDTH=1000&HEIGHT=1000&FORMAT=image/jpeg) wskazuje linię przerywaną przy X −794,3 oraz wysięgnik przy X −805,0. Wymaga poprawy oznakowania i kontroli przednich naroży pojazdów w kolejce.

Próby Windows w oddzielnych katalogach, bez renderowania. W każdej ustawiano pozycję gracza tylko na początku trasy. Przejazdy korzystają ze zwykłego wejścia sterowania i fizyki. Piesi oraz pojazdy AI wyłączone w trakcie długiej próby geometrii. Ślad co sekundę, zdarzenia i pozycja końcowa w Startup/mos-tour.json. Odcinek samochodowy między węzłami 8 a 80 obejmuje wspólną część dwukierunkową. Odcinki skrajne i ruch poprzeczny pozostają do sprawdzenia.

- mos015 wykazało zatrzymania na aucie, krawężniku, słupku przystanku 01 i przeszkodach dla deski. Obydwa przejazdy samochodem po 1577 m bez kolizji.
- mos015b po odsunięciu ruchu od słupków 01 i 06 oba spacery północne dotarły do końca. Na południu zbyt szeroki łuk prowadził w ścianę istniejącej zabudowy.
- mos015c po korekcie szerokości i przesunięciu auta przy Hodowlanej deska przejechała oba odcinki, z jednym kontaktem na kierunek. mos015d zarejestrowało dokładne miejsca przy X −178,76 i −258,11. Dodatkowo wykryto zapas mniejszy od promienia 38 cm przy D-6 oraz dwa poziomy asfaltu przy początku trasy. Test rozpoznaje podparcie stopy w granicach kroku do 19 cm, sprawdza też kolizję całej kapsuły nad podłożem.
- W mos015c wszystkie cztery trasy piesze i dwie samochodowe osiągnęły cel. mos015e zweryfikowało korektę przy D-6 i podparcie na asfalcie. Każda z trzech tras po 1822 próbki bez kolizji. Deska po korekcie czasu przytrzymania skoku 1782,42 i 1787,18 m, bez uderzeń i resetowania. Dalsza część pełnej powtórki trwa. Przeszły 362 testy i 3605 próbek profilu.

## MOS-016 • powtórka tras i W660C124

Walidator qa/moscickiego/tour.py sprawdził osiem pełnych zapisów mos015e z 187da31. Od centrum na południowym chodniku 1787,13 m, powrót 1787,19 m, na północnym 1782,42 i 1782,50 m. Deska 1782,42 i 1787,18 m, samochód 1577,21 i 1577,17 m. Zero kontaktów zarejestrowanych przez kontroler jazdy i zero resetów. Maksymalne odchylenie poprzeczne 0,299 m. Próba geometrii bez ruchu AI.

Włączono 92bff3b i 305feca. Uruchomiono mos-16a i mos-16b z kontrolą przejścia Pułaskiego oraz dostępu przy Bramie Pilzneńskiej. Przeszły 363 testy. Nowa kompilacja Windows mos016. 84 starty headless i 6 z renderowaniem, zero błędów. Włączony ruch przy przystanku 02, oba kierunki ruchu samochodów i pieszych, jedna osoba czekająca, dwa przejścia w 27 s. Powtórzone trzy trasy kapsuły po 1822 próbki. GPU 68,66 s w izolacji, bez przejęcia fokusu. Gotowość po 58,93 s, 30/27/27 FPS w trzech ujęciach menu, do 2,89 GB pamięci wideo i 24678 węzłów. Pojedyncze próbki nie wystarczają do oceny płynności jazdy. Start Pułaskiego wymaga zmiany orientacji, obecnie wiata pozostaje za graczem. W kadrach przy Pułaskiego i Hodowlanej widoczne nieopracowane ściany, luki w pierzejach i na horyzoncie.

## MOS-017 • wcześniejsze odmowy i zmiana obrysu przy nr 55

Wcześniejszy stan atlasu liczył tylko nowe oceny. Włączono wyniki poprzedniego przeglądu 83 budynków ze wspólnego rejestru miasta, z zachowaniem uwag i wyższego z progów. Dla 73 obiektów trwa odmowa do czasu nowej oceny. Cztery odbiory lokalne po poprawkach nie zamykają odbioru zintegrowanego. Za nr 55 pominięto DF0E w geometrii po porównaniu [WFS i NMPT](references/egib.md). Ślad pozostaje w inwentaryzacji do ponownej kontroli z otoczeniem.

## MOS-018 • dziedziniec przy Mościckiego 12

[EGiB, skan i zdjęcia](references/dachy.md) potwierdzają tylko mały budynek z tyłu. W czterech lokalnych próbach mos-112a do d wykonano po dziewięć ujęć. Usunięto przenikanie okna E0D1, skorygowano obróbkę i styk cokołu. Rzut 16,9616 m², wysokości 2,628–3,050 m. Zmierzony w skanie spadek względny przeniesiono na rzędne NMT w lokalnym układzie gry. Zmiana wysokości na dwóch metrach z 28–30 do 3 cm. Dziewięć próbek fizyki odchyla się od modelowanej płaszczyzny o maks. 1,9 mm. Otwarty dziedziniec potwierdza 36 promieni, ścianę i ogrodzenie 54. Na chodniku dodatkowo dwa krańce i 96 odcinków przesunięcia kapsuły. Powtórzono testy wejść E0CF. Przeszły 363 testy.

Wyniki audytu dla a, b i d. Ogrodzenie 76, 79, 83 lokalnie. Brązowe tło siatki nadal wymaga lepszego odniesienia do żywopłotu. 112_BUD 46, 50, 51 roboczo. Otwory, wykończenie i funkcja nieustalone, potrzebny kadr od strony podwórka. Lokalizacja i geometria sprawdzone niezależnie z wykorzystaniem 307 odbić laserowych.

## MOS-019 • przychodnia Mościckiego 14 i Malczewskiego

Punkt wyjścia e5cf838. [Zdjęcia i dane wysokościowe](references/starowolskiego.md). Próby mos-14a i b wykazały błąd skryptu i zbyt stromy uskok chodnika, który zatrzymywał kapsułę. Dopasowano teren do NMT po stronie przychodni i usunięto nadmiarowy pas asfaltu. W próbach c, d, f i h audytor przyznał kolejno 73, 79, 84 i 85. Wersja e służyła kontroli zdobień. Skorygowano położenie pilastrów i rur, szyld ulicy, numer, zwieńczenia, klimatyzatory, fronton nad bocznym balkonem i wysokość bryły. Po obniżeniu dachu o 62 cm próba g wykryła niski prześwit kratki przy końcu ulicy. W h wysokość każdej kraty ogranicza najwyższa z trzech próbek chodnika.

W mos-14h 14 ujęć, 256 pomiarów ścian i podłoża, 256 przemieszczeń kapsuły, 31 mm różnicy przy progu, kalenica 23,25 m nad nim. Testy sąsiedztwa mos-112e/f/g po dziewięć ujęć, powtórzone testy kolizji, bramy KANY i dziedzińca. Kontrola 3605 próbek dróg i 363 testy jednostkowe bez błędów. Weryfikacja miejska czeka na szerszą grupę. Otwarte są rzeczywisty układ przyziemia, stolarka wejścia i drzwi od dziedzińca. Nazwa ulicy przy długim balkonie to Malczewskiego. Ulica Starowolskiego biegnie po przeciwnej stronie Mościckiego.

## MOS-020 • Mościckiego 13 / Starowolskiego 2

Od fc178dd. [Skan i fotografia](references/starowolskiego.md). 221 indywidualnych kart, w tym 175 bez ujęcia elewacji. Próby mos-13a i b przerwane przed renderowaniem z powodu konfliktów nazw. W mos-13c, d i e po 13 widoków. Audyt c 80, e 85. Przełamano obie połacie nad gzymsem w siatce pomiarowej, poprawiono śnieg i usunięto trójkąt wystający na styku z nr 15. Zmieniono węższą oś, osłonę i anteny, usunięto drugą rurę. Sprawdzono rzeczywiste transformacje pięciu szyb w partii przed scaleniem, wierzchołki na styku pięciu płyt L, wysokość nad chodnikiem 26,45 m oraz 256 przekrojów ściana–podłoże i 256 prześwitów. W mos-bend1 siedem ujęć z D7F4, DB29, E013 i DF80. Widać nieopracowane ściany sąsiadów i niedokończony wlot Starowolskiego. Powtórzyć po zmianie kamienic i chodników. Testy dotyczą jednej linii ruchu na odcinku każdej ściany. Nie potwierdzają szerokości całego przejścia przez narożnik ani wejścia. Przeszły 363 testy i 3605 próbek dróg.

## MOS-021 • Mościckiego 15

Od a339fad. [Karta NID i skan](references/nid.md), [uzupełnienia](references/uzupelnienia.md). Siedem osi, zamknięte rolety i metalowe obróbki, próg szacowany pod pierwszym zielonym panelem. W mos-15a/b po 10 zdjęć, w c/d po 12. Audyt a 83, c 86, d 87. Skorygowano tynk szczytu, wysokości i drobne elementy rolet, czapki kominów i krawędzie wylotów. Lamele i żebra blachy przy nr 13 mają zacienienie zależne od rozmiaru piksela. Po zamianie współrzędnych atlasu UV na położenie lokalne uzyskano pełną liczbę podziałów i ograniczono morę. Sąsiednie kadry nie zastępują próby ruchu w mieście.

W mos-row1 i 2 skrajny promień pomiarowy trafiał przed koniec ściany. W mos-row3/4/5 przesunięto początek o 46 cm w głąb wjazdu. Zmierzono 20 przekrojów (minimum 2,838 m) i od początku wjazdu 64 przesunięcia obwiedni 1,86 × 1,52 × 4,27 m na wprost. Dół obwiedni 31,4 cm nad gruntem. Sprawdzić skręt i prześwit dla kół po modelowaniu nr 17. W row5 dziewięć kadrów i brak przejęcia fokusu przez grę. Audyt potwierdził styk DB29 z E012. Próg 57 mm różnicy przy podejściu, dach 8,81 m nad nim. Testy ścian i podłoża w 128 miejscach, 128 odcinków prześwitu. Wszystkie 363 testy i 3605 próbek dróg przeszły. Atlas ma dodatkowe filtry i siedem planów. Sprawdzono logikę wyboru 221 kart budynków, 91 północnych i 130 południowych, a także obecność 477 kadrów.

## MOS-022 • włączenie W660C125 do gałęzi Mościckiego

Na bazie 7ce6933 uwzględniono 24886b3 i 931306a. Zachowano oba zakresy testów, oryginalną geometrię Żydowskiej 22 i poprawki Bramy Pilzneńskiej. Ogród i przejazd kolejowy mają odrębne warunki w shaderze nawierzchni. Sumy wydanej paczki nadal odnoszą się do W660C125. Po połączeniu 302 poprawne zasoby, 364 testy i 3605 próbek dróg. Headless mos-22garden, mos-22mosrail, mos-22mosrow bez błędu. Próby potwierdzają również ściany, dostęp, położenie pięciu szyb i ciągłość wjazdu. Zmiany wspólnego bootstrapu wymagają nowego uruchomienia Windows.

## MOS-023 • próba Windows po integracji i widok Pułaskiego

Od fb39531. Zmieniono położenie i kierunek startu 26, aby pokazać wiatę i znak po prawej od panelu. Nowe wydanie mos023 w izolacji. 84 starty bez obrazu oraz 6 z obrazem bez błędu. 3 × 1822 próbki tras, zero luk i zgłoszeń. Przy przystanku przez 27 s symulacji dwa kierunki ruchu samochodów i pieszych, jeden pasażer i jedno ukończone przejście. W trzech kadrach menu Mościckiego 30/29/29 FPS, 120–6587 wywołań rysowania, 176918–10666562 prymitywów, do 2,90 GB pamięci wideo i 24872 węzłów. Gotowość po 60,982 s, najdłuższe opóźnienie podczas ładowania 2567 ms. Cała próba GPU 70,73 s, 612 próbek na prawym ekranie, bez aktywacji i zmian fokusu. Pojedyncze próbki menu nie mierzą płynności jazdy. Nadal widoczne nieopracowane ściany i luki przy obu zachodnich startach.

Druga kompilacja do mos023-repro z tego samego zestawu 302 zasobów. SHA-256 obu PCK C997DE0A5C63B2775F3A5A89DC4FB35F2FF33AC8D71357F8CF9B281614E59A33. EXE D34D36F3BE1A6C49C56525AE86469B92E4F417DDF0B43CF00DD80C385C4B0562. Zachowano logi i repozytorium źródłowe. Powtórzone 364 testy i próbkowanie 3605 punktów. Rozszerzenie tras samochodu wymaga uwzględnienia jednokierunkowych odcinków. Na fragmencie 80–82 kierunek dozwolony prowadzi do centrum.

## MOS-024 • kierunki, zatrzymania i zachodni łącznik

Od d1e628e. [Pomiary jezdni, kierunki i źródła](references/jezdnie.md). Dojazd przez węzły 0–74 i Szujskiego do 82–87. Powrót 87–82–80–6 ze skrętem na Sowińskiego. Na końcu brak dalszego ciągu do 0 dla samochodu. Przy Pułaskiego odsunięto początek od krawężnika o 74 cm. W mos024a powrót zablokowany przy 51,87 m przez Car_12_5. Auto przeniesiono na południowy wjazd za wlotem Hodowlanej. Położenie na wjeździe to wybór dla gry, nie informacja o wyznaczonym miejscu parkingowym. Zmieniono też tor względem pasów i dodano zatrzymania na Krasińskiego.

W mos024b 8/8 tras, trzy zestawy po 1822 pomiary, bez kontaktów, odzyskań i luk. Auto 1844,05 i 1751,72 m, zatrzymania 3 i 2 po 60 taktów przy prędkości poniżej 0,025 m/s, zapas przodu 0,779–0,830 m do linii wzdłuż toru. Deska 1782,44 i 1787,19 m, odpowiednio 3 i 4 skoki. Pieszo 1787,13 i 1782,42 m na zachód oraz 1787,19 i 1782,53 m na wschód. Walidator wymaga teraz także kolejności przejazdu, początku, końca, postoju i punktów drogi. Dla wcześniejszych prób obowiązuje walidator ich własnej rewizji. Próba izoluje geometrię. Nie obejmuje reakcji kierowcy na światła ani pierwszeństwa w obecności AI.

Lokalne próby po 120 pomiarów. W mos-fork1 droga kończyła się za wcześnie, w mos-fork2 przejście było zbyt krótkie. W mos-fork3 poszerzono przejście, dodano azyl, znaki i skośne zakończenie linii. W mos-fork4 zmieniono południowy wlot, oznakowanie i pasy. W mos-fork5 przesunięto B-2 o 55 cm z krawędzi klina. 384 ruchy kapsuły, 200 przesunięć bryły 1,94 × 1,56 × 4,76 m, 13 ujęć na prawym monitorze bez przejęcia fokusu. Na zmierzonych torach 4974 punkty pod kołami, maksymalne nachylenie 7,96%, minimalny zapas 0,461 m. Kontrola mos-west9 i mos-rail3 z pierwszej paczki bez widocznej regresji w 13 ujęciach. 365 testów. Weryfikacja lokalna dotyczy przejazdu i przejścia, oddzielnie pozostaje otoczenie, drzewa i architektura.

Audyt łącznika 63, 73, 85. Akceptacja dotyczy manewru i oznakowania. W mos024c po dodaniu azylu oba przejazdy i pięć zatrzymań ponownie poprawne. Próbę rozpoczęto przed przesunięciem B-2. Obwiednia ma spód 26 cm nad gruntem i nie wykrywa niskiego krawężnika. Sprawdzić też wschodni pas Szujskiego. Poza zakresem oceny pozostały końcówki wlotów, załamania krawężnika, otoczenie zatoki Szujskiego 07, trasa rowerowa i zieleń.

## MOS-025 • zgodność z W660C126

Do 57eff0e włączono 403c715 z main. Zachowano obie listy scen i testów oraz istniejące skróty opublikowanej paczki W660C125. 304 zasoby, 366 testów, 3605 pomiarów osi oraz 4974 pod kołami. Niezależne próby headless kreta10, weks19, garden, mosfork i mosrow bez błędu. Aktualizacja dotyka wspólnego kodu ścian i testów. Następna integracja Windows po narożniku 16.

## MOS-026 • Mościckiego 16 i Malczewskiego

Baza 48079b9. [NID i ALS](references/nid.md), [uzupełnienia z czterech nalotów](references/wschod2.md). Dom z 1938 r. z loggiami wyciętymi w narożniku. Wersja mos-16c zatrzymana w headless przez konflikt nazwy z klasą bazową. Po poprawce mos-16d uzyskał 78. W e i f usunięto luki okapu, dodano kolizję stopnia i wyposażenie dachu. W g po usunięciu automatycznych drzwi ze szczytu i poprawie pokrycia blachą ocena 86. W grupie h i i wynik nieważny z powodu kadrów w murze sąsiedniego domu. Kamery ustawione na chodniku i przy osi drogi. W j pomost wysunięty przed drugi komin. Czternaście podpór osadzono 34–36 mm w połaci, doprecyzowano pozycje kominów i dziesięciu okien. Na chodniku usunięto dawny pas asfaltu i poprawiono przejście. Próby mos-16j/k po 12 kadrów. Recenzent potwierdził 89/100 dla nr 16 i 83/100 dla styku sześciu budynków. Ocena styku nie zastępuje indywidualnej oceny domu nr 18 ani pozostałych fasad.

W obu próbach kalenica +14,42 m względem podejścia, stopień +0,142 m, dojście 0,061 m, 256 pomiarów ścian i 256 prześwitów, łuk 48 kroków. W grupie dodatkowo 32 promienie przez ścianę wspólną na jednej wysokości i 64 przesunięcia kapsuły wzdłuż chodnika przy nr 18. Do sprawdzenia biały pasek na cokole, wyposażenie narożnika i odnoga Starowolskiego. Zachować jeden komin na styku z DF7E. Atlas ma 387 pozycji, potwierdzono wybór 221 kart budynków i dostępność 617 obrazów.

Powtórka mos024c po dodaniu azylu zakończona na wszystkich ośmiu trasach bez kolizji i odzyskań. W teście 84 startów mos026 odległość 72,38 m między startem 27 a autem po zmianie postoju spowodowała błąd. Start przeniesiono na chodnik 1020116967. Rozpoznawanie nazwy ulicy obejmuje zachodni wlot 833077265, zachowując promień 12 m od osi, 16 m dla zmiany środka transportu oraz początkowe i końcowe węzły trasy. Osobna kontrola odległości do węzła 87 i odsunięcia od pasów.

Po korekcie mos026b uruchomiono 84 starty headless i 6 z obrazem bez błędu. Trasowanie 3 × 1822, brak luk i zgłoszeń. Przy Pułaskiego obserwowano ruch w obu kierunkach, pasażera i ukończone przejście. W trzech kadrach menu Mościckiego 30/30/29 FPS, 2096–6590 wywołań rysowania, 3912592–10434828 prymitywów, do 2,903 GB pamięci wideo i 24923 węzłów. Pojedyncza próbka czasu procesu w 27 sięga 65 ms. Gotowość po 46,721 s, przerwa maks. 1001 ms. Próba 56,33 s, 441 próbek na prawym monitorze, bez zmiany fokusu. Porównanie 15 par obrazów z mos023. Poza zaplanowanymi zmianami ujęć 26 i 27 średnia różnica kanału do 1,49/255, poniżej 1% pikseli różnicy przekraczającej 25. Na 27 widać przejazd, częściowo zasłonięty wlot Hodowlanej i nieukończoną zabudowę. Do poprawy kąt widoku przy odbiorze skrzyżowania. Próba nie zastępuje testu płynności jazdy.

366 testów. W dwóch kompilacjach 305 zasobów, identyczne SHA-256 PCK 2A6D1E2E054B792266288EAACBB92235AC87E57CB728EBC54B9297FF99B0CFC6 oraz EXE D34D36F3BE1A6C49C56525AE86469B92E4F417DDF0B43CF00DD80C385C4B0562.

## MOS-027 • Starowolskiego 2a i ciągłość z nr 13

Baza 8dfe2e9. [Elewacja, balkony i lukarny](references/wschod2.md), [przekroje skanów i kominy](references/wschod3.md). W zakresie widocznym z Mościckiego przedłużono fragment jezdni i dodano pas postoju równoległego 1144163878. Wspólna wysokość odniesienia z E012. Cztery balkony na osi s ≈ 10,6 m i cztery lukarny. Pomiary wyznaczają położenie otworów, wygląd stolarki i krat oparto częściowo na sąsiednim skrzydle. Brakuje danych pod balkonami. Okna w tym miejscu nie należy traktować jako rozstrzygnięcia co do lokalizacji wejścia.

Pierwsza wersja mos-2a1 uzyskała 75. W 2a2 nieprawidłowy zakres zmiennej w próbie uskoku. W 2a3 test wysokości wykrył pominięcie 72 mm w korekcie terenu. W 2a4 i mos-star1 zrównano wysokości ze skanem i zawinięto cokół. Ocena 79 z powodu szczeliny do 63 cm pod wspólnym kominem. W 2a5 konflikt nazwy zmiennej w teście. Po korekcie 2a6, 13f i star2 dały 82 i 85. Wydłużono trzon w dół o 1 m, sprawdzono jego cztery narożniki, dodano kominy na E012 i ujednolicono blachę. Na szwie przy kalenicy wychodził nad połać prostokąt tynku. Cofnięto go pod zmierzoną powierzchnię. W mos-2a7, mos-13g i mos-star3 otrzymano 83 i 85. Recenzent porównał po 35 obrazów obu serii, w tym 21 identycznych, i sprawdził zmienione kadry.

Wysokości z siatki E013 nad chodnikiem wynoszą 20,255 / 22,359 / 22,895 m przy celach 20,28 / 22,36 / 22,90 m. Test objął cztery płyty, cztery szyby lukarn, 192 próby ścian i 192 chodnika, dodatkowy promień na uskoku. Na E012 odpowiednio pięć połączeń płyt, pięć szyb, 256 i 256 pomiarów oraz +26,450 m. W grupie sześć budynków, w tym E011. Kadr podwórza nie potwierdza dojścia. DA5F pochodzi z oryginalnego kafla i wymaga sprawdzenia w mieście.

W mos-13h i mos-star4 kadr 13-flue potwierdził obrócenie trzonu wzdłuż szczytu DB29. Odległość trzonu 52,9 mm, czapy 9,9 mm do granicy. Ocena 86 dla E012, bez regresji E013 w grupie. W 27 kadrach ostatniej pary 19 identycznych i osiem nowych lub zmienionych. Pomiary komina objęły 60 punktów ALS, 58 w obrysie czapy. Odbiory lokalne nie obejmują całego dziedzińca ani wydania. Próby mos026b do uzupełnienia o kontrolę postoju 25 na krawężniku, wyruszenie od Hodowlanej oraz widoczność wlotu za menu.

## MOS-028 • Wąska i współdzielone testy

Baza 0df89d0. Włączono 3bb0630 z W660C129, zachowując obie listy scen testowych i rozdzielenie źródeł od archiwalnych sum wydania. Próby mos-merge28a i b sprawdziły Wąską z czterema oficynami i grupę przy Starowolskiego. Dziewięć oraz trzynaście obrazów. Wszystkie trzynaście na Starowolskiego identyczne bajtowo z mos-star4. Sprawdzono 307 zasobów i 367 testów. Atlas 387 kart i 742 lokalne kadry. Test zintegrowany przewidziany po pracach nad miejscami startu.

## MOS-029 • Postój i wyruszenie w trzech punktach

Baza 0314f09. [Położenie samochodów i linii](references/jezdnie.md), [pomiary zabudowy od nr 17](references/zachod1.md). W mos029a koła prawe i lewe stały na różnych powierzchniach, przechył ok. 5,96°. Zmiana pięciu siatek kafla Krakowskiej, ich kształtów kolizji i materiału pasa. Korekta położenia samochodu, startu przy znaku przystanku 02 i kierunku spojrzenia na Hodowlanej. W izolacji mos-25b ocena 68 z powodu braku materiałów, w mos-25c z mos029b ocena 78 przed domknięciem krawędzi. W mos-25d promień sięgał za blisko innego naroża. W mos-25e i f zmniejszono zasięg do 8 mm w każdą stronę, przy tolerancji 3 mm. W mos-25f poprawiono położenie oznakowania. Niezależne 85 dla pasa po 10 kadrach. Kontrola czterech kół, przechył ok. 0,68°, 644 próby gruntu, 362 przesunięcia wzdłuż t=4,76 m i 128 kontroli czterech pionowych domknięć. W mos-25g ustalono położenie dwóch kolejnych uskoków starej warstwy pod nr 4.

W mos029c kontrolery przebyły 14 304,37 m bez kontaktów ani przywracania postaci. Pieszo 1787,11 i 1782,44 m na zachód oraz 1787,17 i 1782,53 m w kierunku powrotnym po obu stronach. Auto 1844,05 i 1751,42 m z respektowaniem odcinków jednokierunkowych i pięcioma zatrzymaniami. Powrót do węzła 6, bez jazdy pod prąd do 0. Deska 1782,48 i 1787,18 m, odpowiednio 3 i 4 wspomagane skoki. Próba długodystansowa bez ruchu AI. Próby startowe i kontrola ruchu są oddzielne. Żadna z tych prób nie potwierdza pełnego wizualnego odbioru chodników.

Powtarzalny build Windows mos029c, PCK df82ec0417b867031fdd84f1d8f29313fab37776cbbdec20f8fcad366b77d80e, EXE d34d36f3be1a6c49c56525ae86469b92e4f417ddf0b43cf00dd80c385c4b0562. Dziewięć prób startów 25–27 dało 220,04 m bez incydentów. Maksymalne odchylenie od osi testu 0,691 m. Macierz 84 startów, test integracji ruchu, 3 × 1822 stacji i 6 prób graficznych bez błędów. W podglądzie po załadowaniu 50,273 s, najdłuższa przerwa 1205 ms. W trzech nowych widokach chwilowo po 29 kl./s, pamięć wideo do 2,91 GB, do 6604 wywołań rysowania i 10,73 mln prymitywów. To nie jest pomiar płynności spaceru. Launcher potwierdził prawy monitor w 452 próbkach i brak przejęcia fokusu. 308 zasobów, 368 testów, 388 kart atlasu i 766 ujęć.

## MOS-030 • Wschodni koniec postoju przy nr 4

Baza 1135f91. Współrzędne z zachowanych trójkątów krakowska.glb. Domknięcie obu prześwitów widocznych w mos-25f. W kierunku wschodnim od C dodano dwa odcinki po 50 mm wysokości do [−184,3763,63,08395], od D jeden wysokości 53 mm do [−187,30855,63,91195]. Bez zmiany górnych powierzchni. W mos-25h 224 poprzeczne promienie, 362 przesunięcia kapsuły, 644 próby gruntu, jedenaście ujęć w tym nowe bay-corner. Położenie kół bez zmian. 368 testów.

Niezależna ocena pasa wzrosła z 85 do 87. Zgodność trzech nowych krawędzi do 0,05 mm i wcześniejszych czterech do 0,07 mm. Dalsza para krawędzi w kierunku centrum do weryfikacji przy następnym teście grupowym. W mos029c był poprzedni stan z czterema domknięciami.

## MOS-031 • Wspólne testy Wekslarskiej i Mościckiego

Baza bd5b6db. Włączono c458b05 z zachowaniem manifestu źródeł i archiwalnych sum W660C129. W lokalnym teście mos-merge31a sprawdzono Wekslarską 17/19 na ośmiu ujęciach. Jedenaście ujęć mos-merge31b spod nr 4–8 identycznych bajtowo z mos-25h. 309 zasobów i 368 testów.

Niezależna kontrola 15 zdjęć i czterech logów mos029c potwierdza testy startów z MOS-029. W punkcie 26 po 1620 klatkach ruch na dwóch pasach, piesi w obu kierunkach, jedna osoba czekała i jedna przeszła. Brak hamowań w tej próbie. Wymaga sprawdzenia ustępowanie, w tle 26 i 27 widoczne nieukończone budynki, w 25 śnieg słabo przepuszcza oznakowanie.

## MOS-032 • Mościckiego 8, D760

Baza 09e390b. [Zdjęcia, odwzorowanie perspektywy i przekroje ALS](references/start2.md). Stary dach i ściany z krakowska.glb. Zachowano wszystkie 14 trójkątów dachu z osobnym wykończeniem, wycofano trzy z 35 trójkątów ścian razem z odpowiadającymi im kolizjami. Zastąpiła je ściana z głęboką wnęką. Poprzedni generator pomija dwa długie boki. Nowy front ma dwa poziomy otworów, siedem osi, obramienia schodkowe, dwie linie ząbków, jasne pilastry, rynny, pokrywy i autorską uproszczoną ilustrację na tablicy. Widoczny na zdjęciu autobus zasłania drzwi. Kształt skrzydła przyjęty z uwzględnieniem cofnięcia w skanie. Gzyms przy dawnej rzędnej dachu. Uskok całej wysokości między dwoma krańcami chodnika wynosi w kaflu 0,78 m, w ALS 1,24 m. Dla cokołu i parapetów zachowano wspólny poziom względem środka frontu. Parapety na +1,94 i +5,29 m względem przeniesionej bazy, czyli o 0,44 m niżej niż przy odniesieniu do dziedzińca zamiast ulicy. Różnica przy końcach do ok. 0,25 m. Zmianę spadku trzeba rozważyć przy styku całego odcinka.

W mos-8a pomiar podłoża, pierwsze porównanie mos-8b 77/100. W mos-8c próba pomocniczego CharacterBody3D z funkcją _walk_step z gry po obniżeniu obu stopni. Próg pokonany na s 2,41 / 2,60 / 2,79 m. Szerokość sprawdzanej kapsuły 62 cm, wysokość 179 cm. W mos-8d zmiana najwyższego punktu po dodaniu czap wymagała aktualizacji oczekiwań walidatora. W mos-8e po trzynastu kadrach 81. W mos-8f pomiar geometrii podwórza, w mos-8g czternaście ujęć łącznie z mocowaniami przewodów. Próba izolowana nie obejmuje tarasu, sąsiedniej restauracji i ogrodzenia. Obraz jej podłoża ograniczony jest do fragmentu potrzebnego do sprawdzenia wejścia od ulicy.

Niezależna ocena mos-8g wynosi 86. Po 580 próbach głębokości, 290 przesunięciach na chodniku i dziewięciu pomiarach podpór trzy wejścia na stopnie zakończone tuż przed skrzydłem. Wysokości pierwszego stopnia w badanych przekrojach 150–171 mm i drugiego 186 mm. Otwory 2, 4 i 7 od tyłu są długimi przeszkleniami. Dostęp niepotwierdzony. Poziomy do sprawdzenia przy styku z nr 6 według odczytu recenzenta z ALS 2025 od [−254,65, 53,25]. Taras zachodni ok. 207,48–207,50 m, s ≈ 4,5–12 i głębokość do 5,4 m. Stopnie po zachodniej stronie s ≈ 3–4,5. Wąski podest do s ≈ 16,3 na głębokość ok. 1 m. Taras wschodni ok. 207,62–207,68 m od s ≈ 16,5. Sprawdzić stopniowanie i wysięg do 6 m pod kątem widoczności. Zestaw 310 zasobów i 368 testów, 814 kadrów w atlasie.

## MOS-033 • Bima i sprawdzanie wejść

Baza f3b072a. Zmiany do 887022c z W660C132 i archiwalnym wykazem plików W660C131. Przy scaleniu zachowano osobne ustawienie terenu dla Mościckiego, przywracanie danych po wygenerowaniu otoczenia Bimy i obie grupy kamer. 311 zasobów, 369 testów. W próbach mos-merge33a, b i c uzyskano odpowiednio dziesięć kadrów Bimy, osiem Wekslarskiej oraz czternaście nr 8. Pomiary podejścia do trzech wejść Wekslarskiej. Wszystkie czternaście zdjęć D760 identycznych bajtowo z mos-8g. Przed kolejną integracją dostosować zapisy wejść z fronts.gd i rail.gd do wspólnego pomiaru środka drzwi, sprawdzić użycie w trybie inspekcji.

## MOS-034 • Podejścia i próg

Baza b618012. Rejestr wejść dla inspekcji przechowuje środek, normalną, oś i wysokość. W mos-entrya0 brakowało odcinka chodnika za PSSE. Dodano do próby trójkąt ze starszej warstwy sidewalk650_4 według mos-entryscan1. W mos-entrya3 po teście schodów pozostawała kapsuła, która przesłaniała pomiary. Teraz czekamy na usunięcie ciała z fizyki. W mos-entryb0–3 audyt potwierdził identyczność 108 par pomiarów przy 36 wejściach w mieście i lokalnie. Odchyłka powrotu do 0,123 mm. Wśród nich 8 indywidualnych drzwi z kontrolą nazwy kolizji, kąta, środka i wysokości.

Windows mos034a, tryb --qa-startup --historic --inspect --mos-check --mos-access. 84 starty headless i sześć GPU, brak błędów. Pomiar 2073 wpisów nie oznacza dostępności wszystkich przejść. Przy E5C0 sprawdzić koniec podejścia 1,22 m, przy E022 przesłonięcie przez E0D3 na 118 mm. W grupie KANY porównanie z mos-group5 ujawniło obniżenie gzymsu o ok. 21 cm i schowanie górnej krawędzi wschodniego cokołu do 8 cm. Poprzednia ocena 86 dotyczy mos-12f. Konieczna powtórka po korekcie. W trzech pozostałych grupach brak widocznej regresji w 35 kadrach. 369 testów. Ponowne złożenie z 312 zasobów dało ten sam EXE d34d36f3 i PCK 1e881a3ea66bfd9d5b4255a611825ace07baf0085059fcef681a4da47e40ff9b. Uzupełniono [pomiary czterech fasad](references/fronty3.md).

## MOS-035 • KANA, uskok cokołu

Baza 10152d4. W mos-12scan pomiar z fizyki przy wschodniej ścianie od −10,247 do −10,380 m, przy ulicy od −10,407 do −11,044 m na d = 0,295 m. W starym modelu próg cokołu −10,327 m. Mediana narożników była wrażliwa na korekty placu. Budynek względem wschodniego końca chodnika ustawiono z ALS. Różnica skanu względem LoD2 +0,169 m. Baza po dopasowaniu 203,809 m przy poziomie ulicy 204,171 m. Gzyms 213,179 m. Na [zdjęciu KANY](https://kana.pl/wp-content/themes/kana/assets/img/place_map.png) są dwa wyraźne uskoki od wjazdu. Dalszy podział na froncie dopasowano do spadku i ryzalitu, wysokości przybliżone.

W mos-12step1 najniższe odsłonięcie ok. 15 cm. W mos-12step2 między podkładami pozostawała przerwa 83 mm. W mos-12step3 wszystkie podkłady zaczynają się 4 cm w ścianie. Pobrano krawędzie poziomych trójkątów z gotowej siatki, po 40 stanowisk pomiarowych dla każdego z dwóch boków. Wysokości nad powierzchnią z fizyki 217–408 mm od strony placu, 274–520 mm od ulicy. Próg od tyłu bez zmiany. Sprawdzono w trzech scenach z widokami letnimi i zimowymi, w tym 11 ujęć KANY, 7 grupy i 9 podwórza. Ocena niezależna opisana w rejestrze. 369 testów.

## MOS-036 • Mościckiego 6, Soprano i ściana szczytowa nr 8

Baza 5245ecb. [Zdjęcia i położenie witryn](references/start2.md), [okna piętra](references/wschod3.md) oraz [dach i dalsze pomiary](references/fronty4.md). Pierwsza wycinka mos-6a nie odtwarzała kolorów GLB, obserwacja nieważna dla oceny. W mos-6b odtworzono pigment i materiały pokoi. Zastosowano oryginalną bazę oraz korektę zatoki. Przebudowa zachowuje siedem pomieszczeń górnych i cztery dolne z przypisaniami UV. Wymieniono bonie, ramy, okucia i osprzęt. Usunięto niepotwierdzoną nazwę piekarni. Otwór przy s=3,635 m jest oszacowaniem ze skanu. Układ skrzydeł bramy i elementy za kratami interpretowane. Zamiast rozwiniętej markizy przyjęto krótkie złożone osłony jak w pomiarze wysunięcia. Odtworzono drewnianą tablicę, płycinę, uchwyt, wycieraczkę, gabloty i podwieszenie bocznego szyldu. Stoliki, wzór logo, kartki menu i stopień otwarcia bramy są przybliżone.

W mos-6c audyt 77. Widoczne szpary i mocowania urwane przed ścianą. W mos-6d pierwsze próby z boku bramy wykazały brak fizycznego podparcia ościeży. W mos-6e po korekcie 21 pomiarów bramy. W mos-6f wpis 84, pozostał prześwit ok. 5 mm. W mos-6g wynik 85, poprawione domknięcie i kominy. Wspólny kadr mos-68a potwierdził wolny koniec przewodu. Po dodaniu kolanka w mos-6h wszystkie cztery podstawy na połaciach. Z oryginału ponownie użyto 19 trójkątów dachu na 20 narożnikach. Wpusty i rury umieszczono według lokalnych współrzędnych skanu. Progi na dziewięciu przekrojach 56–81 mm, 360 trafień w 90 przekrojach fasady, 180 przesunięć kapsuły, 12 prób występów. Różnica spadku chodnika ok. 0,60 m względem skanu 2025 pozostaje otwarta w kontekście całej pierzei.

D760 w mos-68b miał niewidoczny od zewnątrz tył łącznika. W mos-68c wycofano dodatkową osłonę i wydzielono 10 oryginalnych trójkątów. W razie potrzeby odwracamy ich zwrot ku zewnętrznej stronie, zarówno dla grafiki, jak i dla fizyki. Audyt mos-68c z 11 kadrami, mos-8join2 z 14 oraz mos-6h z 17 kadrami potwierdził po 86/100 dla obu frontów i styku. Wciąż do weryfikacji tarasy, wschodnie wejście nr 6, tylne otwory i kontekst całego kwartału.

W mos036a pełna inspekcja wykazała 10 bezpośrednich trafień z 11 przy E0D4. W starszej warstwie fizyki przed bramą pozostała okładzina lime650_499. Do sceny próbnej dodano również kolizje warstw lime i brick. Po usunięciu odpowiednio 30 i 82 trójkątów fizyki dawnych boni oraz dwóch trójkątów ściany, próba mos-68e zachowuje identyczny obraz z mos-68c w 11 ujęciach. W pełnym Windows mos036b, tryb --tw-probe --expanded --inspect --mos-access, na 985 parcelach zbadano m.in. komplet 11/11 E0D4, 11/11 D760 i 10/10 E4BF, bez uwag w tych trzech wpisach. Na froncie E0D4 zamiast trafienia w pustą oś obrysu wymagany jest profil wnęki w 21 punktach. Na zapleczu nr 8 zwrot sprawdzono 24 pomiarami od strony dziedzińca. Wartości dla drzwi i bramy równe próbie lokalnej. Łącznie 2074 wpisy dojść. Testy Python 369, test placu obejmuje 133 poprawne kontakty, zestaw 312 zasobów. Sprawdzenie podejść w całym mieście nie jest oceną całych 985 budynków.

Porównanie pełnych inspekcji mos034a i mos036b potwierdziło ten sam zbiór bezpośrednich trafień, podpór gruntu, krawędzi bez potwierdzenia i uwag na każdej z 985 parcel. Dawny test_lwowska.check_plan w obu próbach sygnalizuje 6/7 w twL02 na krawędzi 6. Nowszy test qa/lw_front.py w obu potwierdza trzy wejścia w dziewięciu pomiarach oraz cofnięcie bramy o 1,294 m. Różnica wymaga uzgodnienia z QA centrum. Testów Lwowskiej nie zmieniano. Atlas z 1005 kadrami, w tym 51 kart z informacjami o widocznych fragmentach elewacji.

## MOS-037 • Integracja Żydowskiej

Baza 3c8ef9d i zmiany main do f627e2c. Przywracanie 314 zasobów, 371 testów. Wspólne sceny styljoin i florencejoin dały 7 i 11 kadrów w mos-merge37a i mos-merge37b. W mos-merge37c wszystkie 11 kadrów pary nr 6 i 8 identyczne bajtowo z mos-68e. Pomiary podejść, osadzenia bramy i tyłu łącznika spełniają warunki grupy. Archiwalna lista plików z W660C134.

## MOS-038 • Mościckiego 4, obie wnęki wejściowe i szczyt nad Soprano

[Pomiary](references/naroznik4.md), [uzupełnienie z wnętrza restauracji](references/styki.md). Kadr z drugiej strony placu wyjaśnił podziały okien, położenie tablicy, reklamę w wykuszu i dwa oddzielne otwory w szczycie. Z zestawienia z lokalnym katalogiem wynika nazwa BOTTI. Nie przypisujemy do sklepu konkretnych drzwi. Układ półek i asortyment są interpretacją. Bez fotografii i danych kontaktowych w zasobach gry.

- W mos-4a recenzent wskazał uszkodzone litery, złą oś, brak kutych owali, brak ceglanego szczytu i odstającą listwę. W mos-4probe2 wykrył prześwit przy lukarnie. W mos-4b stwierdził wspólną wysokość górnych powierzchni progu i podkładu oraz resztki dawnych ościeżnic. W mos-4c oba problemy zniknęły. W mos-4d poprawiono numer, podziały kwater, wysokość drzwi i szyldów, w mos-4f gzyms pod wykuszem i ekspozycję. W mos-4g pozostały trzy potwierdzone jednostki klimatyzacji. W mos-4h dwie oddzielne owalne wnęki z pionowymi słupkami, krótsza rynna i osobny gzyms. Oceny i uwagi w reviews.json.
- Wspólny tile.gd obsługuje podział współdzielonych siatek nr 4 i 6. Na nr 4 zachowano 17 trójkątów dachu i współrzędne tekstur 24 przeszkleń, w tym 3 od zaplecza. Wycofano z kolizji 4 trójkąty ściany, 282 wyprawy, 12 starego komina i 562 kolejnej warstwy elewacyjnej. Ostatnia warstwa pojawiła się w protokole pełnego miasta mos038a. Uzupełniono próbkę lokalną o jej fizykę. Wnęki pięter modelowane wizualnie, fizyka dojść dotyczy parteru.
- Próba bay4 obejmuje 455 promieni na pięciu wysokościach, 182 ruchy kapsuły, sześć pomiarów stopni 69–81 mm oraz sześć podejść z move_and_slide i _walk_step po 41 taktów. Wspólny bay468 dodaje trzy podejścia do nr 8 i kontrole ścian obu sąsiadów. W mos-468a wyczerpano limit klatek przed rejestracją wyników. Próbę headless zsynchronizowano z fizyką przy 60 Hz. W mos-468b widoki zimowe, w mos-468c wariant dzienny bez śniegu na nawierzchni. Oba zestawy po 12 kadrów. Poza granicą wycinka widać fragmenty sąsiadów, dziedziniec wymaga sprawdzenia w pełnym mieście.

mos-4i, 24 kadry oraz mos-468d, 12 kadrów. QA utrzymało lokalnie 91/100 dla nr 4 po korekcie boku frontonu i wystaw oraz po 86 dla nr 6 i 8. Zostaje wspólny szew z E4BE i przejście pod boczną reklamą. Odtworzenie 316 zasobów, 371 testów. Inspekcja mos038b po mos-4h objęła 985 parcel i 2075 wpisów dostępu. Zbiory usterek podparcia i krawędzi bez zmian względem mos036b, w tym wcześniejsza rozbieżność kontroli twL02. Powtórzyć build po aktualizacji z main.

## MOS-039 · wspólna próba po integracji 8af5938

Na branchu Mościckiego uwzględniono Żydowską 16 i 12. Zachowano bazę plików W660C134 zgodnie z manifestem W660C136. Sprawdzono 318 zasobów i 371 testów. QA sprawdziło 30 kadrów i 310 rekordów pomiarowych w mos-merge39a/b/c. Wszystkie zgodne z bazami, w tym 12/12 z mos-468d.

Windows mos039a, dwie kompilacje zgodne bajtowo. SHA256 PCK 197e8fb5e09634ea5214c36ef66c3870a982e2a843f5e991b251a80ff5936f04, EXE d34d36f3be1a6c49c56525ae86469b92e4f417ddf0b43cf00dd80c385c4b0562. 84 próby startu headless, test podejść, 3 × 1822 próbki tras bez braków i usterek. 6 startów GPU bez błędów i zmian fokusu. Starty 25/26/27 dały 30/30/27 kl./s oraz 2763/6611/4046 wywołań rysowania w podglądzie, pamięć wideo do 2,93 GB. Są to pojedyncze próbki podczas startów, wydajność w ruchu wymaga oddzielnej próby.

## MOS-040 · Sowińskiego 2, D7D4

[Trzy ściany, fronton i dach](references/naroznik4.md), [podwórze i sąsiedzi](references/partery2.md). Stan wyjściowy mos-sow0 miał pięć osi od Sowińskiego i wejście w złej osi. QA oceniło go na 48/100. Teraz sześć osi M, jedna K i cztery S z osobnymi wejściami w M2 i S3. Poprzeczny uskok 19 cm, ornamenty, bonie, naczółki, kuta balustrada i jedenaście tralek. Historyczna reklama Violinex i parasol z fotografii. Parasol jest widoczny latem. Pozostawiono dwie niepotwierdzone elewacje podwórza do sprawdzenia, bez odtwarzania zmyślonych okien na zachodnim szczycie.

Zachowano siedemnaście trójkątów dachu, dodano 1,285 m do ich rzędnych i przedłużono ściany boczne do nowych krawędzi. Osiem ściennych trójkątów wymieniono również w fizyce. Przebudowa wymagała sprawdzania dziedziczenia skryptów z podkatalogów. W mos-sow4 QA przyznało 75, wykryto 28 cm prześwitu w szczycie. W mos-sow5 po uszczelnieniu 78, w mos-sow6 po obrocie trzonów i nadświetlu 81. W mos-sow8 po korekcie zachodniego komina i przejść po łuku 83. W mos-sow9 rozszerzono wycinek terenu o dwa płaty od wschodu. W mos-sow10 zamocowano rozety i zmierzono cofnięcie krat.

Wycinek i miasto mają zgodne podparcie obu drzwi. W mos040a nazwy płatów różniły się przy tym samym poziomie. Od mos040b identyczna siatka. Poziom chodnika S nadal rośnie o 0,878 m zamiast opadać o 0,579 m w ALS. Z tego powodu otwór S3 jest niższy niż w rzeczywistości. Zbadać zmianę nachylenia razem z jezdnią, wlotem i wejściami D7D3. Nie jest to odbiór skrzyżowania.

W mos040b 8/9 bezpośrednich kontaktów D7D4, krata cofnięta na 195 mm poza odcinkiem ±176 mm. Zamiast zwiększać tolerancję, kontrola profilu wymaga siedemdziesięciu trafień z dokładnością 2 mm, w tym we właściwe kraty. W mos040c 9/9 i brak zmian w zbiorze usterek, niezweryfikowanych krawędzi, kontaktów i podparć na 985 parcelach względem mos038b. Nadal wcześniejsze twL02 6/7 w check_plan, kontrola trzech wejść lw_front przechodzi. Łącznie 2073 wpisy dostępu po dodaniu dwóch D7D4 i zmianach Żydowskiej. Lokalnie i w mieście 549 trafień, 366 przesunięć kapsuły, 64 ruchy po łukach w obu kierunkach. Progi 64–88 mm. Lokalnie dodatkowo 6 podejść po 41 klatek kontrolera. Powtórzenie mos-468e zgodne bajtowo w 12/12 z mos-468d. Odtworzono 318 zasobów, przeszło 371 testów.

QA podtrzymało lokalne 83/100 w mos-sow10. Osiem zmienionych ujęć względem mos-sow9 pokazuje wyłącznie drut na balustradzie. Spośród 70 pomiarów cofnięcia 21 trafia w kraty, 39 w pozostałe fragmenty uskoku i 10 w wyższe w planie skrajne pola.

## MOS-041 · skwer Starej Synagogi z main

Włączono 413872f do brancha rekonstrukcji. Odtworzono 319 zasobów, 372 testy przeszły. Połączony wycinek lanepair, 9 widoków w mos-merge41a. W mos-merge41b ponownie testy obu wejść D7D4, profilu krat i skrętów. Wszystkie 24 widoki w obu sezonach zgodne bajtowo z mos-sow10. Kolejna praca obejmuje Krakowską 13 i jej styk z Mościckiego 4.

## MOS-042 · Krakowska 13 i styk z Mościckiego 4

- Poprzedni stan eb16ebb. [Karta i pomiary](references/krakowska13.md). Dawne 81 nie przeszło do bieżącego odbioru. mos-kr0, 6, 7, 9 i 10 oceniał audyt. Wyniki 47 → 73 → 79 → 85 → 85 lokalnie. Odpowiednio 24, 24, 30, 31 i 33 ujęcia. Naprawiono rozdarcie korpusu, ślepe okna, połączenie z apteką oraz odwrócone nachylenie świetlika. Odrębne witryny, wnęki, wejścia, hełm, lukarny i dwa wykusze. Zdjęcia opisują różne lata, wnętrza są interpretacją.
- Zostają 33 trójkąty z 31 węzłami dachu. Usunięcie starych trójkątów warunkowane liczebnością każdej z 13 grup oraz 1834 trójkątów kolizji. Różnicę 1 cm na styku dachów zamyka obróbka. W mos-kr10 zerowy prześwit przy aptece od frontu, reszta połaci E4C0 poza zakresem. Sprawdzić również podwórze i połączenie z kominem w mieście.
- mos-kr10 i mos042c. 848 promieni, 424 przesunięcia kapsuły wzdłuż ścian, 144 na zakrętach i szwie nr 4. 26 okien po dwie próby przesłonięcia. Dla wpuszczonych drzwi przy kontroli krawędzi 5 wymagane 48 bezpośrednich trafień w obie wnęki i ościeża, bez zmiany tolerancji reszty miasta. Progi 59–94 mm. Dodatkowo lokalnie 9 prób dojścia kontrolerem i 3 × 3 próby wejść. Na łączeniu chodników przy wieży łatka ok. 0,039 m², pięć punktów wewnątrz i sześć wokół. Pozostaje widoczna różnica faktury. Sprawdzić rzędne całego wlotu z ALS.
- Pełna inspekcja Windows mos042c z --tw-probe --expanded --inspect --mos-access. 12/12 dla E4BE, 985 parcel porównanych do mos040c. Stary test planu Lwowskiej zgłasza jak wcześniej twL02 6/7, test szczegółowy lw_front potwierdza 9 pomiarów i wnękę 1,294 m. Regresja obrazów mos-kr11 i 12. Wszystkie 24 ujęcia D7D4 i 12 grupy 4–8 identyczne bajtowo z mos-sow10 i mos-468e. Bez końcowego PASS.
- [Zachód](references/zachod2.md). Dodatkowe pomiary dla dziewięciu budynków, trzy karty ze zdjęciem lub identyfikacją warunkową. Przy 88 i 90 cztery rzędy mieszkań z pomiaru, wartość 5 w danych źródłowych pozostawiono do wyjaśnienia. Atlas 388 rekordów, 1535 kadrów. Kolejna synchronizacja z e84ed6b przed D7D3.

## MOS-043 · połączenie z e84ed6b

Po ecf3240 włączono W660C138 z Żydowską 8 oraz placem Rybnym. Pozostawiono rozszerzony wycinek terenu heritage i precyzyjne siatki dla Mościckiego. 322 źródła, 372 testy, próby tras i podłoża bez błędów. mos-merge43a 17 widoków z kontrolą wejść i wystawy, mos-merge43b 33 ujęcia identyczne z mos-kr10. Atlas i oceny bez zmian.

Windows mos043a. Dwie kompilacje z 1748 zasobami i 323 nadpisaniami dały identyczne EXE i PCK. SHA256 pakietu 2B3F7CE69625392330A2FF8CCF08124B7C2032275FBAC4E54E067A0461B38C79. Bez renderowania 84 starty i kontrola zarejestrowanych wejść, 3 × 1822 próbki tras bez luk. Osobna próba --historic-physics zakończona z zerem błędów. Dla Żydowskiej 8 i placu Rybnego 23 otwory, 4 drzwi, 12 dojść, 20 pomiarów progów, 575 prób kapsuły, z czego 87 na schodach. Sam menu.log nie zawiera ścieżek TW_Z8_FOOT, potrzebny physics.log.

Podgląd 384 × 216 po prawej bez przejęcia fokusu. Starty 6/6, odczyty 31, 26 i 26 FPS dla 25–27, maksymalna odczytana pamięć wideo 2,95 GB. Gotowość po 47,919 s, maksymalny odstęp raportowania 1030 ms. To próbki z menu, płynność dłuższej przejażdżki pozostaje do sprawdzenia. Kolejne D7D3 i korekta profilu D7D4. Dane NMT dostępne również dla wschodniej części.

## MOS-044 · profil Sowińskiego 2–4 i dojazd

- Poprzedni commit 8d77894. [Karta pomiarowa wlotów](references/wloty1.md). Łasuch w mos-la2, 13 ujęć, ocena zastanej ściany 35/100. Pięć okien, jedna czytelna kondygnacja, brak drzwi. Zidentyfikowano 26 trójkątów na 18 węzłach D7D3. Następny etap to obie kondygnacje, parter z szyldem i dachem na wspólnym poziomie z nr 2. Drugi daszek jest potwierdzony skanem, funkcja otworu pozostaje niepewna.
- Osobna korekta 2870 wierzchołków publicznych. Odtworzenie wraz z pozostałymi warstwami przez python -B qa/moscickiego/terrain.py z plikiem nmt.tiff z metryki. Model wysokości na początku ulicy ma przesunięcie +1,46 m względem przekrojów ALS. Zachowano je przy powiązaniu z istniejącą jezdnią i gzymsem nr 2, odtworzono spadek ku północy. 648 próbek chodnika, limit nachylenia 9,8%, zachowane granice starszych korekt. W mos-la4 początkowe dwa metry osiągały 12,14%, w mos-la8 wygładzono przejście. Dwa podesty od podwórza wyrównane miejscowo.
- mos044a i b wykazały ponowne pojawienie się drzwi w ścianie wspólnej D724/2/3 z D9A3 po zmianie wysokości otworu. Zmierzono środek i rozmiar, odświeżono tylko ten wpis w closed_doors.gd. mos044c potwierdza zasłonięcie D9A3. Kontakty, podłoże i lista problemów 985 parcel takie jak w mos042c. Kontrola wejść i 372 testy poprawne. Osobne historyczne funkcje test_lwowska.check_plan i test_grade.check_grade nadal wykazują twL02 6/7 oraz 842 generowane ściany przy wymaganych 858 łącznie z 5 własnymi E190, tak samo przed i po korekcie. Nie obniżono wymagań. Sprawdzić rozliczenie ścian wymienionych na indywidualne.
- Utrzymano 33 trójkąty dachu E4BE i 17 D7D4. Na Sowińskiego zachowano oryginalną oś i wysokość nadproża. Podest S3 obniżono o 1,055 m. Progi uliczne D7D4 67–85 mm, 3 punkty od strony dziedzińca w granicach 69 mm. Wejście podwórzowe pozostaje hipotezą. Do sprawdzenia miejsca skośne, znaki i dalsze poziomy dojazdu D9A3.

## MOS-045 · synchronizacja z W660C140

Po 9e422b5 włączono e3515e4. Manifest zachowuje kontrolę 324 źródeł i pliki bazowe W660C140. 373 testy oraz kontrole terenu i ruchu przeszły. mos-merge45a 14 widoków Żydowskiej 17 i skrętu przy Krętej, mos-merge45b 26 widoków Sowińskiego 2 identycznych z mos-la8. Oba podglądy na prawym ekranie, bez aktywacji. Statusy bez zmian. Następna zmiana D7D3.

## MOS-046 · Sowińskiego 4

- Poprzedni commit 1f950a4. [Parter Łasucha](references/partery2.md), [profil](references/wloty1.md). Usunięto dwie stare ściany kolizji i zastąpiono osiem trójkątów dachu z zachowaniem 10 punktów, w lokalnym układzie wysokości z nr 2. Dwie kondygnacje, pięć osi, dwa daszki. Potwierdzone wejście w osi drugiej. Funkcja prawego otworu nieznana. Podwórze oparte na zastanej geometrii gry, bez widoku źródłowego.
- Od mos-la2 (35) do mos-la9 (76) ujawniono kolizję tylnego komina ze ścianą, zaniżony okap i kafle w świetle obu otworów. W mos-la11 (85) odsłonięto oba progi, odsunięto komin o ponad 10 cm od szczytu i dopasowano okap w granicach 3–9 cm od skanu. W mos-la12 (86) przerwano listwę na skrzynce i poprawiono szyld. Delikatne schodkowanie linii w las-seam i zależność od czcionki systemowej pozostają do kontroli w ruchu.
- Próba baylas 20 kadrów na prawym monitorze. 24 przekroje przez dolne partie portali, 5 przez pole skrzynki, 316 promieni i 172 przesunięcia kapsuły. Osobne sumy dla 9 dojść D7D4 i 6 D7D3. Próg 73–88 mm z przodu, 69 mm z tyłu. 373 testy. Pełna scena mos046a przed ostatnią zmianą oznaczeń, 8/8 styków D7D3. Względem mos044c bez zmiany kontaktów i problemów 985 parcel. Nadal występują dwa wcześniejsze sygnały twL02 i check_grade z MOS-044. Brak odbioru z ruchem ulicznym.

## MOS-047 · Windows po korektach Sowińskiego

Po 9f7aa27 włączono 46048da z dokumentacją W660C140. Odtworzono mos047a z dwóch kompilacji, zgodne SHA256 EXE D34D36F3BE1A6C49C56525AE86469B92E4F417DDF0B43CF00DD80C385C4B0562 oraz PCK C03E47C17E84376B29FBA50FE06B798C1DE4DE97747015B48317F95770AD85D9. Bez grafiki 84 uruchomienia, profile wejść i 3 × 1822 prób osi i chodników bez błędów. W kolejce na prawym monitorze 6 startów, brak aktywacji i zmian pierwszego planu. Odczyty dla 25–27 wyniosły 30/30/26 FPS w 384 × 216, do 2,93 GB pamięci graficznej. Są to pojedyncze odczyty w podglądzie. Bez oceny płynności długiego przejazdu. TW_HISTORIC_PHYSICS_END 0, przy Żydowskiej 8 i pl. Rybnym 575 pozycji kapsuły, przy nr 17 kolejne 348, w tym 62 na zakręcie. Brak zmian ocen.

## MOS-048 · Wlot Sowińskiego

- Po bf90c68. [Karta pomiarowa](references/wloty1.md), [uzupełnienia boczne](references/boczne1.md). SOWBAY i SOWPOST oddzielnie. Od mos-pk1 odpowiednio 36/0, w mos-pk3 77/80 z warunkami, po korekcie symbolu, tabliczek i dodaniu pojazdów w mos-pk6 86/86, w mos-pk7 86/88. Rozkład ocen infrastruktury tu i w atlasie według położenia, geometrii, powiązań, oznakowania z nawierzchnią i prób technicznych. Pozycje znaków są przybliżone, tabliczka pod lewym ma nieznaną treść. Ostatnie 19 kadrów park-* i 20 kadrów zabudowy. W ujęciach las-* ukrywane są samochody. W obu zakresach aktywne są ich kolizje.
- Zachowano spadek chodnika, szerokość przy Łasuchu ok. 1,56 m. Granice w shaderze i wybór nawierzchni w kontrolerze zgodne od Z 11 do 40. Przejścia do starej siatki przy obu końcach wymagają dalszego porównania. Osadzono 2 słupy i 2 latarnie. W mos-pk2 próba naroża 0/16 wykryła zbyt bliską podstawę. Po korekcie 8 podpór przy podstawach, 805 pozycji kapsuły, 289 na wolnej kopercie w 17 rzędach. Flota gracza otrzymała 4 dostępne samochody, sprawdzono 16 kół i 141 pozycji skrajni dostawczego. Przejazd na północ przy zadanej prędkości 6 m/s, 29 m, bez kontaktów i odzyskań, maksymalne przechylenie 1,90°. W mos-pk7 włączono tryb śniegu na czas przejazdu. Próba bada prowadzenie po zadanej prostej, bez rozpędzania i hamowania.
- mos048a i mos048b przed i po rozstawieniu znaków. W obu 84 starty, 3 × 1822 przekroje, powtórzenie prób floty, po dziewięć wyjazdów i wyjść ze startów 25–27, po 220,06 m, maksymalne odchylenie 0,691 m. Tylko auto ze startu 25 skręca na Sowińskiego, próba kończy się przed rzędem samochodów. Włączenie ruchu sprawdzono osobno w Pułaskiego. W mos048a inspekcja 985 parcel bez zmiany kontaktów i problemów względem mos046a, w tym te same dwie starsze rozbieżności opisane w MOS-044. 373 testy.
- Kolejno dopasować zmianę Zakątnej 19 z c36db16. Sprawdzić pionowe krawędzie na park-se i park-context. Dodatkowe podłoże ground650 redukuje prześwit, w obu kadrach pozostała niebieska szczelina. Plan po tej poprawce to nr 17 E00F ze zdjęć NID oraz IMG_5392 i IMG_5387, uzupełnionych danymi ALS. Nie ma jeszcze pełnego widoku frontu D7D6 ani 112_BUD.

## MOS-049 · synchronizacja z Zakątną 19

Do ca83b8b włączono c36db16. Zgodność 327 źródeł, pliki wydania W660C140. W mos-merge49a 19 kadrów i kontrola Zakątnej 19, 274 pozycje kapsuły, 3 dojścia, 5 pomiarów progu. mos-merge49b 39/39 identycznych kadrów z mos-pk7. 373 testy przeszły. Oceny bez zmian. Następny krok to analiza połączenia zaimportowanego asfaltu z chodnikiem i kontrola z pozycji park-se i park-context.

## MOS-050 · Domknięcie czterech krawędzi wlotu

- Poprzedni commit 9324158. Analiza trójkątów zaimportowanej jezdni i chodnika mos-pk8 wykazała uskok 50 mm. mos-pk9, dodatkowy promień na starym modelu, brak trafienia w [−207,1502, −5,9273, 46,7391]. Dodano osiem trójkątów w pionie, wspólne dla obrazu i kolizji. W mos-pk10 na obrazie 1280 × 720 w polu x 765–1014, y 542–577 w park-se jest teraz 0 zamiast 760 pikseli błękitu nieba (±14 na kanał). Na park-context w x 321–386, y 570–587 wynik 0 zamiast 176. Obie różnice potwierdził drugi recenzent.
- mos-pk10, 11 i 12 łącznie 83 ujęcia. 352 promienie na 11 uskokach, 362 przesunięcia przy krawędzi i 644 próby gruntu w każdym. SOWBAY 88, SOWPOST 88, BAY25 87. 373 testy. Stan Windows mos050a, zgodne SHA256 powtórzonej kompilacji, PCK AAD794853CDC9D4257A90FDB9523365FD95B10C72D729303398EBEE60CDC091C. 84 starty bez grafiki, trzy tory po 1822 próbki, 9 odjazdów lub wyjść o łącznej długości 220,06 m bez kolizji i odzyskań. Inspekcja 985 parcel w porównaniu z mos048a bez zmian liczby kontaktów, podparcia i list problemów. Obie rozbieżności starszych testów z MOS-044 nadal otwarte.
- Następny budynek E00F w sektorze 2. Materiały w kartach fronty3, wschod2, styki, zachod1. Wymaga sprawdzenia przejście przy nr 15 i skrajne balkony. Brak odbioru ciągłego całej trasy.

## MOS-051 · Mościckiego 17 przy Krasińskiego

- Po d4a1695 dodatkowe próby mos050a. Sześć startów w podglądzie po prawej, 30/30/27 kl./s przy nr 25–27 w 384 × 216. Próby fizyki historycznej bez błędów, Żydowska 8 i 17 oraz Zakątna 19 odpowiednio 575, 348 i 274 prób kapsuły.
- [Front](references/fronty3.md), [zachodnia ściana](references/zachod1.md), [obrys dachu i galerii](references/krzywe17.md). Zastąpiono pięć automatycznych wejść udokumentowanym portalem w s 15,995 m. Trzy kondygnacje, pary okien pod skrajnymi balkonami, kute balustrady, trzy materiały dachu. Skrzydła, ornamentyka i zużycie materiałów przybliżone. Rzędna wejścia 202,37 m plus 62 mm. Przy ścianie zachodniej przyjęto pas pieszy 2,55 m, granica asfaltu pozostaje przybliżona.
- Kolejno mos-17a 36, b 75, c 79. W d limit przerywał marsz. W e i f próbnik startu trafiał w poprzednią pozycję kapsuły. Powrót teraz z miejsca zatrzymania bez zmiany położenia. W g płynne zejście nie powodowało skoków, stąd pomiar sumy obniżeń i sprawdzenie przejścia przez wszystkie dziesięć odcinków. Tolerancja ±241 mm względem stopnia nie dowodzi kontaktu na każdym stopniu. W h i mos-row6 wizualnie 86, następnie w i ujawniono niezabezpieczony brzeg przy s 16,979 oraz 17,083. Odbiór techniczny wycofano.
- mos-17j i mos-row7, 25 i 20 ujęć, ocena niezależna 86. Poręcz wydłużona w modelu o 77 cm do ściany. Nie jest to pomiar z terenu. 81/81 prób kapsułą r 0,31 m. Sześć ścian z 48 promieniami, 16 podpór podestu. Próg, wejście po schodach i zejście z maksymalną zmianą 64,9 / 152,3 / 41,3 mm na krok fizyki. 20 przekrojów wjazdu między nr 15 i 17, minimum 2,838 m. 64 przemieszczenia obwiedni 1,86 × 1,52 × 4,27 m na prostej. Skręt oraz oparcie kół jeszcze do sprawdzenia. Izolacja zachowana. 373 testy, atlas 2033 kadry.
- Windows mos051a sprzed przedłużenia poręczy. 84 starty, 3 × 1822 próbki tras, 9 wyjść i odjazdów 220,06 m, bez błędów. W porównaniu z mos050a 985 parcel bez zmiany kontaktów i podparcia, E00F 12/12. Dwa wcześniejsze testy nadal zgłaszają błędy. Lwowska twL02 6/7 w starym pomiarze prostoliniowym mimo dziewięciu prawidłowych próbek trzech wejść i cofnięcia bramy o 1,294 m w lw_front. W bazowym menu 847 elewacji, w mos034a 844 po wydzieleniu trzech ścian D6AD i od mos040c 842 po wydzieleniu dwóch kolejnych ścian D7D4. Nawet 847 plus 5 E190 nie spełnia dawnego wymagania 858. Nie obniżono wymagań. Następnie integracja 47ae957, kontrola po zmianie poręczy i DF7E.

## MOS-052 · Integracja W660C143

Do 2cc2e66 włączono 48b6964. Kontrola 330 źródeł i 374 testy. Brama Pilzneńska 5 w mos-merge52a, 20 ujęć, 69 przęseł, 6 drzwi, 18 dojść, 30 próbek progów i 582 położenia kapsuły. Grupa E012, DB29, E00F w mos-merge52b, 20/20 obrazów zgodnych bajtowo z mos-row7, ponownie sprawdzone balustrada i stopnie. Prywatne Windows mos052a w dwóch kompilacjach ma zgodne skróty EXE i PCK. SHA256 PCK 254D08C1301E695C03E9C44A3AC435A04EDE752757556CACEBAE1614FDFA90C4. Wyniki pełnej kontroli po zbudowaniu do zapisania w następnym wpisie. Brak zmian ocen.

## MOS-053 · Mościckiego 18, DF7E

- Kontrola mos052a po W660C143 i przed pracami nad nr 18. 84 starty headless i sześć GPU w oknie 384 × 216 na prawym ekranie, bez przejęcia fokusu. Starty 25–27 dały 30 / 30 / 29 kl./s. 3 × 1822 próbki tras, 985 parcel bez zmiany kontaktów i podparcia względem mos050a. E00F 12/12, 62 mm na progu. Dziewięć wyjazdów i wyjść, 220,06 m bez kolizji i powrotów awaryjnych. TW_HISTORIC_PHYSICS_END 0, osobno Żydowska 8 i 17, Zakątna 19 oraz Brama Pilzneńska 5 przeszły kontrole 575 / 348 / 274 / 582 położeń.
- [Dom nr 18](references/dom18.md), [pomiary granicy z nr 20](references/dom20.md). Oceny niezależne. Pierwotne mos-18a 34, mos-18b 72, mos-18c 78. Poziom chodnika w miejscu wejścia według skanów 202,65 m. Zmiana pięter i osi, łącznika, daszka i progów. Poprawiono nawierzchnię i stromy wjazd, przerwa w murze potwierdzona na osi balkonu. Stan otwarcia furtki, okno pod balkonem i stolarka od ulicy szacunkowe.
- W mos-18d sprawdzono geometrię. W mos-18e 79, ciągłe dojście od ulicy, przerwane podparcie figury. W mos-18f dwie kamery weszły w ściany. Po poprawkach mos-18g/h 85, mos-18i/j 86. Połączenie zawiasów, 697 próbek z maksymalnym spadkiem 13,93% i odchyleniem do 2,46 cm przy murze. Dwa ramiona oporowe zbadane 82 promieniami.
- Za klombem gra dawała 206,49 m przy [−372,86], NMT 203,32 m. Przywrócono wysokości z pomiaru, zachowując połączenie z sąsiadami. Generator w qa/moscickiego/terrain.py. Przy granicy z nr 20 dodano trzy kominy klasztoru i czwarty wspólny. W mos-18k błąd nazwy zmiennej zatrzymał próbę przed renderem. W mos-18m/n nowy kierunek ściany kominów obrócił całe ogrodzenie. Odrzucono obie próby. Do kontrolera dodano osobną kontrolę głębokości pięciu trafień w mur i otwarte skrzydło oraz trzech wolnych przekrojów furtki.
- mos-18o i mos-18p 87/100, 36 i 30 ujęć, bez przejęcia fokusu. 15 trafień w drzwi i ościeża, cofnięcie 417 mm. Przejście od furtki do zachodniego progu bez zmiany położenia między etapami, dojście do łącznika i obie tylne klatki. Różnice na krok do 182 / 160 / 144 / 153 mm. Za klombem 140 przekątnych do 5,18%, w niezależnej kontroli obu trójkątów do 6,34%. Odtworzono 2907 rzędnych z NMT po filtrze. 374 testy i atlas 2339 ujęć. Łączenie z DF7D i garażem DF7F pozostaje otwarte. Ten odbiór dotyczy jedynie DF7E w zakresie lokalnym.
- Windows mos053a wykrył regresję. Generator dziedzińców przestał tworzyć dwie ściany D67B na skutek porównania pomiaru sprzed zmiany wysokości z obniżonym terenem. Przeniesiono korektę zaplecza po korekcie Strusińskiej i zachowano łączną różnicę do pierwotnego poziomu. W mos-18q 30/30 ujęć zgodnych bajtowo z mos-18p. Test convent.py odrzucił mos053a i przyjął mos053b. Liczba elewacji powróciła z 840 do 842. D67B odzyskał pierwotną oś wejścia, spocznik dostosowano do nowej rzędnej. Na zapleczu DF7D jedna oś drzwi przesunęła się przy automatycznym podziale elewacji. Uwzględnić w przebudowie nr 20.
- Windows mos053b, dwie kompilacje z jednakowymi EXE i PCK. SHA256 PCK 24AB4003691472DB020AE86E668A495A080553D7266E6317F4A26C5E768F93B0. 84 starty headless i trzy trasy po 1822 próbki bez błędów. 985 parcel bez zmiany kontaktów i podparcia względem mos052a. W DF7E 16/16, w tym profil wnęki, w DF7D 17/17, DF7F 4/4 i D67B 12/12. Dwanaście próbek przy czterech progach DF7E i trzy przy wejściu D67B bez przeszkód. check_fronts i check_square zgodne. Dziewięć wyjść i wyjazdów, 220,06 m bez kolizji i powrotów awaryjnych. Nadal te same niezgodności testów check_plan dla twL02 i check_grade dla liczby elewacji opisane przy MOS-051.
- Sześć startów GPU bez błędów i bez przejęcia fokusu. W porównaniu z mos052a w podglądzie 384 × 216 ładowanie 47,31 s wobec 48,49 s. Trzy starty na Mościckiego 29 / 29 / 29 kl./s przy limicie 30, proces 49,41 ms na próbkę. Wywołania rysowania 2825 / 6632 / 4066, liczba prymitywów wzrosła z 6,47 / 11,22 / 5,99 do 6,98 / 11,35 / 6,11 mln. 73 węzły więcej, pamięć wideo przy ostatnim starcie 2982,81 MB wobec 2971,06 MB. Wymaga dalszego pomiaru podczas ruchu, zwłaszcza w pobliżu nr 18. Silnik nie zwrócił użytecznej miary pamięci statycznej.
- TW_HISTORIC_PHYSICS_END 0, powtórzono kontrole Żydowskiej 8 i 17, Zakątnej 19 i Bramy Pilzneńskiej 5 bez błędów. Następnie integracja 73c6b62 i model nr 20.

## MOS-054 · Integracja Bramy Pilzneńskiej 3 i Wekslarskiej 6

Do 0ce3963 włączono 73c6b62. Zachowano model dzielnicy, procedury QA z main i poprawki terenu. 334 zasoby źródłowe i 374 testy. W mos-merge54a sprawdzono 14 kadrów określonych w tickets. Pierwotne założenie 25 kadrów nie odpowiadało liczbie kamer, 11 porównań z dokumentacji i trzy dodatkowe widoki. W mos-merge54b osiem kadrów i styk Wekslarskiej 4 i 6, w mos-merge54c 30 obrazów zgodnych bajtowo z mos-18q. Wszystkie uruchomienia z grafiką w kolejce z izolacją i prawym ekranem. Windows mos054a, TW_HISTORIC_PHYSICS_END 0, otwory i schody Bramy Pilzneńskiej 3, 218 położeń, Wekslarskiej 6, 592 położenia i styk z nr 4. Powtórzono kontrolę Żydowskiej 8 i 17, Zakątnej 19 i Bramy Pilzneńskiej 5. Bez zmiany ocen. Następny DF7D, widok fasady z poziomu ulicy pozostaje niepotwierdzony.
