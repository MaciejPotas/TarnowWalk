# Tarnów Walk WIP64w, niezależna ocena wizualna C

**FAIL. Średnia 84,80/100 (1272/1500), minimum 78/100 za roślinność, podobieństwo 88/100.** Wymagania wynoszą odpowiednio 95, 90 i 95. Dziesięć z piętnastu ocen nie osiąga 90. Najsilniejsze są sylwetka tramwaju, architektura i szczegóły pomieszczeń. W pierwszej kolejności poprawiłbym powierzchnię placu, szkło, cienie i ślady użytkowania przy lokalach.

## Zakres odbioru

Wszystkie 196 rekordów w views.jsonl i trzech motion.jsonl mają wersję **6.5.3-WIP64w-Photo01** i metodę OpenGL Compatibility. Przejrzałem obrazy z gry, porównałem je z wariantem 2 „Blue Hour Café Tram in Tarnów.png” i fotografiami Tarnowa. Oceny i werdykt przekazałem przed otworzeniem serii V do porównania. Nie czytałem kodu, opisu zmian ani komentarzy do implementacji. Każda kategoria ma tę samą wagę. Noty są oceną obserwatora.

- W 139 ujęciach 01-139 faktyczny rozmiar to 960 × 540, pole widzenia 35° do 74°, jakość 2, sterownik opengl3, llvmpipe LLVM 19.1.7. Zimowy zmierzch, czynne wnętrza, wyłączony ruch samochodów i pieszych, aktywny opad wyłącznie w 22. Wyłączone SSAO, SSIL i SSR.
- Trzy spacery mają po 19 obrazów 768 × 432 przy 73° w chwilach od 000 do 180 co dziesięć kroków symulacji. We wszystkich 57 zapisach parametr grounded jest prawdziwy. Ruch oceniłem z kolejności próbek. Nie znam przebiegu między nimi. Nie weryfikowałem poprawności kolizji, płynności gry, wydajności na komputerze docelowym, systemu Windows ani Forward+. Nie sprawdzałem niezależnie pochodzenia pakietu wykonywalnego.

## Ocena W przed porównaniem z V

