# Otwory przy wspólnych ścianach i Pułaskiego 7

## Granice działek

Skrypt qa/test_party_limits.py odczytuje z pomiaru eksportu końce odcinków, sprawdza ich zgodność z parcels.json i wymaga przeciwnych kierunków obu ścian. Porównuje też ich wysokości. Osiem wspólnych odcinków ma łącznie 69,48 m po zaokrągleniu długości do milimetrów. W ścianach zachowano geometrię konstrukcyjną i kolizje.

- CEBA i E931 - 7,915 m
- CEBA i 10F0 - 3,845 m
- E931 i 10F0 - 7,452 m
- E4CB i 10F0 - 9,364 m
- 10F1 i 10F0 - 6,048 m
- 10F2 i 10F1 - 18,026 m
- E4CA i E4CB - 14,348 m oraz 2,481 m

Odcinki E931 nr 3 i E4CB nr 2 są oddzielone wąską szczeliną. Sąsiedni budynek przecinał wcześniej przestrzeń potrzebną do otwarcia drzwi. Te dwie ściany nie wchodzą do powyższej sumy.

W C73 dla 22 zarejestrowanych otworów na ośmiu parcelach sprawdzono 21 pozycji w planie, po trzy na każdej z siedmiu odległości od elewacji. Minimalny wymagany odstęp od obrysu to 31 cm. Test uwzględnia wnęki własnej parceli. Nie potwierdza liczby wejść w terenie, przechodniości wnętrza ani dostępu z ulicy. CEBA pozostało bez potwierdzonego wejścia. Poprzedni otwór leżał na styku z E931.

## DBC1

Współrzędne ośmiobocznej bryły pochodzą z danych GUGiK w horizon.json.gz. Wysokość szczytu względem podstawy wynosi 5,35 m. Sprawdzono wierzchołek dachu i osiem kontaktów obrysu. Zachowano pierwotne nachylenie połaci.

Identyfikację wspierają [OSM 229323016](https://www.openstreetmap.org/way/229323016) oraz [dane kontaktowe biura podróży](https://travel.jordan.pl/pl/kontakt). Oba źródła wskazują Pułaskiego 7. Wejście skierowano ku chodnikowi [926328138](https://www.openstreetmap.org/way/926328138) i ulicy Pułaskiego. Ten kierunek jest hipotezą. Nie znaleziono jednoznacznego zdjęcia pokazującego elewację tego budynku. Podziały stolarki, kolory i napis wymagają weryfikacji. DBC1 pozostaje w klasie 75, bez możliwości przybliżonego odbioru zaplecza.
