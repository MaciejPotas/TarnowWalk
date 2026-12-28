# Tarnów Walk WIP64t, odbiór wizualny C

**FAIL. Średnia 83,53/100 (1253/15), najniższa nota 76/100 za eliminację proceduralnego wyglądu, podobieństwo 85/100.** Wymagane odpowiednio 95, 90 i 95. Dwanaście z piętnastu not poniżej 90. Wybór perspektywy, czerwieni tramwaju i koloru śniegu jest bardzo trafny. Przy przejściu od panoramy do odległości jednego kroku istotnie spada wiarygodność światła na obiektach, osadzenia ich w otoczeniu i różnorodności wnętrz.

## Materiał i granice kontroli

Wykorzystałem wariant 2 z pliku „Blue Hour Café Tram in Tarnów.png”, fotografie Tarnowa wymienione niżej i własny przegląd 116 widoków z frames/at oraz po 19 obrazów z frames/walk-at, frames/walk-hotel-t i frames/walk-side-t. Oceny przekazałem przed otwarciem zestawu porównawczego S. Nie korzystałem z implementacji ani listy zmian. Nazwa wersji we wszystkich 173 rekordach views.jsonl i motion.jsonl to **6.5.3-WIP64t-Photo01**. Powtórzenie ujęcia 87 po wznowieniu dało identyczny plik PNG, a 88-116 z drugiej serii są identyczne z końcowym zbiorem po połączeniu. Metadane potwierdzają oznaczenie kompilacji. Nie przeprowadzałem osobnego badania zawartości pakietu PCK.

Silnik w trybie OpenGL Compatibility, llvmpipe. Statyczne 960 × 540, skala 1, poziom jakości 2, pola widzenia od 37° do 74°, w 01 wynoszące 73°. Zimowy zmierzch, opad w statycznym 22. Próbki ruchu 768 × 432 przy 73°. Tych rozdzielczości używam w opisach pikseli. Zapis małych elementów przy krawędzi sylwety może zależeć od rozdzielczości. Nie potwierdzam położenia ukrytych powierzchni. Noty są oceną obserwatora, podane pomiary mają ułatwić odtworzenie i rozstrzygnięcie wskazanych problemów.

## Niezależne oceny przed porównaniem z S

| Kryterium | Nota | Co widać w T |
| --- | ---: | --- |
| Zgodność architektoniczna | 91 | Podział pierzei, liczba osi kamienic i proporcje bram przekonują. Złącze budynków 54-55, 105 i detale hotelu odbiegają od zdjęć. |
| Szczegółowość geometrii | 90 | Zbliżenia 65-67 i 94-109 pokazują prawdziwe uskoki kamienia, płyciny i profilowane opaski. Woluty i liście wsporników z bliska pozostają wielokątne. |
| Realizm materiałów | 79 | Blacha, ślady zużycia lakieru i wilgotne płyty różnią się od siebie. Kora, schody, gładkie podziały witryn i tynk przy oglądaniu z metra mają mało drobnych cech. |
| Realizm oświetlenia | 84 | Lampy wydobywają detal obu fasad. Ciepłe odbicia na bruku i okno gabinetu przekonują. Brakuje lokalnych kulminacji światła przez szyby i spadku jasności w głębi części wnętrz. |
| Jakość cieni | 77 | Dobre ocienienie wnęk i koron kamiennych. Nadmierne przyciemnienie przed schodami, szeroki pas pod progiem, wtórny kontur piętra pałacu. |
| Realizm śniegu | 81 | Udeptanie 58, kopczyki 56, 78-79 i czapy na różach mają objętość. Śnieg wokół drzewa jest nadmiernie równy na obwodzie. Brakuje wyraźniejszych pojedynczych odcisków butów w 01. |
| Realizm bruku i nawierzchni | 84 | 08-09 dobrze pokazują przerwy w odbiciu i fugach. Szeroki prosty pas w 56-57 i czerń sąsiadująca z ławkami słabiej odwzorowują mokry kamień. |
| Realizm szyb i odbić | 80 | Widać obrazy przeciwległej pierzei w 88, 90, 103, 106-107. Przechodząc wzdłuż restauracji i galerii, łatwo stracić poczucie bariery szklanej. |
| Jakość wnętrz | 87 | Zróżnicowane gabinety, kawiarnia z ekspresem, telefony na wyspach i rożna w restauracji są czytelne pod kątem. Hotel i sąsiednia galeria trzymają niższy poziom, te same grafiki wiszą obok siebie. |
| Jakość tramwaju | 92 | Właściwa sylweta, złote obramienia, herb, siódemka, wejście, podwozie i podział szyb. Zostaje kwestia drobnych elementów na tle śniegu w 39 i 114, bardzo równych powierzchni i subtelnej kreski przy wejściu. |
| Jakość roślinności | 79 | Krzewy mają widoczne łodygi i oprószone liście. Kielichy róż pod różnymi kątami, lecz rozetom spod nich i korze daleko do naturalnej zmienności. |
| Atmosfera sceny | 88 | Bardzo przekonująca zimowa pora, zwłaszcza w pierwszych próbkach z opadem. Zbyt równa barwa chmur i proste bryły na końcach perspektyw osłabiają głębię. |
| Naturalność otoczenia | 80 | Czytelny układ użytkowy tramwaju, ławek, słupków, ogródków i sklepów. Przechodzień jest uproszczony, otoczenie przy bocznych elewacjach sprawia wrażenie mało używanego. |
| Eliminacja proceduralnego wyglądu | 76 | Zróżnicowana stolarka głównych elewacji pomaga, ale układy stołów, plakatów, roślin, tralek i dalszych okien tworzą powtarzalny rytm. |
| Ogólne podobieństwo wizualne do wzorca | 85 | Bardzo bliska kompozycja 01 i podział temperatur barw. W skali spaceru różnice w materiałach, niebie, szybach i śladach użytkowania są większe niż w pojedynczej panoramie. |

