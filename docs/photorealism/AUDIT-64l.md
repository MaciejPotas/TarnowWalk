# Tarnów Walk 6.5.3 WIP64l Photo01, niezależna ocena wizualna C

**FAIL. Średnia 77,60/100, minimum 69/100, podobieństwo do wariantu 2 wynosi 81/100.** Wymagania to odpowiednio 95, 90 i 95. Najpilniejszą widoczną usterką są kliny płytek chodnikowych pod witrynami za wagonem. W skali całej sceny najwięcej brakuje do wiarygodnego oddania indywidualnych wnętrz, reliefów i światła odbitego od szyb.

Obejrzałem 53 statyczne obrazy z gry 960 × 540 oraz trzy trasy po 19 próbek 768 × 432. Pole widzenia 73°, Godot OpenGL Compatibility, llvmpipe. Profil wysoki dla widoków statycznych, zimowy zmierzch, opad w 22 i na dwóch trasach. Nastrój, oświetlenie i kompozycję oceniłem na podstawie wariantu 2 „Blue Hour Café Tram in Tarnów”, zaś bryłę i układ na podstawie zdjęć Tarnowa. Oceny i werdykt zostały przekazane przed porównaniem ze starszymi obrazami. Nie analizowałem kodu ani wykazu zmian.

## Piętnaście ocen

| Kategoria | Punkty | Uzasadnienie |
|---|---|---|
| Zgodność architektoniczna | 85 | Pałac w 06 i 27 ma charakterystyczne łuki, okno pod balkonem i bankomat. 24 i 40 oddają zadaszenie i jasne podziały werandy. W 31-34 czytelny rytm siedmiu osi hotelu z wejściem pod balkonem. W 36 mało stolarki i okuć, w 44 uproszczone nadokienniki. |
| Szczegółowość geometrii | 81 | Stopnice i mocowania w 38, wykończenie progu w 46, cokół i wnęka w 53 są czytelne. W 26-27 i 31 brakuje głębokiego reliefu. W 50-51 płytki przebijają powierzchnię śniegu. |
| Realizm materiałów | 74 | Lakier w 01 i drewno skrzynek w 25 mają trafione barwy. Tynk w 13 i 44 ma zbyt jednostajną fakturę. W 27 gładkie ostre obramienia sąsiadują z rozmytym ornamentem. Szafki w 49-51 wyglądają jak jednolicie pomalowane bryły. |
| Realizm oświetlenia | 81 | W 01 i 22 światła budynków kontrastują z ulicą, w 10 rozjaśniają tynk. W 24, 31 i 33 powtarzają się kuliste klosze. W 49 wyposażenie ma słaby światłocień. |
| Jakość cieni | 71 | Pod latarnią w 21, drzewem w 19, krzesłami w 29 i na styku muru ze śniegiem w 53 widać przyciemnienie. Słabo zaznaczony cień pod słupkami poręczy w 32 i dekoracjami w 27. |
| Realizm śniegu | 74 | W 08-09 odciski i postrzępiona krawędź przy błocie. W 43, 46, 53 warstwa styka się z murem. W 50-51 zamiast stopniowego prześwitu materiału wystają wielokąty. W 24 dach werandy niemal czysty. |
| Realizm bruku i nawierzchni | 80 | W 08 i 16 złote refleksy rozdzielone na fugach, w 09 wytarty dostęp do schodków. W 05, 11 i 12 pas przy ławkach nagle się urywa. W 15 ślady kół mają zbyt równą szerokość. |
| Realizm szyb i odbić | 72 | 04, 05 i 14 pokazują przestrzeń i częściowe odbicia w wagonie. Pod kątem w 28, 35, 43 i 50 jest zbyt mało śladów przeciwległej ulicy, tafle niemal znikają. |
| Jakość wnętrz | 78 | W 29 i 47 wiarygodne nakrycia, tapicerka i rośliny. W 49-51 można rozpoznać sklep z urządzeniami. Zbliżenia 32, 35, 51 i lewego okna w 53 pokazują niedopracowane przedmioty. |
| Jakość tramwaju | 87 | W 01, 03-05, 14 i 38-39 dobra sylwetka, herb, siódemka, schody, świetlik i lampy. Wsporniki odcinają się od podwozia. Przy końcach wagonu znikają refleksy na drobnych sprzętach i listwach. |
| Jakość roślinności | 72 | W 18 i 23 rozgałęzienia o różnej grubości. W 20, 25 i 39 kwiaty ustawione w równych szeregach, kanciaste listki. W 29 nad rośliną widać odłączoną pionową kreskę. |
| Atmosfera sceny | 85 | 01 i 22 dobrze oddają zestawienie czerwieni, niebieskiej godziny i ciepłych świateł. Słabszy róż przy horyzoncie i mniej czytelnych planów w 11, 12 i 17. |
| Naturalność otoczenia | 74 | 29 i 52 pozwalają przeczytać menu i rozpoznać lokal, w 38 widać ofertę przy wagonie. W 41 rozmyty znak wygląda jak element ściany, pieszy przy pałacu ma sztywną sylwetkę. |
| Eliminacja proceduralnego wyglądu | 69 | Zróżnicowanie lokali w 33, 35 i 49 oraz zapalonych okien w 01 pomaga. W 24 i 28 powtarza się rytm stolików, lamp i roślin. Na półkach 07, 33 i 51 dominują równe szeregi prostych brył. |
| Ogólne podobieństwo wizualne do wzorca | 81 | W 01 i 22 trafiają układ, odcień wagonu i odbicia na mokrej drodze. 05, 13 i 14 ujawniają ciemne końce kabiny, brak szczegółów na parapetach i bardzo wyraźne kontrasty na fasadzie nad tramwajem. Poza osią 01 jakość przestrzenna witryn i detali spada. |

