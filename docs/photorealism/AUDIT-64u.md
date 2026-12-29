# Tarnów Walk WIP64u, odbiór wizualny C

**FAIL. Średnia 83,73/100 (1256/15), najniższa nota 76/100 za eliminację proceduralnego wyglądu, podobieństwo 85/100.** Wymagania wynoszą kolejno 95, 90 i 95. Dwanaście z piętnastu not jest poniżej 90. Mocnymi punktami są kompozycja pierwszego widoku, rozpoznawalny wagon, łuki pałacu i widoczne przez szybę wyposażenie banku. Z perspektywy pieszego najbardziej przeszkadzają niezamknięte krawędzie na styku kamienic, słaba czytelność szkła restauracji i powtarzalność jej wnętrza.

## Przebieg kontroli

Do niezależnej oceny użyłem wariantu 2 „Blue Hour Café Tram in Tarnów.png”, fotografii wymienionych niżej oraz wszystkich 125 widoków z frames/au i po 19 próbek z frames/walk-au, frames/walk-hotel-u i frames/walk-side-u. Oceny przekazałem przed otwarciem zestawów T. Nie korzystałem z kodu, opisów zmian ani pośrednich wersji renderów. Sprawdziłem nazwę **6.5.3-WIP64u-Photo01** we wszystkich 182 rekordach views.jsonl i motion.jsonl. Nie sprawdzałem samodzielnie tożsamości pakietu wykonywalnego.

Godot, tryb OpenGL Compatibility, llvmpipe. Klatki statyczne 960 × 540, skala 1, jakość 2, pola widzenia od 35° do 74°, w 01 wynoszące 73°. Zimowy zmierzch, opad w statycznym 22. Próbki ruchu 768 × 432 przy 73°. Współrzędne w raporcie odnoszą się do oryginalnych rozmiarów tych obrazów. Noty są oceną obserwatora. Miary pikselowe w raporcie służą odtwarzalności testów.

## Niezależne oceny przed porównaniem z T

| Kryterium | Nota | Co widać w U |
| --- | ---: | --- |
| Zgodność architektoniczna | 90 | Zgadzają się proporcje bram i trzech środkowych arkad pałacu, liczba osi dawnego hotelu oraz układ wnęk na Katedralnej. Słabiej wypada styk pierzei w 44, 54 i 124. |
| Szczegółowość geometrii | 90 | Wsporniki, obramowania, tralki, stopnie z noskami i złożone wejścia bronią się przy podejściu. Odsłonięty brzeg przy rurze w 124 nie ma widocznej grubości. |
| Realizm materiałów | 79 | Kamień i miedź mają różny połysk, ale na stolarce w 104 i 124 ciągną się rozmyte smugi. Płaskie barwne pola plakatów w 59 i 118 mają mało cech druku. |
| Realizm oświetlenia | 84 | W 01 światło okien i latarni ładnie chłodzi się na ścianie. W 24, 28 i na bocznej trasie klosze powtarzają tę samą barwę i jasność. |
| Jakość cieni | 80 | Stopnie 121 i 122 stoją pewnie, lecz cień progu 46 ma prostokątne krawędzie, a w 17 na cokole widać jasne punkty. Pod telefonem 100 brakuje styku. |
| Realizm śniegu | 81 | Ślady, odkryty kamień, zróżnicowane czapy na różach. Zbyt równa czapa nad obrzeżem w 30 i pozorna szczelina na parapecie w 65 zdradzają warstwy. |
| Realizm bruku i nawierzchni | 84 | Dobre złote odbicia w poprzek spoin w 08 i 09. Ciemny tor wilgoci za szybko się kończy w 11, 12 i 57. Koleiny w 15 są bardzo równoległe. |
| Realizm szyb i odbić | 81 | Widać głębię banku i kontrast odbić z urządzeniami w 101 i 119. Wzdłuż restauracji uchwyt zdaje się wisieć w powietrzu z powodu prawie niewidocznej tafli. |
| Jakość wnętrz | 88 | Bardzo dobre zaplecze kawiarni, ekspozycja telefonów, księgi i wiatrołap z bankomatem. W lokalu przy Krakowskiej wciąż dominują te same nakrycia, łuki i rośliny. |
| Jakość tramwaju | 92 | Rozpoznawalny numer, herb, profil okien, osadzenie dachu, schodki i sprzęt widoczny przez szybę. Cienkie odłączone punkty w 39 i 114 wymagają weryfikacji. |
| Jakość roślinności | 78 | Widać nieregularność gałęzi i zmienne obciążenie śniegiem. Liście są ostro zakończone w 110-112, kwiaty w 20 i 25 mają podobny pokrój. |
| Atmosfera sceny | 88 | W 01 i 22 wyraźnie czuć zimowy zmierzch i ciepło małej kawiarni. Brakuje części różowozłotego światła nad lewym dachem i zróżnicowania nieba. |
| Naturalność otoczenia | 80 | Pojazd, piesi i wyposażenie ulicy pozwalają ocenić skalę. Nadmiernie czyste przejścia, ściana za wnęką 53 i sztywna sylwetka pieszego w 110 na trasie tramwajowej odciągają uwagę. |
| Eliminacja proceduralnego wyglądu | 76 | Przekonująco różne usługi, ale boczny ruch kamery w 130-180 odsłania długi ciąg tych samych krzeseł, kwiatów, kloszy i obrusów. Ściany mają jednolity rytm zabrudzeń. |
| Ogólne podobieństwo wizualne do wzorca | 85 | Układ pierwszego planu i paleta są bardzo bliskie. Wrażenie fotografii tracą głównie jaśniejsze półcienie elewacji, zbyt jednolita czerwień, ciemny pas mokrego placu i mało zróżnicowany śnieg na krawędziach. |

