# Tarnów Walk WIP64v, niezależna ocena wizualna C

**FAIL. Średnia 84,33/100 (1265 punktów w 15 kategoriach), minimum 76/100 za eliminację proceduralnego wyglądu, podobieństwo do wariantu 2 wynosi 88/100.** Wymagania to odpowiednio 95, 90 i 95. Jedenaście kategorii nie osiąga 90. Najmocniejsze są tramwaj i architektura głównej pierzei. Najbardziej odstają powtarzalność wyposażenia, roślinność i materiały. Osobnej naprawy wymaga przerwany gzyms w 105 i 125.

## Materiał i ograniczenia

Najpierw obejrzałem wariant 2 „Blue Hour Café Tram in Tarnów.png”, fotografie Tarnowa, komplet 134 ujęć statycznych V oraz 57 próbek ruchu. Przekazałem werdykt i oceny przed otwarciem U. Nie korzystałem z implementacji, opisu modyfikacji ani z próbnych renderów. Noty są oceną obserwatora. Pomiar pikseli pomaga ustalić, w którym miejscu powtórzyć test.

Wszystkie 191 rekordów views.jsonl i motion.jsonl mają oznaczenie **6.5.3-WIP64v-Photo01**, OpenGL Compatibility, llvmpipe LLVM 19.1.7. W 134 statycznych obrazach z Godota rozmiar rzeczywisty to 960 × 540, jakość 2, zimowy zmierzch, pola widzenia od 35° do 74°. Opad widoczny w 22, wyłączony w pozostałych statycznych ujęciach. W ruchu 768 × 432 przy 73°, po 19 próbek od 000 do 180 w odstępach po 10 kroków symulacji na każdej trasie.

Nie sprawdzałem samodzielnie pochodzenia pakietu wykonywalnego ani innych konfiguracji. Próbki pozwalają ocenić przestrzeń i zmiany widoku w ruchu. Nie rozstrzygają o płynności gry, czasie generowania klatki na docelowym sprzęcie, kolizjach lub migotaniu między próbkami. Nie weryfikowałem Windows, Forward+, pozostałych ustawień jakości, sezonów i pór doby.

## Niezależne oceny przed porównaniem z U

