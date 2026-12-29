# Tarnów Walk 6.5.3 WIP64k Photo01, niezależna ocena wizualna C

**FAIL. Średnia 77,40/100, minimum 68/100, podobieństwo do wariantu 2 wynosi 81/100.** Wymagania to odpowiednio 95, 90 i 95. Pozostają istotne problemy obrazu. Najpilniej trzeba poprawić styk śniegu z sąsiednią kamienicą i usunąć widoczne w zbliżeniu imitacje napisów.

Obejrzałem 48 kadrów gry 960 × 540 oraz trzy przejścia po 19 próbek 768 × 432. Wspólne ustawienia to Godot OpenGL Compatibility, llvmpipe i pole widzenia 73°. Wysoki profil statyczny pokazuje zimowy zmierzch, w 22 również opad. Kompozycję, materiały i światło odnoszę do „Blue Hour Café Tram in Tarnów”, bryłę i detale miejsca do fotografii. Najpierw oceniłem K i przekazałem werdykt wraz z ocenami, dopiero potem zestawiłem wspólne kadry z J. Do oceny użyłem wyłącznie obrazów i metadanych kamer, bez wglądu w implementację i opisy zmian.

## Oceny

| Kategoria | Punkty | Uzasadnienie |
|---|---|---|
| Zgodność architektoniczna | 85 | Na 06, 27 i 31-32 rozpoznawalna oś pałacu, okno pod balkonem, łuki i układ wejść do banku. Zadaszenie i jasna stolarka w 24 zgodne z fotografią. W 36-37 brak wyrazistych okuć i stolarki Efes, w 45 uproszczone obramienia dalszej pierzei. |
| Szczegółowość geometrii | 81 | Stopnie i uchwyty w 38, wykończony próg w 43 i 46 oraz podziały okien w 44. Dekoracje w 26, 27 i 31 wydają się płaskie. Trasa boczna na początku ujawnia kliny płytek. |
| Realizm materiałów | 74 | Odcień lakieru w 01 odpowiada wzorcowi. Widoczny rysunek desek w 25. Na fasadach w 13 i 44 jednostajna ziarnistość, w 27 nieostre dekoracje sąsiadują z bardzo ostrymi czystymi krawędziami. |
| Realizm oświetlenia | 81 | W 01 i 22 światła wyraźnie odcinają się od błękitu ulicy, w 13 oświetlają tynk. W 24, 31 i 33 w lokalach powtarza się ten sam typ świecącej kuli. Słaby spadek natężenia światła w głębi 43 i 47. |
| Jakość cieni | 71 | Pod latarnią w 21, drzewem w 18-19 oraz nogami krzeseł w 29 i na progu w 43 widać przyciemnienie. Stopy poręczy w 32 wyglądają lekko, brak mocniejszego cienia w reliefach pałacu. |
| Realizm śniegu | 73 | W 08, 09 i 20 widać zdeptanie, przejście w błoto i osad na roślinach. W 43 i 46 ciągła warstwa przy wejściu. Przy sąsiednim domu wystają płytki, pokrywa dachu werandy znikoma w 24, ślady w 16 nazbyt równe. |
| Realizm bruku i nawierzchni | 80 | W 08-09 odblaski rozdzielone na płytkach dobrze oddają wilgoć. W 05, 11 i 12 pas bruku kończy się gwałtownie przy ławkach. W 17 i 37 brak śladów użytkowania dużych pól chodnika. |
| Realizm szyb i odbić | 72 | W 04, 05 i 14 lampy i sprzęty mają różną głębokość za ramami. W skrajnych oknach nikną szczegóły. W 28, 35 i 43 przy patrzeniu pod kątem prawie nie widać odbicia przeciwległych budynków. |
| Jakość wnętrz | 78 | W 29 i 43 wyraźna zastawa, tapicerka i kontakt z podłożem, w 47 czytelny sufit. Słaba indywidualizacja ekspozycji w lokalach, proste skrzynki w 32 i 35. |
| Jakość tramwaju | 87 | W 01, 03-05, 14 i 38-39 dobra sylwetka, herb, siódemka, ścięte naroża, schodki i sprzęt kawiarniany. Wsporniki odcinają się od podwozia, mało szczegółów drewna i sprzętu na końcach wagonu. |
| Jakość roślinności | 72 | W 23 różne grubości gałęzi budują zimową koronę. W 25, 30 i 39 kwiaty i kanciaste listki tworzą powtarzalne szeregi. W 29 cienka kreska wisi przy najwyższych liściach. |
| Atmosfera sceny | 85 | Połączenie czerwieni, niebieskiej godziny i ciepłych świateł działa w 01 i 22. Brakuje różu na horyzoncie i subtelnej głębi poza głównym placem w 11, 12 i 17. |
| Naturalność otoczenia | 73 | Ławki, donice, odciski, tablica 38 i detale wejścia 46 mają czytelną skalę. Kanciasty przechodzień, kartki imitujące tekst w 29 i płaski znak drogowy w 41 psują wrażenie realnego miejsca. |
| Eliminacja proceduralnego wyglądu | 68 | Zróżnicowanie światła w oknach w 01 pomaga. Rozstaw identycznych stołów, roślin i lamp w 24 i 28, podobne półki w 33 i 36 oraz jednolity rytm obramień w 45 wyglądają na wielokrotnie powielone. |
| Ogólne podobieństwo wizualne do wzorca | 81 | W 01 i 22 bliska kompozycja, odcień lakieru i odbicia. W 05, 13 i 14 ciemne końce kabiny, mocny kontrast ze ścianą i brak drobnych refleksów na sprzęcie. Jakość styku wejścia z ulicą w 43 jest dobra, lecz witryny w innych osiach nie dają równie przekonującego wrażenia głębi. |