| Kryterium | Nota | Uzasadnienie na podstawie W |
| --- | ---: | --- |
| Zgodność architektoniczna | 91 | W 27, 83, 104 i 106 widać różne wyniesienie łuków pałacu. Skrajny naczółek kamienicy w 130 trafnie kończy się prostym gzymsem. Połączenie ścian i odwodnienie nie mają pełnego odpowiednika ze zdjęć. |
| Szczegółowość geometrii | 91 | Wieloplanowe spływy na konsolach 107 i 108, uskoki w ościeżach 126 i 127 oraz mocowania poręczy 121 są przekonujące. Miękkie formy sztukaterii pozostają kanciaste. |
| Realizm materiałów | 79 | Dobrze odróżniają się metal, lakier i drewno tramwaju. Z bliska kamień w 126 i 127 jest rozmyty, a kora w 110 i kamień schodów w 137 mają zbyt mało lokalnego zróżnicowania. |
| Realizm oświetlenia | 86 | W 01 i 47 światło żarówek dobrze opisuje przedmioty i ościeża, lecz w 101 oraz 117 boczne ściany są podobnie rozjaśnione na dużej powierzchni. |
| Jakość cieni | 80 | W 121, 122 i 137 schody mają czytelne oparcie. W 120 i pod bocznymi drzwiami restauracji cienie kończą się zbyt równą granicą. |
| Realizm śniegu | 82 | W spacerze płatki mają różną wielkość. W 113 śnieg osiada na kwiatach, w 110 i 128 wygląda jak jednolita gruba pokrywa. W 01 trudno odczytać odciski podeszw. |
| Realizm bruku i nawierzchni | 84 | W 08 i 09 zróżnicowane złote refleksy rozcinają fugi. W 56 i 57 pas wilgoci przy ławce jest zbyt jednolity, w 01 fuga za słabo oddziela mokre płyty. |
| Realizm szyb i odbić | 81 | Odbicie w 135 i 136 nakłada się na żaluzje i lampy, a w tramwaju zmienia się z podejściem. Szkło restauracji i salonu telefonów 101 niemal znika wprost, uchwyty wyglądają na zawieszone w powietrzu. |
| Jakość wnętrz | 90 | Ekspres, zastawa i wieloplanowa sala 47, biuro 97, telefony 100 i przedsionek 117 sugerują różne funkcje. Zdradzają model powtarzane mapy, grafiki opakowań i prostokątne broszury. |
| Jakość tramwaju | 92 | W 03, 05 i 14 czytelne są numer, herb, wyposażenie, obrzeża i konstrukcja wsporcza. Z bliska linie ozdobne schodkują, dach i stopnie są zbyt regularnie wykończone. |
| Jakość roślinności | 78 | W 110 do 114 rozmaite wysokości krzewów i ułożenie płatków budują sylwetkę. Nasady liści wyrastają z podobnych stożków, powtarza się zarys rozety. |
| Atmosfera sceny | 90 | Zimny plac z ciepłymi wnętrzami szczególnie dobrze wypada w pierwszej części spaceru. W 132 do 134 miejscami zbyt intensywny błękit i krótki pas zachodu. |
| Naturalność otoczenia | 81 | Z daleka czytelne kierunki ulic i odstępy między obiektami. Po odejściu od tramwaju uwagę przyciągają puste ściany, niezróżnicowane wydeptanie i mechaniczny rytm małej architektury. |
| Eliminacja proceduralnego wyglądu | 79 | Przy stolikach zmieniają się kolory, naczynia i oprawy. Widać jednak serie niemal takich samych witryn, mebli, łuków i dekoracji roślinnych. |
| Ogólne podobieństwo wizualne do wzorca | 88 | Bardzo bliski układ tramwaju, okien i perspektywy w 01. Od wzorca oddalają go intensywność chmur, ciemniejsza mokra nawierzchnia, śnieg i ostre graficzne krawędzie na parterze. |

## Geometria 01 wobec wariantu 2

Odczyt orientacyjny po przeliczeniu współrzędnych obrazu 1672 × 941 na 960 × 540. Błąd wskazania wynosi kilka pikseli, szczególnie przy śniegu i świetle.

| Punkt orientacyjny | Wariant 2 (x, y) | W (x, y) |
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

| Wycinek | Wzorzec 1672 × 941 | W 960 × 540 | Wzorzec 5 / 50 / 95 | W 5 / 50 / 95 |
|---|---|---|---|---|
| Lewe okno tramwaju | 214,550,316,611 | 131,312,177,351 | 35 / 56 / 99 | 31 / 52 / 103 |
| Środkowe okno | 339,550,445,614 | 187,315,226,349 | 39 / 60 / 116 | 34 / 60 / 128 |
| Prawe okno | 477,553,574,611 | 250,314,294,349 | 39 / 64 / 114 | 39 / 60 / 116 |
| Bruk w świetle latarni | 863,750,1291,770 | 493,450,746,460 | 55 / 85 / 156 | 47 / 72 / 153 |
| Fasada za wagonem, górny rząd | 280,274,660,390 | 161,157,378,224 | 56 / 82 / 128 | 44 / 79 / 120 |
| Fasada za wagonem, dolny rząd piętra | 266,395,659,477 | 153,227,378,274 | 45 / 84 / 120 | 43 / 77 / 122 |
| Pałac, między zwieńczeniami | 788,326,1056,543 | 452,187,606,312 | 27 / 66 / 119 | 37 / 70 / 140 |
| Pierwsza witryna na prawo od wagonu | 859,604,911,680 | 494,351,521,387 | 32 / 105 / 170 | 40 / 104 / 174 |

