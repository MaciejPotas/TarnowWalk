# Drzewa przy Mościckiego

Stan analizy 30 grudnia 2026 r. Warstwa składa się z 56 pni z [modeli drzew GUGiK LoD1](https://www.geoportal.gov.pl/pl/dane/inne-dane/modele-3d-drzew/) i 22 punktów uzupełniających z [OpenStreetMap](https://www.openstreetmap.org/copyright). Źródłowy [ZIP Tarnowa](https://opendata.geoportal.gov.pl/InneDane/Drzewa3D/LOD1/2023/12/1263.zip) zawiera pomiary z chmury punktów. Data źródła w wybranych arkuszach to 6 września 2023 r. Dla OSM obowiązuje stan zapisany w [metryce danych](../sources.json) i licencja ODbL 1.0.

## Weryfikacja danych

| Arkusz w archiwum | Pnie | SHA-256 rozpakowanego GML |
|---|---:|---|
| 1263_M-34-66-D-d-4-3-2.gml | 4484 | ce9816b29c0e702125fa184eb95d2e4f438bbf179a915b7a62a8988d6674eb29 |
| 1263_M-34-66-D-d-4-4-1.gml | 3733 | 92d5131d077ed5731d4d9ede48540d474581059e750790039ae876a1020bc5eb |

W obu arkuszach jedno drzewo tworzą dwa osobne obiekty CityGML. Końcówka identyfikatora „-1” może należeć do pnia lub korony. Dla każdego z 8217 pni sprawdzono obecność wielokąta root-ID_Veg i zgodność wysokości wszystkich punktów jego podstawy z h_nmt. Do projektu trafia środek prostokąta opisanego na podstawie pnia, przeliczony z EPSG 2180 do układu gry. Wysokość pochodzi z veg:height. Zasięg ograniczono do 18 m od osi ulicy, pomiędzy X −1885 a −256. Fragment wschodni zachowuje dotychczasowe nasadzenia.

W pasie było 206 pni z pomiaru i 95 punktów OSM. Najpierw rozpatrzono wyższe drzewa pomiarowe, następnie pozostałe pomiary i OSM. Przy pierwszej przeszkodzie kandydat odpadał. Odrzucono 178 pozycji z powodu danych nawierzchni lub zbyt małego odstępu od krawędzi drogi, 11 ze względu na parkingi, 12 na ciągi piesze, 1 na przejście, 3 na ściany, 1 na oś ulicy i 17 na bliskość przyjętego pnia.

| Kontrolowana odległość pozioma | Minimum w wyniku |
|---|---:|
| Do innego nowego pnia | 3,899 m |
| Do wpisu w dotychczasowym v660/groves.json | 539,939 m |
| Do obrysu budynku | 2,612 m |
| Do obrysu parkingu | 2,493 m |
| Do osi toru | 9,061 m |
| Do osi lub krawędzi ciągu pieszego | 2,169 m |
| Do osi drogi dojazdowej | 5,489 m |
| Do osi ulicy | 5,921 m |
| Do przecięcia osi z nazwanym wlotem | 7,209 m |
| Do punktu przystanku | 13,795 m |
| Do punktu przejścia | 9,118 m |

Wysokości wybranych pni z GUGiK wynoszą od 6,44 do 25,88 m. Pozycja z modelu ALS ma dokładność ograniczoną przez metrową siatkę analizy koron. Pewność średnia dla położenia i wysokości, niska dla aktualnego stanu nasadzeń. Gatunki, kształty koron i wysokości drzew uzupełniających OSM pozostają niepotwierdzone. W grze skala modelu jest przybliżona. Kontrola odległości obejmuje środki pni i zarejestrowane przeszkody. Nadal potrzebne są testy kolizji w grze, kontroli wejść i wizualna ocena zasięgu gałęzi na tle elewacji.

## Odtworzenie

Z katalogu game, z Pythonem, NumPy i Shapely 2, po odtworzeniu ulicy i terenu według [metryki](../REFERENCES.md), uruchomić `python -B qa/moscickiego/trees.py FOLDER --download`. W prywatnym katalogu FOLDER musi się znajdować survey.osm zgodny z metryką. Skrypt pobiera dwa zakresy bajtów archiwum, weryfikuje sumy kontrolne arkuszy i zachowuje je w FOLDER. Przy ponownym użyciu lub z pełnym archiwum pod nazwą drzewa.zip pominąć opcję pobierania.

Wynikowy plik FOLDER/groves.json zawiera w każdym wierszu danych X, Z, skalę, kod źródła oraz zmierzoną wysokość w metrach. Kod 7 oznacza GUGiK ze skalą wysokość / 9 ograniczoną do przedziału 0,58–1,8. Kod 6 oznacza OSM, skalę 1 i wartość null w polu wysokości. Powtórne uruchomienie dla tej samej wersji danych dało 78 pozycji i SHA-256 `8108e6de305513cd59d18b91ec8f56fd29f4bcc56b1d734d3a96ccf8250b99b5`. Surowe archiwum i arkusze pozostają poza projektem.
