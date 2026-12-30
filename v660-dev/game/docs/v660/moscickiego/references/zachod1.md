# Od Starowolskiego do Krasińskiego i dalej na zachód

Nowe pomiary elewacji i otoczenia do [kart skrzyżowania](starowolskiego.md), [pomiaru frontu nr 17](wschod2.md), [boków nr 18 i 20](wschod3.md) oraz [kart dachów i zapleczy](zaplecza.md). Współrzędne [X,Z] w grze, odległości w metrach. Dla każdej linii s rośnie od pierwszego końca do drugiego, d liczę na zewnątrz, a t w głąb budynku. Wysokości z plusem względem lokalnego chodnika lub ogrodu, rzędne bez znaku z 2025 r.

Wykorzystano lotnicze skany GUGiK [2012](https://opendata.geoportal.gov.pl/NumDaneWys/DanePomiaroweLAZ/5045/5045_250588_M-34-66-D-d-4-4-1-4.laz), [2017](https://opendata.geoportal.gov.pl/NumDaneWys/DanePomiaroweLAZ/66823/66823_776511_M-34-66-D-d-4-4-1-4.laz) i [2025](https://opendata.geoportal.gov.pl/NumDaneWys/DanePomiaroweLAZ/83021/83021_1724090_M-34-66-D-d-4-4-1-4.laz). Dla każdego nalotu osobno dopasowano prostą do punktów gruntu w pasie d od 0,15 do 3,50 m, żeby odjąć pochylenie terenu. Szerokość i środek wnęki na podstawie skupisk odbić za licem są przybliżone. Przypisanie wejścia bez zdjęcia oznacza hipotezę. Odstępy osi zwykle odtwarzalne z dokładnością ok. 0,2–0,3 m.

### E00F · Mościckiego 17, ściany boczne i dziedziniec

[Strona Krasińskiego](https://mapy.geoportal.gov.pl/wss/service/PZGIK/ORTO/WMS/HighResolution?SERVICE=WMS&VERSION=1.1.1&REQUEST=GetMap&LAYERS=Raster&STYLES=&SRS=EPSG:2180&BBOX=641727.71,240116.35,641759.71,240148.35&WIDTH=1000&HEIGHT=1000&FORMAT=image/jpeg) i [rzut od podwórza](https://mapy.geoportal.gov.pl/wss/service/PZGIK/ORTO/WMS/HighResolution?SERVICE=WMS&VERSION=1.1.1&REQUEST=GetMap&LAYERS=Raster&STYLES=&SRS=EPSG:2180&BBOX=641743.71,240127.35,641775.71,240159.35&WIDTH=1000&HEIGHT=1000&FORMAT=image/jpeg). Od zachodu wąski chodnik wzdłuż budynku, ciemniejsza obwódka utwardzonego placu, stanowiska równoległe do Krasińskiego i duże korony. Widoczny zachodni balkon. Od tyłu jaśniejszy chodnik, plac i prostopadły doń pas zieleni za granicą posesji. Pokrycie północnego skrzydła od wschodu ma liczne białe przetarcia.

- **Zachodni bok** [−431.44,22.11] → [−423.37,45.70]. Długi pojedynczy balkon na s 12,18–17,01 m. W 2025 r. 96 odbić na płycie, mediana +5,79 m, zasięg do d = 1,54 m. Wyżej 35 odbić przy +6,83 m, głównie d = 1,20–1,39 m. Odpowiadają balustradzie. W 2017 r. potwierdzony zasięg s 12,08–17,12 m. W 2012 r. w północnej części ściany powtarzają się zagłębienia na s ok. 1,9 / 5,0 / 8,3 m, na parterze od +2,4 m. Dalsze osie przesłonięte przez balkon.
- **Wschodni bok** [−402.01,38.27] → [−408.74,15.36]. Skan 2012 obejmuje 809 punktów klasy 6 poniżej +14,4 m. Centralna część wygląda jak gładka ściana, bez odpowiednika zachodniego balkonu. Głębsze odbicia skupione na obu końcach można pomylić z otworami, ponieważ granice pomiaru przecinają przyległe ściany.
- **Wewnętrzne galerie** względem frontu [−423.37,45.70] → [−402.01,38.27]. Niskie podłoże wewnątrz rzutu LoD2 nr 3 potwierdzone przez 1397 odbić o medianie 203,42 m na s 8,95–16,11, t 15,36–22,24. Na skrzydle zachodnim nad dziedzińcem dwie płyty, s 7,53–8,53 i t 18,30–21,62, na 208,02 i 212,19 m, odpowiednio 34 i 102 odbicia. Górne krawędzie barierek 208,98 i 213,06 m. Na drugim piętrze naprzeciw podwórza widoczny dodatkowy pas równoległy do frontu s 9,76–16,09, t 14,60–15,36, rzędna 212,13 m, 99 odbić. Łączy się z galerią wzdłuż wschodniego skrzydła s 16,35–17,45, t do 21,22, rzędna 212,11 m, 127 odbić. Barierki dochodzą do 213,0–213,1 m. Na niższym piętrze brak wystarczających danych do odtworzenia całego obrysu tej litery L.

### osm-1144163767 · mały dach przy zachodniej granicy nr 17

Weryfikacja wcześniejszej ostrożnej oceny z modelu powierzchni. [W północno-zachodniej części ortofotomapy](https://mapy.geoportal.gov.pl/wss/service/PZGIK/ORTO/WMS/HighResolution?SERVICE=WMS&VERSION=1.1.1&REQUEST=GetMap&LAYERS=Raster&STYLES=&SRS=EPSG:2180&BBOX=641727.71,240116.35,641759.71,240148.35&WIDTH=1000&HEIGHT=1000&FORMAT=image/jpeg) widać mały szarozielony dach i cień. W [obrysie OSM](https://www.openstreetmap.org/way/1144163767) z buforem 0,95 m po odrzuceniu korony drzewa pozostaje 112 punktów o rzędnych 203,5–206 m, w klasie 0. Układają się w cztery trójkątne połacie.

- Dopasowanie piramidy o kwadratowej podstawie do odbić daje środek [−441.69,25.33], wierzchołek 204,87 m, okap ok. 204,23 m, wymiar 2,72 × 2,72 m, spadek 0,471 czyli ok. 25,2°. Błąd średniokwadratowy po pierwiastkowaniu 0,035 m. Względem dłuższej krawędzi OSM różnica kąta ok. 2°. Środek dachu jest o ok. 0,70 m bardziej na północ niż środek obrysu ścian 2,45 × 2,21 m.
- Grunt od parkingu 202,3–202,4 m, od Krasińskiego 201,94 m. Skan potwierdza niewielkie zadaszenie pomimo braku odpowiadającego mu budynku w ewidencji. Nie rozstrzyga przeznaczenia ani stopnia zamknięcia ścian.

### DF7E i DF7D · dojścia do nr 18 i 20

[Ortofotomapa ogrodów](https://mapy.geoportal.gov.pl/wss/service/PZGIK/ORTO/WMS/HighResolution?SERVICE=WMS&VERSION=1.1.1&REQUEST=GetMap&LAYERS=Raster&STYLES=&SRS=EPSG:2180&BBOX=641760.21,240089.85,641805.21,240134.85&WIDTH=1000&HEIGHT=1000&FORMAT=image/jpeg), [dłuższe ogrodzenie](https://www.openstreetmap.org/way/1037212962), [odcinek przy nr 22](https://www.openstreetmap.org/way/1037212961), [przegroda między posesjami](https://www.openstreetmap.org/way/1037212963).

**Nr 18.** Linia [−373.54,54.67] → [−391.81,61.11]. Mur przy chodniku d ≈ 10,0 m, rzędna korony ok. 203,80 m. Od wschodu chodnik 202,73 m, od zachodu 202,53 m, widoczna wysokość muru od ok. 1,07 do 1,27 m. Nieprzerwany odcinek ogrodzenia w OSM na osi balkonu ma w skanie wyraźną przerwę w kamiennej podstawie s ok. 9,10–10,45 m od [−385.43,48.26] do [−386.72,48.71]. Kilka odbić na 204,65–204,74 m sugeruje wyższy element furtki. Przerwa wskazuje dojście, nie potwierdza otwartego przejścia.

Na osi s 9,2–10,35 m chodnik ma 202,65 m, tuż za ogrodzeniem nawierzchnia 202,84 m, przy d = 7,0 m już 202,99 m, przy d = 3,0 m ok. 203,07 m. Między d 1,25 a 2,25 m odbicia dochodzą do 203,61 m. Pod samym balkonem brakuje widoku progu. Na osi w ogrodzie [−384.40,53.33] regularna grupa o wymiarach ok. 0,85 × 0,70 m, wysoka na ok. 2,5 m. Po bokach rzędne 205,27–205,35 m, pośrodku 205,47–205,55 m, na dole od południa ok. 204,16 m. Klasyfikacja nalotu 4 i 5. Kształt może oznaczać drobną architekturę lub przyciętą roślinność. Brak zdjęcia rozstrzygającego funkcję.

**Nr 20.** Linia [−391.81,61.11] → [−413.83,69.24]. Odcinki ogrodzenia kończą się w punktach [−404.687,54.944] i [−408.560,56.414]. Przerwa szer. 4,14 m na s 9,94–14,09, d 10,21–10,24 m, również w pobliżu osi balkonu. Mur poza przerwą przy s 0–3 i 17–22 m ma wierzch na 203,47–203,60 m, chodnik 202,50–202,26 m. Większość otoczenia przerwy pod koronami. Oba wejścia do budynków od strony tych dojść pozostają przypuszczalne.

### DF7E · wschodnia połać przy Malczewskiego

[Widok obu skrzydeł](https://mapy.geoportal.gov.pl/wss/service/PZGIK/ORTO/WMS/HighResolution?SERVICE=WMS&VERSION=1.1.1&REQUEST=GetMap&LAYERS=Raster&STYLES=&SRS=EPSG:2180&BBOX=641765.71,240069.35,641839.71,240143.35&WIDTH=1000&HEIGHT=1000&FORMAT=image/jpeg). Od [−351.69,68.57] do [−355.52,52.40] na wschodniej połaci nr 14 duże podwyższenie. Mediana różnicy wysokości między skanem 2025 a LoD2 wynosi tu 0,44 m, podczas gdy dla całości 0,177 m. Rozkład wskazuje załamanie powierzchni.

Dolna krawędź podwyższonej części biegnie od s ≈ 2,95 do 14,85 na t ≈ 0,65 m i rzędnej ok. 215,74 m. Na głębokości t = 2,4 m szerokość maleje do przedziału s 3,85–14,10 m, na t = 3,4 m do ok. 4,3–13,6 m. Płaszczyzna dopasowana do 227 punktów w centralnym pasie ma równanie rzędnej 215,448 + 0,442 × t. Zbliża się do głównej połaci na t ok. 4,4 m. Niżej pozostaje wąska część dachu z wysuniętym okapem ok. 214,3 m. Kształt widoczny w skanie, liczby otworów na pionowym uskoku nie ustalono.

### DF7C · Mościckiego 22

[Galeria z listopada 2021](https://tarnow.eska.pl/tarnow-grozny-wypadek-na-krasinskiego-kobieta-potracona-na-pasach-aa-Yngg-wucy-tMv5.html) i [kadr wzdłuż Krasińskiego na południe](https://cdn.galleries.smcloud.net/t/galleries/gf-y7aY-Yj9X-Hhgy_grozny-wypadek-na-krasinskiego-w-tarnowie-664x442-nocrop.jpg) pokazują narożnik z dwóch stron. Dodatkowy kadr sklepu pod adresem `http://ortomedyka.pl/moscickiego.jpg` na stronie `http://ortomedyka.pl/sklep_moscickiego.html`. Strona ma niezgodny certyfikat HTTPS, zdjęcie było dostępne przez HTTP. Widać na nim trzy poziomy jasnych stopni pod drzwiami od Mościckiego. Perspektywa w poprzedniej karcie pozwalała dostrzec tylko jeden.

- Od [−416.86,59.16] do [−434.79,64.59], L 18,73 m, na obu piętrach zagłębienia w osiach s ok. 3,1 / 6,65 / 11,0 / 14,95 m. Odbicia od dolnych krawędzi okien na +5,8–6,1 i +8,9–9,2 m. Czerwona cegła, jasne opaski i ciemna balustrada portfenetru nad częścią sklepową.
- Na parterze możliwe wejście s ok. 3,2 i okno s ok. 6,7. Na s 10,10–12,04 m daszek na +3,09–3,20 m, 12 odbić w 2017 r. Nad nim otwór w wysuniętym fragmencie. Przy narożniku sklep w szarobrązowym tynku, trzy ciemne pola witryny z nadświetlami, środkowe to drzwi. Szacowane s 15,3–17,95 m. Nad witryną pozioma tablica biało-zielona, po lewej okrągłe niebieskie oznaczenie i wyżej pomarańczowa lampka. Zestawienie identyfikuje narożnik z wcześniejszego zdjęcia.
- Od Krasińskiego [−434.79,64.59] → [−432.82,77.74]. Za narożnikiem potrójna witryna z parapetem nad cokołem i podobną tablicą. Dalej brązowa rura spustowa i pod pomarańczową tablicą dwa przeszklone pola z drzwiami, jeden jasny stopień. Ciemny cokół, dekoracyjny pas cegieł nad parterem, wyżej okna z białymi ramami i metalowymi kratami. Przy jezdni oznakowanie parkingowe.

### DF37 · Mościckiego 19 i wschodni koniec DA10

[Widok od strony południowej, 2021](https://cdn.galleries.smcloud.net/t/galleries/gf-DkV8-1fw4-6a3h_grozny-wypadek-na-krasinskiego-w-tarnowie-664x442-nocrop.jpg) i [parter w głębi zdjęcia z 2019 r.](https://d-art.ppstatic.pl/kadry/k/r/1/21/e7/5c6ffcf80588a_o_xlarge.jpg) w [galerii Gazety Krakowskiej](https://gazetakrakowska.pl/tarnow-kraksa-na-skrzyzowaniu-toyota-wyladowala-na-scianie-kamienicy/gh/13910631). [Ortofotomapa 68 m](https://mapy.geoportal.gov.pl/wss/service/PZGIK/ORTO/WMS/HighResolution?SERVICE=WMS&VERSION=1.1.1&REQUEST=GetMap&LAYERS=Raster&STYLES=&SRS=EPSG:2180&BBOX=641662.71,240078.35,641730.71,240146.35&WIDTH=1000&HEIGHT=1000&FORMAT=image/jpeg) potwierdza ciągłość ciemnego dachu z końcowym fragmentem DA10. Dwa sąsiednie okna połaciowe w środku przedniej części dachu, za nimi długi komin i mniejszy jasny prostokąt. Od podwórza plac postojowy i wąski pas przy budynku.

**Linia DF37** [−485.19,61.86] → [−450.76,53.53]. Ciepły jasny tynk, na dole szarofioletowy cokół z małymi prostokątnymi oknami piwnic. Tuż przed ścianą chodnik i pas drzew. Po stronie Krasińskiego ślepe naroże. Nad parterem widać loggie dzielone na dwa pola z pionową przegrodą i wąskimi ciemnymi prętami balustrady. Część pełnych osłon jest różowobrązowa lub pomarańczowa. Górne otwory mają białe ramy, widać też klimatyzatory.

| Odcinek od zachodu | s [m] | Poziomy płyt względem gruntu [m] | Odbicia 2012 / 2017 na kolejnych płytach |
|---|---|---|---|
| DA10 na przedłużeniu DF37, według linii nr 23 | 28,10–31,81 | +4,32 / +7,24 / +10,20 | 33, 25, 23 / 20, 17, 12 |
| DF37 zachodni pion loggii | 8,00–14,35 | +4,19 / +7,11 / +10,05 | 56, 58, 50 / 33, 40, 40 |
| DF37 wschodni pion loggii | 22,74–29,25 | +4,04 / +6,94 / +9,90 | 54, 52, 55 / 33, 27, 34 |

- Różnice wynikają z nachylenia terenu. Rzędne płyt po uwzględnieniu chodnika są wspólne i wynoszą ok. 206,0 / 208,9 / 211,9 m. Balustrady ok. 1 m wyżej. W tabeli liczba punktów w pasie ±0,20 m wokół poziomu. Kadr potwierdza podział wschodniego pionu. Pozostałe odtworzone na podstawie powtarzalnego układu krawędzi. Węższy pion na końcu DA10 trzeba liczyć względem początku linii DA10.
- Pomiędzy pionami para bliższych zagłębień okiennych na s 2,15 i 3,55 oraz jedno przy 5,2 m. Układ powtarza się po ok. 14,9 m na s 17,0 / 18,4 / 20,1 m. Parapety przy +2,2 / +5,04 / +7,99 / +10,99 m. Zdjęcie parteru pokazuje przy sąsiednich zagłębieniach jedno szerokie trójpolowe okno oraz pojedyncze węższe dwupolowe. Pod loggiami dwa szersze okna. Niepewny dokładny podział wyższych pięter.
- Narożny odcinek s 29,9–35,0 m na wysokościach +0,8–12,5 m jest pełny. W 2012 r. 228 odbić od 0,28 do 0,37 m za linią obrysu, w 2017 r. 117 odbić od 0,26 do 0,32 m. Ściana ma minimalne odchylenia od płaszczyzny.
- Od Krasińskiego [−450.76,53.53] → [−454.54,37.80] długi daszek s 5,79–16,17 m, wysięg do 0,82 m. W 2025 r. 85 trafień na +3,76–3,91 m, mediana +3,85 m. Przy pierwszym końcu daszku wyższy element do +4,64 m. Na ścianie wyżej kilka drobnych występów przy s ok. 3,6, 8,9 i 15,2 m na +7,1–8,3 m. Widać je na fotografii. Obok wejścia pas trawnika. W głębi przy skraju posesji nr 17 czerwony znak zakazu wjazdu.

### DA10 · Mościckiego 23

Oś [−516.34,68.33] → [−485.19,61.86]. Długość 31,81 m. Dwie różne części budynku. Koniec od wschodu zaznaczony w powyższej tabeli ma ponad 3,5 m szerokości i dach ciemny. Czerwone połacie dochodzą do uskoku w rejonie s 27,9 m. [Widok styku dachów](https://mapy.geoportal.gov.pl/wss/service/PZGIK/ORTO/WMS/HighResolution?SERVICE=WMS&VERSION=1.1.1&REQUEST=GetMap&LAYERS=Raster&STYLES=&SRS=EPSG:2180&BBOX=641662.71,240078.35,641730.71,240146.35&WIDTH=1000&HEIGHT=1000&FORMAT=image/jpeg). Poziom wschodniej kalenicy LoD2 ok. 217,1–217,2 m, pozostałej części 214,5–214,6 m.

- W zasadniczej, niższej części na dwóch kondygnacjach naloty 2012 i 2017 wskazują dziewięć osi na s ok. 1,9 / 4,1 / 7,7 / 10,1 / 13,6 / 17,35 / 19,8 / 23,5 / 25,5 m. Układ ostatnich dwóch mniej pewny. Wnęki na parterze zaczynają się na +1,8–2,0 m, na piętrze +5,9–6,1 m. Górne powroty w zagłębieniach na +3,2–3,5 i +7,4–7,6 m nie wyznaczają dokładnej wysokości nadproża.
- W środkowym wysunięciu wnęka schodzi do +0,32 m, s 12,89–14,09 w 2012 r. i s 12,97–14,45 w 2017 r. Środek na s ok. 13,6 m, odcinek sięga 0,6 m za linię odniesienia. Najbardziej prawdopodobne położenie drzwi. Brak pewnego zdjęcia tej elewacji.

### DF7B · Mościckiego 24

[Skos narożnika i górna kondygnacja](https://cdn.galleries.smcloud.net/t/galleries/gf-y7aY-Yj9X-Hhgy_grozny-wypadek-na-krasinskiego-w-tarnowie-664x442-nocrop.jpg) oraz [faktura podstawy ściany](https://d-art.ppstatic.pl/kadry/k/r/1/7d/da/5c6ffcc2ba0f1_o_large.jpg) i [otwór w cokole](https://d-art.ppstatic.pl/kadry/k/r/1/41/ad/5c6ffcfa1a0fd_o_xlarge.jpg) w [galerii z lutego 2019](https://gazetakrakowska.pl/tarnow-kraksa-na-skrzyzowaniu-toyota-wyladowala-na-scianie-kamienicy/gh/13910631). Przypisanie przez usytuowanie względem narożnego sklepu przy nr 22 po przeciwnej stronie. Parter łososiowobrązowy z boniami. Długie prostokątne pola pod oknami są chropowate, z ukośnie ściętymi brzegami. Pod nimi szary cokół, niskie otwory piwniczne z łagodnie wygiętą górną krawędzią. Białe prostokątne ramy ze słupkiem i nadświetlem. Nad parterem szeroki poziomy gzyms. Na piętrze ceglasty odcień z jaśniejszymi opaskami i mocno wystającymi parapetami.

- Front [−445.81,67.87] → [−462.52,72.49]. Siedem osi s ≈ 1,95 / 4,05 / 6,25 / 8,60 / 10,85 / 13,10 / 15,20 m. W 2017 r. odbicia od parapetów na +1,79–1,91 i +5,60–5,83 m. Środkowa wnęka na s 8,03–9,23 m schodzi do +0,32 m, cofa się o ok. 0,4 m i utrzymuje się na wysokości +2,59 m. Prawdopodobne drzwi. Pomiędzy piętrami małe wysunięcie na +4,5 m.
- Od Krasińskiego [−441.20,88.59] → [−444.14,69.04]. W 2012 r. rozpoznano siedem wnęk cofniętych o ponad 24 cm, na s 1,92 / 4,12 / 6,99 / 10,11 / 12,93 / 16,01 / 18,03 m. Odpowiednio 8 / 7 / 6 / 6 / 11 / 8 / 8 trafień na wysokościach +1,55–7,09 m. Dodatkowe okno na ścięciu narożnika potwierdzone zdjęciem.

### Chodniki, krawężniki i próg

W profilu w poprzek ulicy porównano kolejne pasy 16 cm na odcinkach o długości 2 m. Przyjęto za krawężnik powtarzalny skok poziomu gruntu, pomijając pojedyncze uskoki przy pojazdach lub drzewach. Szerokość od obrysu obejmuje pasy trawy i nasadzeń. Przy zebrach krawężnik bywa obniżony.

| Strona | Zakres s | Odległość od obrysu do krawężnika | Typowe obniżenie nawierzchni |
|---|---|---|---|
| Krasińskiego, nr 22 | 4–13 m | 2,08 m | 8–11 cm |
| Krasińskiego, nr 24 | 0–18 m | 2,08 m na południu, 1,92 m przy skrzyżowaniu | 7–11 cm |
| Krasińskiego, nr 19 | 4–16 m | 4,16 m wraz z trawnikiem | 9–14 cm |
| Mościckiego, nr 23 | 0–18 i 22–26 m | ok. 4,16–4,48 m | 4–9 cm |

[Zbliżenie jezdni obok nr 17](https://mapy.geoportal.gov.pl/wss/service/PZGIK/ORTO/WMS/HighResolution?SERVICE=WMS&VERSION=1.1.1&REQUEST=GetMap&LAYERS=Raster&STYLES=&SRS=EPSG:2180&BBOX=641769.21,240114.85,641784.21,240129.85&WIDTH=1000&HEIGHT=1000&FORMAT=image/jpeg). Widoczny ciemny próg modułowy zakończony półkoliście po obu stronach, przybliżone krańce [−401.56,41.73] i [−399.22,48.32]. Długość ok. 7 m, szerokość ok. 0,95 m. W skanie względem lokalnie dopasowanego łuku nawierzchni na środku progu ok. +4 do +5 cm. Poprzeczne szeregi jaśniejszych prostokątnych pól. Tuż na zachód właz [−402.13,47.43] o średnicy ok. 0,67 m. Po zachodniej stronie progu podwójna ciągła, po wschodniej kilka krótkich kresek dojazdu do oznakowania. Przy krawędzi południowej krótkie przerywane odcinki obok zaparkowanych samochodów.

### Występy dachowe do rozmieszczenia w modelu

Zestawienie wybranych regularnych grup w skanie 2025, po odjęciu powierzchni LoD2. Dla każdej bryły wyznaczono przesunięcie jako medianę różnicy wysokości dla punktów klasy 6 co najmniej 0,25 m od obrysu. Odchylenie dodatnie ok. 16–18 cm jest wspólne dla głównych połaci. Następnie dla występów ponad 41 cm po korekcie połączono trafienia oddalone od sąsiada o mniej niż 43 cm w rzucie. Wymiary to rozpiętość trafień równolegle i prostopadle do frontu. Zwykle trzeba dodać ok. 10–20 cm do pełnej szerokości. W skupiskach złożonych wymiary wyznaczają prostokąt obejmujący grupę. Rzędna oznacza medianę powierzchni grupy, bez pojedynczych wysokich przewodów.

| Bryła | Odpowiednik podstawy LoD2 w skanie | Punkty do wyznaczenia podstawy | Korekta |
|---|---:|---:|---:|
| E00F | 202,03 | 12510 | +0,179 |
| DF7E | 202,61 | 10924 | +0,177 |
| DF7D | 202,60 | 7418 | +0,164 |
| DF7C | 201,23 | 6321 | +0,173 |
| DF37 | 201,78 | 8271 | +0,175 |
| DF7B | 201,93 | 4946 | +0,176 |
| DA10 | 201,54 | 10326 | +0,171 |

| Bryła i część | [X,Z] | Wymiary [m] | Rzędna | Punkty |
|---|---|---|---:|---:|
| E00F przy kalenicy | [−420.38,37.20] | 1,84 × 0,79 | 222,18 | 46 |
| E00F przy kalenicy | [−414.14,35.09] | 2,84 × 0,79 | 222,25 | 57 |
| E00F od tyłu | [−418.15,32.85] | 0,98 × 2,96 | 221,34 | 75 |
| DF7E centralny | [−381.49,65.26] | 0,80 × 0,80 | 218,85 | 17 |
| DF7E z wyższym przewodem do 221,09 m | [−379.10,64.26] | 1,89 × 1,07 | 218,82 | 34 |
| DF7E na południe od kalenicy | [−382.00,68.90] | 0,80 × 1,37 | 217,59 | 29 |
| DF7E od wschodu | [−359.94,55.54] | 0,70 × 2,37 | 218,40 | 37 |
| DF7E od wschodu | [−358.75,60.59] | 0,88 × 3,22 | 218,40 | 38 |
| DF7D pierwszy od nr 18 | [−390.60,67.93] | 1,56 × 0,74 | 218,77 | 28 |
| DF7D drugi | [−394.47,69.26] | 1,38 × 0,64 | 218,73 | 23 |
| DF7D trzeci | [−398.26,70.64] | 1,36 × 0,75 | 218,72 | 23 |
| DF7D czwarty | [−405.49,73.33] | 1,67 × 0,82 | 218,72 | 31 |
| DF7D piąty | [−410.55,75.11] | 1,83 × 1,05 | 218,68 | 43 |
| DF7D dodatkowy z tyłu | [−404.98,75.56] | 1,89 × 1,00 | 217,56 | 41 |
| DF7C front | [−421.19,64.80] | 0,73 × 1,10 | 217,01 | 32 |
| DF7C front | [−427.97,66.65] | 0,78 × 1,61 | 218,26 | 28 |
| DF7C tył | [−424.23,69.57] | 2,37 × 1,27 | 218,26 | 70 |
| DF7C tył | [−427.48,69.79] | 0,61 × 0,79 | 218,33 | 19 |
| DF7C tył | [−429.20,72.17] | 1,89 × 0,77 | 218,31 | 41 |
| DF37 front | [−478.84,56.60] | 1,48 × 4,70 | 218,41 | 98 |
| DF37 front | [−471.10,55.01] | 0,90 × 1,35 | 218,25 | 29 |
| DF37 front | [−464.48,52.96] | 0,84 × 3,93 | 217,74 | 71 |
| DF37 front | [−456.90,51.54] | 0,74 × 1,29 | 217,80 | 18 |
| DF37 tył | [−484.64,52.57] | 0,85 × 2,21 | 218,15 | 44 |
| DF37 tył | [−481.99,51.48] | 0,91 × 3,01 | 218,13 | 55 |
| DF37 tył | [−470.22,49.01] | 0,83 × 2,30 | 217,74 | 35 |
| DF37 tył | [−467.54,48.39] | 0,91 × 2,43 | 217,74 | 39 |
| DF37 tył | [−458.47,45.15] | 0,90 × 2,21 | 218,23 | 38 |
| DF37 tył | [−455.41,46.21] | 3,17 × 0,99 | 218,10 | 57 |
| DF7B od narożnika | [−446.77,75.20] | 0,90 × 0,77 | 214,80 | 15 |
| DF7B przy kalenicy | [−449.28,75.77] | 3,46 × 0,64 | 214,93 | 36 |
| DF7B od Mościckiego | [−451.76,74.19] | 0,76 × 1,38 | 214,64 | 25 |
| DF7B przy kalenicy | [−453.85,77.49] | 1,34 × 0,99 | 215,40 | 22 |
| DF7B przy kalenicy | [−457.41,78.34] | 0,90 × 1,97 | 214,86 | 22 |
| DA10 czerwona połać | [−512.85,60.96] | 0,91 × 0,58 | 215,71 | 15 |
| DA10 czerwona połać | [−511.53,60.66] | 1,03 × 0,95 | 215,72 | 21 |
| DA10 czerwona połać | [−505.80,59.48] | 0,76 × 0,80 | 215,74 | 13 |
| DA10 czerwona połać | [−495.84,57.51] | 2,10 × 0,90 | 215,82 | 40 |
| DA10 czerwona połać | [−493.66,57.04] | 1,39 × 0,93 | 215,82 | 31 |

W E00F na styku wewnętrznych połaci linie ścian i luk w siatce dają także długie grupy punktów, np. przy [−420.19,32.88]. Nie należy przypisywać im automatycznie oddzielnych kominów. W DF37 przy [−475.54,52.85] i [−461.73,48.22] występują złożone, krzyżujące się zespoły przewodów. Ich najwyższe odbicia dochodzą do 220,18 i 219,53 m, bryły wymagają podziału według ortofotomapy.
