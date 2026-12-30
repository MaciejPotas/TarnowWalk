# Mościckiego • metryka danych

Oś, wloty, punkty i dopasowania obrysów © [OpenStreetMap contributors](https://www.openstreetmap.org/copyright), ODbL 1.0. Pochodne dane OSM w roads.json i INVENTORY.csv są udostępniane na tej samej licencji. [Modele GUGiK LoD2 z 2017 r.](https://www.geoportal.gov.pl/pl/dane/inne-dane/modele-3d-budynkow/), powiat 1263, PL-KRON86-NH, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Przekształcenia obejmują wybór obiektów, przesunięcie do układu gry, odwrócenie północy oraz zaokrąglenie. [Adresy i SHA-256](sources.json).

Z katalogu game po odtworzeniu terenu uruchom `python -B qa/moscickiego/survey.py FOLDER` z Shapely 2. W FOLDER umieść oba pliki z sources.json. API OSM zwraca stan bieżący, więc do porównań zachowaj prywatny zrzut. Użyto projekcji survey660.py oraz początku EPSG:2180 z district.json. Stare east.osm i krakowska.osm kończą się na 20,974 i 20,966 E. Samo horizon.json.gz sięga do X = −1265,84, kr650.json do −788,73. Nie obejmują Hodowlanej. Ostatnie węzły na osi to 2151934720 i 2151934879. Odcinek 205220652 jest jednokierunkowy do centrum. Pierwsze 38 m 255877872 prowadzą na zachód.

[Inwentaryzacja](INVENTORY.csv) obejmuje pas do 42 m od osi wraz z dodatkowymi obiektami z adresem do 65 m i narożnikami. To lista kandydatów do weryfikacji widoczności. Przecięcie pól powyżej 48% mniejszego obrysu sugeruje dopasowanie, również w zespołach z kilkoma bryłami. Adresy pochodzą z tagów i punktów wewnątrz obrysu. Puste pola wymagają badania. Station to metry wzdłuż osi, gap to minimalna odległość od osi. Existing oznacza obecność w danych projektu, survey to ściany i połacie LoD2, outline to sam obrys. Żadna kategoria nie potwierdza odbioru.

W roads.json części osi opisują kolejno way, indeksy początku i końca, typ, pasy (domyślnie dwa) i kierunek względem osi. Wloty przycięto do 20 m, do 33 m dla Hodowlanej. Nie zakładamy realizacji ronda z dawnej koncepcji [opisywanej przez miasto](https://tarnow.pl/pl/content/download/380174/file/101.%20S.%20Mucha%20-%20odpowied%C5%BA.pdf).

## Pomiar bazowy MOS-001

52c0cc6, potem wyłącznie dokumentacja C120 do 4e0b407. Windows, wspólna kolejka i prawe okno. Headless 75 startów, 22 304 węzły przed zmianami podglądu. GPU 3 starty, 22 307 węzłów, 55,327 s do gotowości, 62,974 s procesu, 15/15 pieszych i 2/2 pojazdów w ruchu. Bez przejęcia fokusu. Prywatne logi baseline/menu.log, gpu.log i isolation.json. Test startowy nie podaje liczby trójkątów, wywołań rysowania ani pełnej charakterystyki klatek.