## Jasność na wycinkach wzorca i ujęcia 01

Obliczyłem bez rozciągania obrazów 5., 50. oraz 95. percentyl Y′ w skali 0-255. Y′ to suma ważona R, G i B z wagami 0,2126, 0,7152 i 0,0722 na ośmiobitowych kanałach obrazu. Każdy prostokąt opisują kolejno jego lewa, górna, prawa i dolna krawędź w pikselach od lewego górnego rogu, dwa ostatnie końce wyłączone. Ze względu na inny rytm otworów i różnice kierunku światła jest to pomoc w lokalizacji rozbieżności, bez oceny na podstawie zgodności pikseli.

| Wycinek | Wzorzec 1672 × 941 | L 960 × 540 | Wzorzec 5 / 50 / 95 | L 5 / 50 / 95 |
|---|---|---|---|---|
| Lewe okno tramwaju | 214,550,316,611 | 131,312,177,351 | 35 / 56 / 99 | 30 / 44 / 104 |
| Środkowe okno | 339,550,445,614 | 187,315,226,349 | 39 / 60 / 116 | 40 / 65 / 159 |
| Prawe okno | 477,553,574,611 | 250,314,294,349 | 39 / 64 / 114 | 37 / 55 / 111 |
| Bruk w świetle latarni | 863,750,1291,770 | 493,450,746,460 | 55 / 85 / 156 | 50 / 74 / 155 |
| Fasada za wagonem, górny rząd | 280,274,660,390 | 161,157,378,224 | 56 / 82 / 128 | 52 / 87 / 136 |
| Fasada za wagonem, dolny rząd piętra | 266,395,659,477 | 153,227,378,274 | 45 / 84 / 120 | 52 / 78 / 171 |
| Pałac, między zwieńczeniami | 788,326,1056,543 | 452,187,606,312 | 27 / 66 / 119 | 40 / 72 / 140 |
| Pierwsza witryna na prawo od wagonu | 859,604,911,680 | 494,351,521,387 | 32 / 105 / 170 | 54 / 91 / 142 |

Mediany RGB lakieru na polu (122,365,180,382) w L wynoszą (92,18,26), przy (93,18,24) na (223,642,315,678) we wzorcu. Na śniegu w L w obszarze (284,484,805,537) wynoszą (118,135,173) wobec (111,130,165) na (494,839,1400,936). Na lewym niebie (15,116,137,181) jest to (107,124,163) wobec (115,128,161) na (27,202,229,324). Zachowałbym lakier, wzmocnił miejscowy róż przy horyzoncie i drobne refleksy na blacie zamiast zmiany ekspozycji całego wagonu.

W 21 tuż pod stopą latarni (649,395,666,399) mediana Y′ wynosi 197. Po bokach (612,395,629,399) i (686,395,703,399) wynosi 227 i 225. W 29 pod nogami krzesła (312,520,319,523) oraz (349,524,356,527) wynosi 77 i 79 wobec 91 na sąsiedniej posadzce (337,507,343,514). W obu miejscach widać przyciemnienie przy styku.

