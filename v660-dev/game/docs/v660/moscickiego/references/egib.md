# Porównanie 221 obrysów z miejską ewidencją budynków

Stan sprawdzony 30 grudnia 2026 r. Data obiektów w miejskim [WFS Tarnowa](https://wms.umt.tarnow.pl/iip/ows?SERVICE=WFS&REQUEST=GetCapabilities) to 29 grudnia 2026 r. Kolumna „WFS” otwiera zapytanie o budynki wokół środka danej pozycji. Identyfikatory porównano z [inwentaryzacją](../INVENTORY.csv), w której geometria pochodzi z innych źródeł i okresów. Nazwy, charakterystykę fasad i wysokości należy sprawdzać w [kartach pomiarów](pomiary.md). Odczyty z WFS są bieżące i po aktualizacji mogą dać inne wyniki.

- 17 okien o boku 215 m z zakładką 10 m. Dane WFS 1.0.0, warstwa ms:budynki, pola ID_BUDYNKU i RODZAJ, geometria w EPSG:2178. Przeliczono współrzędne na EPSG:2180, odjęto odciętą 642176,714621 m, Z uzyskano odejmując rzędną od 240167,35196 m. Po usunięciu powtórzeń było 979 budynków w otoczeniu ulicy. Żaden z nich nie miał wypełnionego pola KONDYGNACJE_NADZIEMNE.
- Dla każdej pozycji obliczono przecięcia z obrysami ewidencji. Uwzględniono pola większe niż 0,5 m². Podane procenty oznaczają udział danego przecięcia w powierzchni obrysu gry. W nawiasie symbol rodzaju budynku według miasta. Kolejność malejąco według powierzchni wspólnej. Kilka wpisów często wskazuje podział jednego korpusu na części ewidencyjne.
- W 195 przypadkach pojedynczy obiekt miejski pokrywa co najmniej 80% obrysu gry. Dla 13 pozycji nie znaleziono przecięcia powyżej progu. Brak przypisania wymaga sprawdzenia ortofotomapy, skanu wysokości oraz widoku z ulicy. Same różnice w ewidencji nie wystarczają do usunięcia budynku. Przykładowo [stacja paliw](https://stacjevaldi.pl/assets/169.webp) ma widoczne na zdjęciu zadaszenia bez osobnych budynków w WFS.
- [osm-221183006](dachy.md) ma obecnie otwarty od góry dziedziniec z przodu i obiekt 112_BUD z tyłu, zgodnie ze skanem z 2025 r. Dla E8F1 przy nr 31 [widok z góry](https://mapy.geoportal.gov.pl/wss/service/PZGIK/ORTO/WMS/HighResolution?SERVICE=WMS&VERSION=1.1.1&REQUEST=GetMap&LAYERS=Raster&STYLES=&SRS=EPSG:2180&BBOX=641389.71,240061.35,641465.71,240137.35&WIDTH=1000&HEIGHT=1000&FORMAT=image/jpeg) nadal pokazuje czerwony dach przy chodniku. [Ewidencja](https://integracja.gugik.gov.pl/cgi-bin/KrajowaIntegracjaEwidencjiGruntow?SERVICE=WMS&VERSION=1.1.1&REQUEST=GetMap&LAYERS=budynki&STYLES=&SRS=EPSG:2180&BBOX=641389.71,240061.35,641465.71,240137.35&WIDTH=1000&HEIGHT=1000&FORMAT=image/png) pokazuje tylko tylny dom w obrębie tej posesji. W [numerycznym modelu pokrycia terenu GUGiK z 27 kwietnia 2025 r.](https://opendata.geoportal.gov.pl/NumDaneWys/NMPT/83023/83023_1723991_M-34-66-D-d-4-4.asc) mediana w rzucie E8F1 to 207,48 m przy gruncie w pobliżu 200,84 m. Późniejsze istnienie zabudowy pozostaje do sprawdzenia.
- Inaczej wypada DF0E na zapleczu nr 55, X −1025,37 i Z 17,11. Nie ma odpowiadającego mu budynku w WFS. W powyższym modelu powierzchni percentyle 5, 50 i 95 w jego rzucie wynoszą odpowiednio 200,02, 200,06 i 200,12 m, tak jak na otaczającym terenie. To mocna przesłanka usunięcia budynku z 2017 r. Pozostawić wolną przestrzeń. Liczby obliczono dla wszystkich środków komórek 0,5 × 0,5 m w obrysach, w PL-EVRF2007-NH, suma SHA-256 źródła `7d9ca2347b92b28e1a3a4bf040218c133e6716fed541fc913105383495e21823`.

## Odcinek 1

| ID | WFS | Przecięcia z EGiB |
|---|---|---|
| DA14 | [1][wfs1] | 126301_1.0230.308_BUD (m) 99.9% |
| D9AB | [1][wfs1] | 126301_1.0230.307_BUD (m) 100.0% |
| E4BE | [1][wfs1] | 126301_1.0250.105520_BUD (m) 100.0% |
| E4C0 | [1][wfs1] | 126301_1.0250.105523_BUD (m) 100.0% |
| E4BF | [1][wfs1] | 126301_1.0250.105521_BUD (m) 100.0% |
| D7DA | [1][wfs1] | 126301_1.0230.303_BUD (h) 99.9% · 126301_1.0230.304_BUD (m) 0.1% |
| D7DB | [1][wfs1] | 126301_1.0230.304_BUD (m) 100.0% |
| E0D4 | [2][wfs2] | 126301_1.0250.117_BUD (h) 99.9% |
| E0E6 | [2][wfs2] | 126301_1.0250.176_BUD (b) 90.2% · 126301_1.0250.105532_BUD (b) 9.1% · 126301_1.0250.105519_BUD (i) 0.7% |
| DC6F | [1][wfs1] | 126301_1.0230.302_BUD (h) 99.9% |
| E253 | [2][wfs2] | 126301_1.0250.105518_BUD (i) 99.9% |
| osm-221182696 | [2][wfs2] | 126301_1.0250.177_BUD (t) 98.6% |
| D7D4 | [2][wfs2] | 126301_1.0230.295_BUD (m) 99.9% |
| D7D3 | [2][wfs2] | 126301_1.0230.294_BUD (m) 99.9% |
| D760 | [2][wfs2] | 126301_1.0250.116_BUD (h) 100.0% |
| DA5D | [2][wfs2] | 126301_1.0230.381_BUD (h) 99.9% |
| osm-1077489184 | [2][wfs2] | — |
| D724 | [3][wfs3] | 126301_1.0230.291_BUD (m) 99.9% |
| E022 | [2][wfs2] | 126301_1.0250.179_BUD (t) 99.9% |
| D7D5 | [2][wfs2] | 126301_1.0230.296_BUD (t) 99.9% |
| osm-1076154096 | [2][wfs2] | 126301_1.0250.105537_BUD (i) 98.1% |
| D7D6 | [2][wfs2] | 126301_1.0230.297_BUD (h) 99.9% |
| E0D3 | [2][wfs2] | 126301_1.0250.115_BUD (z) 100.0% |
| D7D7 | [2][wfs2] | 126301_1.0230.298_BUD (m) 100.0% |
| D6AD | [3][wfs3] | 126301_1.0230.299_BUD (m) 100.0% |
| E0CF | [2][wfs2] | 126301_1.0250.110_BUD (b) 100.0% |
| E0D2 | [2][wfs2] | 126301_1.0250.114_BUD (m) 99.9% |
| E0D1 | [2][wfs2] | 126301_1.0250.113_BUD (h) 99.8% |
| osm-221183006 | [2][wfs2] | 126301_1.0250.112_BUD (i) 24.3% · 126301_1.0250.110_BUD (b) 2.2% |
| D7F4 | [2][wfs2] | 126301_1.0250.108_BUD (z) 97.9% |

## Odcinek 2

| ID | WFS | Przecięcia z EGiB |
|---|---|---|
| DA5F | [3][wfs3] | 126301_1.0230.229_BUD (m) 100.0% |
| E013 | [2][wfs2] | 126301_1.0230.228_BUD (m) 99.9% |
| DF80 | [2][wfs2] | 126301_1.0250.109_BUD (m) 99.9% |
| E012 | [2][wfs2] | 126301_1.0230.227_BUD (m) 100.0% |
| DC72 | [3][wfs3] | 126301_1.0230.226_BUD (m) 99.9% |
| E010 | [2][wfs2] | 126301_1.0230.224_BUD (t) 99.9% |
| E011 | [2][wfs2] | 126301_1.0230.225_BUD (m) 99.9% |
| DF7E | [2][wfs2] | 126301_1.0250.106_BUD (m) 100.0% |
| DB29 | [2][wfs2] | 126301_1.0230.223_BUD (m) 100.0% |
| osm-1144163856 | [2][wfs2] | — |
| DF7F | [2][wfs2] | 126301_1.0250.107_BUD (t) 99.9% |
| DF5C | [4][wfs4] | 126301_1.0230.221_BUD (m) 99.8% |
| DF7D | [2][wfs2] | 126301_1.0250.105_BUD (m) 100.0% |
| E00F | [4][wfs4] | 126301_1.0230.222_BUD (m) 100.0% |
| D67A | [4][wfs4] | 126301_1.0250.159_BUD (m) 99.9% |
| DF7C | [4][wfs4] | 126301_1.0250.104_BUD (m) 100.0% |
| osm-1144163767 | [4][wfs4] | — |
| DF7B | [4][wfs4] | 126301_1.0250.103_BUD (m) 100.0% |
| E10E | [4][wfs4] | 126301_1.0250.222_BUD (m) 99.9% |
| DF38 | [4][wfs4] | 126301_1.0230.152_BUD (m) 100.0% |
| DF37 | [4][wfs4] | 126301_1.0230.151_BUD (m) 99.9% |
| DF7A | [4][wfs4] | 126301_1.0250.101_BUD (t) 99.9% |
| osm-1141781255 | [4][wfs4] | — |
| DF79 | [4][wfs4] | 126301_1.0250.100_BUD (m) 100.0% |
| osm-1490284855 | [4][wfs4] | — |
| E0D5 | [4][wfs4] | 126301_1.0250.119_BUD (m) 100.0% |
| E0D6 | [4][wfs4] | 126301_1.0250.121_BUD (m) 99.9% |
| E056 | [4][wfs4] | 126301_1.0250.99_BUD (m) 100.0% |
| osm-1036991611 | [4][wfs4] | 126301_1.0250.120_BUD (t) 95.8% |
| DA10 | [4][wfs4] | 126301_1.0230.90_BUD (m) 99.9% |
| DA11 | [5][wfs5] | 126301_1.0230.91_BUD (m) 100.0% |
| D74B | [4][wfs4] | 126301_1.0250.98_BUD (m) 99.9% |
| E192 | [4][wfs4] | 126301_1.0250.138_BUD (m) 99.9% |
| E6C1 | [4][wfs4] | 126301_1.0250.139_BUD (h) 60.2% · 126301_1.0250.140_BUD (h) 39.7% |
| E191 | [4][wfs4] | 126301_1.0250.136_BUD (m) 99.9% |
| DF78 | [4][wfs4] | 126301_1.0250.97_BUD (m) 99.9% |
| D967 | [4][wfs4] | 126301_1.0230.89_BUD (b) 99.9% |
| E0E2 | [4][wfs4] | 126301_1.0250.96_BUD (t) 99.9% |
| DF77 | [4][wfs4] | 126301_1.0250.95_BUD (m) 100.0% |

## Odcinek 3

| ID | WFS | Przecięcia z EGiB |
|---|---|---|
| DEBC | [6][wfs6] | 126301_1.0250.81_BUD (h) 96.6% · 126301_1.0250.82_BUD (h) 1.5% |
| E86B | [6][wfs6] | 126301_1.0250.105528_BUD (i) 90.7% · 126301_1.0250.105530_BUD (h) 0.6% |
| DA70 | [6][wfs6] | 126301_1.0250.80_BUD (b) 97.8% |
| osm-229322869 | [6][wfs6] | 126301_1.0250.105528_BUD (i) 39.5% · 126301_1.0250.78_BUD (i) 37.0% · 126301_1.0250.79_BUD (i) 2.7% |
| DEBD | [6][wfs6] | 126301_1.0250.82_BUD (h) 99.0% · 126301_1.0250.83_BUD (h) 0.9% |
| DF45 | [6][wfs6] | 126301_1.0230.48_BUD (k) 99.9% |
| DEBE | [6][wfs6] | 126301_1.0250.83_BUD (h) 96.5% |
| DEBA | [6][wfs6] | 126301_1.0250.74_BUD (m) 99.9% |
| osm-229322765 | [6][wfs6] | — |
| DEB9 | [6][wfs6] | 126301_1.0250.73_BUD (m) 99.9% |
| DEB8 | [6][wfs6] | 126301_1.0250.72_BUD (m) 100.0% |
| DDFF | [6][wfs6] | 126301_1.0250.71_BUD (b) 100.0% |
| DEBF | [6][wfs6] | 126301_1.0250.84_BUD (m) 99.9% |
| DF44 | [6][wfs6] | 126301_1.0230.46_BUD (h) 100.0% |
| DEC0 | [6][wfs6] | 126301_1.0250.85_BUD (m) 99.9% |
| DF43 | [6][wfs6] | 126301_1.0230.45_BUD (h) 99.9% |
| DEC2 | [6][wfs6] | 126301_1.0250.89_BUD (m) 100.0% |
| DB21 | [7][wfs7] | 126301_1.0230.54_BUD (k) 99.8% |
| E0E1 | [6][wfs6] | 126301_1.0250.19_BUD (m) 99.9% |
| E7E6 | [6][wfs6] | 126301_1.0230.105473_BUD (m) 99.9% |
| E8F1 | [6][wfs6] | — |
| DC7B | [6][wfs6] | 126301_1.0250.21_BUD (h) 99.8% |
| osm-1021606367 | [6][wfs6] | 126301_1.0230.105501_BUD (m) 88.3% |
| E84A | [6][wfs6] | 126301_1.0250.92_BUD (h) 100.0% |
| DC7C | [6][wfs6] | 126301_1.0250.22_BUD (m) 100.0% |
| DF76 | [6][wfs6] | 126301_1.0250.94_BUD (s) 92.3% · 126301_1.0250.92_BUD (h) 7.3% |
| D6A9 | [6][wfs6] | 126301_1.0230.44_BUD (m) 99.9% |
| DF41 | [6][wfs6] | 126301_1.0230.41_BUD (h) 95.5% · 126301_1.0230.44_BUD (m) 2.5% |
| E01C | [6][wfs6] | 126301_1.0250.91_BUD (b) 99.9% |
| osm-229322893 | [6][wfs6] | 126301_1.0250.17_BUD (i) 91.5% · 126301_1.0250.94_BUD (s) 2.6% |
| DF42 | [6][wfs6] | 126301_1.0230.43_BUD (m) 100.0% |
| DEC3 | [6][wfs6] | 126301_1.0250.90_BUD (h) 99.9% |
| DC79 | [6][wfs6] | 126301_1.0250.16_BUD (m) 100.0% |
| DE7A | [6][wfs6] | 126301_1.0230.1_BUD (m) 99.8% |
| DD24 | [6][wfs6] | 126301_1.0230.39_BUD (m) 99.2% |

## Odcinek 4

| ID | WFS | Przecięcia z EGiB |
|---|---|---|
| D80E | [8][wfs8] | 126301_1.0249.109_BUD (m) 99.9% |
| DBBB | [8][wfs8] | 126301_1.0249.199_BUD (h) 99.9% |
| DC0E | [8][wfs8] | 126301_1.0172.228_BUD (m) 100.0% |
| DBBA | [8][wfs8] | 126301_1.0249.198_BUD (h) 99.9% |
| DBB9 | [8][wfs8] | 126301_1.0249.197_BUD (m) 99.9% |
| DA2A | [8][wfs8] | 126301_1.0172.225_BUD (m) 99.9% |
| osm-946412136 | [8][wfs8] | 126301_1.0249.105531_BUD (m) 62.4% |
| DB08 | [8][wfs8] | 126301_1.0249.196_BUD (m) 100.0% |
| DF14 | [8][wfs8] | 126301_1.0172.329_BUD (m) 100.0% |
| E8A5 | [8][wfs8] | 126301_1.0249.105524_BUD (m) 89.1% |
| DA6D | [8][wfs8] | 126301_1.0249.195_BUD (t) 99.9% |
| DB06 | [8][wfs8] | 126301_1.0249.193_BUD (m) 99.9% |
| DF13 | [8][wfs8] | 126301_1.0172.328_BUD (m) 99.9% |
| DF12 | [8][wfs8] | 126301_1.0172.327_BUD (m) 99.9% |
| DB05 | [8][wfs8] | 126301_1.0249.192_BUD (m) 99.9% |
| DB02 | [8][wfs8] | 126301_1.0249.189_BUD (t) 99.9% |
| DB00 | [8][wfs8] | 126301_1.0249.187_BUD (m) 99.9% |
| DB01 | [8][wfs8] | 126301_1.0249.188_BUD (m) 99.9% |
| DB03 | [8][wfs8] | 126301_1.0249.190_BUD (h) 99.9% |
| DB04 | [8][wfs8] | 126301_1.0249.191_BUD (t) 99.8% |
| DF11 | [8][wfs8] | 126301_1.0172.326_BUD (h) 99.9% |
| D870 | [8][wfs8] | 126301_1.0172.374_BUD (m) 99.9% |
| D86F | [8][wfs8] | 126301_1.0172.373_BUD (m) 99.9% |
| E36B | [8][wfs8] | 126301_1.0249.105518_BUD (m) 42.1% · 126301_1.0249.105517_BUD (m) 24.9% · 126301_1.0249.105516_BUD (m) 19.0% |
| E1B1 | [8][wfs8] | 126301_1.0249.79_BUD (m) 99.9% |
| E3B7 | [8][wfs8] | 126301_1.0249.183_BUD (i) 57.8% · 126301_1.0249.182_BUD (h) 42.1% |
| E0FE | [8][wfs8] | 126301_1.0172.371_BUD (h) 99.4% |
| DAFF | [8][wfs8] | 126301_1.0249.181_BUD (m) 99.9% |
| D766 | [8][wfs8] | 126301_1.0249.180_BUD (m) 99.9% |
| D96F | [8][wfs8] | 126301_1.0172.375_BUD (i) 99.9% |
| DAFE | [8][wfs8] | 126301_1.0249.179_BUD (h) 99.8% |
| DF10 | [8][wfs8] | 126301_1.0172.324_BUD (h) 98.0% |
| E0E0 | [8][wfs8] | 126301_1.0249.177_BUD (m) 100.0% |
| DAFD | [8][wfs8] | 126301_1.0249.176_BUD (m) 100.0% |
| DA4E | [9][wfs9] | 126301_1.0249.175_BUD (m) 99.9% |
| DF0E | [9][wfs9] | — |
| DA4D | [9][wfs9] | 126301_1.0249.174_BUD (m) 99.9% |
| DF0D | [9][wfs9] | 126301_1.0172.321_BUD (m) 99.9% |
| DA4C | [9][wfs9] | 126301_1.0249.168_BUD (m) 93.8% |
| DA48 | [9][wfs9] | 126301_1.0249.168_BUD (m) 98.3% |
| DF0B | [9][wfs9] | 126301_1.0172.319_BUD (m) 99.9% |
| DF0C | [9][wfs9] | 126301_1.0172.320_BUD (t) 99.9% |
| DF0A | [9][wfs9] | 126301_1.0172.318_BUD (h) 99.9% |
| DE54 | [9][wfs9] | 126301_1.0172.317_BUD (h) 100.0% |
| DC10 | [9][wfs9] | 126301_1.0172.231_BUD (m) 100.0% |

## Odcinek 5

| ID | WFS | Przecięcia z EGiB |
|---|---|---|
| DA4B | [9][wfs9] | 126301_1.0249.172_BUD (m) 100.0% |
| DA63 | [9][wfs9] | 126301_1.0249.169_BUD (m) 99.9% |
| DE52 | [10][wfs10] | 126301_1.0172.315_BUD (m) 100.0% |
| DA4A | [9][wfs9] | 126301_1.0249.171_BUD (h) 100.0% |
| E0CD | [11][wfs11] | 126301_1.0232.137_BUD (m) 100.0% |
| DD2C | [10][wfs10] | 126301_1.0172.314_BUD (m) 99.9% |
| DE50 | [12][wfs12] | 126301_1.0172.311_BUD (m) 99.5% |
| osm-229322773 | [10][wfs10] | 126301_1.0172.313_BUD (m) 80.3% |
| E0CB | [11][wfs11] | 126301_1.0232.134_BUD (m) 99.9% |
| DE4E | [12][wfs12] | 126301_1.0172.304_BUD (m) 99.6% |
| DE4D | [12][wfs12] | 126301_1.0172.303_BUD (t) 94.1% |
| E0CC | [11][wfs11] | 126301_1.0232.135_BUD (m) 99.9% |
| E0CA | [11][wfs11] | 126301_1.0232.133_BUD (m) 99.9% |
| E0FD | [12][wfs12] | 126301_1.0172.297_BUD (m) 100.0% |
| osm-1569562350 | [12][wfs12] | 126301_1.0172.105457_BUD (i) 92.4% |
| DD97 | [12][wfs12] | 126301_1.0172.293_BUD (m) 100.0% |
| DD98 | [12][wfs12] | 126301_1.0172.295_BUD (m) 99.9% |
| osm-1017772985 | [12][wfs12] | 126301_1.0172.294_BUD (t) 87.4% |
| DD96 | [12][wfs12] | 126301_1.0172.292_BUD (m) 99.9% |
| DE49 | [12][wfs12] | 126301_1.0172.299_BUD (m) 99.9% |
| D75E | [12][wfs12] | 126301_1.0232.132_BUD (m) 100.0% |
| E080 | [12][wfs12] | 126301_1.0173.13_BUD (m) 99.9% |
| D96A | [12][wfs12] | 126301_1.0173.11_BUD (m) 99.9% |
| E0C9 | [12][wfs12] | 126301_1.0232.130_BUD (m) 97.9% |
| E07E | [12][wfs12] | 126301_1.0173.9_BUD (m) 99.9% |
| osm-229326940 | [13][wfs13] | — |
| DFC5 | [12][wfs12] | 126301_1.0173.7_BUD (m) 99.9% |
| E0C8 | [13][wfs13] | 126301_1.0232.129_BUD (m) 99.9% |
| DFC2 | [12][wfs12] | 126301_1.0173.4_BUD (m) 100.0% |
| DFC3 | [13][wfs13] | 126301_1.0173.5_BUD (m) 100.0% |

## Odcinek 6

| ID | WFS | Przecięcia z EGiB |
|---|---|---|
| E0C7 | [13][wfs13] | 126301_1.0232.127_BUD (m) 99.8% |
| osm-1569562351 | [13][wfs13] | 126301_1.0232.128_BUD (i) 84.8% |
| E0C6 | [13][wfs13] | 126301_1.0232.126_BUD (t) 99.8% |
| E13D | [13][wfs13] | 126301_1.0173.26_BUD (m) 93.3% |
| E0C5 | [13][wfs13] | 126301_1.0232.125_BUD (t) 99.8% |
| DFC1 | [13][wfs13] | 126301_1.0173.3_BUD (m) 99.9% |
| DF5F | [13][wfs13] | 126301_1.0232.124_BUD (m) 100.0% |
| E0C2 | [13][wfs13] | 126301_1.0232.121_BUD (h) 100.0% |
| osm-833077269 | [13][wfs13] | — |
| osm-1157729925 | [13][wfs13] | — |
| E0C3 | [13][wfs13] | 126301_1.0232.122_BUD (h) 99.9% |
| osm-229322884 | [13][wfs13] | 126301_1.0173.105123_BUD (h) 90.6% |
| E00D | [13][wfs13] | 126301_1.0232.118_BUD (m) 100.0% |
| osm-833077268 | [13][wfs13] | — |
| E00E | [13][wfs13] | 126301_1.0232.119_BUD (m) 85.4% |
| E00B | [13][wfs13] | 126301_1.0232.116_BUD (m) 100.0% |
| E082 | [14][wfs14] | 126301_1.0173.15_BUD (b) 100.0% |
| E00C | [13][wfs13] | 126301_1.0232.117_BUD (m) 100.0% |
| E0DC | [15][wfs15] | 126301_1.0233.26_BUD (m) 95.0% |
| E18E | [15][wfs15] | 126301_1.0233.25_BUD (t) 99.9% |
| osm-229326944 | [15][wfs15] | 126301_1.0233.24_BUD (t) 69.9% |
| E18D | [15][wfs15] | 126301_1.0233.23_BUD (m) 99.9% |
| E18C | [15][wfs15] | 126301_1.0233.20_BUD (m) 99.9% |
| E84D | [15][wfs15] | 126301_1.0233.18_BUD (s) 78.3% · 126301_1.0233.12_BUD (i) 21.7% |
| E18A | [15][wfs15] | 126301_1.0233.14_BUD (m) 99.9% |
| E84C | [15][wfs15] | 126301_1.0233.17_BUD (s) 55.4% · 126301_1.0233.16_BUD (s) 44.5% |
| E18B | [15][wfs15] | 126301_1.0233.15_BUD (m) 99.9% |
| E189 | [16][wfs16] | 126301_1.0233.11_BUD (h) 99.9% |
| D671 | [15][wfs15] | 126301_1.0233.42_BUD (m) 98.6% |
| osm-1095487842 | [15][wfs15] | 126301_1.0233.105235_BUD (m) 86.2% · 126301_1.0233.42_BUD (m) 6.6% |
| E8C5 | [16][wfs16] | 126301_1.0233.105236_BUD (m) 71.1% |
| E8C4 | [16][wfs16] | 126301_1.0233.105231_BUD (m) 35.4% · 126301_1.0233.105234_BUD (m) 33.5% · 126301_1.0233.105233_BUD (m) 5.2% |
| E8C3 | [16][wfs16] | 126301_1.0233.105229_BUD (m) 56.5% · 126301_1.0233.105227_BUD (m) 20.2% · 126301_1.0233.105231_BUD (m) 6.8% · 126301_1.0233.105228_BUD (m) 3.5% |

## Odcinek 7

| ID | WFS | Przecięcia z EGiB |
|---|---|---|
| osm-906074649 | [16][wfs16] | — |
| osm-229459938 | [17][wfs17] | 126301_1.0199.208_BUD (m) 83.9% |
| E846 | [17][wfs17] | 126301_1.0199.105546_BUD (m) 83.4% |
| osm-229460089 | [17][wfs17] | 126301_1.0199.208_BUD (m) 4.0% |
| 0EE5 | [17][wfs17] | 126301_1.0199.205_BUD (m) 95.8% |
| D4CC | [17][wfs17] | 126301_1.0200.251_BUD (m) 97.7% · 126301_1.0200.246_BUD (m) 1.7% |
| 0469 | [17][wfs17] | 126301_1.0200.246_BUD (m) 97.1% |
| 0EE4 | [17][wfs17] | 126301_1.0199.204_BUD (m) 98.7% |
| osm-229346363 | [17][wfs17] | 126301_1.0200.242_BUD (m) 91.2% |

[wfs1]: https://wms.umt.tarnow.pl/iip/ows?SERVICE=WFS&VERSION=1.0.0&REQUEST=GetFeature&TYPENAME=ms:budynki&SRSNAME=EPSG:2178&BBOX=7498711.68,5541526.16,7498926.68,5541741.16
[wfs2]: https://wms.umt.tarnow.pl/iip/ows?SERVICE=WFS&VERSION=1.0.0&REQUEST=GetFeature&TYPENAME=ms:budynki&SRSNAME=EPSG:2178&BBOX=7498506.68,5541531.65,7498721.68,5541746.65
[wfs3]: https://wms.umt.tarnow.pl/iip/ows?SERVICE=WFS&VERSION=1.0.0&REQUEST=GetFeature&TYPENAME=ms:budynki&SRSNAME=EPSG:2178&BBOX=7498512.16,5541736.65,7498727.16,5541951.65
[wfs4]: https://wms.umt.tarnow.pl/iip/ows?SERVICE=WFS&VERSION=1.0.0&REQUEST=GetFeature&TYPENAME=ms:budynki&SRSNAME=EPSG:2178&BBOX=7498301.67,5541537.13,7498516.67,5541752.13
[wfs5]: https://wms.umt.tarnow.pl/iip/ows?SERVICE=WFS&VERSION=1.0.0&REQUEST=GetFeature&TYPENAME=ms:budynki&SRSNAME=EPSG:2178&BBOX=7498307.16,5541742.14,7498522.16,5541957.14
[wfs6]: https://wms.umt.tarnow.pl/iip/ows?SERVICE=WFS&VERSION=1.0.0&REQUEST=GetFeature&TYPENAME=ms:budynki&SRSNAME=EPSG:2178&BBOX=7498096.67,5541542.62,7498311.67,5541757.62
[wfs7]: https://wms.umt.tarnow.pl/iip/ows?SERVICE=WFS&VERSION=1.0.0&REQUEST=GetFeature&TYPENAME=ms:budynki&SRSNAME=EPSG:2178&BBOX=7498102.15,5541747.62,7498317.15,5541962.62
[wfs8]: https://wms.umt.tarnow.pl/iip/ows?SERVICE=WFS&VERSION=1.0.0&REQUEST=GetFeature&TYPENAME=ms:budynki&SRSNAME=EPSG:2178&BBOX=7497891.66,5541548.1,7498106.66,5541763.1
[wfs9]: https://wms.umt.tarnow.pl/iip/ows?SERVICE=WFS&VERSION=1.0.0&REQUEST=GetFeature&TYPENAME=ms:budynki&SRSNAME=EPSG:2178&BBOX=7497686.66,5541553.59,7497901.66,5541768.59
[wfs10]: https://wms.umt.tarnow.pl/iip/ows?SERVICE=WFS&VERSION=1.0.0&REQUEST=GetFeature&TYPENAME=ms:budynki&SRSNAME=EPSG:2178&BBOX=7497692.14,5541758.59,7497907.14,5541973.59
[wfs11]: https://wms.umt.tarnow.pl/iip/ows?SERVICE=WFS&VERSION=1.0.0&REQUEST=GetFeature&TYPENAME=ms:budynki&SRSNAME=EPSG:2178&BBOX=7497481.65,5541559.07,7497696.65,5541774.07
[wfs12]: https://wms.umt.tarnow.pl/iip/ows?SERVICE=WFS&VERSION=1.0.0&REQUEST=GetFeature&TYPENAME=ms:budynki&SRSNAME=EPSG:2178&BBOX=7497487.14,5541764.08,7497702.14,5541979.08
[wfs13]: https://wms.umt.tarnow.pl/iip/ows?SERVICE=WFS&VERSION=1.0.0&REQUEST=GetFeature&TYPENAME=ms:budynki&SRSNAME=EPSG:2178&BBOX=7497282.14,5541769.56,7497497.14,5541984.56
[wfs14]: https://wms.umt.tarnow.pl/iip/ows?SERVICE=WFS&VERSION=1.0.0&REQUEST=GetFeature&TYPENAME=ms:budynki&SRSNAME=EPSG:2178&BBOX=7497287.62,5541974.56,7497502.62,5542189.56
[wfs15]: https://wms.umt.tarnow.pl/iip/ows?SERVICE=WFS&VERSION=1.0.0&REQUEST=GetFeature&TYPENAME=ms:budynki&SRSNAME=EPSG:2178&BBOX=7497077.13,5541775.05,7497292.13,5541990.05
[wfs16]: https://wms.umt.tarnow.pl/iip/ows?SERVICE=WFS&VERSION=1.0.0&REQUEST=GetFeature&TYPENAME=ms:budynki&SRSNAME=EPSG:2178&BBOX=7497082.62,5541980.05,7497297.62,5542195.05
[wfs17]: https://wms.umt.tarnow.pl/iip/ows?SERVICE=WFS&VERSION=1.0.0&REQUEST=GetFeature&TYPENAME=ms:budynki&SRSNAME=EPSG:2178&BBOX=7496877.61,5541985.54,7497092.61,5542200.54