## Geometria 01 wobec wariantu 2

Odczyt orientacyjny po przeliczeniu współrzędnych obrazu 1672 × 941 na 960 × 540. Błąd wskazania wynosi kilka pikseli, szczególnie przy śniegu i świetle.

| Punkt orientacyjny | Wariant 2 (x, y) | U (x, y) |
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

| Wycinek | Wzorzec 1672 × 941 | U 960 × 540 | Wzorzec 5 / 50 / 95 | U 5 / 50 / 95 |
|---|---|---|---|---|
| Lewe okno tramwaju | 214,550,316,611 | 131,312,177,351 | 35 / 56 / 99 | 33 / 54 / 105 |
| Środkowe okno | 339,550,445,614 | 187,315,226,349 | 39 / 60 / 116 | 37 / 62 / 129 |
| Prawe okno | 477,553,574,611 | 250,314,294,349 | 39 / 64 / 114 | 41 / 62 / 117 |
| Bruk w świetle latarni | 863,750,1291,770 | 493,450,746,460 | 55 / 85 / 156 | 50 / 74 / 154 |
| Fasada za wagonem, górny rząd | 280,274,660,390 | 161,157,378,224 | 56 / 82 / 128 | 54 / 92 / 133 |
| Fasada za wagonem, dolny rząd piętra | 266,395,659,477 | 153,227,378,274 | 45 / 84 / 120 | 56 / 85 / 171 |
| Pałac, między zwieńczeniami | 788,326,1056,543 | 452,187,606,312 | 27 / 66 / 119 | 40 / 73 / 139 |
| Pierwsza witryna na prawo od wagonu | 859,604,911,680 | 494,351,521,387 | 32 / 105 / 170 | 43 / 106 / 174 |

Mediany RGB lakieru na polu (122,365,180,382) w U wynoszą (92,18,26), przy (93,18,24) na (223,642,315,678) we wzorcu. Na śniegu w U w obszarze (284,484,805,537) wynoszą (110,130,166) wobec (111,130,165) na (494,839,1400,936). Na lewym niebie (15,116,137,181) jest to (115,126,157) wobec (115,128,161) na (27,202,229,324). U góry nieba (114,9,518,110) mediana RGB wynosi (91,114,159), wobec (84,115,158) na (198,15,920,206) we wzorcu. Odchylenie standardowe składowej czerwonej wynosi 1,88 wobec 15,28. Zachowałbym lakier i śnieg. Zróżnicowałbym lokalnie chmury, zwłaszcza w górze kadru. W środkowym oknie różnica wysokich świateł względem wzorca wynosi 13, w prawym 3. Większym odstępstwem jest dolny rząd okien na piętrze białej kamienicy, gdzie różnica wynosi 51.

W 21 tuż pod stopą latarni (649,395,666,399) mediana Y′ wynosi 200. Po bokach (612,395,629,399) i (686,395,703,399) wynosi 219 i 222. W 29 pod nogami krzesła (312,520,319,523) oraz (349,524,356,527) wynosi 77 i 79 wobec 91 na sąsiedniej posadzce (337,507,343,514). W obu miejscach widać przyciemnienie przy styku.