| Kryterium | Nota | Co widać w V |
| --- | ---: | --- |
| Zgodność architektoniczna | 91 | 01, 27, 44, 54-55, 83-84, 106-109. Zgodne hierarchie osi, różne łuki pałacu, nadokienniki obu kamienic i po trzy osie po obu stronach centralnej osi hotelu. Mało czytelna para rur przy styku jasnej kamienicy z pałacem. |
| Szczegółowość geometrii | 91 | W 07, 10, 44, 85-87, 126-127 opaski i gzymsy mają wyraźny profil. W 125 zakończenie listwy wygląda jak oderwany prostokąt. Ściana szczytowa w 131 jest prawie pusta. |
| Realizm materiałów | 79 | Ornament pałacu i lakier wagonu odróżniają się od śniegu, natomiast w 49-51, 117-119 i 131 tynk, drewno i obudowy urządzeń mają zbliżony, zbyt równy połysk lub mat. |
| Realizm oświetlenia | 86 | W 01, 22, 130 dobrze wypada asymetria rozświetlonych okien. W 24, 28 i na trasie bocznej jasność kolejnych kloszy prawie nie zależy od głębokości pomieszczeń. |
| Jakość cieni | 80 | 21, 33, 120-122. Mocowanie barier i stopy lamp przekonują. Przy telefonach w 100 i pod obramowaniem drzewa w 19 podparcie trudno odczytać. |
| Realizm śniegu | 81 | W 08, 16, 58 wyjeżdżona pokrywa ma ślady i uskoki. W 30 i 128 śnieg układa się w ciągły wał z regularnie falującą krawędzią. |
| Realizm bruku i nawierzchni | 84 | W 08-09, 78-79 fugi rozbijają złote smugi, ale w 05, 11, 12, 56-57 koniec wilgotnego pasa odcina się ostrzej niż w obrazie odniesienia. |
| Realizm szyb i odbić | 81 | W 03, 88-91, 100-103, 119 widoczne nałożenie wnętrza i odbicia. Na trasie bocznej uchwyty są wyraźniejsze od tafli, na których wiszą. |
| Jakość wnętrz | 88 | Szczególnie 03, 14, 35, 44, 52, 61-64, 117-119, 130. Ekspres, naczynia, książki i bankomat tworzą rozpoznawalne lokale. Plakaty i ekran w banku wyglądają jak zastępcze prostokąty. |
| Jakość tramwaju | 92 | W 01, 03-05, 14, 22 czytelne załamania pudła, godło, siódemka, schody i świetlik. W 39 i 114 do weryfikacji drobne punkty przy obrysie. |
| Jakość roślinności | 78 | W 18-20, 23, 25, 30, 39, 92-93, 110-112 są widoczne piętra gałęzi i różnice obciążenia śniegiem. Z bliska ostre liście i często powtarzane róże wyglądają sztucznie. |
| Atmosfera sceny | 90 | 01, 22 i początek trasy tramwajowej łączą ciepło lokali z zimnym powietrzem i wilgotnym brukiem. Turkus chmur w 132 i 134 odciąga wzrok od placu. |
| Naturalność otoczenia | 80 | 37, 45, 70, 97-99, 133. Stopnie, gabloty i mała architektura osadzają widok w mieście, ale w głębi wyróżniają się płaskie bryły i proste sylwetki ludzi. |
| Eliminacja proceduralnego wyglądu | 76 | W 24, 28, 40, 46-48 oraz na trasie bocznej dominuje regularny rytm identycznych zestawów krzeseł, kwiatów, nakryć, donic i lamp. |
| Ogólne podobieństwo wizualne do wzorca | 88 | 01 i 22 są bardzo bliskie kadrem, wielkością wagonu i oświetleniem okien. Najwięcej brakuje różnorodności faktur, subtelnych półcieni, przejść na bruku, ciepła na horyzoncie i głębi dalszych fasad. |

## Geometria 01 wobec wariantu 2

Odczyt orientacyjny po przeliczeniu współrzędnych obrazu 1672 × 941 na 960 × 540. Błąd wskazania wynosi kilka pikseli, szczególnie przy śniegu i świetle.

| Punkt orientacyjny | Wariant 2 (x, y) | V (x, y) |
| --- | ---: | ---: |
| Szczyt ryzalitu | 740, 82 | 737, 82 |
| Lewy narożnik jasnej fasady | 153, 149 | 154, 150 |
| Prawy narożnik jej dachu | 394, 127 | 394, 127 |
| Stopa latarni na prawo od tramwaju | 591, 411 | 594, 405 |
| Dolna krawędź prawego końca wagonu | 450, 411 | 450, 402 |
| Prawy narożnik dachu wagonu | 429, 289 | 430, 286 |
| Wysunięty koniec odbieraka | 237, 227 | 240, 225 |
| Środek bliższej skrzynki roślin | 349, 424 | 264, 426 |
| Kosz po prawej | 898, 447 | 899, 444 |

Zbliżenie kamery do lewego krańca lub przesunięcie całego tramwaju byłoby błędem. Wyraźne przesunięcie donicy wiąże się z pozostawieniem wejścia przy schodkach. To uzasadnione odstępstwo ze względu na zgodność z fotografią. O notę podobieństwa w większym stopniu decydują niebo, odbicia i ślady użytkowania.

## Jasność na wycinkach wzorca i ujęcia 01

Obliczyłem bez rozciągania obrazów 5., 50. oraz 95. percentyl Y′ w skali 0-255. Y′ to suma ważona R, G i B z wagami 0,2126, 0,7152 i 0,0722 na ośmiobitowych kanałach obrazu. Każdy prostokąt opisują kolejno jego lewa, górna, prawa i dolna krawędź w pikselach od lewego górnego rogu, dwa ostatnie końce wyłączone. Ze względu na inny rytm otworów i różnice kierunku światła jest to pomoc w lokalizacji rozbieżności, bez oceny na podstawie zgodności pikseli.

