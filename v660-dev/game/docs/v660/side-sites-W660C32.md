# W660C32 - dwa kioski i zaplecze przy Bema

## Podwórze między Bema 29 i Krakowską 28

Obiekt [osm-1034601500](https://www.openstreetmap.org/way/1034601500) leży w głębi podwórza, w wewnętrznym narożniku dwóch skrzydeł. Przylega do ścian CD2C i 0EF9. Nie ma elewacji przy ulicy. Stąd klasa zaplecza i próg 70 dla każdej z dwóch ocen. Wcześniejszy wynik wizualny 62 i decyzja REJECTED pozostają historyczne. Nowy model wymaga osobnego odbioru APPROXIMATE.

Archiwalne rejestry braki-architektura-sectorRest04AR.csv, AS i AT mają status NO_EVIDENCE. 30 grudnia 2026 sprawdzono ponownie zdjęcia dla zapytań „Tarnów Krakowska Bandrowskiego podwórze Bema kamienica skwer Małkowskiego widok z lotu ptaka” i „Tarnów ul. Bema 29 Krakowska 28 podwórze oficyna”. Nie ustalono zdjęcia przedstawiającego ten narożnik. Zdjęcia ogłoszeń bez potwierdzonej lokalizacji wykluczono.

W archiwalnym krakowska.osm obrys ma 3,52 m² i oznaczenie building=yes. Kr650.json pokazuje krawędzie sąsiednich skrzydeł. Trzy narożniki dopasowano do ich wierzchołków. Czwarty przeniesiono o zbliżony wektor. W C31 tylko 11 z 49 pionowych próbek trafiło w wystające detale sąsiednich ścian. Nie były dowodem na istnienie kompletnego zadaszenia.

Model przybliżony ma jedną kondygnację. Przyjęto płaskie zadaszenie na poziomie -4,71 m, około 4,33 m nad lokalną nawierzchnią. Górna krawędź leży pod sąsiednimi gzymsami na -4,54 i -4,46 m. Układ wejścia, stolarki, szkła i kolorów jest szacunkowy. Oryginalny obrys oraz oddzielne pomiary obu sąsiadów zachowano.

## Przystanek Krakowska 03

Archiwalne east.osm i krakowska.osm opisują dwa osobne kioski ze wspólną krawędzią. [osm-229322837](https://www.openstreetmap.org/way/229322837) ma oznaczenie fast_food, [osm-942539756](https://www.openstreetmap.org/way/942539756) ma oznaczenia bakery i pastry. W obu przypadkach źródłem obrysu jest EGiB. To inna lokalizacja niż kioski E2B6 i kasa przy Plantach.

Przywrócono geometrię obrysów z inwentaryzacji gry. W C31 ściany i witryny render650_1591 były przesunięte względem nich o około -0,31 m w X i +0,15 m w Z. Generator landscape650.py tworzył jedynie pasy otaczające dach. Wysokości i materiały pozostawiono na podstawie istniejącego modelu. Nie dopisano nazw handlowych, reklam ani wyposażenia na podstawie ujęć innych kiosków. Nowe zdjęcia z wyszukiwania przy Krakowskiej, Ujejskiego i placu Popiełuszki nie potwierdziły wystroju elewacji. Oba obiekty zachowują próg 75 i wymagają potwierdzenia fotograficznego. Nie kwalifikują się do przybliżonego odbioru.