## Odniesienie do rzeczywistego miasta

* [Hotel Gal, widok od strony schodków](https://www.hotelgaltarnow.pl/images/cafe-tramwaj.jpg) i [druga strona wagonu](https://www.trasadlabobasa.pl/image/10525.jpg) potwierdzają herb, siódemkę, schodki i tablicę. Różne dekoracje czoła zależą od fotografii. Nie wymagam konkretnego malowidła ani zastąpienia herbu napisem z wizji artystycznej. Zdjęcie Hotelu Gal potwierdza również układ krótkich okien po stronie placu przy Katedralnej. [Galeria Efes](https://efestarnow.pl/?strona=galeria) pokazuje stoły, rolety i fragmenty cegły w lokalu.
* [Wnętrze kawiarni w wagonie](https://www.busemprzezswiat.pl/wp-content/uploads/2017/12/tramwaj-cafe.jpg) służy do oceny przekroju przestrzeni, boksów i listew pod sufitem. Wzorzec rozstrzyga o zimowej palecie i nastroju.
* [Pałac Sanguszków](https://upload.wikimedia.org/wikipedia/commons/0/0e/Pa%C5%82ac_Sanguszk%C3%B3w_w_Tarnowie_-_1.jpg) wyjaśnia okno pod balkonem i bankomat. [Fotografia dawnego Hotelu Krakowskiego](https://tarnow.ikc.pl/wp-content/uploads/2024/07/Monika-Batko-Hotel-Krakowski_w-1024x683.jpg), [starsza fotografia](https://tarnow-miasto.prv.pl/mwjpg.jpg) oraz [ujęcie schodków i cokołu](https://www.mojamalopolska.pl/wp-content/uploads/2014/08/cafe-tramwaj-tarnow-2.jpg) ilustrują podziały elewacji i różne daty ekspozycji szyldów. Bez ustalenia roku rekonstrukcji nie traktuję zmiany najemcy jako błędu bryły. Na zdjęciu z przeciwnej strony tramwaju widać również zadaszenie i jasne podziały werandy.
* [Panorama placu](https://mir-s3-cdn-cf.behance.net/project_modules/max_1200/198caf27742283.5636a015e23f6.png) oraz [zdjęcie In Your Pocket](https://s.inyourpocket.com/img/background/5650-800x1024.jpg) pozwalają rozróżnić poziomy gzyms po lewej od dwóch rur i bogatszy rozcięty naczółek z medalionem po ich prawej stronie. Ten drugi należy do pałacu. Na białej elewacji sześć osi ma kolejno trójkąt, łuk, trójkąt, łuk, trójkąt i prosty gzyms. Zachować tę kolejność z 44, pomimo różnic względem koncepcji artystycznej.

## Przejścia piesze

- **Tramwaj, 7,13 m, z opadem.** W 000-070 widoczny jest ruch na tle okien pałacu. Duży obrót między 070 i 080 zmienia perspektywę na wagon i światła. Przechodzień w 110 wygląda, jakby przyklękał. Skontrolować sąsiednie klatki w trakcie kroku. W 120-140 śnieg na załamaniu dachu ma schodkowy kontur. W 140-170 czytelna paralaksa ekspresu i półek, przy 160 przy prawej górnej krawędzi drobne ciemne ząbki. W 170-180 opis sterowania zasłania część karty. Sprawdzić również bez interfejsu.
- **Hotel, 6,73 m, z opadem.** W 000-050 z daleka widać ciepłe wejście. W 060-100 stopień wyraźnie styka się ze śniegiem. Zachować delikatny cień przy krawędzi. W 090-120 pod cokołem po prawej widać wycięcia, szczególnie w 090 koło (560,277). W 140 widać niebieskawy próg na wysokości y340 między ościeżami. Kolejne stopnie wchodzą pod kamerę w odpowiedniej kolejności. W 140-180 wyposażenie, drzwi wewnętrzne, zegar i broszury zachowują czytelność mimo refleksów na szkle. Pionowy ruch kamery wyhamowuje przy drzwiach.
- **Boczna trasa przy Tatrzańskiej, 7,54 m, bez opadu.** W 000-060 prawidłowa zmiana kąta widzenia wnęki po lewej. Przed drzwiami w 070-110 widać prostokąt cienia, w 080 jego narożniki są przy (384,255) i (524,251). Uchwyt w 100 około (430,166) przypomina niezależny przedmiot na tle sali. W 130-180 widać uskok listew przy rurze. Szyld jest czytelny, ale kolejne stoły, lampy i krzesła ustawione niemal identycznie wzmacniają wrażenie sztuczności.

W każdej z 57 próbek od 000 do 180 w odstępach po 10 kroków symulacji parametr grounded jest prawdziwy. Zbadane fragmenty są przestrzennie spójne. Nie da się na tej podstawie potwierdzić ciągłości ruchu postaci, braku migotania, kolizji między próbkami ani wydajności. Powtórzyć w pełnej częstości klatek z zatrzymaniem w miejscach opisanych poniżej, także bez opadu, w trybie 1920 × 1080. Nie testowałem Windows, Forward+, innych poziomów jakości, pór roku ani pór dnia.

## Problemy i ponowna kontrola

Wnioski o przyczynie są hipotezami z obrazu. Priorytet 1 dotyczy rozbieżności widocznych podczas zwykłego przejścia lub porównania z wariantem 2. Priorytet 2 obejmuje lokalne defekty, a 3 szczegóły, które trzeba jeszcze rozstrzygnąć w większej rozdzielczości.

| Priorytet i miejsce | Problem i podejrzewana przyczyna | Oczekiwany wygląd i powtórka |
| --- | --- | --- |
| 1. Pałac, prawa brama i naroże 104-105, 123-125 | W 124 różowa ściana przy rurze kończy się ostrzem przy (516,397). Przez wnękę widać śnieg i zupełnie pustą tylną ścianę. W 125 widać tę samą krawędź aż do gzymsu. Prawdopodobnie odsłonięty brzeg płaszczyzny przy sąsiedniej bryle. | Wprowadzić widoczną grubość, boczną powierzchnię, cień w głębi i styk cokołu z gruntem. Sprawdzić 124 przy przejściu o 0,5 m w obie strony i spojrzeniu w górę jak w 125. Zachować widoczność tablicy w 123. |
| 1. Weranda i lokal 24, 28-29, 40-43, 46-48, 52-53 | Prostokąt cienia progu, szklane drzwi słabo oddzielone od sali. W 53 zbyt pusta tylna ściana. W 42-43 poziomy listew różnią się przy rurze. Klosze, układy stołów, roślin i obrusów tworzą długi równy ciąg. | Uzależnić odbicie od kąta i światła z naprzeciwka. Skontrolować na całej bocznej trasie z uwzględnieniem 080 i 100. Przy wąskim styku progu z gruntem cień powinien wygasać bez ostrej granicy. Porównać ustawienie stołów, stopień nakrycia, zmienne oświetlenie grup i odsłonięcia krzeseł w 130-180. Zachować jasne podziały i czytelność menu 52. |
| 1. Niebo i dalszy plan 01, 11-13, 17, 22-23, 45 | Górna warstwa chmur ma za mało różnic barwy i słabe podświetlenie od dołu. Na końcu ulicy ostro odcina się mało zróżnicowana sylweta dachów. | Utrzymać paletę śniegu i czerwieni wagonu. Sprawdzić w wycinkach 01 lokalne zmiany chmur i jaśniejszy zaróżowiony prześwit z lewej. Podczas obrotu z 11 do 13 i 45 dalekie bryły powinny zachować uskoki i detal dachu. |
| 1. Bruk i śnieg 01-02, 08-09, 11-12, 15-17, 37, 56-58, 70, 78-79 | Ciemny, prawie ciągły pas przy ławkach. Odwodnienie i ślady wyglądają podobnie na długich odcinkach. Podejrzewam zbyt regularny rozkład wilgotności i udeptania. | Sprawdzić odciski o różnej głębokości, strużki prowadzone spoinami i stopniowe zanikanie wilgoci na skraju roztopów. Utrzymać złote odbicia w 08 i 09. Obejrzeć 56-58 i 78-79 wzdłuż krawężnika oraz z góry. |
| 2. Dawny hotel i bank 21, 26, 31-34, 45, 68-69, 74-77, 117-122 | Mimo dobrych stopni w 69 pod cokołem zostały drobne wycięcia. W 74 przy (155,271) i w 120 przy (100,303) cienka zielonoszara kreska, w 76 przy x615 wystaje błękitna płaszczyzna pod ciemnym obramieniem. W 117 plakaty i ekran przypominają abstrakcyjne znaki, zegar pokazuje około 10.05 przy zimowym zmierzchu. | Sprawdzić styki cokołu w 69, 74, 76 oraz 090-120 trasy. Zachować odczytywalne stopnice i podstopnice 121-122. Ustalić funkcję kreski i płaszczyzny spod naroża w próbie z niskiej kamery. Dodać drobniejsze szczegóły druku, sprawdzić porę na zegarze względem ustawień sceny. Obejrzeć girlandy nad oknami na zdjęciu hotelu. |
| 2. Pałac 06-07, 10, 15, 27, 61-67, 83-87, 94-96, 106-109 | Na lewym parapecie w 65 ciepły pasek widać pomiędzy śniegiem a krawędzią. Przy x235 w y24-26 jasność wynosi 177-178 wobec 106 przy y22. Może to być przerwa, ale sam kolor nie rozstrzyga kształtu spodniej strony. W 87 pozostaje pionowa druga krawędź po prawej. | Przejść kamerą na wysokość parapetu i obejrzeć pod kątem z obu stron. Śnieg powinien opierać się na występie. Zachować różnicę wzniosu łuków. Na fotografii pałacu przeskalowanej do 768 px szerokości łuki środkowe mają około 13 px wzniosu na 50 px rozpiętości, boczne 6 na 50. W U odpowiednio około 61/240 w 27, 132/535 w 106, 80/342 w 107, 90/390 w 108 i 37/315 w 83 oraz 32/255 w 104. |
| 2. Biała kamienica 13, 44, 49-51, 54-55 | Na złączu elewacji nie rozpoznaję podwójnego pionu rur ze zdjęć. Narożnik i obramienia sklepu wyglądają płasko. | Sprawdzić na wprost i skośnie, czy obie rury mają czytelne profile i cień. Zachować właściwą kolejność zwieńczeń z 44. |
| 2. Drzewo, krzewy i skrzynki 18-20, 23, 25, 30, 92-93, 110-114 | Równy obwód śniegu nad obrzeżem w 30, silny cień u podstawy w 19, ostre i podobnie rozstawione liście oraz rozmyta kora. | Zróżnicować odsłonięcia obrzeża, obciążenie i kierunek ugięcia liści. Okrążyć drzewo z wysokości kolan i oczu, porównać 110-112 z drugą stroną, a 92-93 i 113-114 z przeciwległymi końcami skrzynek. |
| 2. Witryny i drzwi 35-36, 49-51, 59-60, 71-73, 80-82, 88-91, 97-103, 115-116 | W 100 telefon koło (523,281) nie ma wyraźnego oparcia, a na Katedralnej w 116 uchwyt zlewa się z jasną ladą. Przyczyną może być mały kontrast przy styku i za mały wpływ odbicia na szybie. | Zachować mapę i detale telefonów. W 100-103 sprawdzić punkt styku telefonu i podstawy przy przesunięciu kamery. W 89, 91, 115-116 uchwyt powinien odcinać się również na tle jasnych przedmiotów. |
| 3. Tramwaj oraz cienkie elementy 03-05, 14, 17, 29, 38-39, 47, 113-114 | W 39 x614-616 i y142-145 oraz 114 x46-52 i y197-203 małe ciemne elementy na tle śniegu odsuwa od ramy kilka pikseli. W 17 na cokole jasne punkty przy (247,404), (271,401) i (343,391). W 29 przy x246 y252-262 drobna zielona kreska. W 47 słabo widoczne mocowanie lampy. Możliwa utrata cienkich krawędzi podczas próbkowania. | Powtórzyć w 1920 × 1080 przy ruchu bocznym. Sprawdzić połączenie zawiasu z ramą i przewodu z kloszem. Jeśli drobiny zmieniają pozycję względem powierzchni, zbadać nakładanie się warstw. Zachować detal ekspresu i wejścia. |

## Porównanie po przekazaniu niezależnych ocen

W T użyłem 116 widoków z frames/at, 9 z frames/at-extra oraz po 19 próbek z frames/walk-at, frames/walk-hotel-t i frames/walk-side-t. W każdym odpowiadającym ujęciu zgadzają się rozmiary, pozycje, obroty kamer, kąty widzenia i ustawienia opadu. Na trasach zgodne numery próbek, odległości i stan podparcia. Liczby zmienionych pikseli poniżej dotyczą bezwzględnej różnicy większej niż 12 jednostek przynajmniej jednego kanału RGB.

- **Zakres różnic.** 80 ze 125 statycznych PNG jest identycznych bajtowo, w tym 01, 22, 24-31, 39-44, 46, 65, 87-93, 100-103, 106-110, 113-116 i 124. W 15, 55, 81-82, 94 i 99 wystąpiły różnice poniżej lub równe progowi. Różnice w 03, 19 i 111 dotyczą przede wszystkim schodów banku w tle. Pierwszy plan, w tym liście w 111, pozostał taki sam. Słabsza o punkt nota roślin i architektury to zmienność oceny obserwatora i efekt dodatkowego spojrzenia na naroże, bez dowodu technicznego pogorszenia tych obiektów.
- **Wyraźna poprawa progu i schodów.** W 75 i 120 znikła szczelina pod progiem. W 77, 121 i 122 ubyło czarnej obwódki przy stopniach, a poziome krawędzie kamienia stały się łagodniejsze. W 121, w polu (291,338,620,347), mediana Y′ wzrosła z 32,5 do 100,8, liczba pikseli poniżej 42 spadła z 2041 do 0. W 122, w polu (319,320,430,345), mediana wzrosła z 42,6 do 107,6. Cień przestał sprawiać wrażenie głębokiego otworu pod schodami.
- **Możliwe lokalne pogorszenie w 69.** Z prawej strony schodów znikły poziome podziały okładziny, pozostała prawie jednolita ściana. W (684,98,954,306) mediana Y′ wzrosła z 31,5 do 49,8, odchylenie standardowe zmalało z 5,4 do 1,7. Obejrzeć 69 i 122 pod światło i ustalić ze zdjęcia, czy to rzeczywiście powierzchnia jednego bloku. Nawet przy monolitycznym boku potrzebuje delikatnego urozmaicenia faktury. Nie przywracać czarnej szczeliny.
- **Wyposażenie i odbicia.** W 117-119 zmieniło się odpowiednio 155 438, 184 301 i 154 806 pikseli. Tam, gdzie stały mało zrozumiałe bryły, widać bankomat, klawiaturę, stojak z broszurami, zegar, roletę i szczegóły zamknięcia drzwi. W 117 po prawej (555,155,666,385) odchylenie standardowe Y′ wzrosło z 12,6 do 46,1. W 118 i 119 ramy odpowiednio zasłaniają różne części wyposażenia. W tych dwóch kadrach słabo widać przedmiot nazwany w identyfikatorze, bo środkowy słupek przesłania ulotki w 118 i bankomat w 119. Do ponownego testu ustawić kamery także po przeciwnych stronach.
- **Czytelność tablicy.** W 123 w prostokącie (279,228,671,278) zakres liter jaśniejszych niż Y′ 160 wzrósł z x350-608 do x316-641, czyli z 259 do 326 px. Przy oglądaniu po skosie w 125 łatwiej odczytać nazwę. Sam styk murów w 124 nie uległ zmianie.
- **Ruch.** Wszystkie 19 próbek bocznych są identyczne. Na trasie hotelowej zmiany obejmują schody, wejście, wnętrze oraz inne położenie opadu. W 180 zmieniło się 131 813 pikseli. Na trasie tramwajowej wszystkie 19 próbek różni się, m.in. położeniem płatków. W 130 na fragmencie (96,160,102,173) średnia bezwzględna różnica Y′ między sąsiednimi wierszami wyniosła 3,48 w T i 4,45 w U, w 120 (44,155,52,170) po 1,54. Nie uznaję tego za potwierdzenie regresji krawędzi bez powtórki bez płatków. Nie stwierdziłem zmiany położenia kamer ani drogi wejścia na stopnie.

W T średnia wyniosła 83,53, minimum 76 i podobieństwo 85. W U średnia wzrosła o 0,20 punktu, minimum i podobieństwo pozostały takie same. Najmocniejsze dowody poprawy dotyczą małego odcinka przy dawnym hotelu. Wędrówka wzdłuż restauracji i odniesienie do wariantu 2 w 01 wciąż pokazują te same odstępstwa. Werdykt po zestawieniu pozostaje **FAIL**.
