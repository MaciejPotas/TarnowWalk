# Kolejne próby

## 2026-12-28 | WIP63q | kontrola startowa

Pierwotna metoda z zastępczym podglądem EGL zaniżała nasycenie i pomijała część problemów z cieniami. Zastąpiono ją zrzutami bezpośrednio z Viewport w Godocie na Xorg i programowym OpenGL. Stanowisko pomiarowe nie zastępuje testu na GPU. Oceniono widoki 01-14 z 960 x 540. Podczas osobnej próby gracz przeszedł 6,73 m, próbkowanie co 10 kroków fizyki przy 60 Hz. Widoki 15-17 dodano do protokołu po pierwszej ocenie.

Ocena C 41,13, najsłabsza kategoria 26, podobieństwo 47. Wynik FAIL. Priorytety obejmują czerwone wnętrza, czarne szyby, brak głębi i kontaktu, lewitujące podkłady, szwy śniegu i powtarzalność dekoracji. Odrzucono rozjaśnianie samego żarnika. Trwa próba przebudowy wyposażenia, koloru i geometrii.

## Kontrola wersji z 28.12.2026

Wszystkie liczby w kolumnach jakości pochodzą z oceny C. Zestaw kadrów powiększał się po zgłoszeniu nowych problemów. Wyniki nie są pomiarem odległości między pikselami.

| Wersja i commit | Średnia | Minimum | Podobieństwo | Ujęcia + ruch | Wynik |
|---|---:|---:|---:|---:|---|
| q 7d1ed625 | 41,13 | 26 | 47 | 14 + 19 | FAIL, pierwotna ocena statyczna |
| r f292025f | 51,53 | 27 | 61 | 17 + 19 | FAIL |
| s 1c50b0c9 | 49,27 | 26 | 57 | 17 + 19 | FAIL |
| t a9ccc034 | 52,73 | 19 | 64 | 22 + 19 | FAIL |
| u 547c5e09 | 57,60 | 37 | 69 | 22 + 19 | FAIL |
| v 152530b4 | 60,33 | 41 | 70 | 24 + 19 | FAIL |
| w przed korektą rantu | 61,07 | 48 | 67 | 26 + 19 | FAIL |
| w3 dbb58700 | brak | brak | brak | 5 | sprawdzono tylko śnieg na rancie |
| x 407883cd | 64,73 | 52 | 70 | 29 + 19 | FAIL |
| y 5fe0c041 | 65,20 | 53 | 71 | 31 + 19 | FAIL |
| z 553cb348 | 65,47 | 53 | 71 | 31 + 19 | FAIL |
| 64a f2f1fb16 | 66,93 | 53 | 72 | 34 + 19 | FAIL |
| 64b 3116b9f4 | 67,87 | 53 | 73 | 34 + 19 | FAIL |
| 64c a1979943 | 69,33 | 56 | 74 | 34 + 19 + 19 | FAIL |
| 64d c677da82 | 70,00 | 59 | 74 | 35 + 19 + 19 | FAIL |

- R. Wprowadzono przecięcia promieni ze sprzętami i wyposażeniem witryn, dopasowano ekspozycję wnętrz, przebudowano wagon i styk nawierzchni. Odrzucono zbyt jasne odbicia na mokrym kamieniu. 680 sprawdzeń.
- S. Dwie projekcje otoczenia odbite w szybach powstają z oryginalnych siatek miasta. To przybliżenie dla obiektów statycznych z błędem paralaksy przy dużych kątach. Poprawiono tralki, śnieg na gzymsach i wnętrze kawiarni. Zidentyfikowano regresję po podniesieniu tylnej warstwy śniegu nad pas bruku. 682 sprawdzenia po rozszerzeniu testu śladów o kontrolę obu kanałów.
- T. Przywrócono widoczność kamieni i refleksów. Skrócono szyny, uszczelniono podsufitkę, dodano ławki i siedem otworów sklepowych przy Wałowej. Ujęcie 21 wykazało, że za czterema nadal stoi druga ściana. Odrzucono też silne zaciemnienie podwozia. 692 sprawdzenia po poprawieniu testu widoczności śniegu na ławce. Dziecko ukrytego obiektu trzeba sprawdzać przez is_visible_in_tree().
- U 547c5e09. Przesunięto dolne wierzchołki dwóch ściennych trójkątów za gzyms. Zachowano oryginalne szyby oraz siatki kolizji. Poprawiono detale lipy, podwozie, śnieg przy donicach, materiały drobnych brył i powrót światła od nieba. Dodano do przeglądu widoki 18-22. Zmieniono test opadu, który zakładał 3100 zamiast 4900 cząstek, dodano kontrolę rozkładu rozmiarów. 696 sprawdzeń w 12 skryptach. PCK odtworzony bajt po bajcie po odzyskaniu bazy i odtworzeniu layout.bin, layout.json i signs.dat.

- V 152530b4. Spłycono cień kierunkowy o zmierzchu, zachowując jasność dzienną po przywróceniu profilu. Odtworzono profilowane parapety, obramowania i gzymsy Batorego oraz zimowe nakładki. Dopracowano wejścia i artykuły w sklepie W1, powierzchnie bruku, kwiaty i brzeg zwału. Zniknęły prosty pas na śniegu i dzienny cień przy Krakowskiej. Pozostały błędy wskazane w [ocenie V](AUDIT-63v.md). Zestaw 24 ujęć zawiera 14 powtórzeń pozycji, obrotu, FOV i ustawień miasta z Q. Tylko 22 obejmuje aktywny opad. Weryfikacja ruchu opiera się na 19 próbkach z opadem co 10 kroków przy 60 Hz. Odległość od pozycji startowej na końcu trasy 6,731 m. Skok między próbkami nie jest pomiarem drgań tekstur. Ujęcia V 01-05 i 06-24 wykonano w dwóch uruchomieniach po przerwaniu pierwszego procesu. Zapisano 24 kompletne rekordy parametrów oraz 19 rekordów ruchu.

