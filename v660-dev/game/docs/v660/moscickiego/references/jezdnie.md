# Kierunki przejazdu i pomiary oznakowania Mościckiego

Stan analizy 30 grudnia 2026 r. Indeksy od zera dotyczą `axis` w `v660/moscickiego/roads.json`. Pary [X,Z] w metrach, X rośnie na wschód, Z na południe. Dane dotyczą odtworzenia ruchu w grze. Nie ma tu bieżącej kontroli znaków w terenie ani tymczasowych ograniczeń.

### Trasa dla samochodu

- **Na zachód** od Nowego Światu 0 → 6 → 74, w prawo na łącznik Szujskiego, przy jego końcu STOP i w lewo główną Szujskiego do 82. Dalej po Mościckiego 82 → 86 → 87. Jadąc prosto przez skrzyżowanie z Hodowlaną, zająć lewy z dwóch pasów na zachód. Wjazd w Hodowlaną na północ wymaga prawego pasa i skrętu w 86.
- **Na wschód** od Hodowlanej 87 → 86 → 82 → 80 → 74 → 6. W 6 skręcić w lewo w Sowińskiego. Powrót do 0 wymaga pętli przez Rogoyskiego, Kopernika i Nowy Świat. Droga od 6 pod prąd do 0 jest wykluczona.
- **Nie ma drugiej zachodniej jezdni Mościckiego na 80–82.** Północne pasy należą do dwukierunkowej Szujskiego. Zachodni pas Szujskiego oddziela od południowego wlotu podwójna ciągła. [Łącznik przy Dobrej 205220652](https://www.openstreetmap.org/way/205220652) ma kierunek 82 → 80. [Zakaz skrętu 4233534](https://www.openstreetmap.org/relation/4233534) obowiązuje z Szujskiego 173066536 na 205220652 w węźle 1838930817. Sam zakaz dotyczy innego manewru niż próba przejazdu 80 → 82. Przejazd w tym drugim kierunku wyklucza `oneway=yes`.
- [Początkowy odcinek 255877872](https://www.openstreetmap.org/way/255877872) ma kierunek 0 → 6. Na [ortofotomapie początku ulicy](https://mapy.geoportal.gov.pl/wss/service/PZGIK/ORTO/WMS/HighResolution?SERVICE=WMS&VERSION=1.1.1&REQUEST=GetMap&LAYERS=Raster&STYLES=&SRS=EPSG:2180&BBOX=641956.71,240082.35,642020.71,240146.35&WIDTH=1000&HEIGHT=1000&FORMAT=image/jpeg) widać miejsca postojowe i jeden wolny tor między zaparkowanymi pojazdami. Pole liczby pasów w `parts` ma wartość zastępczą 2 także na 0–6 oraz 80–82, bo `survey.py` stosuje domyślne `lanes=2` przy braku tego tagu. Na obu odcinkach prowadzić jeden kierunek. Na odcinku 6–80 w rejestrze nie ma dróg jednokierunkowych na osi Mościckiego.

Podstawą są [dane © współtwórców OpenStreetMap na ODbL](https://www.openstreetmap.org/copyright), [wycinek użyty przez survey.py](https://api.openstreetmap.org/api/0.6/map?bbox=20.9560,50.0100,20.9840,50.0170) oraz ortofotomapa GUGiK. Sprawdzono kierunki dróg, relacje ograniczeń skrętu, węzły STOP oraz ciągłość po wspólnych identyfikatorach węzłów. Poniżej podano osobno oś z `survey.project` oraz przybliżony środek pasa odczytany ze zdjęć. Współrzędne obrazu przeliczono z EPSG:2180 przez WGS84 i tę samą funkcję gry. Pomiar wzrokowy ma niepewność około 0,5–1 m, większą pod drzewami i na łukach.

### Objazd 74 → 82

| Odcinek w kolejności przejazdu | Przebieg i pasy | Długość osi |
|---|---|---:|
| [173067542 v5](https://www.openstreetmap.org/way/173067542/history/5) | Od 1838926247 do 1838930843 na północ, odwrotnie do kolejności zapisu. Ruch dwukierunkowy, na zdjęciu po jednym pasie w przeciwnych kierunkach z poszerzeniem na wlocie. | 86,38 m |
| [173066536 v15](https://www.openstreetmap.org/way/173066536/history/15) | Od 1838930843 do 1838930817 na zachód, odwrotnie do kolejności zapisu. Ruch dwukierunkowy, po jednym pasie. Dodatkowy lewoskręt od wschodu przy skrzyżowaniu i zatoka autobusowa po stronie północnej. | 182,15 m |
| [287851505](https://www.openstreetmap.org/way/287851505) | 82 → 86 na zachód pasy lewy na wprost i prawy do skrętu w Hodowlaną. W przeciwnym kierunku jeden pas. | — |
| [833077265](https://www.openstreetmap.org/way/833077265) | 86 → 87 na zachód jeden pas. Jadąc od zachodu na wschód są dwa, lewy do skrętu i prawy na wprost. | — |

Dwa odcinki Szujskiego nie mają tagu `lanes`. Liczba pasów na nich wynika z widocznego oznakowania. W `links` obie drogi są skrócone do końcówek przy Mościckiego. Pełny przebieg osi objazdu 268,53 m, 13 węzłów, ze wspólnym węzłem w pozycji 4.

```json
[
  [-1608.077,-169.161],[-1606.488,-172.738],[-1605.499,-178.389],
  [-1615.072,-248.068],[-1615.836,-254.418],[-1630.147,-252.971],
  [-1672.498,-248.256],[-1717.075,-243.448],[-1739.137,-241.673],
  [-1753.840,-240.682],[-1761.682,-240.307],[-1772.799,-240.234],
  [-1797.059,-243.537]
]
```

W tej samej kolejności identyfikatory OSM wynoszą 1838926247, 13250414151, 13250414152, 13250414153, 1838930843, 8789875667, 1838930799, 2201174279, 2201174278, 1838918630, 1838918638, 1838918635, 1838930817.

[Węzeł 13250414151](https://www.openstreetmap.org/node/13250414151) ma STOP w kierunku południowym. Nie dotyczy jazdy z 74 na północ. [Węzeł 13250414153](https://www.openstreetmap.org/node/13250414153) ma STOP w kierunku północnym. Przed lewoskrętem z łącznika widoczna ciągła poprzeczna od [−1612.2,−248.0] do [−1607.4,−248.2], dalej ukośny odcinek ku wschodowi. Do zatrzymania doprowadzić przód pojazdu. Przejście z azylem [3144593564](https://www.openstreetmap.org/node/3144593564) jest po wschodniej stronie toru lewoskrętu, przy [−1601.1,−255.1]. [Przejście na Chyszowskiej](https://www.openstreetmap.org/node/5469405086) leży na wlocie północnym.

### Punkty kontroli środków pasów

Wartości w blokach podano w kolejności jazdy. Na łukach i w cieniu są to interpolowane punkty prowadzące między widocznymi liniami i krawędziami. Dodatkowe przesuwanie ich o połowę pasa wypchnęłoby tor poza jego środek. Oś OSM nie wszędzie pokrywa się z linią między pasami.

- [Skręt w łącznik](https://mapy.geoportal.gov.pl/wss/service/PZGIK/ORTO/WMS/HighResolution?SERVICE=WMS&VERSION=1.1.1&REQUEST=GetMap&LAYERS=Raster&STYLES=&SRS=EPSG:2180&BBOX=640542.21,240312.85,640597.21,240367.85&WIDTH=1000&HEIGHT=1000&FORMAT=image/jpeg), [otoczenie całego łącznika](https://mapy.geoportal.gov.pl/wss/service/PZGIK/ORTO/WMS/HighResolution?SERVICE=WMS&VERSION=1.1.1&REQUEST=GetMap&LAYERS=Raster&STYLES=&SRS=EPSG:2180&BBOX=640497.21,240313.85,640632.21,240448.85&WIDTH=1000&HEIGHT=1000&FORMAT=image/jpeg), [wlot z linią STOP](https://mapy.geoportal.gov.pl/wss/service/PZGIK/ORTO/WMS/HighResolution?SERVICE=WMS&VERSION=1.1.1&REQUEST=GetMap&LAYERS=Raster&STYLES=&SRS=EPSG:2180&BBOX=640536.71,240392.35,640586.71,240442.35&WIDTH=1000&HEIGHT=1000&FORMAT=image/jpeg) i [obszar wyłączony z ruchu na zachód od wlotu](https://mapy.geoportal.gov.pl/wss/service/PZGIK/ORTO/WMS/HighResolution?SERVICE=WMS&VERSION=1.1.1&REQUEST=GetMap&LAYERS=Raster&STYLES=&SRS=EPSG:2180&BBOX=640482.21,240373.85,640573.21,240464.85&WIDTH=1000&HEIGHT=1000&FORMAT=image/jpeg). Po zatrzymaniu skręcać w otwarciu między azylem a skośnym kreskowaniem. Na Szujskiego jechać po **północnej** stronie kreskowanego pola. [Obrys pola](https://mapy.geoportal.gov.pl/wss/service/PZGIK/ORTO/WMS/HighResolution?SERVICE=WMS&VERSION=1.1.1&REQUEST=GetMap&LAYERS=Raster&STYLES=&SRS=EPSG:2180&BBOX=640517.71,240397.35,640565.71,240445.35&WIDTH=1000&HEIGHT=1000&FORMAT=image/jpeg) w przybliżeniu prowadzi przez [−1659.2,−249.6], [−1647.5,−252.9], [−1637.8,−254.7], [−1629.8,−255.6], [−1624.8,−255.5], [−1618.7,−251.7], [−1630.5,−250.8].

```json
[
  [-1592.1,-163.4],[-1598.1,-166.5],[-1600.5,-169.1],[-1602.0,-173.2],
  [-1602.5,-179.8],[-1604.7,-198.8],[-1607.6,-222.0],[-1609.8,-239.0],
  [-1610.7,-248.1],[-1611.7,-252.1],[-1614.0,-256.0],[-1617.0,-258.0],
  [-1620.2,-258.4],[-1629.2,-257.2],[-1636.8,-256.2],[-1648.0,-254.6],
  [-1659.3,-252.5],[-1671.6,-250.6],[-1693.9,-247.8]
]
```

- Dla kontroli **południowa** strona tego samego pola, przeciwległy pas na wschód do skrzyżowania Szujskiego. Na północ od jezdni pozostaje zatoka [Szujskiego 07](https://www.openstreetmap.org/node/4000734023), oddzielona linią przerywaną.

```json
[[-1693.9,-243.9],[-1671.6,-246.9],[-1659.3,-248.2],[-1648.1,-248.4],[-1637.0,-248.8],[-1621.1,-249.6],[-1613.9,-250.7]]
```

- [Od Chyszowskiej](https://mapy.geoportal.gov.pl/wss/service/PZGIK/ORTO/WMS/HighResolution?SERVICE=WMS&VERSION=1.1.1&REQUEST=GetMap&LAYERS=Raster&STYLES=&SRS=EPSG:2180&BBOX=640474.71,240387.35,640530.71,240443.35&WIDTH=1000&HEIGHT=1000&FORMAT=image/jpeg) [wzdłuż zielonego klina](https://mapy.geoportal.gov.pl/wss/service/PZGIK/ORTO/WMS/HighResolution?SERVICE=WMS&VERSION=1.1.1&REQUEST=GetMap&LAYERS=Raster&STYLES=&SRS=EPSG:2180&BBOX=640411.71,240371.35,640493.71,240453.35&WIDTH=1000&HEIGHT=1000&FORMAT=image/jpeg) i [dalej do zbiegu ulic przy Dobrej](https://mapy.geoportal.gov.pl/wss/service/PZGIK/ORTO/WMS/HighResolution?SERVICE=WMS&VERSION=1.1.1&REQUEST=GetMap&LAYERS=Raster&STYLES=&SRS=EPSG:2180&BBOX=640355.71,240367.35,640431.71,240443.35&WIDTH=1000&HEIGHT=1000&FORMAT=image/jpeg). Zachodni pas Szujskiego leży po północnej stronie podwójnej linii ciągłej. Przy rozszerzeniu do trzech pasów przejść na tor na wprost, po lewej od prawego pasa do skrętu w Hodowlaną.

```json
[[-1693.9,-247.8],[-1715.9,-245.8],[-1738.5,-243.8],[-1751.3,-242.8],[-1763.1,-242.7],[-1772.1,-243.4],[-1782.4,-244.3],[-1790.8,-245.7],[-1796.7,-247.3],[-1804.2,-247.9],[-1815.6,-251.1],[-1830.9,-255.0],[-1842.5,-257.6],[-1859.1,-261.5]]
```

- [Rozdzielenie jezdni w kierunku centrum](https://mapy.geoportal.gov.pl/wss/service/PZGIK/ORTO/WMS/HighResolution?SERVICE=WMS&VERSION=1.1.1&REQUEST=GetMap&LAYERS=Raster&STYLES=&SRS=EPSG:2180&BBOX=640391.71,240376.35,640435.71,240420.35&WIDTH=1000&HEIGHT=1000&FORMAT=image/jpeg) i [zbliżenie kreskowania](https://mapy.geoportal.gov.pl/wss/service/PZGIK/ORTO/WMS/HighResolution?SERVICE=WMS&VERSION=1.1.1&REQUEST=GetMap&LAYERS=Raster&STYLES=&SRS=EPSG:2180&BBOX=640386.21,240381.85,640429.21,240424.85&WIDTH=1000&HEIGHT=1000&FORMAT=image/jpeg). Po przejeździe przez tory pojazd powracający do centrum po Mościckiego odchodzi w prawo, na **południe** od kreskowanego trójkąta. Pozostanie na północ od trójkąta prowadzi na wschód Szujskiego. Na wysokości X = −1763 orientacyjne Z kolejnych torów od północy wynoszą −242,7 na zachód Szujskiego, −238,5 na wschód Szujskiego, −231,5 na wschód Mościckiego. Rejon −1786 do −1770 jest zacieniony, szerokość pomalowanej wysepki jest przybliżeniem.

```json
[[-1848.8,-252.8],[-1831.7,-248.7],[-1819.1,-245.7],[-1807.0,-243.2],[-1797.5,-241.3],[-1786.9,-238.1],[-1778.0,-235.9],[-1771.8,-234.2],[-1763.5,-231.5],[-1751.0,-228.6],[-1730.9,-221.8]]
```

- [Przejazd kolejowy i wlot Hodowlanej](https://mapy.geoportal.gov.pl/wss/service/PZGIK/ORTO/WMS/HighResolution?SERVICE=WMS&VERSION=1.1.1&REQUEST=GetMap&LAYERS=Raster&STYLES=&SRS=EPSG:2180&BBOX=640285.71,240372.35,640387.71,240474.35&WIDTH=1000&HEIGHT=1000&FORMAT=image/jpeg). Alternatywny tor skrętu na północ przez wschodnią połówkę przejścia, na prawym pasie.

```json
[[-1804.8,-250.7],[-1815.5,-254.8],[-1830.3,-258.7],[-1843.9,-262.7],[-1849.7,-265.0],[-1851.4,-268.8],[-1852.1,-275.7]]
```

### Pętla od 6 do 0 w centrum

[Komunikat miasta z 15 lipca 2025 r.](https://www.tarnow.pl/Dla-mieszkancow/Aktualnosci/Miasto/Zmiany-w-organizacji-ruchu) precyzuje kierunek na Kopernika od Rogoyskiego do Nowego Światu i zmianę Sowińskiego od 16 lipca. [Wcześniejszy komunikat](https://www.tarnow.pl/Dla-mieszkancow/Aktualnosci/Miasto/Zmiana-w-organizacji-ruchu-na-ulicach-Batorego-i-Sowinskiego) wyjaśnia, że na Batorego w przeciwnym kierunku dopuszczono rowery. Samochód nie może użyć Batorego jako skrótu z Sowińskiego do Nowego Światu.

Pętla ma 609,64 m po osi i 30 węzłów. Wszystkie odcinki są jednokierunkowe zgodnie z kolejnością OSM. Ostatnia kolumna odnosi się do geometrii `v660/ways.json` zastanej w chwili analizy. Brak ciągłej drogi dla auta w bazowych danych gry. W granicach tych danych przejazd powrotny można zakończyć po skręcie na Sowińskiego w 6. Nie przeprowadzano testu jazdy w silniku.

| Ulica | Way | Indeksy poniżej | W bazowej geometrii |
|---|---|---:|---|
| Sowińskiego | [209936978](https://www.openstreetmap.org/way/209936978) | 0–6 | tak |
| Sowińskiego | [959988569](https://www.openstreetmap.org/way/959988569) | 6–9 | brak |
| Rogoyskiego | [201786683](https://www.openstreetmap.org/way/201786683) | 9–12 | brak |
| Kopernika | [396321165](https://www.openstreetmap.org/way/396321165) | 12–17 | brak |
| Nowy Świat | [540519296](https://www.openstreetmap.org/way/540519296) | 17–20 | brak |
| Nowy Świat | [1122311045](https://www.openstreetmap.org/way/1122311045) | 20–23 | brak |
| Nowy Świat | [396841176](https://www.openstreetmap.org/way/396841176) | 23–28 | tak |
| Nowy Świat | [1579799413](https://www.openstreetmap.org/way/1579799413) | 28–29 | tak |

```json
[
  [-203.594,51.483],[-204.274,39.373],[-209.876,13.198],[-220.733,-38.449],
  [-224.287,-71.660],[-228.209,-113.342],[-231.414,-147.185],[-233.837,-158.303],
  [-236.034,-170.340],[-236.445,-172.074],[-237.454,-183.898],[-236.864,-194.863],
  [-235.389,-218.102],[-233.163,-217.883],[-231.697,-217.744],[-213.542,-216.626],
  [-178.423,-214.457],[-172.183,-214.189],[-174.279,-157.417],[-174.623,-147.158],
  [-174.450,-126.609],[-174.527,-124.928],[-176.742,-77.758],[-178.223,-57.175],
  [-181.919,-13.979],[-180.879,-5.024],[-176.588,11.959],[-166.809,44.882],
  [-165.683,49.776],[-167.685,56.933]
]
```

### Starowolskiego i Malczewskiego

Na [ortofotomapie z wlotami](https://mapy.geoportal.gov.pl/wss/service/PZGIK/ORTO/WMS/HighResolution?SERVICE=WMS&VERSION=1.1.1&REQUEST=GetMap&LAYERS=Raster&STYLES=&SRS=EPSG:2180&BBOX=641799.21,240097.85,641890.21,240188.85&WIDTH=1000&HEIGHT=1000&FORMAT=image/jpeg) widać dwie zebry na Mościckiego, jedną na Malczewskiego i przejście bez pasów na Starowolskiego. [Zbliżenie linii i południowej zebry](https://mapy.geoportal.gov.pl/wss/service/PZGIK/ORTO/WMS/HighResolution?SERVICE=WMS&VERSION=1.1.1&REQUEST=GetMap&LAYERS=Raster&STYLES=&SRS=EPSG:2180&BBOX=641809.71,240119.35,641835.71,240145.35&WIDTH=1000&HEIGHT=1000&FORMAT=image/jpeg) pozwala odróżnić poprzeczne ciągłe za przejściami od linii przerywanych przed nimi. Kierunek STOP odnosi się do ruchu samochodów po Mościckiego. Środki przejść podano w umownym punkcie OSM. Współrzędne krańców linii wynikają z pomiaru obrazu.

| Kierunek | Przerywana przed zebrą | Zebra | Ciągła STOP za zebrą |
|---|---|---|---|
| Na zachód od Nowego Światu | [−343.7,21.9] → [−342.7,24.7] | [7196233080](https://www.openstreetmap.org/node/7196233080) [−346.853,26.507] | [13250414147](https://www.openstreetmap.org/node/13250414147) [−352.3,22.3] → [−350.9,27.3] |
| Na wschód od Krasińskiego | [−364.3,32.9] → [−363.4,35.7] | [7196233079](https://www.openstreetmap.org/node/7196233079) [−360.539,31.005] | [13250414148](https://www.openstreetmap.org/node/13250414148) [−356.8,31.1] → [−355.5,35.6] |

Na osi Mościckiego STOP wypada w 16 na zachód i 18 na wschód. W obu przypadkach odstęp między zebrą a linią jest krótki. Przy animacji zatrzymania ustawić przód przed ciągłą i uwzględnić zajętość przejścia przez pieszych. [Malczewskiego](https://www.openstreetmap.org/node/7196233078) ma pasy przy [−352.510,36.339]. [Starowolskiego](https://www.openstreetmap.org/node/7196233081) ma przejście nieoznaczone przy [−355.472,21.922].

### Dalsze zatrzymania

- [Krasińskiego](https://mapy.geoportal.gov.pl/wss/service/PZGIK/ORTO/WMS/HighResolution?SERVICE=WMS&VERSION=1.1.1&REQUEST=GetMap&LAYERS=Raster&STYLES=&SRS=EPSG:2180&BBOX=641707.21,240080.85,641762.21,240135.85&WIDTH=1000&HEIGHT=1000&FORMAT=image/jpeg) ma cztery zebry. STOP na zachód w 23, [13250414149](https://www.openstreetmap.org/node/13250414149), linia [−439.0,52.5] → [−437.9,57.2]. STOP na wschód w 25, [13250414150](https://www.openstreetmap.org/node/13250414150), linia [−445.7,59.9] → [−444.4,64.2]. Ze zdjęcia środki zebr na Mościckiego około [−430.0,55.7] i [−451.6,61.0], na drodze poprzecznej [−443.3,51.5] i [−439.8,66.0].
- W 30 [Sikorskiego](https://www.openstreetmap.org/node/584467152) i w 43 [Pułaskiego](https://www.openstreetmap.org/node/1838930836) ruch regulowany światłami. Dla usytuowania wysięgników zob. [kartę Pułaskiego](pulaskiego.md).

### Pas postojowy przy Sowińskiego, nr 6–8

[Ortofotomapa GUGiK](https://mapy.geoportal.gov.pl/wss/service/PZGIK/ORTO/WMS/HighResolution?SERVICE=WMS&VERSION=1.1.1&REQUEST=GetMap&LAYERS=Raster&STYLES=&SRS=EPSG:2180&BBOX=641921.71,240092.35,641981.71,240152.35&WIDTH=750&HEIGHT=750&FORMAT=image/jpeg). Kadr 60 × 60 m, 8 cm na piksel. Punkt odniesienia to węzeł 6 przy [−203.594,51.483]. Odległość s rośnie w kierunku 7, t w stronę numerów 6 i 8. Środki pięciu aut wypadają na s ≈ 8,74 / 14,29 / 19,73 / 26,77 / 33,41 m, przy t ≈ 3,01 / 3,04 / 3,11 / 3,01 / 2,85 m. Analiza powtarzalności jasności co 1 m dała t ≈ 2,19 − 0,01176 · s dla s od 10 do 42 m. Sprawdzenie w pasach co 4 m dało kolejno t = 2,01 / 2,03 / 2,01 / 1,94 / 1,88 / 1,82 / 1,76 / 1,74 / 1,67 m. Poprzeczne zamknięcie przy s ≈ 5,26 m. Po zachodniej stronie widoczność końca linii ograniczają pojazdy. Na potrzeby modelu przyjęto s ≈ 45,3 m. Krawędź chodnika t ≈ 4,19 m na odcinku środkowym. Wysokość krawężnika i rytm oznakowania są przybliżone.

Wcześniejsza powierzchnia pochodzi z krakowska.glb. Między asfaltem a chodnikiem znajdowała się dodatkowa warstwa chodnika, częściowo w świetle pasa postoju. Korekta obejmuje osobne trójkąty z obu partii asfaltu, obu partii chodnika i odcinek krawężnika. Pomiary pozycji pojazdu są względem siatek renderu i kolizji w działającej grze. Siatka DEM w tym miejscu nie jest powierzchnią jezdną.