## Odniesienie do rzeczywistego miasta

* [Hotel Gal, widok od strony schodków](https://www.hotelgaltarnow.pl/images/cafe-tramwaj.jpg) i [druga strona wagonu](https://www.trasadlabobasa.pl/image/10525.jpg) potwierdzają herb, siódemkę, schodki i tablicę. Różne dekoracje czoła zależą od fotografii. Nie wymagam konkretnego malowidła ani zastąpienia herbu napisem z wizji artystycznej. Zdjęcie Hotelu Gal potwierdza również układ krótkich okien po stronie placu przy Katedralnej. [Galeria Efes](https://efestarnow.pl/?strona=galeria) pokazuje stoły, rolety i fragmenty cegły w lokalu.
* [Wnętrze kawiarni w wagonie](https://www.busemprzezswiat.pl/wp-content/uploads/2017/12/tramwaj-cafe.jpg) służy do oceny przekroju przestrzeni, boksów i listew pod sufitem. Wzorzec rozstrzyga o zimowej palecie i nastroju.
* [Pałac Sanguszków](https://upload.wikimedia.org/wikipedia/commons/0/0e/Pa%C5%82ac_Sanguszk%C3%B3w_w_Tarnowie_-_1.jpg) wyjaśnia okno pod balkonem i bankomat. [Fotografia dawnego Hotelu Krakowskiego](https://tarnow.ikc.pl/wp-content/uploads/2024/07/Monika-Batko-Hotel-Krakowski_w-1024x683.jpg), [starsza fotografia](https://tarnow-miasto.prv.pl/mwjpg.jpg) oraz [ujęcie schodków i cokołu](https://www.mojamalopolska.pl/wp-content/uploads/2014/08/cafe-tramwaj-tarnow-2.jpg) ilustrują podziały elewacji i różne daty ekspozycji szyldów. Bez ustalenia roku rekonstrukcji nie traktuję zmiany najemcy jako błędu bryły. Na zdjęciu z przeciwnej strony tramwaju widać również zadaszenie i jasne podziały werandy.
* [Zbliżenie tramwaju i dwóch okien za nim](https://s.inyourpocket.com/img/background/5650-800x1024.jpg) pokazuje łuk nad skrajnym prawym oknem przy sąsiednim trójkątnym nadokienniku. W 44 skrajny nadokiennik jest prosty. [Restauracja i cukiernia](https://kudelski.pl/kontakt/) mają lokal przy Krakowskiej 1. Treść kartek w 52 oceniam pod względem czytelności i charakteru miejsca, bez potwierdzania aktualnego asortymentu.

## Spacery

* **Tramwaj, 7,13 m z opadem.** W 000-070 ruch przy skraju kadru i stopniowe odsłanianie bocznych powierzchni. 080-110 pokazuje zmianę złotego odbicia na mokrych płytach i kanciastą sylwetkę pieszego. W 120-140 w tle widać schodkowanie naroża przy Katedralnej. W 150-180 lampy i sprzęt przesuwają się względem ram, panel interfejsu zasłania dół tablicy i schodów.
* **Hotel, 6,73 m z opadem.** W 000-060 zachowana oś wejścia. 070-130 słabe cienie przy poręczy i drobne ciemne ząbki pod lewym cokołem. W 140-180 za drzwiami brakuje faktury wyposażenia, słupek dzielący szybę zasłania środek wnętrza. Po lewej nie da się dokładnie rozpoznać przeznaczenia wysokiej szafki, po prawej wisi szary prostokąt.
* **Boczne wejście, 7,54 m bez opadu.** 000-060 śnieg gładko dochodzi do obu kamienic i do wnęki. W 070-120 pod progiem widoczne delikatne fugi. Przy zbliżeniu górnej krawędzi drzwi w 130-180 widać dwie karty w ramce i ciągły sufit z listwami. Interfejs częściowo zasłania próg. Sama treść obu kart najczytelniejsza w 29 i 52.
* W każdej z 57 próbek od 0 do 180 co dziesięć kroków symulacji zapisano kontakt z podłożem. Nie wynika z tego ciągła płynność, brak migotania między próbkami, wydajność na komputerze użytkownika ani stan Windows i Forward+.

## Problemy i sposób ponownego badania

P1 to problem istotny dla wizualnego odbioru, P2 to miejscowa wada lub kwestia wymagająca potwierdzenia. Przyczyny są hipotezami opartymi na obrazie.

| Priorytet, miejsce | Problem względem odniesienia | Hipoteza | Oczekiwany obraz i retest |
|---|---|---|---|
| P1, 49-51, witryny za tramwajem | Pod dwoma oknami i przy drzwiach ze śniegu wystają całe narożniki płytek. W 50 widać uskoki przy x = 350-375, 489 i 590. W 51 przy lewym skraju x = 0-317. | Chodnik i śnieg mają inny spadek lub poziom. | Wyznaczyć obie powierzchnie względem wspólnego profilu gruntu wzdłuż całej pierzei. Powtórzyć przekroje poniżej i przejść po obu stronach drzwi przy ziemi, także bez opadu. Wymagam ciągłej warstwy z miękkimi prześwitami zamiast ostrych klinów. |
| P1, 13, 49-51 i 53 | W centralnym wejściu sklepu trudno dostrzec uchwyt, za szkłem dominuje zielona płaszczyzna. Półki mają równe pola, ekran z samą smugą. W 53 z lewej beżowe owale i pudła. | Zbyt uproszczona grafika ekranów, niewielka głębia wyposażenia i brak precyzyjnej stolarki wejścia. | Dodać rozpoznawalne kontury urządzeń, okucia, czytelne oznaczenie miejsca i ekspozycję w głębi. W 50-51 sprawdzić, czy z obu stron można wskazać drzwi i rodzaj sklepu. W 53 odróżnić wyposażenie od zasłony. |
| P1, 40-41, 48 | Znak drogowy ma wygląd rozmytego nadruku w bramie. Brak planów na dalszej elewacji. | Płaskie odwzorowanie tła i otworów. | Porównać 41 z pozycją przesuniętą o metr i z podejściem do bramy. Znak powinien mieć podporę i przesuwać się na tle oddzielnego przejazdu. |
| P1, 07, 10, 27, 31, 44-45 | Ostra stolarka przy jednolitym szumie tynku i miękkich ornamentach. Uproszczone zwieńczenie prawego okna w 44, powtarzalne ściany w 45. | Brak odrębnych profili i cienia w skali pojedynczego ornamentu. | Wykonać jedno kompletne przęsło według zdjęcia i sprawdzić frontalnie oraz z dwóch skosów. Zachować jasny tynk. Sprawdzić podstawę iglicy widocznej w 34 i 45 w osi ulicy. |
| P1, 17, 24, 28, 33, 36, 43 | W lokalach powtarzają się identyczne układy i oprawy. Wiele szyb praktycznie niewidocznych ze skosu. | Powielane zestawy dekoracji oraz dominacja światła wypełniającego. | Zróżnicować sposób oświetlenia zależnie od funkcji lokali i dodać osłonięte strefy w głębi. W 28, 35, 43 i 50 przy obrocie kamery sprawdzić widoczność wnętrza i wzrost odbicia ulicy. |
| P1, 05, 11-12, 15-16 | Odgarnięty bruk nagle się kończy, ślady opon przebiegają zbyt regularnie. | Osobne maski na kolejnych odcinkach. | Związać odsłonięcia z ruchem pieszych i kół. Przejść przy ławkach z obu stron także z niską kamerą, zachować blask 08-09. |
| P2, 04-05, 13-14 | Ciemne końce kabiny, mało szczegółów drewna i sprzętu. | Zbyt jednolity połysk i miejscowe przygaszenie. | Odtworzyć drobne refleksy na bokach kabiny. Powtórzyć 05 i 14, koniec trasy przy wagonie i pomiar okien 01. Nie zwiększać blasku środkowej lampy. |
| P2, 29-30, 47 | W 29 x = 246, y = 252-262 pozornie oderwany zielony odcinek. W 30 cienkie poziome płatki bez widocznego oparcia. W 47 przewód lampy zaczyna się na gładkim suficie bez rozetki. | Zanik detali przy próbkowaniu i zbyt delikatne połączenia. | Porównać 540p i 1080p przy niewielkim obrocie. Sprawdzić połączenie liścia z łodygą i punkt kotwienia przewodu, odróżnić zanik od faktycznej szczeliny. |
| P2, 32, 35, 36 i koniec trasy hotelowej | Pudełkowate wyposażenie, słabe podparcie optyczne poręczy. Możliwe kolejne drobne kliny w lewym dolnym rogu 36 i pod lewym cokołem hotelu w 090-110. | Brak detali urządzeń i cienia przy styku. Lokalne nierówności śniegu. | Sprawdzić blisko z obu stron, przy niskiej kamerze i bez opadu. Zweryfikować 36 przy x = 52, y = 529 oraz hotel 100 przy x = 86, y = 289. |

## Różnice względem K po niezależnej ocenie

W 48 podstawowych i 5 dodatkowych parach statycznych zgadzały się pozycje, orientacje, rozmiary, pole widzenia, pogoda i ustawienia. W każdej z trzech tras po 19 zgodnych pozycji i orientacji, te same odległości i kroki symulacji. Obrazy 07, 17, 19-21, 25, 27, 30-35, 37-39, 45 oraz hotel 160-180 są identyczne bajtowo. Rozkład płatków w dwóch spacerach zmienia się między wersjami, stąd nie przypisuję drobnych różnic w nich wyłącznie geometrii.

1. **Śnieg przy Tatrzańskiej.** Pierwszy piksel o B > 117 i B − R > 24 w pionach x = 24, 59, 101, 119, 160, 197 w bocznym spacerze 000, od y = 277 do 349. W K y = 318, 336, 321, 315, 335, 319, w L y = 321, 320, 319, 318, 317, 316. W 53 od y = 316 do 419 dla x = 82, 210, 343, 489 wyniki K to 378, 382, 388, 376, w L 360, 363, 364, 367. W obu ujęciach potwierdzam usunięcie ostrych klinów. W 43 na x = 25, 90, 160, 201, 721, 742 od y = 436 do 495 zachowano dobre wartości 455, 456, 457, 457, 464, 464.
2. **Targowa.** Kliny w 50-51 występowały już w K. W 50 w prostokącie (475,419,505,426) i 51 w polu (0,431,312,449) brak jakiejkolwiek różnicy RGB pomiędzy wersjami. Z uwagi na inne oświetlenie w 50 jako przybliżony początek śniegu przyjmuję B > 155 i B − R > 10 od y = 393 do 510. Na x = 462, 489, 523, 558, 590, 616 w obu wersjach pierwsze trafienia to y = 407, 424, 422, 436, 450, 448. Widać dwukrotne cofnięcie krawędzi. W 51 oglądać też same fugi na wystających płytkach.
3. **Menu i restauracja.** W 29 i 52 zamiast pasków da się przeczytać nazwy lokali i potraw, w 47 także ze skosu. W 43 liczba pionowych różnic sąsiednich pikseli przekraczających 50 poziomów Y′ w polach (704,131,781,158), (705,162,766,185), (701,156,764,184) pozostaje zerowa. W 47 górny koniec przewodu pośrodku jest niżej, brak dowodu na przenikanie przez sufit. W 29 odłączona kreska przy liściu skróciła się z 13 do 11 pikseli i nadal jest widoczna.
4. **Salon za tramwajem.** Pięć niemal takich samych ekspozycji z wazonami w K zastąpiło jedno spójne wnętrze z ekranami, ladami i nowymi oprawami. W 49 w pionowych wycinkach y = 198-340, x w przedziałach domkniętych 137-244, 296-396, 435-505, 548-662 i 711-783 mediany Y′ zmieniły się z 93, 113, 95, 102, 89 na 93, 128, 105, 114, 97. Mniej złotych akcentów pomimo wyższych półtonów. Zmiana wzmacnia indywidualność lokalu, ale rozległa zielona ściana odciąga wzrok w 13. Brak jednoznacznego potwierdzenia wyposażenia salonu na zdjęciach, dlatego nie punktuję zgodności konkretnego najemcy.
5. **Podobieństwo 81.** W 01 górna część fasady za tramwajem przybliżyła się do celu 82, z mediany 93 do 87. W dolnym pasie mediana pozostaje 78 przy celu 84, a 95. percentyl rośnie ze 164 do 171 przy celu 120. W szybach z 46, 63, 54 do 44, 65, 55 przy celu 56, 60, 64. Zysk na górnej fasadzie równoważą duży kontrast niżej i ciemne końce wagonu, a poprawa menu i śniegu jest miejscowa. Nie widzę pogorszenia całego obrazu, utrzymuję tę samą ocenę podobieństwa.