- W. Zmieniono nasadę, gałęzie i UV kory lipy, podziały ściany na styku hotelu i sąsiedniej kamienicy, uzupełniono dach D658. Wysokości kominów i kształty obróbek są szacunkowe. Po przeniesieniu donicy oraz otwarciu dojścia do schodków kapsuła gracza dociera do zamkniętych drzwi. Zmiana kolizji wpłynęła na końcówkę spaceru, 7,13 m od startu w miejsce 6,73 m. W 796 sprawdzeniach nie wykryto białego obrysu ze starej warstwy śniegu. Wskazał go C. Wersja sprzed poprawki nie jest rekomendowana. PCK bc76105aa48ecf1cd5c627b783c14e9f57a9f3e9b13c63612cfdc4c2eef32646.
- W3. Commit dbb58700 zawiera korektę W. Oddzielono pokrywę ruchomej donicy i dodano cztery testy przywracania śniegu i braku obrysu. 56 sprawdzeń skryptu sobieski_walk, lokalna kontrola C w 03, 04, 09, 20, 25. Nie przenosimy oceny W ani wyniku 5 widoków na cały poprawiony pakiet.
- X. Podwyższony sufit tramwaju i zakrzywione połacie, klosze, odbicia w szybach pod balkonem i światło za żaluzjami, wspólne wnętrze Tatrzańskiej za 16 szybami zamiast pojedynczych wystaw. Układ stołów, krzeseł i lady jest przybliżony. Ujęcia 27-29 obejmują centralne okno pałacu i oba kierunki wzdłuż restauracji. 803 sprawdzenia w 13 skryptach. PCK e08b7729b7bf95f9a8bf05f657b4c9ad9f22d8e5ab9fdd3a335dfa422130a278. SHA-256 pakietu Windows 91a4b843962823583d14bc7974195bb00d5e5a1426ffd13be3e2611daf9e3354. Skontrolowano integralność archiwum, binarne porównanie obydwu plików po rozpakowaniu i uruchomienie zasobów pod Linux. Nie wykonano testów na Windows.

- Y 5fe0c041. Po sprawdzeniu pozycji wierzchołków zmieniono położenie sześciu z czternastu górnych szyb hotelu, których otwory mają niezależną płaszczyznę. Przyjęto 15,9 cm od lica do szkła. Dodano powroty pod łukami D658 i detale nad oknami. Białe ośmiokątne fragmenty przed schodami zastąpiono ciągłą siatką łączącą brzeg śniegu z fugami. Zmiana barw nieba dotyczy zimowego zmierzchu, a nie ekspozycji całej gry. Do kontroli dodano dwie kamery oraz oddzielny pomiar bez F8 i z F8. W 31 ujawniono P0. Samo przeniesienie szyb nie usuwa drugiego obrazu balustrady, latarni i przewodów. Odrzucono tę metodę jako docelową.

- Z 553cb348. Odbicie otoczenia wagonu w dwóch płaszczyznach. Skrócenie toru i cienia do wewnętrznego obrysu wagonu na podstawie fotografii Hotelu Gal. Testy położenia podkładów i geometrii podparcia. 820 sprawdzeń w 14 skryptach. Kontrolę wznowiono po 29 z 31 ujęć, na tym samym PCK. Ruch oceniony w 19 próbkach. P0 pozostawało widoczne na piętrach hotelu.
- 64a f2f1fb16. W1, osobne glify dla 14 szyb i przesunięcie drzwi na oś balkonu. Modelowe gzymsy, wycinki własnego materiału tylko dla ornamentów. Sześć trójkątów za drzwiami sklepu usunięto z profilu szczegółowego. Stopnie, cokół i poręcze wg zdjęcia z 2014 r., układ pięter według zdjęcia Moniki Batko. Wymiary stopni i ornamenty to szacunki. Zachowano dawne szyldy. DC6D, dwa łukowe naczółki i jeden płaski. D658, poprawione lunety. Nowa ciągłość śniegu na skrzyżowaniu, koleiny i zaspy pod ławkami. Zmiany lokalnego światła, nieba i lakieru. Pierwsza próba schodów pozostawiała stopy na pochyłości. Po wydłużeniu podestu o 21,5 cm test przeszedł, wysokość 1,998 m przy wejściu i 1,298 m po powrocie. W 64a test barwy nieba nie przeszedł, pozostaje otwarty. Wyniku nie wolno oznaczać jako przyjęty.