## Jasność na wycinkach wzorca i ujęcia 01

Obliczyłem bez rozciągania obrazów 5., 50. oraz 95. percentyl Y′ w skali 0-255. Y′ to suma ważona R, G i B z wagami 0,2126, 0,7152 i 0,0722 na ośmiobitowych kanałach obrazu. Każdy prostokąt opisują kolejno jego lewa, górna, prawa i dolna krawędź w pikselach od lewego górnego rogu, dwa ostatnie końce wyłączone. Ze względu na inny rytm otworów i różnice kierunku światła jest to pomoc w lokalizacji rozbieżności, bez oceny na podstawie zgodności pikseli.

| Wycinek | Wzorzec 1672 × 941 | K 960 × 540 | Wzorzec 5 / 50 / 95 | K 5 / 50 / 95 |
|---|---|---|---|---|
| Lewe okno tramwaju | 214,550,316,611 | 131,312,177,351 | 35 / 56 / 99 | 30 / 46 / 104 |
| Środkowe okno | 339,550,445,614 | 187,315,226,349 | 39 / 60 / 116 | 39 / 63 / 159 |
| Prawe okno | 477,553,574,611 | 250,314,294,349 | 39 / 64 / 114 | 36 / 54 / 111 |
| Bruk w świetle latarni | 863,750,1291,770 | 493,450,746,460 | 55 / 85 / 156 | 50 / 74 / 155 |
| Fasada za wagonem, górny rząd | 280,274,660,390 | 161,157,378,224 | 56 / 82 / 128 | 52 / 93 / 146 |
| Fasada za wagonem, dolny rząd piętra | 266,395,659,477 | 153,227,378,274 | 45 / 84 / 120 | 52 / 78 / 164 |
| Pałac, między zwieńczeniami | 788,326,1056,543 | 452,187,606,312 | 27 / 66 / 119 | 40 / 72 / 140 |
| Pierwsza witryna na prawo od wagonu | 859,604,911,680 | 494,351,521,387 | 32 / 105 / 170 | 54 / 91 / 142 |

