### Pomiary wlotów Nowego Światu i Sowińskiego · sektor 1

Współrzędne w metrach, zapis [X,Z]. Z rośnie na południe układu 1992. Rzędne H w PL-EVRF2007-NH, do porównań z grą Y ≈ H − 214,846. Różnicę 0,17 m względem odniesienia NMT 214,6759 przyjęto lokalnie, nie jako ścisłą transformację geodezyjną. Błąd dodatni oznacza, że powierzchnia gry wypada za wysoko.

[Chmura GUGiK 27.04.2025](https://opendata.geoportal.gov.pl/NumDaneWys/DanePomiaroweLAZ/83021/83021_1724090_M-34-66-D-d-4-4-1-4.laz), [dwa starsze naloty](start2.md), [ortofoto Sowińskiego i Mościckiego](https://mapy.geoportal.gov.pl/wss/service/PZGIK/ORTO/WMS/HighResolution?SERVICE=WMS&VERSION=1.1.1&REQUEST=GetMap&LAYERS=Raster&STYLES=&SRS=EPSG:2180&BBOX=641937.40,240088.95,642011.40,240162.95&WIDTH=1000&HEIGHT=1000&FORMAT=image/jpeg), [otoczenie placu przy słoniu](https://mapy.geoportal.gov.pl/wss/service/PZGIK/ORTO/WMS/HighResolution?SERVICE=WMS&VERSION=1.1.1&REQUEST=GetMap&LAYERS=Raster&STYLES=&SRS=EPSG:2180&BBOX=641979.31,240068.95,642041.31,240130.95&WIDTH=1000&HEIGHT=1000&FORMAT=image/jpeg). Stan nawierzchni i znaków powiązany z datą materiałów. Brak oględzin w terenie.

### Chodniki

Regresja rzędnych ALS klasy 2 w pasie d od 0,30 do 1,60 m od lica. s od pierwszego wierzchołka krawędzi w kierunku następnego. Przy narożniku są różnice kilku cm między liniami, należy połączyć je jednym wspólnym węzłem. Y₀ i Y₁ wyliczone z regresji na końcach, Δ na próbkach odsuniętych o 0,30 m od obu końców i d=0,65. W kolumnie Δ dla D7D3/4 i D7D4/9 użyto publicznej siatki gry. W pozostałych miejscach użyto trójkątów zaimportowanego chodnika Krakowskiej. Dla skosu D7D4 koniec przechodzi na siatkę publiczną.

| Lico | Początek | L | H(s) | Y₀ → Y₁ | Δ gra − ALS |
|---|---|---:|---|---|---|
| D7D3/4 | [−214.47,24.78] | 15,37 | 206,975 − 0,0327 s | −7,87 → −8,37 | +2,95 → +3,69 |
| D7D4/9 | [−211.00,40.04] | 15,65 | 207,571 − 0,0368 s | −7,28 → −7,85 | +1,53 → +2,91 |
| D7D4/8 | [−214.19,42.62] | 4,10 | 207,611 + 0,0037 s | −7,24 → −7,22 | +1,22 → +1,38 |
| D7D4/7 | [−230.11,36.28] | 17,14 | 206,698 + 0,0509 s | −8,15 → −7,27 | +1,64 → +1,21 |
| E4BF/9 | [−188.15,65.66] | 18,48 | 209,266 − 0,0527 s | −5,58 → −6,55 | +0,10 → +0,74 |
| E4BE/13 | [−181.71,68.81] | 7,16 | 209,692 − 0,0554 s | −5,15 → −5,55 | −0,18 → +0,07 |
| E4BE/12 | [−174.79,80.54] | 13,62 | 210,271 − 0,0390 s | −4,58 → −5,11 | −0,56 → −0,23 |
| E4BE/11 | [−175.93,83.46] | 3,13 | 210,315 − 0,0092 s | −4,53 → −4,56 | −0,64 → −0,58 |
| E4BE/10 | [−191.60,92.94] | 18,31 | 209,670 + 0,0340 s | −5,18 → −4,55 | −0,44 → −0,71 |

Największe zniekształcenie jest na Sowińskiego. Na północ wzdłuż D7D4 i D7D3 chodnik w terenie schodzi o około 1,1 m. Na siatce gry podnosi się o około 1,1 m. Przy D7D3/4 i D7D4/9 granica asfaltu określona zerem pola odległości siatki jest odpowiednio około 3,7 i 3,6 m od lica. W [widoku z góry](https://mapy.geoportal.gov.pl/wss/service/PZGIK/ORTO/WMS/HighResolution?SERVICE=WMS&VERSION=1.1.1&REQUEST=GetMap&LAYERS=Raster&STYLES=&SRS=EPSG:2180&BBOX=641957.41,240118.12,641982.41,240143.12&WIDTH=1000&HEIGHT=1000&FORMAT=image/jpeg) po tej stronie jest wąski chodnik i skośne parkowanie. Ciąg chodnika do miejsca parkowania ma około 1,4–1,6 m. Ostatnie pole dla osoby z niepełnosprawnością jest niebieskie z białą kopertą. Przybliżone rogi [−209.7,33.6], [−206.1,35.1], [−205.3,39.0], [−209.0,37.1]. Pojazd zasłania północny róg. Na ortofotomapie brak wyraźnego białego przejścia przez jezdnię Sowińskiego na tym wlocie.

### Profil Mościckiego

Oś według roads.json. Kolumna siatki z interpolacji dwóch trójkątów tych samych pól co promenade.floor_sample po nałożeniu join.deflate. Przy ujemnej masce wszystkich wierzchołków komórki district.gd pomija tę powierzchnię. W tych miejscach sam odczyt wysokości z siatki jest niewystarczający. Ostatnia kolumna pochodzi z trójkątów źródłowego importu Krakowskiej dla materiałów asphalt lub ground650, przed modyfikacjami w czasie działania gry. To kontrola danych, bez uruchamiania sceny. Przy X≈−256 użyto NMT. Na pozycjach 0 i 1 nie znaleziono w tym imporcie asfaltu wprost pod osią, ground650 to tylko dolne podłoże.

| Indeks | X,Z | Y z ALS | Y z siatki | Import |
|---|---|---:|---:|---:|
| 0 | −167.68,56.93 | −4,65 | −5,09 | −5,12 podłoże |
| 1 | −172.42,59.05 | −4,89 | −5,33 | −5,28 podłoże |
| 2 | −176.13,60.24 | −5,05 | −5,38 | −5,33 |
| 3 | −179.78,60.59 | −5,24 | −5,48 | −5,43 |
| 4 | −183.42,59.96 | −5,44 | −5,55 | −5,50 |
| 5 | −188.81,57.77 | −5,76 | −5,65 | −5,60 |
| 6 | −203.59,51.48 | −6,65 | −5,95 | −5,90 |
| 7 | −256.00,31.86 | −9,16 NMT | −7,24 | −7,19 |

Pełne źródło NMT z qa/moscickiego/terrain.py ma 1936 × 577 próbek. Dopiero po wczytaniu skrypt ogranicza je do 1687 kolumn i kończy na X=−250. Po zachowaniu pełnego zakresu i identycznej filtracji trzykrotnie na obu osiach różnica NMT względem ALS w obrębie powyższych chodników ma odchylenie standardowe 2,0–3,4 cm. Przy krawężnikach i pod ścianami lokalnie większa, np. pod podcieniem D7DA do około 22 cm. Do rejestracji wysokości można użyć jednego pola dla wszystkich warstw, z osobnym zachowaniem uskoków pomiędzy chodnikiem a jezdnią.

Kontrola węzłów z bay.gd. Y przefiltrowanego NMT przed dodaniem uskoków krawężnika. W nawiasie zmiana względem wysokości zapisanej w tym pliku. E i F odnoszą się do pierwotnych X,Z przed shifted.

- A −6,95 (−1,00), B −9,17 (−1,95), C −6,65 (−0,73), D −6,57 (−0,77).
- E −7,49 (−1,38), F −7,92 (−1,56), G −9,17 (−2,05), H −9,16 (−1,97), I −9,21 (−2,04).
- j −5,78 (−0,15), k0 −5,39 (+0,12), l −5,55 (−0,03), lower_d −6,57 (−0,71).

Przy korekcie istniejących węzłów należy przenieść całą pionową kolumnę punktów o wspólne Δ. Nadanie wspólnej wysokości górze i dołowi zlikwiduje krawężnik. Szczeliny pomiędzy warstwami należy sprawdzić szczególnie na połączeniach A–C i H–I. Przy długim boku A–B rozważyć dodatkowy przekrój przy X≈−230, by uchwycić zmianę pochylenia na zachód.

### Oznakowanie poziome

Odczyt pikseli WMS. Tolerancja ok. 0,1–0,25 m na jasnych krawędziach. W miejscach zacienionych lub mocno wytartych do 0,4 m. Wektory u podają kierunek długiego boku malowanego pasa. Pozycja każdego pasa to środek pierwszego plus k razy krok, k od zera.

- [Mościckiego](https://mapy.geoportal.gov.pl/wss/service/PZGIK/ORTO/WMS/HighResolution?SERVICE=WMS&VERSION=1.1.1&REQUEST=GetMap&LAYERS=Raster&STYLES=&SRS=EPSG:2180&BBOX=641989.41,240097.26,642009.41,240117.26&WIDTH=1000&HEIGHT=1000&FORMAT=image/jpeg), [węzeł OSM](https://www.openstreetmap.org/node/9217115734). Pięć pasów ok. 3,55 × 0,50 m, pierwszy [−177.16,58.38], krok [0.223,0.986], u [0.975,−0.224]. Środek przejścia [−176.71,60.35], o ok. 0,5 m na zachód względem OSM. Cień obejmuje część drugiego i trzeciego pasa. Linia zatrzymania od Nowego Światu, pięć prostokątów ok. 0,75 × 0,50 m, pierwszy [−173.27,57.16], krok [0.204,0.98] równoległy do ich długiej osi. [Zdjęcie boczne](https://radiokrakow.pl/media/cache/widen_992/media/data/34478/1979f971d83b8153b96c49e9e95e02ba.webp) potwierdza kostkę ceglastą przy narożniku i szarą wewnątrz placu. Przy wschodnim końcu pierwszego pasa import asphalt kończy się do około 1 m wcześniej niż wskazuje odczyt ortofotomapy, trzeba sprawdzić styk nawierzchni.
- [Nowy Świat](https://mapy.geoportal.gov.pl/wss/service/PZGIK/ORTO/WMS/HighResolution?SERVICE=WMS&VERSION=1.1.1&REQUEST=GetMap&LAYERS=Raster&STYLES=&SRS=EPSG:2180&BBOX=641999.63,240112.45,642019.63,240132.45&WIDTH=1000&HEIGHT=1000&FORMAT=image/jpeg), [węzeł OSM](https://www.openstreetmap.org/node/9249145034). Siedem pasów ok. 4 × 0,50 m, pierwszy [−169.97,45.86], krok [0.963,−0.283], u [0.277,0.961]. Środek [−167.08,45.01]. Linia zatrzymania od północy, siedem prostokątów ok. 0,75 × 0,50 m wzdłuż odcinka od [−171.02,41.72] do [−165.34,40.06]. Środkiem od południa dochodzi pojedyncza biała linia do czwartego pasa. Przy [−165.0,55.8] przechodzi w klin z ukośnymi pasami przed wysepką.
- [Zatoka po południowej stronie Mościckiego](https://mapy.geoportal.gov.pl/wss/service/PZGIK/ORTO/WMS/HighResolution?SERVICE=WMS&VERSION=1.1.1&REQUEST=GetMap&LAYERS=Raster&STYLES=&SRS=EPSG:2180&BBOX=641951.28,240111.80,641971.28,240131.80&WIDTH=1000&HEIGHT=1000&FORMAT=image/jpeg). Wschodni koniec przerywanej linii w przybliżeniu [−209.0,51.9], dalej skośnie do krawężnika przy [−209.8,53.79]. W kierunku zachodnim krótkie kreski biegną do [−225.0,45.5] i dalej poza kadr.

### Słupy i znaki

- [Latarnia na Sowińskiego przy wylocie](https://mapy.geoportal.gov.pl/wss/service/PZGIK/ORTO/WMS/HighResolution?SERVICE=WMS&VERSION=1.1.1&REQUEST=GetMap&LAYERS=Raster&STYLES=&SRS=EPSG:2180&BBOX=641967.41,240118.85,641983.41,240134.85&WIDTH=1000&HEIGHT=1000&FORMAT=image/jpeg). Biała wydłużona oprawa na krótkim prostym ramieniu skierowanym ku jezdni. W ALS siedem odbić od [−201.43,39.76] do [−202.46,40.27]. Środek klosza ok. [−202.30,40.10], góra +9,6 m. Oś słupa przy [−201.20,39.80], Y gruntu ok. −7,06. Pojedyncze odbicie na +2,97 m w pobliżu tej osi. [Zdjęcie od nr 4](https://img.truvvle.com/?src=aHR0cHM6Ly9pbWcudHJhdmVsZmVlZC5pby9oYWxsbWFubiUyRjIwMjAwODIzVDAwNDc0OTA0MVotSU1HXzU0MTAuanBn&width=2000) pokazuje w tym miejscu niebieski znak ruchu jednokierunkowego skierowany do wjeżdżających od Mościckiego.
- [Druga latarnia, przy wjeździe po wschodniej stronie](https://mapy.geoportal.gov.pl/wss/service/PZGIK/ORTO/WMS/HighResolution?SERVICE=WMS&VERSION=1.1.1&REQUEST=GetMap&LAYERS=Raster&STYLES=&SRS=EPSG:2180&BBOX=641962.41,240135.85,641982.41,240155.85&WIDTH=1000&HEIGHT=1000&FORMAT=image/jpeg). Siedem odbić od [−205.71,21.80] do [−207.02,22.06]. Środek oprawy [−206.70,21.97] na ok. +9,9 m. Słup ok. [−205.4,21.7], Y gruntu ok. −7,96. Oba miejsca ustawienia słupów mają tolerancję ok. ±0,3 m, końce ramion są pewniejsze. Pole jezdni siatki gry w punkcie pierwszej i drugiej podstawy jest dodatnie o ok. 0,25 i 0,7 m. Należy uzgodnić granicę chodnika z pozycjami słupów.
- [Słup na wysepce Krakowskiej](krakowska13.md) [−164.3,75.4], Y gruntu ok. −4,13. W imporcie chodnik w tej osi −4,81, najbliższa oprawa materiału lantern w [−164.095,85.848], odległość 10,45 m. Sześciu opraw wysepki w tej warstwie brak. [Zdjęcie wysepki](https://upload.wikimedia.org/wikipedia/commons/f/fd/Tarnow_kamienica_Krakowska_13.jpg) pokazuje B-2 przymocowany do słupa po lewej od strony fotografującego. Brązowe tablice kierunkowe na osobnym cienkim słupku ok. 0,9–1,3 m w prawo. Ze względu na drzewo brak pewnego miejsca wbicia tego słupka. Dwa wyraźne zespoły zwrotów w rejonie północnego końca wysepki [−165.12,65.62] +2,24–2,33 m i [−164.34,63.41] +2,48–2,64 m, brak odczytu symboli.
- Przy słoniu [−175.48,56.61], Y gruntu −5,00, trzy zwroty na +2,67–3,17 m. Na [zdjęciu od południa](https://radiokrakow.pl/media/cache/widen_992/media/data/34478/1979f971d83b8153b96c49e9e95e02ba.webp) wąski bok i tył znaku przy pierwszym pasie, prawdopodobnie D-6. Od strony Nowego Światu przed pasami [−173.08,44.44] trzy zwroty na +2,85–3,39 m i [−171.76,44.19] pojedynczy na +2,74 m. Pewne położenie skupień, bez potwierdzenia symboli. W v660/signs.json nie ma słupków dla tych dwóch przejść. W v660/groves.json i v660/moscickiego/groves.json nie ma drzew w obrębie −235 < X < −150, 5 < Z < 100. Przy dodawaniu zieleni należy osobno sprawdzić obiekty Krakowskiej.
- [Chodnik przy nr 4](https://img.truvvle.com/?src=aHR0cHM6Ly9pbWcudHJhdmVsZmVlZC5pby9oYWxsbWFubiUyRjIwMjAwODIzVDAwNDc0OTA0MVotSU1HXzU0MTAuanBn&width=2000). Przy krawędzi zatoki dwa niebieskie znaki na odrębnych słupkach. Bliższy fotografującemu P z symbolem koperty i białą tabliczką z wózkiem. Pozycja ok. [−194.18,61.10], Y gruntu −5,96. Odbicia na +2,72–3,15 m w 2025 i w tych samych współrzędnych w 2012 i 2017. Dalej ku zachodowi w 2017 r. [−199.12,58.63], Y gruntu −6,26, rzędne górnych zwrotów 211,03 i 211,58. Ten słupek słabiej potwierdzony. Widok zasłania rewers znaku.
- [Narożnik Sowińskiego 2](https://upload.wikimedia.org/wikipedia/commons/2/25/Tarnow_kamienica_Sowinskiego_2_1.jpg) i [widok od strony Mościckiego](https://upload.wikimedia.org/wikipedia/commons/7/79/Tarnow_kamienica_Sowinskiego_2_2.jpg). Wąski zielonkawoszary parkomat [−211.45,42.80], górna płaszczyzna +1,70–1,80 m, pięć zwrotów z 2025 r. i pięć z 2017 r. Obok od zachodu na [−212.2,43.04] wspólny słupek z bordową tabliczką ulicy i niebieskim oznaczeniem parkomatu. Odbicia z 2017 r. przy 209,86–209,97 m. Od strony Sowińskiego mały betonowy kosz, ok. [−211.0,41.95] z odczytu ortofotomapy, wys. szacowana 0,75–0,85 m. Przed ostatnim oknem M6 z [pomiaru frontu](naroznik4.md) trójkątny żółty A-20, orientacyjnie [−217.1,42.7] z tolerancją do 0,7 m. Obok parkingu od Sowińskiego dwa osobne znaki P, z prawej z tabliczką z wózkiem. Brak pewnych punktów podstaw obu.