| Wycinek | Wzorzec 1672 × 941 | V 960 × 540 | Wzorzec 5 / 50 / 95 | V 5 / 50 / 95 |
|---|---|---|---|---|
| Lewe okno tramwaju | 214,550,316,611 | 131,312,177,351 | 35 / 56 / 99 | 31 / 52 / 103 |
| Środkowe okno | 339,550,445,614 | 187,315,226,349 | 39 / 60 / 116 | 34 / 60 / 128 |
| Prawe okno | 477,553,574,611 | 250,314,294,349 | 39 / 64 / 114 | 39 / 60 / 116 |
| Bruk w świetle latarni | 863,750,1291,770 | 493,450,746,460 | 55 / 85 / 156 | 47 / 72 / 153 |
| Fasada za wagonem, górny rząd | 280,274,660,390 | 161,157,378,224 | 56 / 82 / 128 | 44 / 79 / 120 |
| Fasada za wagonem, dolny rząd piętra | 266,395,659,477 | 153,227,378,274 | 45 / 84 / 120 | 43 / 77 / 122 |
| Pałac, między zwieńczeniami | 788,326,1056,543 | 452,187,606,312 | 27 / 66 / 119 | 37 / 70 / 138 |
| Pierwsza witryna na prawo od wagonu | 859,604,911,680 | 494,351,521,387 | 32 / 105 / 170 | 40 / 104 / 174 |

Mediany RGB lakieru na polu (122,365,180,382) w V wynoszą (90,14,22), przy (93,18,24) na (223,642,315,678) we wzorcu. Na śniegu w V w obszarze (284,484,805,537) wynoszą (110,130,166) wobec (111,130,165) na (494,839,1400,936). Na lewym niebie (15,116,137,181) jest to (103,117,150) wobec (115,128,161) na (27,202,229,324). U góry nieba (114,9,518,110) mediana RGB wynosi (74,114,164), wobec (84,115,158) na (198,15,920,206) we wzorcu. Odchylenie standardowe składowej czerwonej wynosi 6,07 wobec 15,28. Warto utrzymać kolor śniegu i jasność okien. Do sprawdzenia pozostają ciemniejszy horyzont i zbyt niebieska góra nieba. Na bruku mediana jest niższa od wzorca o około 14 poziomów, przy zbliżonych wysokich światłach.

W 21 tuż pod stopą latarni (649,395,666,399) mediana Y′ wynosi 200. Po bokach (612,395,629,399) i (686,395,703,399) wynosi 219 i 222. W 29 pod nogami krzesła (312,520,319,523) oraz (349,524,356,527) wynosi 77 i 79 wobec 91 na sąsiedniej posadzce (337,507,343,514). W obu miejscach widać przyciemnienie przy styku.

## Odniesienie do rzeczywistego miasta

