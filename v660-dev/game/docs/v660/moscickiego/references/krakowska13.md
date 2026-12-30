# Krakowska 13 · narożnik przy początku Mościckiego

Uzupełnienie [pierwszych pomiarów E4BE w styki.md](styki.md), [nr 4 od Mościckiego](naroznik4.md) i [identyfikacji pierzei](narozniki.md). Wymiary w metrach, wysokości bezwzględne w PL-EVRF2007-NH, T oznacza lokalny chodnik. s rośnie od pierwszego węzła krawędzi do drugiego, d dodatnie na zewnątrz.

### Podstawa odczytów

- [Zdjęcie główne, 5248 × 4000](https://upload.wikimedia.org/wikipedia/commons/f/fd/Tarnow_kamienica_Krakowska_13.jpg), [opis](https://commons.wikimedia.org/wiki/File:Tarnow_kamienica_Krakowska_13.jpg). Widok niemal na wprost wejścia pod wieżą. Dla skalowania do 2080 × 1585 px środek narożnych drzwi wypada przy x 1068, iglica przy x 1028, pierwsza witryna od Mościckiego przy x 1274. Poziomy odczytane z fotografii oszacowano po dopasowaniu projekcji przestrzennej do środków parapetów, lukarn i narożników trzech ścian. Zwykle 0,10–0,20 m niepewności w pionie, do ok. 0,35 m w poziomie, więcej przy uciętych polach i na iglicy.
- [Ujęcie wzdłuż Krakowskiej w kierunku zachodnim](https://upload.wikimedia.org/wikipedia/commons/5/56/Uk%C5%82ad_urbanistyczny_miasta_Tarnowa_-_ul._Krakowska_-_1..JPG) pozwala porównać boczne okna wieży, zwężenie dachu i lukarnę. [Widok z chodnika przy nr 4](https://img.truvvle.com/?src=aHR0cHM6Ly9pbWcudHJhdmVsZmVlZC5pby9oYWxsbWFubiUyRjIwMjAwODIzVDAwNDc0OTA0MVotSU1HXzU0MTAuanBn&width=2000) pokazuje ostatnie dwie osie parteru od Mościckiego. [Witryna Sajbazar](https://sajbazar.pl/userdata/public/upload/sklepstacjonarnyfoto.jpg) pokazuje profil i podziały po przeciwnej stronie. Aktualnych najemców od Mościckiego nie potwierdzono.
- [Narożnik z góry](https://mapy.geoportal.gov.pl/wss/service/PZGIK/ORTO/WMS/HighResolution?SERVICE=WMS&VERSION=1.1.1&REQUEST=GetMap&LAYERS=Raster&STYLES=&SRS=EPSG:2180&BBOX=641978.91,240074.85,642016.91,240112.85&WIDTH=1000&HEIGHT=1000&FORMAT=image/jpeg), [pokrycie, lukarny i układ kominów](https://mapy.geoportal.gov.pl/wss/service/PZGIK/ORTO/WMS/HighResolution?SERVICE=WMS&VERSION=1.1.1&REQUEST=GetMap&LAYERS=Raster&STYLES=&SRS=EPSG:2180&BBOX=641976.91,240074.65,642002.91,240100.65&WIDTH=1000&HEIGHT=1000&FORMAT=image/jpeg), [naloty ALS GUGiK 2012, 2017, 2025 i linki do arkuszy](start2.md), [obrys OSM](https://www.openstreetmap.org/way/221182552), [powiązanie ewidencyjne](egib.md). Do położenia w planie użyto skanów, ponieważ górne krawędzie na zwykłej ortofotomapie mają lokalne przesunięcie rzędu kilkudziesięciu centymetrów. Do porównania odbić ze starszych skanów posłużył miejscowy profil gruntu. Przy szacowaniu szerokości otworów uwzględniono mniejszą dostępność wnętrza ościeży dla promienia skanera.

### Węzły i chodnik

LoD2 ma podstawę 208,64 dla E4BE i 208,15 dla E4BF. Połacie E4BE wypadają w skanie 2025 o ok. 0,17 m powyżej LoD2, różnica dla środkowych połaci od podwórza to 0,16–0,18, od ulicy 0,18–0,24 z uwzględnieniem lukarn. Dodanie stałej 0,17 do rzędnych dachu dobrze odtwarza kalenicę ok. 233,20 m. Podstawa modelu nie reprezentuje przyległego spadzistego chodnika.

| Węzeł E4BE | Węzeł E4BF | [X,Z] według E4BE | ΔX E4BF wobec E4BE |
|---:|---:|---|---:|
| 14 | 9 | [−188.14,65.66] | −0,01 |
| 0 | 8 | [−190.95,71.40] | 0 |
| 1 | 7 | [−192.11,70.84] | 0 |
| 2 | 6 | [−195.22,77.19] | −0,01 |

ΔZ = 0 dla całego styku. Węzły 14 i 2 można zespolić z już przyjętymi węzłami nr 4. Na odcinku 14 → 0 kalenica spotyka granicę przy [−190.40,70.28]. Na odcinku 0 → 1 poziom LoD2 w obu końcach wynosi 232,25. Dalej do węzła 2 spadek do 227,90. Na zachodzie sąsiad E4C0 przylega wzdłuż węzłów 8 → 9 → 10. Uliczne ściany zaczynają się w węźle 10.

| Krawędź | Odcinek w kierunku s | Długość | Osie pięter s | T przy osiach |
|---:|---|---:|---|---|
| 10 | [−191.60,92.94] → [−175.93,83.46] | 18,31 | 1,95 / 5,35 / 9,30 / 13,15 / 16,65 | 209,73 / 209,86 / 209,97 / 210,11 / 210,25 |
| 11 | [−175.93,83.46] → [−174.79,80.54] | 3,13 | ok. 1,41 | 210,31 |
| 12 | [−174.79,80.54] → [−181.71,68.81] | 13,62 | 2,58 / 6,92 / 11,33 | 210,17 / 210,04 / 209,83 |
| 13 | [−181.71,68.81] → [−188.14,65.66] | 7,16 | 2,70 / 5,60 | 209,55 / 209,39 |

T to mediana klasy gruntu w 2025 w pasie d 0,15–1,60, po 0,55 m na boki od osi. Przy s 9,30 na krawędzi 10 tylko dwa trafienia, wynik zgodny z interpolacją chodnika pod wykuszem. Na styku z nr 4 ok. 209,30, przy załamaniu 13/12 ok. 209,70–209,72. W poprzek chodnik łagodnie opada ku jezdni. Na krawędzi 13 w s 3,5 przy d 0,25 rzędna 209,55, przy d 1,75 rzędna 209,45, dalej d 3,75 rzędna 209,50. Na krawędzi 12 w s 3,5 te same próbki mają 210,21 / 210,13 / 210,12, w s 11,5 odpowiednio 209,85 / 209,83 / 209,91. Przed drzwiami pod wieżą poziom utrzymuje się blisko 210,31 do d ok. 2,3.

### Rysunek parteru

Wspólna pozioma linia nadproży 214,02. Na fotografii w przeliczeniu na 2080 px wypada pomiędzy wierszami 1255–1268 dla krawędzi 12, 1272–1274 dla 11 oraz 1278–1283 dla dwu wschodnich witryn ściany 10. Pod szkleniem cienkie czerwone parapety, w cokole kratki z ciemnych pionowych prętów w prostokątnych ramach. Spód okien na krawędziach 12 i 13 ok. 210,9. Górna powierzchnia cokołu przy filarach ok. 211,05–211,15. Jego kamienne bloki mają dwa–cztery widoczne rzędy poziomych spoin zależnie od pochylenia chodnika.

- **13.** Dwie wąskie witryny w kolorze białym. W świetle ościeży zarejestrowano po 7 i 10 odbić przy ok. 210,87, odpowiednio w s 1,96–3,37 oraz 4,86–6,30, najgłębiej d −0,55 i −0,59. Ok. 0,8–0,9 m muru przed stykiem z nr 4. Na ujęciu wzdłuż chodnika pod oboma polami ciemne kratki z pionowymi prętami. Powyżej obu pól płaskie prostokątne wnęki. Przy początku krawędzi 13 miedzianobrązowy pion spustu, z obejmami, szerszym łączeniem przy cokole i zaślepką rewizyjną przy chodniku. Powyżej pierwszego piętra brak widoku prawie na wprost, obie osie potwierdzają skany z 2012 i 2017.
- **12.** Trzy białe witryny z nadświetlem. Zasięgi przy ościeżach w projekcji na lico s ok. 1,1–3,8 / 5,45–8,7 / 10,3–13,0, z niepewnością do 0,35 przy dalszych krawędziach. Odpowiadają im węższe zakresy w głębi z [pomiaru ALS](styki.md). Dwa pionowe słupki przechodzą przez wszystkie poziomy szklenia, dzieląc każdą witrynę na wąskie boki po ok. 20% szerokości i szerszy środek. Jedna poprzeczka na ok. 212,95. Kratki piwniczne pod witrynami, dobrze widoczna pierwsza, szer. ok. 0,7 m. Na niezasłoniętych odcinkach prostokątne cofnięcia w tynku o szerokości witryny na 214,22–214,73. Dolne partie witryn w starszym ujęciu przesłonięte od wewnątrz żółtawymi płytami.
- **11.** Na wprost wejście w s ok. 0,72–2,20, z białym profilem. Wąskie pole po lewej szer. ok. 0,32 m, szersze skrzydło na prawo od niego. Poprzeczka oddzielająca nierozcięte nadświetle wypada na ok. 212,70. Próg tuż nad chodnikiem, z uwagi na cień i niepewność rzutu zdjęcie nie wyznacza osobnego stopnia. Między drzwiami i pierwszą witryną od Mościckiego jasnoróżowy filar bez poziomych spoin. Przy oknie na piętrze widać zwisający przewód.
- **10.** Od strony Krakowskiej 15 kolejno witryna i drzwi pod wspólnym turkusowym szyldem Sajbazar, wąskie wejście do budynku pod wykuszem, a dalej dwie wysokie witryny. [Bliższy widok sklepu](https://sajbazar.pl/userdata/public/upload/sklepstacjonarnyfoto.jpg) pokazuje cienkie pionowe listewki tła, biały kursywny napis, podświetlany od tyłu, sięgający poniżej dolnej krawędzi tablicy. Na ujęciu ogólnym długość tablicy ok. 5,8–6,2 m, s ok. 0,8–6,8 i poziomy ok. 214,1–214,95. Drzwi przy s 4,6 z niskim progiem i szkleniem po prawej, górne pole okna z lewej wyższe od pola nad drzwiami. Pod wykuszem wejście szer. ok. 1,1 m w s ok. 8,9–10,0. Na zdjęciu ogólnym nad nim ciemna pionowa tablica z czerwonym owalem i niżej mniejsza purpurowa na 212,4–212,9. Z prawej duża jasnoszara tablica z drobnymi polami i przyciski. Ostatnie dwie witryny szer. ok. 2,3 m, z jednym pionowym słupkiem i poprzeczką na 213,0. Kraty w obu niskich cokołach. Pomiędzy ostatnią witryną a wejściem pod wieżą jasny, ukośny korpus kamery ściennej przy nadprożu.

### Piętra, wykusze i opaski

| Element | Parapet | Poprzeczka | Nadproże | Detal |
|---|---:|---:|---:|---|
| I piętro | 216,04 | 217,50 | 218,31 | Prosta biała rama, na płycinie pod oknem delikatny ukośny wzór |
| II piętro | 220,10 | 221,55 | 222,47 | Biały uskok nad otworem, na części górnych kwater ciemna kolista rozeta |
| III piętro | 224,17 | 225,50 | 226,38 | Nad prostym otworem jasna obwódka zwieńczona łukiem odcinkowym do ok. 226,95 |

Na fasadzie nadproża i parapety są niemal poziome. Zmienia się wysokość nad chodnikiem. Pod wykuszem od Mościckiego względem T = 210,04 parapety wypadają na +6,0 / +10,06 / +14,13. Przy nr 4 w s 5,60 na +6,65 / +10,71 / +14,78. W narożniku od Krakowskiej w s 16,65 na +5,79 / +9,85 / +13,92. Przy wejściach na balkony na III piętrze próg niżej od parapetu, na poziomie samej płyty.

- **Podziały poziome.** Pomiędzy parterem a pierwszym piętrem ciągły profilowy pas ok. 214,94–215,20 z ciemną czerwonobrązową obróbką górnej krawędzi i drobnymi kolcami. W środkach filarów oraz na bokach wykuszy wąskie wystające oprawy oświetleniowe, poziome, zwykle na 216,1–216,2. Widoczny łączący je cienki kabel. Nad oknami I piętra wąski poziomy profil i płaskie prostokątne wnęki na 218,45–219,02. Pod parapetami II piętra relief z trzema płytkimi uskokami do ok. 219,15–219,35. Na 223,0–223,2 kolejne ciągłe wąskie obramienie z ciemnoczerwoną kapą. Pod parapetami ostatniej kondygnacji krótsze jasne płyciny o podciętych rogach. Szeroki gzyms pod okapem ma kilka równoległych białych stopni od ok. 227,45 do 228,10.
- **Szerokości.** Płaskie okna w ścianie 12 ok. 1,4 m w świetle i do ok. 1,9 m z obramieniem. Biały środkowy słupek dzieli otwór na dwa pola. W ścianie 13 oba otwory mają przy parapetach 1,1–1,45 m odległości między skrajnymi odbiciami w głębi. Nadproży w tej ścianie nie udało się potwierdzić równie dobrze. Front każdego z dwóch dużych prostokątnych wykuszy ma jeden otwór szer. ok. 1,9 m z trzema niemal równymi polami i jedną poprzeczką, na bokach wąskie okna szer. ok. 0,48–0,6 m. Na drugim piętrze motyw rozety w skrajnych kwaterach górnych. Na zdjęciu ogólnym kilka szyb otwartych.
- **Wykusz 12.** Na I i II piętrze s ok. 4,85–8,98, czoło w d ok. 1,15. Dolny profil i płyta s ok. 4,76–9,19, d do 1,44, na 215,19. Spód przechodzi od jasnego pasa do różowego zaokrąglenia, a na dole do znacznie węższej, spłaszczonej podstawy na ok. 214,3–214,4. Balkon na III piętrze s 4,74–9,23, d do 1,44 na 223,25–223,29. U góry ciemnobrunatna ażurowa balustrada do ok. 224,26 z gęstymi pionowymi prętami, poziomym ryglem i dużymi elipsami. Czerwone i białe donice za balustradą. Za nią szeroki otwór z wysokimi skrzydłami i górnym polem.
- **Wykusz 10.** Około s 7,04–11,42. Czoło w d 1,28–1,40, dolna i górna płyta do d 1,66. Poziomy 215,17 i 223,21. Ten sam układ opasek, na dole od strony ściany widać krótszy płaski odcinek. Na górze balustrada i widoczne donice jak od Mościckiego. Krawędź okapu od zachodu do wieży przechodzi z d ok. 0,5 do 0,85, część przesunięcia wynika ze stopniowego zwiększenia d samego lica względem prostej krawędzi 10.
- **Kolory zaobserwowane na zdjęciu głównym.** Mediany małych próbek tynku górnych kondygnacji od #cbc0bc do #d0c2bb, opaski ok. #cacbc5, parter #bd8f8a do #c0918e, kamień u dołu w świetle #794630, blacha od #26292c do #4f4745. Są to barwy przy oświetleniu zdjęcia. Nie należy traktować ich jako bezpośrednio zmierzonych właściwości materiałów.

### Wieża na skosie 11

Oś [−175.70,82.04] w układzie krawędzi 11 ma s = 1,41 i d = −0,30. Przyjęto za wspólną dla kolejnych przekrojów. Na odcinku od 215,6 do 227,5 dla s 0,04–3,13 i d > 0,10 w trzech skanach 229 odbić. Kwartyle odległości od osi 1,54 / 1,63 / 1,71 m, a 90. percentyl 1,79. Dla górnej obręczy 86 odbić, mediana 2,02 i 90. percentyl 2,17. Wymiar samej ściany szacunkowo r ok. 1,68 m. Oś wykuszu nie pokrywa się dokładnie ze środkiem krawędzi 11.

| Rzędna | Kształt ku górze |
|---|---|
| 214,3–215,2 | Podcięta różowa misa zwężona u dołu, nad nią profil i r ok. 1,82 na 215,19. Parter pod nią płaski. |
| 215,2–227,5 | Zaokrąglony wykusz. Na każdy rząd jedno dwuskrzydłowe okno ok. 1,1–1,2 m na osi i dwa węższe po ok. 0,45–0,55 m, na bokach nieco głębiej osadzone. Każde z poprzeczką jak w pozostałej części budynku. |
| 218,55–219,10 | Łukowy biały pas z drobnymi prawie kwadratowymi płycinami. Wyżej płaskie różowe pole i białe reliefy pod parapetami. |
| 223,1–223,3 i 226,4–226,55 | Ciemnoczerwona obróbka między kondygnacjami i na górze ostatnich okien jasny łukowy pas bez indywidualnych nadokienników. |
| 227,50–228,12 | Biały schodkowy gzyms wyprowadzony do r ok. 2,16, spinający obie pierzeje. |
| 228,12–229,52 | Ciemna blacha na ośmiobocznym cokole, r ok. 1,82. Widoczne trzy małe poziome okna 228,48–229,0, szer. ok. 0,82 z grubym białym obramieniem. |
| 229,52–229,98 | Kilkustopniowy ciemny okap, r ok. 1,96. Na środku jasny reflektor. |
| 230,0–231,7 | Ciemne łuski ułożone w ukośną kratę. Małe pojedyncze okienka na 231,0–231,34 w wystających oprawach, szer. ok. 0,30. Trzy widoczne strome daszki o podstawie ok. 0,65–0,75, z małymi kulkami i krótkimi iglicami do ok. 232,45. |
| 231,7–233,0 | Krzywoliniowe przejście. W skanie r ok. 1,62 przy 231,75, 1,55 przy 232,0, 1,23 przy 232,5, 1,09 przy 232,75, 0,91 przy 233,0. |
| 233,0–234,6 | Wąska szyja, następnie wystająca stopniowana listwa przy ok. 234,2–234,6. Pomiędzy 233,0 i 234,4 brak gęstego próbkowania. |
| 234,6–235,9 | Niewielka kopułka. Promień ok. 0,85 przy 234,75 i ok. 0,48 przy 235,75. |
| 235,9–237,4 | Cienka iglica z kulą przy ok. 236,5 i małą trójkątną chorągiewką u góry. Najwyższy zwrot w skanie 236,95. Górna końcówka z fotografii przy 237,4 ma niepewność ok. 0,4 m. |

### Lukarny i styki połaci

Od Mościckiego i Krakowskiej grafitowa blacha z regularnymi równoległymi rąbkami w kierunku spadku. Od podwórza jaśniejsza. Patrząc od wejścia narożnego, widać białe czoła lukarn z wąskim ciemnym obramieniem łukowego daszka. W środku po dwa smukłe jasne skrzydła, bez poziomej poprzeczki, łącznie ok. 1,15–1,2 m szerokości na 228,65–229,6. Ponad prostym nadprożem płytkie łukowe pole i ciemna krawędź blachy.

| Krawędź | Odcinki s na przedniej części daszków w ALS 2025 | Położenie czoła d |
|---:|---|---|
| 10 | 1,23–2,80 / 4,50–6,16 / 8,36–9,97 / 12,19–13,80 / 15,73–17,65 | od ok. −0,07 do 0,13 |
| 12 | 1,74–3,43 / 6,17–7,83 / 10,56–12,28 | ok. −0,16 |
| 13 | 1,97–3,55 | ok. −0,13 |

Przy krawędzi 12 mediana 230,27–230,29 w d od −0,55 do −0,15. Czołowy łuk ma wierzchołek na ok. 230,38. Dalej w głąb połaci w d ok. −0,95 mediana 230,37–230,40 i w d ok. −1,60 mediana 230,51–230,56, wierzch łuku ok. 230,65. Zanik przy d ok. −2,4. Na połaci 13 w drugiej osi odrębne małe okno dachowe widoczne na ortofotomapie, brak drugiej pełnej lukarny. Przy s 3,81–5,4 i d ok. −0,1 do −0,6 niskie podwyższenie do ok. 229,18, od s 5,6 stopniowo wzrasta do 229,62, od s 6,07 skok do 230,52 i dalej przejście w wyższe zwieńczenie przy E4BF. Najbliższe rąbki dachu nr 4 są czerwone, granica zmiany koloru dochodzi do styku budynków.

**Występy dachowe.** Środki i wymiary wyznaczone z najmniejszego prostokąta obejmującego najwyższe zwroty, z kontrolą orientacji na ortofotomapie. u to jednostkowy kierunek dłuższej krawędzi w układzie [X,Z]. Niepewność wymiarów ok. 0,15–0,25 m, otwory i cienkie rury mogą być mniejsze. Przy pomiarach od strony podwórza uwzględniono także niższe skupienia.

| [X,Z] | Długość × szer. | u | Wierzch | Przybliżona połać pod środkiem |
|---|---|---|---:|---:|
| [−190.21,72.10] | 2,72 × 0,47 | [0.90,0.43] | 233,67 | 232,22 |
| [−185.71,74.59] | 1,54 × 0,52 | [0.75,0.66] | 233,74 | 232,46 |
| [−181.39,79.19] | 2,86 × 0,51 | [0.86,−0.50] | 233,66 | 232,57 |
| [−184.76,81.03] | szersza podstawa ok. 1,9 × 1,3 i wąska czapa | ok. [0.86,−0.50] dla czapy | 233,29 / 233,59 | 232,27 |
| [−188.39,83.23] | 1,05 × 0,45 | [0.92,−0.40] | 233,72 | 232,16 |
| [−195.00,86.61] | 2,83 × 0,52 | [0.48,0.88] | 233,59 | 231,70 |

W pobliżu [−184.0,80.8] trzy wyższe odbicia na 234,68–234,70. Przy [−189.3,78.1] i [−187.3,77.5] dwa oddzielne skupienia, odpowiednio ok. 231,86 i 231,96. Przy [−191.2,80.7] ok. 231,87 z punktami do 232,10. Wokół tych ostatnich skupień na ortofotomapie widać również prostokątne świetliki. Nad połacią 12 obok wieży na fotografii wyróżnia się ceglany komin z ciemną czapą. Zdjęcie z ulicy nie pozwala określić materiału wszystkich pozostałych kominów.

### Wyposażenie chodnika i skrzyżowania

- Od strony nr 4 przy fasadzie 13 chodnik z drobnych szarych kostek układanych równolegle do elewacji. Rozszerzenie narożne w ujęciu od wschodu z prostokątnych czerwonawych kostek układanych w jodełkę. Szeroka biała linia zamyka miejsce postojowe od strony skrzyżowania, dodatkowe oznaczenie P po zewnętrznej stronie chodnika. Przy witrynie Sajbazar większe jasnoszare płyty. Na ortofotomapie naprzeciw krawędzi 12 widać zatokę jednego auta równolegle do kierunku Nowego Światu i od strony Krakowskiej dwa zakrzywione pasy wokół zieleni.
- W [−178.9,65.2] okrągłe szaroniebieskie zadaszenie, r ok. 0,8. Na obrzeżu 29 odbić na 212,75–213,0 i cztery przy środku na 213,50–213,75. Grunt ok. 209,8. Przypomina zwieńczenie słupa ogłoszeniowego. Funkcja niepotwierdzona. Przy [−176.3,88.3] duża jasna okrągła donica, średnica ok. 2,2, rant na 210,50–210,75, korona przyciętego drzewa do 213,75.
- **Latarnia na wysepce.** Środek słupa ok. [−164.3,75.4], teren ok. 210,7. Sześć cienkich wygiętych ramion srebrzystoszarych rozdziela się przy 222,1–222,9. Odczytane w ALS górne powierzchnie głów opraw kolejno [−167.0,75.9] na 223,8 / [−165.9,73.5] na 224,4 / [−163.7,72.8] na 224,2 / [−161.6,74.8] na 223,9 / [−162.4,77.4] na 223,9 / [−165.0,77.9] na 223,8. Zdjęcie pokazuje srebrną obudowę, spody opraw ciemne z jasnym prostokątnym kloszem. Niżej poziomy wysięgnik ze zwisającą jasną kopułą i cienki przewód. Obok brązowy kierunkowskaz z jasnymi napisami oraz czerwony znak zakazu wjazdu. Za słupem świerk, w 2025 r. korona blisko [−163.7,73.2] do 220,0, ok. 9,3 m powyżej gruntu. Zachować pojedyncze drzewo, jeśli figuruje już w zestawie zieleni.