Mediany RGB lakieru na polu (122,365,180,382) w W wynoszą (90,14,22), przy (93,18,24) na (223,642,315,678) we wzorcu. Na śniegu w W w obszarze (284,484,805,537) wynoszą (110,130,166) wobec (111,130,165) na (494,839,1400,936). Na lewym niebie (15,116,137,181) jest to (103,117,150) wobec (115,128,161) na (27,202,229,324). U góry nieba (114,9,518,110) mediana RGB wynosi (74,114,164), wobec (84,115,158) na (198,15,920,206) we wzorcu. Odchylenie standardowe składowej czerwonej wynosi 6,07 wobec 15,28. Warto utrzymać kolor śniegu i jasność okien. Do sprawdzenia pozostają ciemniejszy horyzont i zbyt niebieska góra nieba. Na bruku mediana jest niższa od wzorca o około 14 poziomów, przy zbliżonych wysokich światłach.

W 21 tuż pod stopą latarni (649,395,666,399) mediana Y′ wynosi 200. Po bokach (612,395,629,399) i (686,395,703,399) wynosi 219 i 222. W 29 pod nogami krzesła (320,516,327,519) oraz (358,517,365,520) wynosi 72 i 67 wobec 87 na sąsiedniej posadzce (337,507,343,514). W obu miejscach widać przyciemnienie przy styku.

## Odniesienie do rzeczywistego miasta