* [Hotel Gal, widok od strony schodków](https://www.hotelgaltarnow.pl/images/cafe-tramwaj.jpg) i [druga strona wagonu](https://www.trasadlabobasa.pl/image/10525.jpg) potwierdzają herb, siódemkę, schodki i tablicę. Różne dekoracje czoła zależą od fotografii. Nie wymagam konkretnego malowidła ani zastąpienia herbu napisem z wizji artystycznej. Zdjęcie Hotelu Gal potwierdza również układ krótkich okien po stronie placu przy Katedralnej. [Galeria Efes](https://efestarnow.pl/?strona=galeria) pokazuje stoły, rolety i fragmenty cegły w lokalu.
* [Wnętrze kawiarni w wagonie](https://www.busemprzezswiat.pl/wp-content/uploads/2017/12/tramwaj-cafe.jpg) służy do oceny przekroju przestrzeni, boksów i listew pod sufitem. Wzorzec rozstrzyga o zimowej palecie i nastroju.
* [Pałac Sanguszków](https://upload.wikimedia.org/wikipedia/commons/0/0e/Pa%C5%82ac_Sanguszk%C3%B3w_w_Tarnowie_-_1.jpg) wyjaśnia okno pod balkonem i bankomat. [Fotografia dawnego Hotelu Krakowskiego](https://tarnow.ikc.pl/wp-content/uploads/2024/07/Monika-Batko-Hotel-Krakowski_w-1024x683.jpg), [starsza fotografia](https://tarnow-miasto.prv.pl/mwjpg.jpg) oraz [ujęcie schodków i cokołu](https://www.mojamalopolska.pl/wp-content/uploads/2014/08/cafe-tramwaj-tarnow-2.jpg) ilustrują podziały elewacji i różne daty ekspozycji szyldów. Bez ustalenia roku rekonstrukcji nie traktuję zmiany najemcy jako błędu bryły. Na zdjęciu z przeciwnej strony tramwaju widać również zadaszenie i jasne podziały werandy.
* [Panorama placu](https://mir-s3-cdn-cf.behance.net/project_modules/max_1200/198caf27742283.5636a015e23f6.png) oraz [zdjęcie In Your Pocket](https://s.inyourpocket.com/img/background/5650-800x1024.jpg) pozwalają rozróżnić poziomy gzyms po lewej od dwóch rur i bogatszy rozcięty naczółek z medalionem po ich prawej stronie. Ten drugi należy do pałacu. Na białej elewacji sześć osi ma kolejno trójkąt, łuk, trójkąt, łuk, trójkąt i prosty gzyms. Zachować tę kolejność z 44, pomimo różnic względem koncepcji artystycznej.

## Wiarygodność ruchu

- **Tramwaj, 7,13 m z opadem.** W 000-070 tramwaj przesłania kolejne osie jasnej kamienicy, ślady światła wydłużają się na bruku. Między 070 i 080 kamera wyraźnie zmienia kąt. W 110 pieszy przy prawej krawędzi wygląda na przyklękającego. W 120-140 załamanie śniegu na dachu jest kanciaste. W 140-170 czytelna jest paralaksa ekspresu, półki, filiżanek i odbicia. W 170-180 interfejs przesłania kawałek tablicy kawiarni.
- **Hotel, 6,73 m z opadem.** W 000-050 dobrze czytelne schody i oświetlenie. W 060-120 stopnice kolejno schodzą pod kamerę, cień przy balustradzie utrzymuje się. W 090 przy (560,277) dolna krawędź cokołu ma niewielkie wycięcia, w 140 pod drzwiami błękitny pas przy y340. W 150-180 widać odrębne warstwy szkła, plakatów, półek i drzwi wewnętrznych.
- **Krakowska, trasa boczna przy Tatrzańskiej, 7,54 m bez opadu.** W 000-060 widać zmianę kąta przy wnęce z lewej. Od 070 do 110 widać nienaturalny cień progu. W 100 uchwyt przy (430,166) wydaje się osobnym przedmiotem. W 130-180 widać nierówną wysokość gzymsów przy rurze i kolejne prawie identyczne nakrycia. Położenie stolików względem ram zmienia się zgodnie z kierunkiem spaceru.

We wszystkich 57 próbkach parametr grounded ma wartość prawdziwą. Nie zauważyłem nagłego przemieszczenia obiektu niezależnego od ruchu kamery. Do rozstrzygnięcia subtelnych zmian potrzebne jest nagranie przy pełnej częstości klatek, także bez interfejsu i bez opadu, w 1920 × 1080. Szczególnie ważne są zwrot na placu, faza kroku pieszego, przejście po schodach oraz mijanie szyby restauracji.

## Co wymaga poprawy i jak to sprawdzić

Przyczyny są hipotezami z obserwacji obrazu. Priorytet 1 obejmuje usterki widoczne na głównych trasach lub ważne dla porównania z wzorcem, 2 lokalne niedociągnięcia, 3 detale wymagające sprawdzenia przy większej rozdzielczości.

| Priorytet i miejsce | Problem oraz możliwa przyczyna | Oczekiwany wygląd i ponowna kontrola |
| --- | --- | --- |
| 1. Naroże przy pałacu, 104-105, 123-125 | Na różowym boku muru w 125 są dwie oddzielne jasne plamy koło (545,144) i (585,137). Listwa prawdopodobnie przecina ścianę. Tę samą anomalię widać w 105 przy (647,124). | Zachować zamknięty bok i cokół 124. Gzyms powinien spójnie zakręcać lub kończyć się na narożniku. Przesunąć kamerę o pół metra w obie strony i powtórzyć spojrzenie w górę 125. Sprawdzić ciągłość profilu i czytelność tablicy w 123. |
| 1. Kawiarnia i weranda 24, 28-29, 40-43, 46-48, 52-53 | W 46 i bocznym 080 prostokąt cienia od (384,255) do (524,251) odcina się na śniegu. Odbić prawie nie widać. W 42-43 przy rurze jest uskok listew, w 53 pusta ściana, w 46-48 wielokrotnie identyczne ustawienie zastawy i lamp. | Cień powinien łagodnie wygasać od progu. Sprawdzić zmienność odbicia ulicy na drzwiach względem uchwytu, stanu nakrycia, kolorów kwiatów i ustawienia krzeseł. Powtórzyć trasę boczną w obie strony, szczególnie 070-110 i 130-180, zachować czytelne menu 52. |
| 1. Niebo i dalszy plan 01, 11-13, 17, 22-23, 45, 132-134 | W 01 i 22 niebo w osi placu jest turkusowe, a ciepły prześwit z lewej za ciemny. W 132-134 przy zmianie kąta szczególnie widoczna duża różnica nasycenia chmur. W głębi ulicy odcinają się proste bryły. | Powtórzyć pomiar pól nieba 01 oraz obrót z 132 do 134. Sprawdzić delikatne zaróżowienie chmur od dołu i mniejszy kontrast nasycenia w środku, zachowując rytm okien i szczegóły dalszych dachów. |
| 1. Nawierzchnia 01-02, 08-09, 11-12, 15-17, 37, 56-58, 70, 78-79 | Ciemny tor wilgoci, równoległe ślady w 15, nagłe zakończenie mokrego obszaru przy ławkach. Prawdopodobnie zbyt jednolity rozkład mokrych pól. | W 56-58 i 78-79 sprawdzić strużki prowadzone spoinami i przejścia od wody przez roztopy do suchego śniegu. W 01 powtórzyć pomiar półtonów bez rozjaśniania złotych refleksów w 08 i 09. |
| 2. Dach pałacu w 128 oraz parapet w 65 | Śnieg przykrywa niemal całą połać podobnymi fałdami. Ciemny pasek pod kominem koło (780,28) może być obróbką blacharską albo przerwą. W 65 pod śniegiem przy (166,22) i (807,37) widać prześwit. | Obejrzeć pod kątem na wysokości parapetu i komina, rozstrzygnąć styk z występem i dachem. Zróżnicować odsłonięcia pokrycia wokół przeszkód i krawędzi w 128, sprawdzić też sylwetę w 01 i 22. |
| 2. Opaski pałacu 06-07, 10, 15, 27, 61-67, 83-87, 94-96, 106-109, 126-127 | Przy sąsiednich oknach, w 127 przy x120-173, y74, widać wtórne obrysy. Możliwa pozostałość obramienia w fakturze tynku. | Zestawić 87 na wprost i skośnie 126-127. Obrys powinien odpowiadać rzeczywistemu profilowi. Zachować różne wzniosy arkad. Na zdjęciu pałacu przy szerokości 768 px środkowe mają około 13/50, boczne 6/50. W V odpowiednio około 61/240 w 27, 132/535 w 106, 80/342 w 107, 90/390 w 108 oraz 37/315 w 83 i 32/255 w 104. |
| 2. Jasna kamienica 13, 44, 49-51, 54-55, 129-131 | Brak czytelnej pary pionów rur w styku obu budynków, przy x50-207 w 131 jednolity jasny bok. Słabo zróżnicowane oprawy sklepu. | Sprawdzić rzuty na wprost i z boku w świetle krańcowym. Oczekuję czytelnych pionów i cienia oraz faktury ściany. Zachować porządek zwieńczeń z 44 i relacje świateł 129-131. |
| 2. Dawny hotel i bank 21, 26, 31-34, 45, 68-69, 74-77, 117-122 | W 69 drobne wycięcia pod płytami i bardzo gładki bok schodów. W 74 przy (155,271) i 120 przy (100,303) cienka zielonkawa kreska. W 76 przy x615 wystaje błękitna płaszczyzna pod ciemnym obramieniem. W 117-119 wyświetlacz i grafiki złożone z jednolitych pól, zegar wskazuje około 10.05 przy zimowym zmierzchu. | Potwierdzić ciągłość cokołu z niskiej kamery 69, 74, 76 i na trasie 090-120. Zachować cień i stopnice 121-122. W 160-180 sprawdzić szczegóły wydruku i wskazówki względem ustawień sceny. Zestawić detale górnych kondygnacji ze zdjęciem hotelu. |
| 2. Zieleń 18-20, 23, 25, 30, 92-93, 110-114 | Równy obwód śniegu w 30, szeroki cień pod obrzeżem w 19, podobnie rozmieszczone ostre liście i rozmyta kora. | Okrążyć drzewo z wysokości kolan i oczu. Sprawdzić kontakt obrzeża z gruntem, odsłonięcia krawędzi rabaty, zmienność kąta i ugięcia liści oraz odległości między różami na obu końcach skrzynek. |
| 2. Witryny i drzwi 35-36, 49-51, 59-60, 71-73, 80-82, 88-91, 97-103, 115-116 | W 100 telefon koło (523,281) nie ma wyraźnego oparcia, a na Katedralnej w 115 część uchwytu nadal ginie na ciemnym tle. Prawdopodobny brak różnicy jasności lub cienia. | W 100-103 sprawdzić styk telefonu ze stojakiem przy ruchu na boki. W 89-91 i 115-116 uchwyt powinien odcinać się na tle jasnej lady i ciemnego słupka. Zachować czytelność mapy i urządzeń. |
| 3. Tramwaj i drobne detale 03-05, 14, 17, 29, 38-39, 47, 113-114 | Przy x614-616 i y142-145 w 39 oraz x46-52 i y197-203 w 114 ciemne punkty na śniegu dzieli od ramy kilka pikseli. W 17 na cokole jasne punkty przy (247,404), (271,401) i (343,391). W 29 przy x246 y252-262 zielona kreska. W 47 słabo widoczne mocowanie lampy. Możliwa utrata cienkich krawędzi przy próbkowaniu. | W 1920 × 1080 przy ruchu bocznym sprawdzić, czy punkty należą do mocowania, czy przesuwają się po powierzchni. Sprawdzić zawiasy, przewód lampy i krawędź cokołu przy zatrzymanej kamerze oraz w ruchu bez opadu. |

## Porównanie z U po wydaniu niezależnego werdyktu

Porównałem 125 głównych i 9 dodatkowych statycznych kadrów U oraz po 19 próbek z trzech spacerów. Dla każdej pary zgadzają się rozmiar, pozycja kamery, obrót, kąt widzenia i ustawienie opadu. Również odległość, krok symulacji i stan podparcia na trasach są zgodne. Uwzględniłem pikselowe różnice większe od 12 poziomów w przynajmniej jednym kanale RGB. Próg ten przekroczyło przynajmniej w jednym pikselu 90 ze 134 obrazów statycznych. W pozostałych 44 występują drobniejsze różnice. Same liczby zmienionych pikseli nie określają jakości.

- **Poprawa kompozycji światła.** W 01 i 22 wyraźniej widać jasne wnętrza w pierwszym i dwóch ostatnich oknach najwyższego piętra oraz po prawej na kondygnacji poniżej. W 44, 54-55, 129-131 można rozpoznać małe lampy i ciemniejsze pomieszczenia pomiędzy nimi. W dolnym rzędzie w 01 wysokie światła Y′ spadły ze 171 do 122 przy 120 we wzorcu, mediana z 85 do 77 przy 84 we wzorcu. Zmniejszyło się przepalenie okien, lecz można jeszcze odzyskać trochę jasności ściany. Prawie jednolity fragment góry nieba w U ma w V więcej struktury. Odchylenie standardowe kanału czerwonego wzrosło z 1,88 do 6,07.
- **Pogorszenie barwy horyzontu i półtonów nawierzchni.** Po lewej nad dachem mediana RGB zmieniła się z (115,126,157) na (103,117,150) przy (115,128,161) we wzorcu. U góry płaty chmur stały się bardziej turkusowe. W 01 na bruku mediana Y′ spadła z 74 do około 72 przy 85 we wzorcu, mimo bardzo zbliżonych wysokich świateł 154 i 153. Warto rozdzielić korektę nieba od jasności odbicia i zachować kolor śniegu.
- **Poprawa styku ścian i potwierdzona regresja gzymsu.** W 124 w polu (463,345,511,383) zamiast prześwitu i jasnej ściany jest cokół, mediana Y′ spadła ze 167 do 44. W 125 w obszarze (532,128,592,155) w U jasna listwa z Y′ powyżej 201 biegła nieprzerwanie od x534 do 590. W V pozostały dwa odcinki x534-557 i x580-590. Liczba jasnych pikseli spadła z 665 do 388. Środkowa część (558,138,579,143) ma medianę Y′ 94 wobec dawnych 223. Zmianę potwierdza drugi kąt w 105. Zachować ścianę i skorygować tylko styk z listwą.
- **Pałac.** W 87, 126 i 127 zmienił się profil środkowej opaski, długość parapetu i zaleganie śniegu. Zniknął dodatkowy pion po prawej stronie środkowego okna, przy sąsiednich widoczne resztki podobnych obrysów. W 128 z bliska zamiast powtarzanych rzędów odkrytych dachówek widać falującą pokrywę śniegu. Na polu (58,47,594,246) odchylenie standardowe Y′ zmalało z 22 do 8,4, a średnia bezwzględna różnica sąsiednich wierszy z 25,1 do 0,7. Sylweta z placu lepiej odpowiada zimie. Z bliska zniknęły prawie wszystkie drobne nierówności i za wyraźne są pasma fal. Pasek pod kominem był widoczny także w U.
- **Katedralna.** W 115 i 116 zmieniło się ponad próg odpowiednio 551 i 998 pikseli. W 116 mediana Y′ części uchwytu (477,254,482,305) spadła z 76 do 35 przy stałym tle (461,287,470,306) o medianie 115. Na tle lady uchwyt ma lepszy kontrast. Na ciemnym tle pod skosem w 115 wymaga ponownego sprawdzenia.
- **Trasy.** Na bocznej pięć z 19 próbek przekroczyło próg, łącznie 8158 pikseli, najwięcej w prawym górnym rogu w 170 i 180. Uchwyt w 100 i cień progu w 080 pozostają bez zauważalnej poprawy. W spacerze hotelowym ponad próg zmieniło się 16 z 19 próbek, łącznie 90 905 pikseli, głównie bliżej początku trasy. W końcowych 160-180 nie stwierdziłem dużych zmian. Na trasie tramwajowej wszystkie 19 próbek przekracza próg, łącznie 1 110 669 pikseli, głównie na tle nieba i kamienicy. W 120 na dalekim narożniku (44,155,52,170) średnia bezwzględna różnica Y′ sąsiednich wierszy wzrosła z 1,54 do 3,15. W 130 na (96,160,102,173) spadła z 4,45 do 3,53, a w 140 na (140,164,146,177) jest niemal stała, 3,52 i 3,54. To za mało, by stwierdzić trwałe pogorszenie krawędzi. Powtórzyć bez płatków i porównać te same momenty.

Średnia U wynosiła 83,73, w V wzrosła o 0,60 punktu. Minimum pozostało 76, podobieństwo wzrosło z 85 do 88. Najwięcej daje poprawa układu świateł na kamienicy za tramwajem. Główny widok lepiej odpowiada koncepcji, lecz lokalna regresja gzymsu, uproszczone materiały oraz powtarzalność widoczna podczas spaceru pozostają do rozwiązania. **Werdykt po porównaniu pozostaje FAIL.**
