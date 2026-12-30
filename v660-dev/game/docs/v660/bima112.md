# E7C8 - Bima i dziedziniec W660C112

W660C110 otrzymało 82/100. Pierwszą iterację W660C112 oceniono na 86/100 przy progu 90. Druga wersja czeka na odbiór.

## Źródła i decyzje

- [Zdjęcie osiowe](https://i.iplsc.com/bima-to-pozostalosc-po-spalonej-w-czasie-wojny-synagodze-cud/000DLY6V4SNYVHRG-C122-F4.jpg) pokazuje ubytki jasnych warstw pod gzymsem i na kolumnach. Wprowadzono łuszczącą się wyprawę dopasowaną do stożkowych trzonów, relief liści i nieregularne resztki tynku na podniebieniu arkad.
- [Widok ukośny](https://upload.wikimedia.org/wikipedia/commons/f/fa/Bima_Starej_Synagogi_w_Tarnowie.jpg) pokazuje szerokie płyty za ceglanym obrzeżem i rząd krzewów. Dodano pierścień płyt o szerokości 1,31 m i osiem zimujących krzewów po wschodniej stronie, z przerwą naprzeciw stopnia.
- [Dojście do placu](https://s.inyourpocket.com/gallery/153558.jpg) pokazuje kamienny mur z ceglaną nadbudową. Północne dojście modelu ma dwa odcinki muru, otwór 2,72 m oraz sześć stopni po 12,4 cm. Długość muru i liczba stopni wynikają z dostępnej różnicy wysokości w grze. Ustawienie muru, poszczególnych kamieni, krzewów i detali głowic jest przybliżone.

## Kontrola

Z katalogu gry uruchomić `python -B -m unittest discover -s qa -p test_bima112.py`. Sześć prób sprawdzają nawierzchnię na podstawie terenowej siatki wysokościowej i jej podziału na trójkąty. Sprawdzają środkowe punkty stopnic, dojście do najniższego stopnia, szerokość przejścia i pozycję startową gracza. To test obliczeniowy. Pełny odbiór wymaga osobnego sprawdzenia fizyki gracza i obrazu.

W seryjnej próbie `--historic` oczekiwane są `TW_BIMA_COURT [6.18,1.36,6,26,...]` oraz `TW_BIMA perimeter 84 blocked []`. Powtórzyć ujęcia vault, corner, path, detail i roof. Sprawdzić stopnie od północy, np. z (326.5, 5.74, -190.6) w stronę (327.5, 7.53, -177.6), FOV 54°. Ocena placu powinna uwzględnić nadal powtarzalne fasady jego sąsiadów.

## Druga próba po ocenie 86/100

Pierwszy kadr od północy pokazał, że nasyp zakrywa większość fundamentu. Pierwsza seria miała 84 punkty wolnego obwodu, ale test tych punktów nie obejmuje muru. Pogłębiono zatem teren po stronie dolnego chodnika, oparto schody i krawędź placu na pełnych fundamentach. Mur ma nieregularne kamienie, stopniowaną koronę i wydzielone kolizje jej odcinków. Sześć dolnych stopni, pośredni oraz brzeg cokołu prowadzą przez osiem zmian wysokości. Przy murze dodano 18 mniejszych krzewów. Próba w siatce wysokościowej pokazuje dolny chodnik około 1,03 do 1,11 m poniżej podestu w ośmiu próbkach przed murem.

[Zbliżenie głowic i trzonów](https://images.squarespace-cdn.com/content/v1/5b70d1974611a078ccb9db7e/1594141680077-M4XBH7ONLJVXEERUIRTQ/bima-tarnow-1000.jpg) ujawniło zbyt jasne duże plamy i brak stalowych ściągów. Zmniejszono rozmiar śladów tynku, zróżnicowano ich barwy, przyciemniono podniebienie i dodano ściągi na wysokości nasady łuku. Powtórzyć ujęcia wall, vault i corner.