## Geometria 01 wobec wariantu 2

Odczyt orientacyjny po przeliczeniu współrzędnych obrazu 1672 × 941 na 960 × 540. Błąd wskazania wynosi kilka pikseli, szczególnie przy śniegu i świetle.

| Punkt orientacyjny | Wariant 2 (x, y) | T (x, y) |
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

| Wycinek | Wzorzec 1672 × 941 | T 960 × 540 | Wzorzec 5 / 50 / 95 | T 5 / 50 / 95 |
|---|---|---|---|---|
| Lewe okno tramwaju | 214,550,316,611 | 131,312,177,351 | 35 / 56 / 99 | 33 / 54 / 105 |
| Środkowe okno | 339,550,445,614 | 187,315,226,349 | 39 / 60 / 116 | 37 / 62 / 129 |
| Prawe okno | 477,553,574,611 | 250,314,294,349 | 39 / 64 / 114 | 41 / 62 / 117 |
| Bruk w świetle latarni | 863,750,1291,770 | 493,450,746,460 | 55 / 85 / 156 | 50 / 74 / 154 |
| Fasada za wagonem, górny rząd | 280,274,660,390 | 161,157,378,224 | 56 / 82 / 128 | 54 / 92 / 133 |
| Fasada za wagonem, dolny rząd piętra | 266,395,659,477 | 153,227,378,274 | 45 / 84 / 120 | 56 / 85 / 171 |
| Pałac, między zwieńczeniami | 788,326,1056,543 | 452,187,606,312 | 27 / 66 / 119 | 40 / 73 / 139 |
| Pierwsza witryna na prawo od wagonu | 859,604,911,680 | 494,351,521,387 | 32 / 105 / 170 | 43 / 106 / 174 |

Mediany RGB lakieru na polu (122,365,180,382) w T wynoszą (92,18,26), przy (93,18,24) na (223,642,315,678) we wzorcu. Na śniegu w T w obszarze (284,484,805,537) wynoszą (110,130,166) wobec (111,130,165) na (494,839,1400,936). Na lewym niebie (15,116,137,181) jest to (115,126,157) wobec (115,128,161) na (27,202,229,324). U góry nieba (114,9,518,110) mediana RGB wynosi (91,114,159), wobec (84,115,158) na (198,15,920,206) we wzorcu. Odchylenie standardowe składowej czerwonej wynosi 1,88 wobec 15,28. Zachowałbym lakier i śnieg. Zróżnicowałbym lokalnie chmury, zwłaszcza w górze kadru. W środkowym oknie różnica wysokich świateł względem wzorca wynosi 13, w prawym 3. Większym odstępstwem jest dolny rząd okien na piętrze białej kamienicy, gdzie różnica wynosi 51.