W wagonie natężenie półtonów jest bliskie wariantowi 2. W dwóch skrajnych wycinkach jest nieco ciemniej, w środku mocniej świeci klosz. Sugeruję zachować obecną ekspozycję kabiny i sprawdzić, czy boczne detale pozostają czytelne pod kątem w wyższej rozdzielczości. Na ścianie po lewej światło jest bardziej kontrastowe. Na wystawie pałacu brakuje rozpiętości tonalnej między cieniem pod półką a żarówką. Przyjęty odcień lakieru bliski wzorcowi. Mediany RGB we fragmencie panelu wynoszą odpowiednio (92,18,26) w K i (93,18,24) we wzorcu.

W 21 jasność Y′ na śniegu tuż pod stopą latarni w polu (649,395,666,399) ma medianę 197. Po bokach w polach (612,395,629,399) i (686,395,703,399) jest to 227 oraz 225. Kontakt jest czytelny, światło rozciąga się jednak szeroko po śniegu.

## Odniesienie do rzeczywistego miasta

* [Hotel Gal, widok od strony schodków](https://www.hotelgaltarnow.pl/images/cafe-tramwaj.jpg) i [druga strona wagonu](https://www.trasadlabobasa.pl/image/10525.jpg) potwierdzają herb, siódemkę, schodki i tablicę. Różne dekoracje czoła zależą od fotografii. Nie wymagam konkretnego malowidła ani zastąpienia herbu napisem z wizji artystycznej. Zdjęcie Hotelu Gal potwierdza również układ krótkich okien po stronie placu przy Katedralnej. [Galeria Efes](https://efestarnow.pl/?strona=galeria) pokazuje stoły, rolety i fragmenty cegły w lokalu.
* [Wnętrze kawiarni w wagonie](https://www.busemprzezswiat.pl/wp-content/uploads/2017/12/tramwaj-cafe.jpg) służy do oceny przekroju przestrzeni, boksów i listew pod sufitem. Wzorzec rozstrzyga o zimowej palecie i nastroju.
* [Pałac Sanguszków](https://upload.wikimedia.org/wikipedia/commons/0/0e/Pa%C5%82ac_Sanguszk%C3%B3w_w_Tarnowie_-_1.jpg) wyjaśnia okno pod balkonem i bankomat. [Fotografia dawnego Hotelu Krakowskiego](https://tarnow.ikc.pl/wp-content/uploads/2024/07/Monika-Batko-Hotel-Krakowski_w-1024x683.jpg), [starsza fotografia](https://tarnow-miasto.prv.pl/mwjpg.jpg) oraz [ujęcie schodków i cokołu](https://www.mojamalopolska.pl/wp-content/uploads/2014/08/cafe-tramwaj-tarnow-2.jpg) ilustrują podziały elewacji i różne daty ekspozycji szyldów. Bez ustalenia roku rekonstrukcji nie traktuję zmiany najemcy jako błędu bryły. Na zdjęciu z przeciwnej strony tramwaju widać również zadaszenie i jasne podziały werandy.

## Trzy trasy

* **Tramwaj, 7,13 m z opadem.** W 000-070 widoczny ruch przy skraju kadru. W 080-110 rozbłyski przesuwają się po bruku i rozdzielają na fugach, przechodzień ma kanciastą głowę i sztywną sylwetkę. W 120-140 schodkowanie naroża w tle przy Katedralnej. W 150-180 widać przesunięcia lamp i sprzętu względem ram okien. Panel interfejsu zasłania dół schodów.
* **Hotel, 6,73 m z opadem.** W 000-060 łuki i stopnie czytelnie prowadzą do wejścia. W 070-130 brak wyraźnego cienia w punktach oparcia poręczy. 140-180 za drzwiami brakuje faktury wyposażenia, przed końcem słupek dzielący szybę zasłania środek wnętrza.
* **Boczne wejście, 7,54 m bez opadu.** W 000-050 przy lewym skraju obrazu na tle śniegu widać dwa ostre zęby płytek, potem fragment jednego. W 060-120 wzdłuż restauracji nie widzę już przerw w śniegu. Od 130 panel interfejsu przesłania część progu. W 130-180 widać przesuwanie się stolików względem ram, równy sufit i pionowe zawieszenia lamp. W 46 próg ma wyraźne czoło i przyciemnienie przy podstawie, w 47 powierzchnia sufitu ciągła, w 48 brak wyraźnej szczeliny na styku z chodnikiem.
* Próbki co dziesięć kroków symulacji, od 0 do 180. Same obrazy nie rozstrzygają płynności gry, możliwego migotania pomiędzy próbkami, wydajności na sprzęcie użytkownika, stanu Forward+ ani Windows.

## Otwarte problemy i powtórzenie testów

P1 oznacza istotną usterkę lub znaczące odstępstwo od zamierzonego realizmu. P2 obejmuje lokalną niedokładność lub element wymagający dodatkowej kontroli. Przyczyny są hipotezami wyprowadzonymi z obrazu.

| Priorytet i miejsce | Problem względem odniesienia | Prawdopodobna przyczyna | Oczekiwany obraz i test |
|---|---|---|---|
| P1, boczna trasa 000-050, żółty budynek po lewej | W śniegu wystają dwa trójkąty z fugami, mimo ciągłości przy samym wejściu. | Niezależne płaszczyzny płyt i śniegu na zboczu. | Powiązać wysokości wzdłuż całej ulicy, włącznie z wnęką między domami. Powtórzyć 000-060, sprawdzić współrzędne poniżej i przejść od przeciwnej strony przy ziemi. Cel to naturalna krawędź bez wystających rogów. |
| P1, 29, 42, 43 i 47 | Dwie kartki w ramce z paskami w miejscu wierszy tekstu. Tak blisko kamery widać atrapę, szczególnie w 29 przy x = 632-750. | Nadmierne uproszczenie grafiki oglądanej z bliska. | Zastosować czytelne literowe nagłówki i różne układy treści, jak na tablicy tramwaju w 38. Powtórzyć 29 i przejście boczne na obu rozdzielczościach. Sprawdzić czytelność nagłówka przy podejściu. |
| P1, 40, 41 i 48 | Za werandą rozmyty znak wygląda jak nadruk w bramie, dalsza elewacja traci głębię. | Płaskie odwzorowanie tła i otworów. | Obserwacja z dwóch punktów oddalonych o metr i z bliska. Znak powinien mieć podporę i przesuwać się na tle osobnego przejazdu. |
| P1, 07, 10, 13, 27, 44-45 | Ostra stolarka przy jednolitym szumie tynku i miękkich ornamentach. Wzorzec i zdjęcia pokazują głęboki relief i lokalne zużycie. | Dekoracje w jednej warstwie, słabe zaciemnienie wnęk. | Przebudować jedno przęsło z odrębnymi profilami, drobnym cieniem i miejscowymi przebarwieniami. Sprawdzić oba skosy i 44, zachować jasny kolor ściany. 34 i 45 wskazują na iglicę za narożnikiem, jej podstawę zweryfikować od osi ulicy. |
| P1, 17, 24, 28, 33, 36, 43 | Identyczne ustawienia przedmiotów i dyski lamp powtarzają się w różnych lokalach. Szyby słabo pokazują odbite ulice pod kątem. | Powielane zestawy dekoracji i mocne wypełnienie światłem. | Przygotować indywidualne ekspozycje lokali i osłonięte strefy w głębi. Przejść wzdłuż witryn. W 28, 35 i 43 powinno pozostać widać wnętrze oraz narastające pod kątem odbicie pierzei. |
| P1, 05, 11-12, 15-16 | Odgarnięty bruk nagle się kończy, szerokość śladów jest stała. | Zbyt regularna maska i przerywanie jej na granicach odcinków. | Związać odsłonięcia z ruchem pieszych i kół. Sprawdzić wzdłuż ławek z obu stron również z niskiej kamery, zachować połysk 08-09. |
| P2, 04-05, 13-14 | Ciemne końce kabiny i brak drobnych refleksów na sprzęcie, mocny klosz pośrodku. | Lokalne przygaszenie i zbyt jednolity połysk. | Przywrócić szczegół drewna i krawędzi w bocznych oknach. Obejrzeć 05, 14 i koniec trasy przy wagonie, skontrolować rozkład świateł 01 bez globalnej zmiany ekspozycji. |
| P2, 19, 29-30 | W 29 x = 246, y = 249-261 odłączona kreska nad liśćmi. W 19 i 30 cienkie fragmenty śniegu bez widocznego oparcia. | Zbyt cienkie zakończenia i niedopasowane listki. | Powtórzyć z obu stron także w 1080p, upewnić się, że każdy fragment łączy się z rośliną. |
| P2, 32, 35 i koniec podejścia do banku | Automat, telefony i tabliczki wyglądają jak jednakowe pudełka. Poręcz ma słaby kontakt ze schodami. | Brak drobnych detali i cieniowania przy styku. | Sprawdzić rozpoznawalność urządzeń po kształcie oraz cienie pod słupkami w 070-180 przy przesunięciu kamery w bok. |

## Zestawienie J i K po niezależnej ocenie

W 15 wspólnych kadrach zgadzały się pozycje, kąty, pola widzenia, rozmiary, pogoda i ustawienia. W 19 parach bocznej trasy zgadzają się punkty, odległości i orientacje. W 01, 13, 21, 22 i 44 pliki PNG są identyczne bajtowo. Nie miałem pozostałych 33 widoków J ani obrazów obu starszych tras do bezpośredniego porównania.

* **43, dół ściany.** Pierwszy piksel śniegu przy B > 117 i B − R > 24 w zakresie y od 436 do 495 na x = 25, 90, 160, 201, 721, 742 wypada w J na y = 450, 465, 452, 468, 481, 460, w K na 455, 456, 457, 457, 464, 464. Zniknęły ząbki przy wejściu. W 46 widać prawidłowe zakończenie progu.
* **Boczny spacer 000, sąsiad.** To samo kryterium w zakresie y = 277-349, na x = 24, 59, 101, 119, 160, 197 daje w obu wersjach 318, 336, 321, 315, 335, 319. Trójkąty przy x = 59 i 160 pozostają. Są widoczne już w J, więc nie przypisuję ich tej zmianie.
* **43, sufit przez prawe okno.** Liczba pionowych różnic sąsiednich pikseli przekraczających 50 poziomów Y′ w polach (704,131,781,158), (705,162,766,185) i (701,156,764,184) spadła ze 146, 127 i 88 w J do zera w każdym polu K. Nie należy dodawać wyników nachodzących na siebie pól. Brak przerywanych poziomych rys potwierdza 47 oraz końcowa część przejścia.
* **29, wnętrze.** Pod dwiema przednimi nogami prawego krzesła w polach (312,520,319,523) oraz (349,524,356,527) mediany Y′ zmalały ze 102 i 101 w J do 77 i 79 w K. W polu posadzki (337,507,343,514) wartość spadła ze 102 do 91. Większy spadek przy samych nogach i widoczny obrys wspierają ocenę poprawy kontaktu. Nowy problem stanowią dwie kartki z kreskami na ścianie w K. W J w tym miejscu był mur.
* **Podobieństwo 81 zamiast 80.** Zysk wynika z wiarygodniejszej obserwacji restauracji z bliska, usunięcia klinów przy samym wejściu, korekty sufitu i cieni pod meblami. Obraz 01 się nie zmienił. Brak wiarygodnego tekstu obok drzwi, zęby przy sąsiedzie i niewielka głębia w pozostałych witrynach ograniczają ocenę. Nadal daleko do szczegółowości, warstw odbić i naturalności śniegu z wariantu 2.