* [Hotel Gal, widok od strony schodków](https://www.hotelgaltarnow.pl/images/cafe-tramwaj.jpg) i [druga strona wagonu](https://www.trasadlabobasa.pl/image/10525.jpg) potwierdzają herb, siódemkę, schodki i tablicę. Różne dekoracje czoła zależą od fotografii. Nie wymagam konkretnego malowidła ani zastąpienia herbu napisem z wizji artystycznej. Zdjęcie Hotelu Gal potwierdza również układ krótkich okien po stronie placu przy Katedralnej. [Galeria Efes](https://efestarnow.pl/?strona=galeria) pokazuje stoły, rolety i fragmenty cegły w lokalu.
* [Wnętrze kawiarni w wagonie](https://www.busemprzezswiat.pl/wp-content/uploads/2017/12/tramwaj-cafe.jpg) służy do oceny przekroju przestrzeni, boksów i listew pod sufitem. Wzorzec rozstrzyga o zimowej palecie i nastroju.
* [Pałac Sanguszków](https://upload.wikimedia.org/wikipedia/commons/0/0e/Pa%C5%82ac_Sanguszk%C3%B3w_w_Tarnowie_-_1.jpg) wyjaśnia okno pod balkonem i bankomat. [Fotografia dawnego Hotelu Krakowskiego](https://tarnow.ikc.pl/wp-content/uploads/2024/07/Monika-Batko-Hotel-Krakowski_w-1024x683.jpg), [starsza fotografia](https://tarnow-miasto.prv.pl/mwjpg.jpg) oraz [ujęcie schodków i cokołu](https://www.mojamalopolska.pl/wp-content/uploads/2014/08/cafe-tramwaj-tarnow-2.jpg) ilustrują podziały elewacji i różne daty ekspozycji szyldów. Bez ustalenia roku rekonstrukcji nie traktuję zmiany najemcy jako błędu bryły. Na zdjęciu z przeciwnej strony tramwaju widać również zadaszenie i jasne podziały werandy.
* [Panorama placu](https://mir-s3-cdn-cf.behance.net/project_modules/max_1200/198caf27742283.5636a015e23f6.png) oraz [zdjęcie In Your Pocket](https://s.inyourpocket.com/img/background/5650-800x1024.jpg) pozwalają rozróżnić poziomy gzyms po lewej od dwóch rur i bogatszy rozcięty naczółek z medalionem po ich prawej stronie. Ten drugi należy do pałacu. Na białej elewacji sześć osi ma kolejno trójkąt, łuk, trójkąt, łuk, trójkąt i prosty gzyms. Zachować tę kolejność z 44, pomimo różnic względem koncepcji artystycznej.

## Wiarygodność ruchu

- **Tramwaj, 7,13 m z opadem.** W 000-070 naturalna zmiana przesłaniania okien kamienicy i złotych refleksów na bruku. Między 070 i 080 widoczna duża zmiana kierunku kamery. W 110 pieszy przy prawej krawędzi nisko ugina nogi. W 120-140 śnieg na załamaniu dachu ma kanciasty kontur. W 140-180 eksponaty, ekspres, wieszana półka i oprawy za szkłem dobrze zmieniają położenie względem ram. Interfejs zasłania znaczną część tablicy kawiarni.
- **Hotel, 6,73 m z opadem.** Szyld i klatka wejściowa pozostają na osi. Od 060 do 120 kolejne stopnice znikają pod kamerą, poręcze dobrze prowadzą wzrok. W 090 poniżej kamienia przy (560,277) są niewielkie wycięcia, w 140 pod drzwiami przy y340 niebieski pas. W 150-180 odrębne warstwy odbicia i żaluzji ujawniają głębię. Plakaty i bankomat z odległości kroku są wyraźnie uproszczone.
- **Krakowska przy Tatrzańskiej, 7,54 m bez opadu.** W 000-050 zmiana kąta wokół wnęki po lewej i rozłożenie stolików są wiarygodne. W 070-110 widać prostokąt cienia progu i pozornie unoszący się uchwyt, w 100 około (430,166). W 130-180 zza kolejnych podziałów odsłaniają się abażury, krzesła i zróżnicowana zastawa. W głębi po prawej pozostaje rytm bardzo podobnych wnęk.

Nie widzę skoku obiektu niezależnego od kamery. Dla kontroli subtelnego migotania, kroku pieszego, skrętu przy tramwaju, wejścia po schodach oraz mijania przeszkleń potrzebny jest ciągły zapis 1920 × 1080 z tym samym przebiegiem, również bez interfejsu i bez opadu.

## Co poprawić i jak to zweryfikować

Źródła problemów podaję jako hipotezy do sprawdzenia. Priorytet 1 dotyczy głównego widoku lub spacerów, 2 miejscowych rozbieżności, 3 drobnych detali.

| Priorytet i miejsce | Obserwacja oraz prawdopodobna przyczyna | Cel i ponowny test |
| --- | --- | --- |
| 1. Plac 01-02, 05, 08-09, 11-12, 15-17, 37, 56-58, 70, 78-79 | Mokry pas ciemniejszy od wzorca, miejscami odcięty przy ławce. Ślady opon w 15 podobnie szerokie. Rozkład wilgoci za mało zależy od położenia płyt. | W 01 sprawdzić półtony pod latarnią z zachowaniem refleksów w 08 i 09. Obejrzeć w 56-58 i 78-79 z dwóch stron, czy brzeg podąża za spoinami i przechodzi w zróżnicowane ślady obuwia. |
| 1. Niebo i dalszy plan 01, 11-13, 17, 22-23, 45, 132-134 | Turkusowy środek kontrastuje z ciemniejszym od odniesienia horyzontem po lewej. Odległe bryły stają się płaskie, szczególnie ich jasne boki i dachy. | Ponowić pomiar koloru obu obszarów nieba w 01. Obserwować zachowanie różowych prześwitów od 132 do 134. Sprawdzić sylwety kominów przy obrocie. |
| 1. Restauracja 24, 28-29, 40-43, 46-48, 52-53, boczny spacer 070-180 | Prostokąt cienia w 080 od (384,255) do (524,251), niewielka zmienność natężenia odbicia otoczenia na drzwiach. W 42-43 przy rurze uskok gzymsu, w 53 pusta ściana. | Oczekuję rozproszonej krawędzi cienia, przesuwającego się refleksu za uchwytem i wyjaśnienia różnicy wysokości gzymsów na podstawie zdjęcia na wprost. Powtórzyć mijanie w obie strony. Zachować czytelne menu 52. |
| 1. Hotel i bank 21, 26, 31-34, 45, 68-69, 74-77, 117-122, 135-139 | W 74 przy (155,271) i w 120 przy (100,303) cienka zielonkawa linia. W 76 przy x615 wystaje błękitna płaszczyzna. Ściany schodów mają jednolicie ciemne spoiny, pod płytami cokołu są drobne wycięcia. W 117-119 wyświetlacz i druki wyglądają schematycznie. | Obejrzeć profil listew z wysokości kolan w 69, 74, 76 i 137-139, zbadać styk płyt na trasie 090-140. Zachować ciągłość stopnic w 121. W 135-136 oraz na końcu trasy ocenić grafikę nadruków i wskazania zegara około 10.05 wobec zmierzchu. |
| 2. Zieleń 18-20, 23, 25, 30, 38-39, 92-93, 110-114 | W 19 obrzeże ma szeroki cień, w 30 śnieg zasłania całe boki. Podobny układ nasad liści, kanciaste krawędzie, słabo zróżnicowana kora. | Okrążyć drzewo, sprawdzić osadzenie krzewów i fragmenty widocznej krawędzi rabaty z dwóch wysokości. Ocenić nieregularność rozstawu i zgięcia liści pod obciążeniem śniegiem w 113-114. |
| 2. Pałac 06-07, 10, 15, 27, 61-67, 83-87, 94-96, 106-109, 126-128 | W 87 przy sąsiednich oknach i w 127 przy x120-173 widoczny wtórny obrys, prawdopodobnie z materiału ściany. Na dachu w 128 zbyt regularne fale i ciemny pasek pod kominem koło (780,28). | Zestawić 87 i 126-127 przy świetle skośnym. Oczekuję zgodności krawędzi ze sztukaterią. Obejrzeć styk komina z dachem na wysokości połaci. Zachować różne proporcje łuków. Po przeliczeniu fotografii pałacu na szerokość 768 px wznios względem rozpiętości to około 13/50 w środku i 6/50 z boku. W W odpowiednio 61/240 w 27 i 37/315 w 83 oraz 32/255 w 104. |
| 2. Kamienica za tramwajem 13, 44, 49-51, 54-55, 129-131 | Przy styku z pałacem brakuje wyraźnej pary pionów odwodnienia. W 131 lewy bok wygląda jak gładka jasna płaszczyzna. | Obejrzeć wzdłuż styku i prostopadle do niego. Sprawdzić rury oraz cieniowanie bocznego tynku. Zachować kolejność nadokienników w 44 i oświetlenie końcowych osi w 130. |
| 2. Witryny 35-36, 59-60, 71-73, 80-82, 88-91, 97-103, 115-116 | W 100 telefon koło (523,281) wygląda na odsunięty od podstawki. W 101 uchwyt niemal bez widocznego szkła, w 115 za mało kontrastuje z ciemnym tłem. | Wykonać łuk naprzeciw obu drzwi i stolika. Sprawdzić czytelność odbić i styku telefonu w 100-103, a uchwytu na jasnym i ciemnym tle w 89-91 i 115-116. |
| 3. Tramwaj i drobne detale 03-05, 14, 17, 39, 47, 114 | Linie ozdobne schodkują. Na cokole w 17 jasne punkty przy (247,404), (271,401) i (343,391). W 47 drobne plamki koło (116,60) i (167,52) na zadaszeniu. Możliwa utrata cienkich krawędzi. | Powtórzyć w 1920 × 1080 bez opadu. Obserwować mocowania i załamanie dachu w obu kierunkach, ustalić czy jasne punkty poruszają się względem powierzchni. |

## Porównanie z V po niezależnej ocenie

W 134 podstawowych i pięciu dodatkowych parach ujęć statycznych zgodne są identyfikatory, położenie, orientacja, pole widzenia, rozmiar i ustawienia sceny. Dla każdej z 57 par spacerowych zgadzają się również krok symulacji, odległość, opad i parametr grounded. Za różnicę wartą obejrzenia przyjąłem zmianę większą od 12 poziomów w co najmniej jednym kanale RGB. To wskaźnik miejsca zmiany, nie jej jakości.

| Seria | Pary powyżej progu | Suma zmienionych pikseli powyżej progu | Pliki identyczne bajtowo |
| --- | ---: | ---: | ---: |
| 01-134 | 74/134 | 336 194 | 56 |
| 135-139 | 3/5 | 28 742 | 2 |
| Tramwaj | 19/19 | 85 555 | 0 |
| Hotel | 15/19 | 25 020 | 3 |
| Krakowska | 19/19 | 280 548 | 0 |

- **Usunięta przerwa listwy w 105 i 125.** W 125 w polu (532,128,592,155) liczba pikseli o Y′ powyżej 201 spadła z 388 do 0. Zniknęły dwa jasne prostokąty. W miejscu poprzedniej przerwy (558,138,579,143) mediana wzrosła z 94 do 120. Widoczny jest ciągły profil zakręcający przy rurze. W 105 potwierdza to drugi kąt. Tablica 123 i zamknięty cokół 124 pozostały identyczne. Powtórzyć po każdej zmianie naroża z przesunięciem o pół metra w obie strony i z zadartą kamerą.
- **Śnieg i drobne elementy.** W 65 na obszarze od (140,11) do (845,46) ponad próg zmieniło się 6527 pikseli. Widać kontakt śniegu z parapetami po obu stronach. W 128 zmiana powyżej progu ograniczona do y395-426, pasy na połaci pozostały. W 39 i 114 zniknęły odseparowane punkty przy obrysie wagonu, odpowiednio 14 i 187 pikseli powyżej progu. W 17 brak zmian.
- **Restauracja.** Najsilniejsza poprawa podczas spaceru. W 29 rozstawiono krzesła inaczej, ułożenie listków jest spójniejsze, nad łodygą nie widzę już odrębnej kreski przy (246,259). W 47 zmiana 54 053 pikseli. Widać mocowanie przewodu i klosz z fałdami, czajniczek i pieczywo zamiast kolejnej kopii nakrycia. W 52 zmiana 39 689 pikseli, widać inne ustawienie krzeseł po prawej, menu nadal wyraźne. W bocznym 080 zmiany powyżej progu kończą się na y199. Prostokątny cień progu nadal widać przy y255.
- **Schody.** W 69, 77, 122 i 137-139 nowe poziome podziały porządkują boczną ścianę. W 137, 138 i 139 zmieniło się odpowiednio 13 627, 9336 i 5779 pikseli. Nie stwierdzam prześwitu pod schodami. Sam cokół przy ścianie w 69 i próg w 120 nadal mają te same niedoskonałości. W 117-119, 135-136 oraz ostatnich trzech klatkach trasy hotelowej obrazy są identyczne. Przedsionek zachował dotychczasowe zalety i uproszczenia.
- **Plac.** W 01 i 22 maszyna wykrywa tylko 1850 i 1849 pikseli powyżej progu. W 01 po zmianie śniegu na parapetach 95. percentyl jasności pola pałacu wzrósł ze 138 do 140 przy 119 w obrazie odniesienia. To niewielkie oddalenie w jednym pomiarze, bez wyraźnej utraty jakości całości. W 120 na trasie tramwajowej średnia różnica bezwzględna Y′ sąsiednich wierszy w (44,155,52,170) spadła z 3,15 do 1,57. W 130 na (96,160,102,173) utrzymała się na 3,53, a w 140 na (140,164,146,177) na 3,54. Płatki mogą wpływać na wynik. Powtórzyć w tych samych kadrach bez opadu.

Nie znalazłem nowej istotnej regresji w udostępnionych obrazach. Od V średnia wzrosła z 84,33 do 84,80. Zmiany ocen dotyczą eliminacji proceduralnego wyglądu (+3), wnętrz (+2), śniegu (+1) i naturalności (+1). Minimum wzrosło z 76 do 78. Podobieństwo pozostaje na 88, gdyż główne zmiany w restauracji i na schodach niemal nie wpływają na widok 01. **Końcowy werdykt pozostaje FAIL.**
