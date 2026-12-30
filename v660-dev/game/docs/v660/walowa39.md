# Wałowa 39 i 41

Obie kamienice mają parter i dwa piętra. W modelu rysunek elewacji powstał na podstawie zdjęć Andrzeja Otrębskiego z Wikimedia Commons. Współrzędne w metrach, wysokości gzymsów i spadek chodnika pochodzą z lokalnych plików `blocks.json` i `terrain.bin`. Zdjęć nie włączono do gry.

| Adres | Odcinek od ulicy | Lewy koniec X, Z | Prawy koniec X, Z | Szerokość | Gzyms Y |
| --- | --- | --- | --- | --- | --- |
| [Wałowa 39](https://commons.wikimedia.org/wiki/File:Tarnow_kamienica_Walowa_39.jpg) | D7A6/1 | 340.91, -212.54 | 329.18, -217.63 | 12.787 | 16.73 |
| [Wałowa 41](https://commons.wikimedia.org/wiki/File:Tarnow_kamienica_Walowa_41.jpg) | DB73/1 | 354.80, -206.37 | 340.91, -212.54 | 15.199 | 16.22 |

## Wałowa 39

Cztery osie liczone od lewej z perspektywy pieszego. Nad czarną bramą w drugiej osi znajdują się dwa kamienne balkony na wolutach i pionowe zwieńczenie z kartuszem i sylwetką orła. W pierwszym piętrze zachowano półkoliste podziały naświetli, a poniżej pasa okien biegnie meander. Wzory reliefów i kształty balustrad stanowią interpretację detali widocznych na zdjęciu.

Archiwalne szyldy wskazują na sprzedaż kosmetyków i lokal gastronomiczny. Adres [Elit Kebab](https://teatr.tarnow.pl/bez-kategorii/elit-kebab-ul-walowa-39/) podaje także tarnowski teatr. W trzeciej osi jest oddzielne wejście do lokalu gastronomicznego. Od W660C113 pierwsza oś ma wystawę po lewej i węższe drzwi po prawej. Dwa stopnie mają szacunkowo 16,6 cm łącznej wysokości. Czwarta oś mieści ekspozycję za szkłem. Aktualnego układu lokali i rodzaju kosmetyków nie potwierdzono.

## Wałowa 41

Pięć osi, w tym wejścia w pierwszej, trzeciej i piątej. Do środkowego wejścia prowadzą trzy niskie stopnie o łącznym wzniesieniu 16,2 cm. Ich wysokość jest przybliżona. Różowy parter z poziomym boniowaniem i kamiennym cokołem wieńczy pas oddzielający go od żółtej cegły. Białe obramienia mają różowe listwy, trójkątne naczółki na pierwszym piętrze i proste na drugim. Metalowe balkony znajdują się w trzeciej osi pierwszego piętra oraz drugiej i czwartej osi drugiego piętra. Pod gzymsem umieszczono pięć półkolistych otworów, na krawędzi dachu ażurowy metalowy fryz.

Adres potwierdza [pizzeria VANNI](https://vanni.pl/). [Zdjęcie wejścia](https://przemekszczotko.pl/tarnow/vanni-pizzeria/) pokazuje jasny napis w ciemnym naświetlu i sąsiednią witrynę po lewej. Lokal przypisano do prawej części elewacji. Wyposażenie za szkłem, rozmieszczenie lamp i obecny wygląd pozostałych szyldów są przybliżone.

## Kontrola

Moduł `v660/walowa_39.gd` wykorzystuje ściany, dachy i kolizje dzielnicy. Sześć progów dodaje do `entrance_points`, uwzględniając nachylenie chodnika i podwyższenie środkowych drzwi nr 41. Schody są wizualne i nie modyfikują kolizji. Polecenie `python -B qa/test_walowa39.py` sprawdza końce ścian i orientację, wymiary, rozstaw osi, układ balkonów oraz teren przy progach. Po podaniu ścieżki do logu z --inspect jako argumentu test weryfikuje utworzenie obu fasad oraz próby dojścia do sześciu progów. Do porównania wizualnego służą kadry D7A6-front, D7A6-door, D7A6-roof, DB73-front, DB73-door i DB73-roof.
