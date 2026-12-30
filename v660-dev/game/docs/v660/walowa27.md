# Wałowa 27 i 29

## D648

[Obrys 213811553](https://www.openstreetmap.org/way/213811553) obejmuje punkty [Wałowa 27](https://www.openstreetmap.org/node/2424006587) i [Basztowa 5](https://www.openstreetmap.org/node/2377667412). Od strony Bastei [zdjęcie BWA](https://bwa.tarnow.pl/uploads/site/filemanager/zwiedzanie/mca/Wa%C5%82owa%2025%20fot.%20Przemys%C5%82aw%20Sroka.webp) pokazuje jasny tynk, dolną kondygnację z poziomymi podziałami, jasne obramowania i gzyms ze zdecydowaną ciemną krawędzią. Układ pięter na pełnej elewacji wymaga potwierdzenia.

Położenie lokali w archiwalnym market-source.osm po projekcji do X/Z to Żabka (239,612, -233,215) i Sesil (252,750, -231,885). Adresy porównano z [wykazem sklepu](https://gdziezabka.pl/sklep/ID0E214-tarnow-ul-walowa-27-lok-1/) i [dystrybutorem](https://feba.pl/sesil.html). Model odtwarza kolejność lokali. Podziały stolarki, szerokość witryn, odcienie i wnętrza są rekonstrukcją przybliżoną. Nie wykorzystano wizerunków produktów ani logotypów.

## DBAB

[Obrys 213811913](https://www.openstreetmap.org/way/213811913) mieści [Wałową 29](https://www.openstreetmap.org/node/2424006716) i [Rybną 4](https://www.openstreetmap.org/node/2424007454). Archiwalne WGS84 po przeliczeniu wskazuje sklep Gry i Karty (263,054, -232,103) i [lokal Granda](https://www.it.tarnow.pl/object/granda-bar/) (270,717, -231,106). Aktualny najem do weryfikacji.

[Widok od Rybnej](https://dynamic-media-cdn.tripadvisor.com/media/photo-o/28/b3/bd/c7/caption.jpg?h=1200&s=1&w=1200) pokazuje koralowy tynk, układ parteru i dwóch pięter, łukową bramę, zaokrąglony narożnik z kartuszem i naprzemienne pasy na parterze. [Zdjęcie Radia Kraków](https://www.radiokrakow.pl/aktualnosci/tarnow/inauguracja-roku-brandstaettera-w-tarnowie-w-piatek-konferencja/) pokazuje umiejscowienie rzeźby przy samym narożniku. W grze jest autorska, uproszczona bryła z brązu. Dokładna rzeźba, wzór kartusza i układ otworów od Wałowej pozostają hipotezami.

## Kontrola

Względem bazowego modelu zastąpiono sześć elewacji. Oryginalne powierzchnie kolizji i dachy pozostają w district.gd. D648 ma dwie części od Wałowej i jedną od Bastei. DBAB ma dwa skrzydła uliczne i wypukły narożnik z dziesięciu odcinków. Oś zakrzywionej ściany odstaje w połowie odcinka o 22 cm od ścięcia w danych geodezyjnych. Na wspólnej ścianie D648/11 i DBAB/2 nie tworzono dodatkowych witryn ani drzwi.

Testy w qa/test_walowa27.py sprawdzają wymiary, kierunek obrysu, rytmy okien, poziomy terenu przy siedmiu wejściach i odrzucanie niekompletnych pomiarów. Uruchomienie skryptu ze ścieżką logu z --inspect dodatkowo weryfikuje utworzone elewacje i rzeczywiste próby wejść. Oddzielny odbiór wizualny nadal wymagany.