W 21 tuż pod stopą latarni (649,395,666,399) mediana Y′ wynosi 200. Po bokach (612,395,629,399) i (686,395,703,399) wynosi 219 i 222. W 29 pod nogami krzesła (312,520,319,523) oraz (349,524,356,527) wynosi 77 i 79 wobec 91 na sąsiedniej posadzce (337,507,343,514). W obu miejscach widać przyciemnienie przy styku.

## Odniesienie do rzeczywistego miasta

* [Hotel Gal, widok od strony schodków](https://www.hotelgaltarnow.pl/images/cafe-tramwaj.jpg) i [druga strona wagonu](https://www.trasadlabobasa.pl/image/10525.jpg) potwierdzają herb, siódemkę, schodki i tablicę. Różne dekoracje czoła zależą od fotografii. Nie wymagam konkretnego malowidła ani zastąpienia herbu napisem z wizji artystycznej. Zdjęcie Hotelu Gal potwierdza również układ krótkich okien po stronie placu przy Katedralnej. [Galeria Efes](https://efestarnow.pl/?strona=galeria) pokazuje stoły, rolety i fragmenty cegły w lokalu.
* [Wnętrze kawiarni w wagonie](https://www.busemprzezswiat.pl/wp-content/uploads/2017/12/tramwaj-cafe.jpg) służy do oceny przekroju przestrzeni, boksów i listew pod sufitem. Wzorzec rozstrzyga o zimowej palecie i nastroju.
* [Pałac Sanguszków](https://upload.wikimedia.org/wikipedia/commons/0/0e/Pa%C5%82ac_Sanguszk%C3%B3w_w_Tarnowie_-_1.jpg) wyjaśnia okno pod balkonem i bankomat. [Fotografia dawnego Hotelu Krakowskiego](https://tarnow.ikc.pl/wp-content/uploads/2024/07/Monika-Batko-Hotel-Krakowski_w-1024x683.jpg), [starsza fotografia](https://tarnow-miasto.prv.pl/mwjpg.jpg) oraz [ujęcie schodków i cokołu](https://www.mojamalopolska.pl/wp-content/uploads/2014/08/cafe-tramwaj-tarnow-2.jpg) ilustrują podziały elewacji i różne daty ekspozycji szyldów. Bez ustalenia roku rekonstrukcji nie traktuję zmiany najemcy jako błędu bryły. Na zdjęciu z przeciwnej strony tramwaju widać również zadaszenie i jasne podziały werandy.
* [Panorama placu](https://mir-s3-cdn-cf.behance.net/project_modules/max_1200/198caf27742283.5636a015e23f6.png) oraz [zdjęcie In Your Pocket](https://s.inyourpocket.com/img/background/5650-800x1024.jpg) pozwalają rozróżnić poziomy gzyms po lewej od dwóch rur i bogatszy rozcięty naczółek z medalionem po ich prawej stronie. Ten drugi należy do pałacu. Na białej elewacji sześć osi ma kolejno trójkąt, łuk, trójkąt, łuk, trójkąt i prosty gzyms. Zachować tę kolejność z 44, pomimo różnic względem koncepcji artystycznej.

## Ocena ruchu z próbek

- **Tramwaj, 7,13 m, z opadem.** Przechodzień jest czytelny na tle gabinetów w 000-070. Po dużym obrocie kamery między 070 i 080 widać łamanie ciepłych odbić na fugach. Przy zbliżeniu 120-140 krawędź śniegu nad narożną szybą ma schodkowy kontur. W 140-170 ekspres i półka przemieszczają się względem ramy okna w przekonujący sposób. W 170-180 opis sterowania zakrywa dół karty.
- **Hotel, 6,73 m, z opadem.** Bank i witryna obok są dobrze rozróżnialne w 000-050. W 060-100 uwagę odciąga ciemna obwódka pod schodami, w 090-120 widać wycięcia pod prawym cokołem. Poręcze mają spójne położenie, stopnie znikają pod kamerą we właściwej kolejności. Składowa pionowa pozycji wzrasta między 120 i 160 z 2,98 przez 3,15, 3,37 i 3,58 do 3,66 m, pozostaje stała do 180. W końcówce przy drzwiach po lewej stoi uproszczona szafka. W 180 po prawej (543,90,575,210) płaski szary prostokąt na cienkiej linii, bez czytelnej funkcji.
- **Boczna trasa przy Tatrzańskiej, 7,54 m, bez opadu.** Otwieranie widoku na wnękę przy galerii w 000-060 wygląda naturalnie. Od 070 do 130 na drzwiach słabo widać odbicie, pod progiem zacienienie układa się w prostokąt. W 080 jego granice wypadają blisko (384,255) i (524,251). W 130-180 widać różnicę wysokości listew po obu stronach rury. Szyld czytelny, w głębi po prawej powtarzają się nakrycia stołów.

W 57 próbkach od 000 do 180 co 10 kroków symulacji parametr grounded jest prawdziwy. Zmiany perspektywy i paralaksa zgadzają się z ruchem kamery. Sprawdzenie trzech tras nie rozstrzyga o kolizjach między próbkami, ciągłości ruchu postaci, drobnym migotaniu i szybkości renderowania. Dalsza kontrola wymaga ciągłego zapisu z pełną częstością klatek również przy zatrzymaniu i obrocie pod światło. Windows, Forward+, inne ustawienia jakości, pory dnia i roku nie były tu testowane.

## Priorytety i warunki powtórki

Przyczyny są hipotezami opartymi na obrazie. W pierwszej kolejności warto zająć się zjawiskami widocznymi w trakcie spaceru, następnie zbliżeniami i detalem.

| Priorytet, miejsce | Problem i możliwa przyczyna | Oczekiwany wygląd i kontrola |
| --- | --- | --- |
| 1. Hotel 21, 26, 31-34, 45, 68-69, 74-77 | Szeroki ciemny pas pod pierwszym stopniem, z boku zlewa się z cokołem. Możliwe nałożenie kilku szerokich cieni. Na kamiennym przyziemiu widać wycięcia pod płytami. Siedem osi i balkon przekonują, lecz detale opasek i girland są uboższe niż na zdjęciu hotelu. | Rozdzielić stopnicę, podstopnicę i nierówne oparcie w śniegu. Wzdłuż cokołu przyciemnić lokalnie przy samych stykach. Powtórzyć trasę hotelową 060-140 z obu stron przy oświetleniu bocznym. Z niskiej kamery stopień nie powinien wyglądać na zawieszony. |
| 1. Próg 42-43, 46, 53 i restauracja 88-91, 115-116 | Prostokątny pas pod drzwiami i mało odbicia przy przejściu bokiem. Na Katedralnej wprost przez uchwyt przebiega jasny pas rożna i lady. Podejrzewam niedostateczne rozdzielenie światła na szybie, uchwycie i za drzwiami. | Zapewnić lokalny cień progu, widoczne krawędzie pochwytu i odbicie, które przesuwa się względem wyposażenia. Powtórzyć przejście boczne 070-130 oraz obrót przez 89, 91, 115, 116 z obu stron. |
| 1. Śnieg i bruk 01-02, 08-09, 11-12, 15-17, 37, 56-58, 70, 78-79 | Dobrze rozbite złote smugi koło latarni, dalej ostre zakończenia i długie równoległe brzegi, przy ławkach pojawia się jednolita czerń. W 15 ślady są podobnej szerokości. Możliwa zbyt jednolita szerokość strefy roztopów. | Dodać różne głębokości odcisków, wyjścia spod ławek, drobne strużki w spoinach i stopniowe wysychanie poza światłem lampy. W powtórce 01, 08, 56-58, 70, 78-79 patrzeć równolegle do krawężnika i z góry, utrzymać jasność śniegu i odbicie latarni. |
| 1. Niebo i perspektywa 01, 11-13, 17, 22-23, 45 | Górna część nieba ma małe zróżnicowanie czerwieni względem wariantu 2. Dalekie budynki przy zmianie kierunku patrzenia wyglądają jak proste pudełka. Przypuszczalnie za mało zmienności chmur i detalu sylwety dachów. | Zachować ogólną niebieską tonację. Zróżnicować gradient, podświetlenie od dołu i kontrast w głębi. Zmierzyć ponownie górny wycinek, skontrolować dachy w 120-140 z opadem i bez. |
| 2. Pałac 06-07, 10, 15, 27, 61-67, 83-87, 94-96, 104-109 | Łuki, nisze, bankomat i kamienne wsporniki mają czytelny profil. Zostaje ciemny wtórny brzeg po prawej w 87, kanciasty pasek w 15 oraz jasna wnęka przy rurze obok bramy w 105. Możliwe odrębne warstwy tynku i obramienia. | Obejrzeć styki ościeży 87, 104-105, 109 przy przesunięciu kamery o pół metra i w pełnym HD. Zachować różne wysokości łuków. Na fotografii pałacu w szerokości 768 px środkowe mają orientacyjnie 13 px wzniosu na 50 px rozpiętości, boczne 6 na 50. W T odpowiednio 61/240 w 27, 132/535 w 106, 80/342 w 107, 90/390 w 108 i 37/315 w 83 oraz 32/255 w 104. |
| 2. Biała fasada i styk z pałacem 13, 44, 49-51, 54-55 | Poprawny układ naczółków. Nie rozpoznaję podwójnego pionu rur ze zdjęć przy styku. Opaski witryn są bardzo jednolite. Może chodzić o brak widocznej szczeliny między pionami. | Sprawdzić prostopadle i po skosie, czy dwie rury dają odrębne sylwety i cienie. Nie przesuwać medalionu z prawej na lewą stronę granicy. |
| 2. Drzewo i rabaty 18-20, 23, 25, 30, 92-93, 110-114 | Obwód śniegu nad betonowym obrzeżem ma równą wysokość, ciemna obwódka w 19 pozornie unosi podstawę. Ostre liście występują w podobnych odstępach, a kora jest rozmyta. Podejrzewam zbyt niską zmienność nachylenia liści i odkładania śniegu. | Zachować łodygi i nierówne oprószenie, dopuścić odsłonięcia górnej krawędzi w miejscach kontaktu. W 19, 30 i 110-112 sprawdzić pełny obwód z wysokości oczu i kolan. W 92-93 oraz 113-114 porównać obie strony skrzynki. |
| 2. Wagon 03-05, 14, 38-39, 113-114 | W 39 przy x614-616 i y142-145 oraz w 114 przy x46-52 i y197-203 małe ciemne kształty oddziela od obrysu 3-5 px śniegu. Możliwe skrajne elementy metalowe z niewidocznym mocowaniem lub zbyt cienka krawędź. Nie da się na tej podstawie potwierdzić oderwania geometrii. | Wykonać 1920 × 1080 z obu pozycji oraz krótki najazd z boku. Zawias powinien mieć czytelne połączenie z ramą. Zachować dobre detale herbowe, mosiężny ekspres i półkę. Przy wejściu sprawdzić także czytelność karty w 170-180 po wyłączeniu opisu klawiszy. |
| 2. Witryny i biura 35-36, 49-51, 59-60, 71-73, 80-82, 97-103 | Telefon na ekspozytorze nie ma widocznego cienia w punkcie styku. W witrynach powracają podobne grafiki. W gabinetach widoczna mapa i segregatory. Powtarzalność prawdopodobnie wynika z użycia podobnego wystroju w sąsiadujących polach. | Zróżnicować głębokość i zużycie ekspozycji. Sprawdzić przyleganie podstaw telefonów w 100 i pod kątem w 102-103, zachować widoczność mapy w 97-99. |
| 3. Weranda 24, 28-29, 40-41, 47-48, 52 | Dach i jasne podziały dobrze oddają zdjęcie. Nakrycia i stoły mają ten sam układ. Cienka zielona kreska w 29 przy x246 y252-262, w 47 bardzo słabo widoczne mocowanie lampy. Możliwe nałożenie krawędzi przy małej rozdzielczości. | Dodać drobne różnice w użytkowaniu stolików, w 29 i 47 obejrzeć przewód i ramę z obu stron przy podwojonej rozdzielczości. Zachować czytelne menu w 52. |

## Kontrola zmian po niezależnej ocenie

Porównałem 105 widoków z frames/as i 11 z frames/as-extra oraz po 19 próbek tramwaju, hotelu i trasy bocznej S z odpowiadającymi im obrazami T. Zgodne pozycje i obroty kamer, kąty widzenia, wymiary, ustawienia opadu oraz numery próbek, odległości i stan podparcia umożliwiają zestawienie 1 do 1. Wśród 116 widoków 39 jest identycznych, m.in. 11, 17, 21, 24, 28-29, 31, 33, 40-54, 68-69, 74-78, 95-96 i 104-105. Identyczne są również wszystkie próbki boczne i 160-180 przy hotelu. W pozostałych próbkach hotelowych widać inne położenie płatków. W 19 próbkach tramwajowych są różnice w opadzie, roślinach i elementach fasady. Brak dowodów na zmianę przebiegu tras.

- **Panorama.** Przy progu bezwzględnej zmiany większej niż 12 jednostek przynajmniej jednego kanału RGB różni się 3707 pikseli w 01 i 3694 w 22. W 01 nie stwierdziłem żadnej zmiany RGB na pierwszym planie od y410 do dołu kadru. Wciąż istotne jest zróżnicowanie śladów w śniegu.
- **Pałac.** W 27 zmieniły się 34 103 piksele powyżej podanego progu, w 106 aż 76 174. Wznios środkowego łuku w 27 zmalał ze 116 do około 61 px przy tej samej rozpiętości 240 px. To wyraźnie przybliża proporcję do zdjęcia. W 106-109 i 66 lepiej widać podstawę, ustąpił jasny sierp pod balkonem. W 87 przy prawym ościeżu (591,142,629,356) odchylenie standardowe Y′ spadło z 34,86 do 16,55. Zmniejszył się kontrast drugiej krawędzi. W 97 w polu (485,219,535,281) wzrosło z 7,23 do 16,55. Na mapie łatwiej rozpoznać rzekę.
- **Rośliny i śnieg.** W 30 w polu (468,437,530,484) liczba pikseli Y′ poniżej 55 spadła z 512 do zera. Zniknęły ciemne przebicia, choć równa czapa nadal wygląda sztucznie. W 92 w polu (180,86,583,311) liczba pikseli Y′ powyżej 150 zmalała z 9872 do 5110. Więcej zieleni pod śniegiem, mniej ostrych białych płytek. W 23 w polu (102,407,168,423) liczba pikseli Y′ powyżej 150 zmalała z 40 do zera, zniknął szereg jasnych punktów.
- **Katedralna, możliwe miejscowe pogorszenie w 116.** W 88-91 i 115-116 szkło i cieniowanie framugi sugerują większą głębię niż w S. Na lewym ościeżu 116 w polu (252,130,320,380) mediana Y′ spadła ze 116 do 70, a odchylenie standardowe wzrosło z 0,23 do 8,30. Górna część uchwytu (475,245,481,271) ma teraz medianę 113 wobec 162 tuż obok (486,245,491,271). W S było 61 wobec 162. Spadek kontrastu z ok. 101 do 49 osłabia widoczność uchwytu na jasnym tle. Niżej, w zakresie y285-310, lewa strona uchwytu ma teraz Y′ ok. 133, a prawa 75 przy tle 114. Powstał czytelny połysk, ale w pomniejszeniu pochwyt częściowo zlewa się z ladą. Skontrolować go podczas podejścia i obrotu, zachować zróżnicowanie ościeża.
- **Pozostałe problemy.** Wycinki 39 (604,140,620,148) i 114 (42,194,62,207) z drobnymi elementami przy wagonie są identyczne z S. Bez zmian również wycinek 100 (205,243,551,312) przy telefonach. W tych miejscach brak nowej regresji i brak dowodu usunięcia problemu.

W poprzednim niezależnym odbiorze S średnia wyniosła 78,53, minimum 69 i podobieństwo 82. Różnice ocen wynoszą odpowiednio +5,00, +7 i +3 punkty. Część różnicy to zmienność oceny obserwatora i szerszy zestaw zbliżeń w T. Za dowód poprawy przyjmuję obserwację zmian w odpowiadających sobie ujęciach. Przykładowo lepsza ogólna nota nawierzchni nie dowodzi zmiany bruku w dolnej części 01. Priorytetem pozostają zakotwiczenie schodów i progów, czytelność szyb z bliska i zróżnicowanie ulicy poza głównym kadrem. Werdykt po porównaniu pozostaje **FAIL**.
