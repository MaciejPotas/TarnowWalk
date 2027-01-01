### osm-1021606367 · Mościckiego 31B

[PRG](https://ogcapi.geoportal.gov.pl/res/ims/maps/prg_ad/apiFeatures/collections/PunktAdresowy/items?bbox=20.9741,50.01071,20.97785,50.01181&f=json&limit=250) umieszcza 31B w [−766.16,70.62]. [EGiB](egib.md) identyfikuje budynek jako 126301_1.0230.105501_BUD o powierzchni ok. 119,75 m². [BDOT10k](https://opendata.geoportal.gov.pl/bdot10k/12/1263_GML.zip), OT_BUBD_A c55f2865-f110-11ea-982f-b8ca3aa2e5c2, wersja z 7 września 2020 r., geometria z EGiB, 119,72 m², dwie kondygnacje wg [zestawienia](../levels.csv). [Obrys OSM](https://www.openstreetmap.org/way/1021606367) jest uproszczony i przesunięty ku ulicy. [Ortofotomapa budynku i bramy](https://mapy.geoportal.gov.pl/wss/service/PZGIK/ORTO/WMS/HighResolution?SERVICE=WMS&VERSION=1.1.1&REQUEST=GetMap&LAYERS=Raster&STYLES=&SRS=EPSG:2180&BBOX=641396.41,240090.65,641425.41,240119.65&WIDTH=1000&HEIGHT=1000&FORMAT=image/jpeg) i [szerszy widok drzew przy 31 i 31B](https://mapy.geoportal.gov.pl/wss/service/PZGIK/ORTO/WMS/HighResolution?SERVICE=WMS&VERSION=1.1.1&REQUEST=GetMap&LAYERS=Raster&STYLES=&SRS=EPSG:2180&BBOX=641396.61,240081.35,641450.61,240135.35&WIDTH=1000&HEIGHT=1000&FORMAT=image/jpeg). [ALS z lat 2012, 2017, 2025 i korekty rzędnych](dom29.md) oraz [ALS z 2023 r.](https://opendata.geoportal.gov.pl/NumDaneWys/DanePomiaroweLAZ/78660/78660_1429209_M-34-66-D-d-4-4-1-3.laz) na tym samym arkuszu. W 2012 r. w miejscu domu była zieleń. W 2017 r. widoczny już główny dach i jeszcze niższa część frontowa. Dla wysokości docelowych przyjęto rok 2025.

Układ [X,Z] = [−767.865,71.846] + s [0.999375,−0.035358] + t [−0.035358,−0.999375]. Początek w wierzchołku nr 3 z pierwotnego obrysu OSM, t w głąb posesji, H w m PL-EVRF2007-NH. Rzut BDOT w świecie gry, domknąć do pierwszego wierzchołka.

```
[[-764.51,50.86],[-763.82,70.88],[-772.17,70.84],[-772.15,70.61],
 [-768.06,70.66],[-768.27,63.78],[-767.88,63.77],[-767.93,62.17],
 [-771.52,62.28],[-771.86,51.10]]
```

### Dwa różne przekroje

- Przy jezdni ściana szerokości 8,35 m biegnie od s≈−4,27 t≈1,16 do s≈4,07 t≈0,82. Odcinek zachodni do s≈−0,16 ma tylko ok. 0,22 m grubości. Za nim otwarty pas. Dla s od −4,15 do −0,9 i t 2–9,5 wszystkie 347 trafień ALS 2025 mają H od ok. 201,1 do 201,44. Najczęściej H 201,15–201,20. Przy ścianie w s≈−0,65 poziom 201,21. Jasny wąski pas na ortofotomapie w tej części nie wystarcza do uzasadnienia kolejnego pełnego dachu. Od ulicy do H 205,15–205,23 sięga zarówno obramowanie jak i przylegająca zieleń.
- Parterowa część wschodnia s≈−0,16 do 4,07, od t≈1 do 9,67. Na zachodniej ścianie uskok o 0,39 m w stronę wschodnią przy t≈8,07. Płaski jasnoszary dach H≈204,028 + 0,0089s + 0,0010t, 451 próbek. Boki wystają ponad połać. Na s≈−0,1 H 205,03–205,12, po przeciwnej stronie na s≈3,65–4,0 H 205,11–205,18. Przednia krawędź do H 205,26. W 2017 r. sam stropodach miał H ok. 203,86.
- Tylny dom s≈−3,32 do 4,09 i t≈9,67–20,86. Oba szczyty prostopadłe do osi podjazdu. Okapy przy s≈−3,1 i 4,05 na H≈206,7–206,8. Zachodnia połać H≈209,298 + 0,8231s + 0,0020t (376 odbić), wschodnia H≈210,125 − 0,8201s − 0,0034t (418). Kalenica od [−767.74,62.11] do [−768.17,50.99], H≈209,70, nachylenie obu połaci ok. 39,4°. Szare krycie z regularnymi liniami od kalenicy do okapu. Połać wschodnia w cieniu. Punkt s 3,76 t 9,71 H 207,69 przy samym krańcu nie wystarcza do umieszczenia dużego komina.

### Dojście i widoczność od ulicy

- [Ogrodzenie](https://www.openstreetmap.org/way/1138961265) od [−772.90,72.93] do [−760.47,72.91]. Trafienia na t ok. −0,85 do H 203,15–203,28 przed parterem, bardziej rozłożysta zieleń po stronie zachodniej. Od s≈4,2 na wschód górne odbicia na H 202,63–202,90. W tym miejscu [brama](https://www.openstreetmap.org/node/10616261939) [−762.03,72.92], s≈5,79, t≈−1,28, prześwit w planie ok. 3,1 m. [Podjazd](https://www.openstreetmap.org/way/1138961266) od [−762.04,74.14] do [−762.83,53.77]. Zostawić przejazd na wschód od s=4,1. Widać go również na zdjęciu lotniczym.
- Grunt przed ogrodzeniem na t≈−2 H≈201,05, przy t≈−1 H≈201,10, za nim t≈0,3 H≈201,17. Na podjeździe s≈4,3–6,6 do t≈11 H≈201,03–201,10, dalej przy s≈5,3 do t≈19 H≈201,03–200,98. Przy samej ścianie na s≈4,3 H≈201,12–201,16. Za domem przy t≈21,5 H≈201,08–201,18.
- Od wschodu przy parterze dwa powroty ze ściany przy s≈4,2 t 8,85 i 9,29 H 202,80 i 202,48. W tylnej części 24 odbicia układają się wzdłuż s 4,13–4,20 przy t 10,59–20,74 H 202,02–203,38. Brak rozpoznawalnej wnęki. Starsze odczyty z 2017 r. dotyczą wcześniejszego stanu ścian. Nie udało się potwierdzić osi drzwi, okien ani podziałów bramy na fotografii ulicznej. Najlepiej udokumentowany jest dostęp od wschodu.

### Drzewa przy 31 i 31B

Położenia pni wg OSM, pomiary koron w ALS 2025 w klasie 5 powyżej H 205,8. Rzut X × Z podano od 1. do 99. percentyla i zaokrąglono. Środek to mediany X i Z w obrębie korony. H dolne to 5. percentyl w tej samej próbie. Na styku koron dokładność zasięgu spada do ok. 1 m. Przed wstawieniem sprawdzić istniejące drzewa w tych miejscach.

| Drzewo | Pień [X,Z] | H gruntu | Środek korony [X,Z] | Rzut X × Z w m | H dolne / szczyt |
|---|---|---|---|---|---|
| [Przy wjeździe do 31B](https://www.openstreetmap.org/node/10616261743) | [−758.18,76.83] | 201,01 | [−757.04,76.73] | 10,6 × 9,2 | 207,69 / 218,95 |
| [Przed wschodnim występem 31](https://www.openstreetmap.org/node/10616261744) | [−744.17,77.49] | 201,01 | [−742.71,77.57] | 7,5 × 8,1 | 207,86 / 218,87 |
| [Za linią ogrodzenia przy 29](https://www.openstreetmap.org/node/10616261745) | [−736.61,71.69] | 201,05 | [−736.97,69.28] | 10,5 × 11,3 | 207,27 / 221,04 |

Na tyłach 31B korony [−764.85,43.20] i [−769.50,47.75] zachodzą na siebie, wspólny szczyt H 211,48 w [−765.62,45.15]. Od strony [nr 33](dom33.md) dwie wąskie korony ze szczytami [−775.82,57.82] H 213,37 oraz [−775.65,63.67] H 211,65. Przy podjeździe 31B między [−762,54] i [−761,70] niższa zieleń o zmiennej szerokości i H do ok. 204. Szczegóły zabudowy sąsiada podano [osobno](dom31.md).