- 64b 3116b9f4. Poprawiono kolor zenitu bez osłabiania kontroli F5. Wnętrza banku korzystają z odrębnego zestawu wyposażenia, z komputerem, kontuarem, miejscami do siedzenia i wolnym przejściem. Okna hotelu otrzymały wizualizację wnętrz i odbicie tramwaju w odwróconej projekcji. Zmieniono przekrój trzech wnęk cokołu pałacu. Kasetę i napis bankomatu wymodelowano szacunkowo. Zmieniono kształt reliefów, stopień zróżnicowania tynku i kolor lakieru. W 27 nadal widoczna granica pokrywy przy cokole.
- 64c a1979943. Nowy przekrój schodów banku i rynien, balustrady, rośliny oraz śnieg na rancie. W 27 zamiast skokowej maski schronienia pod ścianą liczymy odległość od płaszczyzny pałacu. W 07 i 27 walidator potwierdził ciągłość. Dodano drugą trasę. Poprawiono identyfikator nakładki i odczyt wielkości obrazu po pomiarze. Zaliczone 860 kontroli w 17 skryptach. Ocena negatywna, patrz AUDIT-64c.md.
- 64d c677da82. Weranda ma podbitkę i widok na sąsiednią salę, witryny E2C1 wspólną przestrzeń. Nowe ujęcie 35. Przy schodach do banku poprawiono listwę, pręty i linię środka stopni. Użyto filtrowanego odbicia korony w szybie i obliczania pola krycia przewodów w oknach piętra. 885 kontroli technicznych, ocena negatywna w AUDIT-64d.md.
- 64e 0aef3c61. Współrzędne odbić wyliczone z par latarni, warstwa śniegu na wagonie i zmieniony lakier. W 05 zniknął biały pas na słupku. Mokre zagłębienia zależą od wysokości wierzchołków kamieni. Akumulacja i nacisk stóp zmieniają położenie wierzchołków śniegu. W 08 stracono za dużo kontrastu śladów. Dwie warstwy chmur, zmiany wyposażenia sklepów. Odrzucono testową wersję nieba o mniejszej różnicy barwy, bo straciła ciepło przy horyzoncie i kontrast chmur. 885 kontroli technicznych. [Ocena C](AUDIT-64e.md) po 35 ujęciach i obu trasach, wynik negatywny 72,33, minimum 63, podobieństwo 78.
- 64f e3d1e65c. Nowy cokół, glify i parapety E2C1 na podstawie otworów modelu. Osobny materiał szyldu banku, podziały elewacji przy schodach. Uzupełnienie portali Katedralnej 4 z zachowaniem trzech istniejących szyb. Kolory, profil zdobień i wystrój lokali są przybliżone. Wzmocniono kontrast śladów. W 36 i 37 oceniono narożnik z dwóch nowych kierunków. C stwierdził błędne proporcje górnych okien i brak cofniętego wejścia. 894 kontrole techniczne w 17 skryptach, w tym ponowny test sobieski_walk. [Ocena C](AUDIT-64f.md) po 37 kadrach i obu trasach. Wynik negatywny 72,53, minimum 63, podobieństwo 79. Szyld i cokół poprawione, nowe ujęcia ujawniły błędy wejścia i proporcji okien.

Porównanie śladów butów w trybie Compatibility. Rozstęp percentyli 95 i 5 jasności obrazu RGB z wagami 0,2126, 0,7152 i 0,0722, piksele od lewego górnego rogu, koniec zakresu wyłączny. Kadr 08, prostokąt (372,388)-(408,403), kolejne wyniki 64d, 64e, 64f wynoszą 36,7, 15,1 i 23,2. Kadr 09, prostokąt (108,344)-(158,383) daje odpowiednio 51,0, 13,8 i 22,9. C znów dostrzega pojedyncze odciski, ale obrzeża są za miękkie. Pomiar dotyczy fragmentów śniegu, bez przeliczenia na ocenę wizualną.

## WIP64g | 1af5ec7b | w trakcie oceny

- Odrzucono samą korektę materiału szyny jako rozwiązanie jasnego paska. Promień z 14 w pikselu (782,497) trafił najpierw w wapienne obrzeże, 3,9 mm nad brukiem w tym miejscu. Liczymy zasięg cienia podwozia i kół na tej powierzchni. W próbie pośredniej w (780,493) C zaobserwował zmianę z RGB 186/155/135 na 19/18/19. Zostawiono wąski refleks na samej szynie. Zmieniono przekrój śniegu na dachu, odbicie okien pałacu i przenikanie światła przez drugą szybę.
- Wydzielono E2C1 z siatki kamienia pałacu. Zmiana zakresu przestrzennego siatki wpływała na oświetlenie w Compatibility. C w próbie pośredniej potwierdził przywrócenie mediany koloru pałacu z 64e w 06, 07 i 10. W 07 wycinek (502,245)-(564,396) wrócił z RGB 100/96/112 do 127/112/119. W 35 brak różnic względem 64f.
- Katedralna 4. Wejście cofnięte o około 92 cm z czterema stopniami i kolizją. Zachowano adresy wnętrz. Proporcje gzymsów i okien oszacowano na podstawie zdjęcia. Odrzucono pierwszą próbę, w której gzyms przesłaniał szyld i filary wchodziły w szyby. Poprawiono osie wnęk i krawędź listwy. Powtórzyć kontrolę 36 i 37.
- Na Targowej 14 trójkątów warstwy asfaltu leżało 24 mm powyżej kamienia. Dodano ten sam materiał śniegu i koleiny, skorygowano przejście przy krawędzi mapy światła i położenie maski śniegu przy narożniku.

C w pierwszych 10 ujęciach 64g potwierdził cztery odsłonięte okna i szyld w 36, cofnięte wejście i zniknięcie klina asfaltu. W 36 i 37 pozostały cienkie linie w poprzek śniegu, w 37 zbyt ostry koniec bruku. W 12 i 37 boczna ściana ma wciąż inne proporcje niż na fotografii. Na 19 próbkach dojścia do banku nadal widać kanciaste wyposażenie przedsionka. Brak końcowej oceny wizualnej tej rewizji.

## WIP64h

Wysoka część pierzei Katedralnej ma siedem okien i kominowe zakończenia. Rozmiar otworów i układ za narożnikiem są przybliżone. W 36 i 37 kontrolować linię styku śniegu z płytami i proporcje okien poniżej. Obrzeża mają osobny materiał z pasmem śniegu prowadzonym po konturze kamieni. Przebudowano światłocień chmur. Na tablicy kawiarni po obu stronach są napisy i filiżanka. To dekoracja, nie zapis bieżącej oferty. Po pierwszym sprawdzeniu 38 i 39 usunięto wiersz schowany za stopniem. W 39 kwiaty nadal częściowo przesłaniają dół napisu. Zarejestrowano te same nowe kamery na pakiecie 64g, korzystając ze skryptu 64h.

Wstępny przegląd C potwierdza czytelność tablicy i ujawnia powtarzalność śniegu na kwiatach, płaską granicę bruku przy ławkach, jasną stolarkę i zbyt przejrzysty wagon. Weryfikacja ruchu na 64g w 1920 x 1080 nie wykazała przyczyny zgłoszonego migotania.

## WIP64i

Na podstawie zdjęć od placu i [od Batorego](https://www.flickr.com/photos/sieczu/15358195579/) powstały dwa wejścia Tatrzańskiej, dach z dachówkami, okap, cokół, jaśniejsze słupki i zamknięcie lewej połaci. Zachowano wszystkie przęsła i oryginalną geometrię przeszkleń. Na zdjęciach weranda wydaje się krótsza, szczegółowe wymiary drzwi są przybliżone. Wnętrza to rekonstrukcja wirtualna z dwunastoma stolikami z nakryciami i sześcioma roślinami. Rośliny w skrzynkach przed tramwajem mają inny profil śniegu na płatkach. W widokach 40-42 kontrolować oba wejścia i połączenie z elewacją.

W trakcie równoległych testów system przerwał dwa procesy graficzne. Wznowiono brakujące ujęcia 34-35 z 64h oraz 25, 28, 29, 39-42 z 64i przy niezmienionych pakietach i tych samych ustawieniach. Do porównań czasu klatki nie używać równoległych pomiarów. Sterownik llvmpipe ostrzega o niedostępnym V-Sync i wygładzaniu ekranowym w Compatibility. Przegląd ramek testowych w 64i nie wyjaśnia objawów z laptopa.

## WIP64j

Odbicie w szybach obu stron tramwaju odnosi się do płaszczyzn elewacji i latarni w scenie. Przyciemniono prześwit przez drugą szybę, zachowując światła wewnątrz. Na Targowej 1 ramy dwunastu okien zyskały drewniane wykończenie i grubszy rygiel. W górnej szybie usunięto centralny słupek, a we wnękach zmieniono oświetlenie. Układ nadświetli jest przybliżeniem na podstawie [zdjęcia od placu](https://www.hotelgaltarnow.pl/images/cafe-tramwaj.jpg). Zmieniono tylko powierzchnię ram na siatce okiennej. Przy F9 konieczne było odtwarzanie również pustego nadpisania materiału. Dwa cykle F9 przeszły na tej wersji.

W Tatrzańskiej wewnętrzna ściana wychodziła przed szybę. Cofnięto jej 12 wierzchołków, dodano okucia i rurę spustową na łączeniu różnych wysokości gzymsów. W śniegu pod werandą uwzględniono wysunięte filary. Cień przy latarni bazuje na środku żeliwnej stopy (40,900 m, -31,900 m), na granicy mapy widoczności nieba. Dodano kamery 43-45. Dwa testowe pakiety 64j sprzed korekty odpływu i konfliktu nazwy w shaderze nie są używane do porównań.

## WIP64j po kontroli C

45 statycznych ujęć i dwie trasy po 19 próbek, [FAIL](AUDIT-64j.md). 1004 kontrole techniczne w 22 skryptach. Kolejna iteracja obejmuje styk chodnika z elewacją, sufit i cienie wewnątrz restauracji. Wstępny pomiar wykazał szczelinę pod ścianą do 115 mm. Przejście próbne wzdłuż Batorego ma około 7,4 m. Weryfikacja nowego pakietu i obrazów pozostaje otwarta.

## Próba lokalnego światła w wagonie po WIP64j

Materiał [cafe_light.gdshader](../../work/cafe_light.gdshader) przeznaczony jest tylko dla powierzchni wyposażenia TW_Cafe_Tables. Oprawy, szyby, kamera i ekspozycja pozostają bez zmian. Punkty światła odpowiadają trzem lampom z cafe_tables.gd i czterem kloszom z coach.gd. Rozproszone światło przy ekspresie jest oszacowane. Cień obejmuje podstawy trzech lampek, trzy wazony i dziesięć spodków na blacie. Próba nie zmienia domyślnego PCK ani jego sumy kontrolnej.

Z katalogu repozytorium wykonaj `python work/tests/cafe_probe.py --pack test.pck --out frames/cafe`. Wybierz nowy katalog docelowy. Dla drugiego renderera użyj nowej ścieżki oraz `--renderer forward_plus --size 1920x1080`. Skrypt wykonuje dziewięć par ujęć na jednym pakiecie. Korzysta z pliku photo_survey.gd tej samej wersji i zapisuje skrypt próby oraz identyfikatory danych wejściowych. Dla ujęcia 22 ocenić także rozkład płatków. Zmiana bajtów PNG nie rozstrzyga o jakości.

Stan próby przed ponownym uruchomieniem Godota po utracie łączności z maszyną graficzną - NOT VERIFIED. Wymaga kompilacji, oceny zbliżeń 05 i 14 oraz ponownego pomiaru 01. Nie zaliczać jako poprawy do czasu kontroli. Jeżeli wynik zachowa światło środkowej lampy i odzyska widoczność sprzętów przy końcach, przenieść materiał do obsługi profilu z przywracaniem poprzedniej powierzchni po F9.

## 2026-12-28 | WIP64k i WIP64l

Próba doświetlenia wagonu na 64j obejmowała dziewięć par. W 01 zaledwie 6 pikseli przekroczyło zmianę 2 poziomów Y′, w 05 i 14 odpowiednio 35 i 41. Ujęcia 38 i 39 nie zmieniły się. Próbę odrzucono. Kolejny eksperyment powinien objąć widoczne powierzchnie powyżej blatu i tylne szyby.

W 64k skorygowano 52 wierzchołki cokołu przy Batorego według spadku chodnika. Na podstawie [fotografii Dariusza Sieczkowskiego](https://www.flickr.com/photos/sieczu/15358195579/) dodano stopnie, obramowania i gablotę. Śnieg dochodzi do lokalnej płaszczyzny DB25, bez schodkowania co pół metra przy wejściu. Cienie pod czterema nogami krzeseł, stołem i donicami oraz filtrowanie listew sufitu oceniono w zbliżeniu i podczas trzeciego spaceru. Dodano kamery 46-48.

W 64l wprowadzono ciągły lokal za pięcioma oknami przy Targowej 1, zmieniono oświetlenie elewacji i dodano widoki 49-53. [Położenie](https://fotokresy.pl/Tarnow/u25812%2Cul_Targowa.html) i [rodzaj lokalu](https://teleguru.pl/wyszukiwarka-salonow/any/malopolskie/tarnow/plus-tarnow-ul-targowa-1/) stanowią kontekst. Meble, kolory oraz ekspozycja to interpretacja. Gablota przy Batorego zawiera dwie autorskie karty z nazwami według [menu](https://kudelski.pl/menu/) i [oferty cukierni](https://kudelski.pl/), bez cen. Skorygowano śnieg na odcinku do wnęki, lampy i rośliny za szkłem.

## WIP64m | 28.12.2026

Targowa 1. Przekroje trójkątów na powierzchni 1 chodnika wskazują wysokość y = 0,82965 + 0,024543 x - 0,017695 z w lokalnych osiach elewacji z dodatnim z do wnętrza. Błąd dopasowania w próbkach poniżej 0,08 mm. W pierwszej próbie pozostał odsłonięty wąski pas po wyższej stronie. Druga próba prowadzi pokrywę do lica ramy. Wejście ma osobne cofnięcie. Nie zmieniano kolizji.

Sprawdzono 53 ujęcia i 3 trasy po 19 próbek. Po ustaleniu nowych kamer wykonano również siedem prób na tym samym PCK, używając zewnętrznego skryptu rozszerzonego o widoki 54-60. Rejestracja i ustawienia jak w 64k i 64l. Na 50 przecięcie promieni z chodnikiem dla granicy jasności daje x od 5,495 do 5,507 m w układzie tramwaju. Zbiega się z końcem obszaru oceniania cienia, a nie z granicą nowej maski.

## WIP64n | 28.12.2026

- Śnieg. Generator wypieka na 4,8 m mapę 512 × 512 z wysokością skorupy, dwiema składowymi nachylenia i przesłanianiem z 8 kierunków i 4 promieni. Dwie różnie zorientowane skale z mipmapami. Kontrola roztopów w koleinach, styków przy ławkach i końca cienia pałacu nad Targową. Korekta barwy nieba nad horyzontem.
- Wagon. Do wspólnej geometrii trafiły rolety, klosze, naczynia, patery, butelki i wazony. Skorygowano lokalne oświetlenie porcelany i odbicia w tylnej szybie.
- Targowa 1. Profilowanie sześciu nadokienników, wsporników i wnęk. Detale zależą od rozmiaru w pikselach. Po kontroli widoku 54 obniżono szczyt o 82 mm. Ostatnie okno zachowuje płaskie zwieńczenie.
- Poprawiono test zestawu map. Kontroluje nazwy pięciu pól i ich mipmapy. [1043/1043](TEST-64n.json), [niezależna ocena](AUDIT-64n.md) negatywna. Dalsza praca na ujęciach 61-70.

## WIP64o | 28.12.2026

- W parterze przy placu zamiana powtarzalnych ekspozycji na biura z meblami, książkami, planami, zegarem i oświetleniem. Układ jest interpretacją funkcji budynku. Po pomiarze pierwszej wersji zmniejszono blask i poprawiono cienie mebli.
- Cztery wsporniki i dwa zdobione klucze łuków w jednej dodatkowej powierzchni. Po stwierdzeniu prześwitów w 67 dodano zaprawę w 42 stykach kamieni i zamknięto oparcia łuku przy bankomacie. Po 27 wprowadzono warstwę za płytami na czterech filarach. Wymiary wgłębień dekoracji oszacowane ze zdjęcia. Obrys otworów pierwotnego modelu zachowany.
- Cienie pod ośmioma stopami poręczy i w narożach stopni, zaprawa w cokole, styk śniegu ze schodami. Zmierzona trzecia krawędź muru przy Katedralnej zastępuje poszarpaną granicę opartą na rzadkiej siatce. Kolizje i geometria stopni bez zmian.
- [1064 kontrole w 24 skryptach](TEST-64o.json), [niezależna ocena](AUDIT-64o.md). Zachować N jako punkt odniesienia dla szyb. Następna iteracja ma przywrócić czytelność wnętrz także pod kątem.

## WIP64p | 28.12.2026

- Targowa 1. Przekroje wykazały kolizje w czterech miejscach. Na podstawie [fotografii Hotelu Gal](https://www.hotelgaltarnow.pl/images/cafe-tramwaj.jpg) przywrócono pary konsol. Pierwszą korektę ze światłem 97 mm poprawiono po inspekcji ukośnej. Po podniesieniu gzymsu odstęp od naczółków 243 mm, rezerwa do parapetu 118 mm. Wymiary z modelu.
- W wagonie przeprojektowano półkę i naczynia. Ekspres z manometrem i młynkiem to interpretacja wyposażenia kawiarni. Po próbie z boku dodano ciepły refleks na chromie, skorygowano kontrast oraz światło na rolecie i suficie.
- Warstwa ze śladami butów o szerokości 24 m. Przeniesiono obliczanie pochodnych przed rozgałęzienie i wprowadzono płynne wygaszanie reliefu. Usunięto szereg punktów z ujęcia 30.
- Batorego. Wspólne wnętrze dla trzech witryn o kolumnach 68, 71 i 74 w wierszu 5. Pierwsza próba z powtarzalną grafiką została odrzucona. Zróżnicowano wykończenie, układ i treść oprawionych prac, dodano cień styku. Funkcja galerii jest interpretacją, bez nowego oznakowania na elewacji.
- [1066 kontroli w 24 skryptach](TEST-64p.json), [recenzja](AUDIT-64p.md). 73 widoki, 3 trasy i 14 kamer do kontroli nowych usterek.

## WIP64q | 28.12.2026

- Pałac. Po pierwszej próbie zostały jasne kliny nad łukiem i odsłonięty brzeg okna na piętrze. Skorygowano cofnięcie obramień na obu powierzchniach, dodano płyciny bramy, poprawiono oparcia i podniebienie łuku. W siedmiu gabinetach pojawiły się odbicia, regały i teczki na bocznych ścianach. Wyposażenie to interpretacja.
- Batorego. Po pierwszej regulacji stężeń daszku test wykrył ruch sześciu dodatkowych wierzchołków. Po zawężeniu zakresu głębokości obejmuje on tylko 336 wierzchołków siedmiu uchwytów. Sprawdzono też ich normalne.
- Uzupełniono styk śniegu ze sklepem na dwóch płaszczyznach 80 i 106 mm nad lokalnym poziomem. Złagodzono granicę mokrego bruku przy ławkach. Dodatkowe kamery 74-87 sprawdzają także krawędzie wnęk i podparcia.
- Pierwszy test F5 odrzucił zbyt mały udział błękitu w zenicie. Po zmianie koloru i ponownym zbudowaniu PCK przeliczono wszystkie kadry, trasy i testy. Poprzedni przebieg przerwał się po 66 klatkach. W finalnym zestawie Q wszystkie 87 ujęć pochodzi z jednego procesu. HTML zawiera 24 pary widoków, pięć par z trasy i odniesienie do wariantu 2.

## WIP64r | 28.12.2026

- Katedralna 4. Trzy przeszklenia 196-198 na parterze otrzymały wspólną salę i oświetlenie. Cegła, czarne fotele, jasne stoliki i ciemna podłoga odnoszą się do [galerii Efesu](https://efestarnow.pl/?strona=galeria). Układ mebli jest szacunkowy. Odrzucono zbyt owalne opiekacze po podglądzie w 89 i 91. Zmiana ograniczona do parteru, bez ingerencji w piwnicę.
- Podzielono krawędź chodnika według zmierzonych płaszczyzn przy Katedralnej, Targowej i w narożniku hotelu. W 89 zęby odsłoniętego chodnika mieściły się na pierwszych 65 cm od ściany. W 76 dodatkowo konieczne były dwa załamania powyżej 23,884 m w układzie elewacji.
- Donice. Zróżnicowano otwarcie i kierunek pąków. Zamiast płaskich prostokątów na liściach osadzono wypukły śnieg. Po pierwszej próbie obniżono i przesunięto zbyt równe czapy na różach. 57 134 wierzchołki i 65 714 trójkątów na obu donicach w jednej powierzchni. Zachowano ciąg losowań późniejszego bruku. Lipa ma ciągłe pędy, śnieg zanikający na pionowych gałązkach i dodatkowe pokrycie ziemi. Pierwszą zbyt jasną warstwę przy obrzeżu skorygowano w drugim podejściu.
- Pierwsze uruchomienie rozszerzonego testu Efesu nie przeszło dwóch prób przywracania szyb. Skrypt porównywał zimową kamerę ze zwykłą porą roku przywróconą po jej ustawieniu. Obecny test oddzielnie sprawdza lato, zapisane ustawienia, F5, wyłączenie i powrót F9 oraz F6. Wszystkie 58 prób tego skryptu przeszło na tej samej wersji PCK. Powtórzono pełny zestaw, 1124 kontrole w 25 skryptach. Porównanie HTML zawiera 20 par statycznych, pięć z trasy i wariant 2.

## WIP64s | 28.12.2026

- Boczne wjazdy pałacu. Zastąpiono półkola odcinkami o strzałce 0,298 m na 2,382 m szerokości otworu. Proporcja 12,51% odpowiada odczytowi około 8 na 64 piksele z fotografii. Dopasowano kamienne ciosy i dębowe płyciny do każdego otworu. Po próbie z 104 zmniejszono tabliczkę kolidującą z krawędzią. W 11, 15, 16, 104 i 105 sprawdzono prześwity i zawiasy.
- Wnętrza gabinetów. Zmiana ekspozycji miejscowej i rozkładu odbić. W 01 w prostokącie (494,351)-(521,387) percentyle Y′ 5, 50 i 95 wynosiły w R 69, 105, 180. W pierwszej próbie 52, 102, 178, docelowo 43, 105,5 i 174. Odrzucono pierwszą wersję ze zbyt mocnym wypełnieniem.
- Plac Sobieskiego 2. Dopasowano okucia, zawiasy, zakończenia uchwytu, ekspozycję urządzeń i odbicie pałacu do rzeczywistych współrzędnych szkła. Sprzęt i aranżacja są interpretacją. Test spaceru sprawdza mocowanie uchwytu i położenie zawiasów względem ramy po przełączeniu F9. Dodano 12 kamer i sprawdzono trzy trasy.

## WIP64t | 28.12.2026

- Pałac. Trzy środkowe arkady mają profil odcinkowy. W 27, po uwzględnieniu pochylenia kamery, wzniesienie to 61,7 px przy szerokości 234,8 px. Daje to 26,3%, blisko odczytu 17 na 65 na zdjęciu. Spód balkonu zamknięto po 22 odcinkach oryginalnego obrysu, sprawdzono 12 promieniami od dołu. Po próbie z 27 poszerzono podkład pod parapetem o 13 mm na stronę. W 87 poprawiono położenie cienia ościeżnicy.
- Efes. Ciepłe światło kinkietów, odbicia w trzech szybach i cieniowanie wnęki. Odrzucono rozpoznawanie krawędzi stopni według samej wysokości, bo w 115 na ścianie zostały ciemne prostokąty. Zastosowano osobne oznaczenia wierzchołków. Układ wyposażenia stanowi interpretację.
- Zaspa wokół lipy. 144 przekroje po 14 próbek obejmują 48 elementów obrzeża. Test sprawdza ciągłość, wysokość i rozwinięcie tekstury na stromym odcinku. Donice. Osad związany ze współrzędnymi liścia i płatka, wygładzanie według pochodnych ekranowych. Pozostawiono wypukłe czapy w środku róży. Zmienna faza osadu wynika z położenia rośliny i nie zależy od kamery. 53 753 wierzchołki i 63 510 trójkątów na obu donicach wobec 65 714 trójkątów w S.
- Salon i gabinet. Zmatowiono poziome obróbki parapetu, zachowano połysk klamki. Zmniejszono kontrast pierwszej próby mapy w 97, odchylenie Y′ 23,37 było wyższe od 15,14 w R. Finalny pomiar 16,55.

## WIP64u | 28.12.2026

- Bank. Światło i odbicie Targowej na drzwiach, nowa para uchwytów z mocowaniem, dolne osłony, drugi komplet drzwi, zegar, ulotki i terminal. Układ przedsionka jest interpretacją. Usunięto 12 trójkątów starego uchwytu przed szybą.
- Próg sklepu i schody. Pomiary wykazały przede wszystkim zbyt szeroki pas cienia, a także niewielkie szczeliny na łączeniach. Domknięto połączenia, dostosowano zasięg cienia do krawędzi i pozostawiono niezmienione kolizje. Sprawdzono kontakt z podłożem podczas wchodzenia.
- Tabliczka placu. Inne marginesy i skład liter przy niezmienionej wielkości tabliczki i położeniu mocowań. Nowe ujęcia 117-125 i sprawdzenie przełączeń pogody oraz F9.

## WIP64v | 28.12.2026

- Pałac. Poprawiono profil opasek i osadzenie śniegu na pochyłym gzymsie, w tym zawinięcie obróbki. Weryfikacja z przodu, od dołu i ukośnie w 10, 87 oraz 126-128. Przy Krakowskiej 2 zamknięto odsłonięty bok ściany, dodano cokół i cień na śniegu. Próby głębokości obejmują pięć wysokości. Pięć asercji przez pomyłkę wykonano po dwa razy, 1201 zaliczonych sprawdzeń zawiera te powtórzenia. W kolejnej wersji usunięto drugi przebieg.
- Targowa 1. Układ 12 pokoi zachowano, zmieniono oświetlenie, dodano lokalne lampki. Zmierzono rozkład jasności w ujęciu 01 i sprawdzono 129-131. W 116 poprawiono kontrast patynowanego uchwytu na tle wnętrza Efesu.
- Niebo. Dwie warstwy chmur generowane przy pakowaniu. Odrzucono zmniejszenie oddziaływania mgły na niebo, gdyż prawa strona zbyt mocno się rozjaśniła. Zamiast tego zmieniono barwę mgły w profilu zimowego zmierzchu i skorygowano kontrast górnej warstwy chmur. Kontrola ciągłości tekstury na południku i trzy kierunki patrzenia w 132-134.

## WIP64w | 28.12.2026

- Pałac i Krakowska 2. Dopasowano tylne krawędzie 44 czap śniegu do kamiennych opasek. Test wykorzystuje wierzchołki kamienia i przekroje pięciu punktów każdej krawędzi. Wydłużono boczny profil sztukaterii nad rurą, który w V przecinał się z tynkiem.
- Tramwaj. Osadzono 60 nitów w listwach obu kabin. Pierwszy test wykrywał też ciemny słupek szyby 27 mm od lica odniesienia. Po odseparowaniu mosiądzu od słupka sondy sprawdzają rzeczywiste oparcie każdego nitu. Po korekcie testu wynik 14/14.
- Schody dawnego hotelu. Wprowadzono spoiny głębokości 5 mm na bocznych ściankach. Sondy sprawdzają powierzchnię okładziny i cofnięcie zaprawy między 3 i 7 mm. Ujęcia 135 i 136 odsłaniają urządzenia za słupkiem przedsionka, 137-139 oba boki schodów i ostatni stopień.
- Tatrzańska. Różne nakrycia, kształty naczyń, mosiężne mocowania lamp i niższa paproć w miejscu powtórzonej palmy. To interpretacja wystroju sali. Układ witryn nie uległ zmianie.
- Test pakietu sprawdza nagłówek PE x64, identyfikator wersji w PCK i zgodność punktów wejścia ze źródłami. Nie uruchamia programów Windows.

## WIP64x | 28.12.2026 | Zapis przed zakończeniem recenzji ruchu

[Kod gry ed81b29c](https://github.com/MaciejPotas/TarnowWalk/commit/ed81b29c3c466610d8ccd317a09f7368e6202f67). PCK `e4143394b9c86ea21ccb5d0d90af352773aa8fb5eb4bb1d18c88efde7fbea681`. ZIP Windows x64 WIP64x Photo01 ma 288312023 B, SHA-256 `5fbe636a6d881833c2e47fdb714a146559bafddd80b58161a13c4fdeefdae52c`. CRC oraz porównanie rozpakowanego programu i danych z wejściem poprawne. Zweryfikowano dziewięć skrótów do wspólnego EXE i zgodność skryptów w PCK. Nie uruchomiono Windows ani sprzętowego Forward+.

- Godot 4.8 Linux, Compatibility, llvmpipe. 1221 kontroli w 25 skryptach, cztery dodatkowe próby obrazu restauracji. 147 widoków i trzy trasy po 19 próbek, gracz na podłożu. Pozycje, kąty i dystanse na trasach zgodne z W. Porównanie HTML zawiera 33 pary.
- Ocena C przed przerwaniem dostępu do renderów obejmowała 147 widoków i 9 z 57 próbek ruchu. Wstępnie 85,60/100, minimum 78, podobieństwo 91. Wynik ujemny. Pozostałe 48 próbek i porównanie regresji z W wymagają dokończenia. W 127 widoczne płaskie cienie pod obramowaniem, w 145 puste partery pomiędzy salonem a Tatrzańską. W 143-145 ślady pieszych mało wyraźne. W 141 uproszczone tło z kamery technicznej.
- W kolejnej iteracji sprawdzić odblaski szyb w 101 oraz wzdłuż Batorego, przejście śniegu w cień przed progiem w ruchu 080-120, szyby i wyposażenie przedsionka banku w 117-119, 135-136 i 148-149 oraz dach i elewację Targowej 2 w 01, 12, 13 i 150-152. Zmiany opadu porównać w 22 oraz z kamery gracza.
- Analiza par pomiarowych działa poza grą. Funkcję porównującą sprawdzono w silniku JS V8 na dwóch zapisach W z llvmpipe. Testy obejmują także syntetyczne dane 180 klatek i odrzucenie 24 uszkodzonych lub nieporównywalnych par. To sprawdzenie obliczeń, bez pomiaru czasu na sprzęcie użytkownika.

### Wstępne noty niezależnego recenzenta C

Suma 1284/1500. Status niezaliczony. W 000-080 trasy tramwajowej widoczna paralaksa między wagonem i elewacją. Panel sterowania zakrywa lewy dolny narożnik. Próbki co dziesięć kroków nie wystarczą do diagnozy migotania. W 22 włączono opad, pozostałe kamery statyczne pracowały bez opadu. Rozdzielczości 960 × 540 i 768 × 432 w ruchu.

| Kategoria | Ocena | Przykłady |
| --- | ---: | --- |
| Architektura | 91 | 27, 83, 104 i 106-109. Różne wysokości arkad, do sprawdzenia dwie rury na styku sąsiednich budynków. |
| Geometria | 91 | 65-69 i 123-127. Uproszczone wsporniki i mocowanie oznaczenia placu. |
| Materiały | 79 | 87 i 126-127. Podwójne cienie profili, w 110-112 rozciągnięta kora. |
| Światło | 88 | Zbyt równomierne wypełnienie w 71-73, 100, 117 i 129-130. |
| Cienie | 80 | 19 i 30. Zbyt szeroka obwódka na śniegu. |
| Śnieg | 82 | 143-145. Potrzebne czytelniejsze odciski pięty i przodu buta. |
| Nawierzchnie | 86 | 57, 78-79. Rozmyta granica kamienia i pokrywy śniegu. |
| Szyby i odbicia | 82 | 71-73 i 101-102. Słabo widoczne tafle. W 146 ziarniste smugi. |
| Wnętrza | 90 | Powtarzające się mapy biura i grafiki produktów. |
| Tramwaj | 93 | 03, 05 i 14. Mało śladów użytkowania na lakierze i podwoziu. |
| Roślinność | 78 | 92-93 i 110-114. Podobne liście i płatki, regularne kępki wokół pnia. |
| Atmosfera | 92 | 01, 22 i 132-134. Dobre zestawienie barw, jednostajne boczne pierzeje. |
| Naturalność | 82 | 70 i 145. Uproszczone dojścia i sąsiednie ekspozycje. |
| Ograniczenie powtarzalności | 79 | 73, 97, 108, 129-130 i 147. Powtarzające się grafiki i oprawy. |
| Podobieństwo | 91 | 01. Zbieżność głównych linii kadru. Zbyt równe światło okien i mało wyraźne ślady na placu. |
