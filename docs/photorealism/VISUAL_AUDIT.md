# Przeglądy niezależne

[Historia wyników i testów](ITERATIONS.md) | [R](AUDIT-63r.md) | [S](AUDIT-63s.md) | [T](AUDIT-63t.md) | [U](AUDIT-63u.md) | [V](AUDIT-63v.md) | [W i lokalna kontrola W3](AUDIT-63w.md) | [X](AUDIT-63x.md) | [Y](AUDIT-63y.md) | [Z](AUDIT-63z.md) | [64a](AUDIT-64a.md) | [64b](AUDIT-64b.md) | [64c](AUDIT-64c.md) | [64d](AUDIT-64d.md) | [64e](AUDIT-64e.md) | [64f](AUDIT-64f.md)

Raporty zawierają uzasadnienia wszystkich 15 ocen, kolejność niezależnej analizy i porównania, priorytet, przypuszczalną przyczynę oraz sposób ponownej weryfikacji. W Q, R i S metadane spaceru zawierają lokalny obrót kamery na uchwycie. Od T jest to obrót w świecie. Do porównań z R i S używać wspólnych pozycji i obrazu. Obroty zapisane dla statycznych kamer od początku dotyczą świata.

# Tarnów Walk 3D | Niezależna ocena C | WIP63q

**Decyzja wizualna FAIL.** W kadrze 01 układ wagonu, donic, latarni i zwieńczenia budynku jest bliski wzorcowi. Poziom wykonania pozostaje nierówny nawet w tym ujęciu. Parter świeci jaskrawą czerwienią, śnieg ma plamistą granatową powierzchnię, a czarne kwatery okienne w głębi wyglądają jak otwory w makiecie. Odchylenie kamery od osi referencyjnej ujawnia znacznie większe różnice.

## Zakres i kryterium

Oglądałem nieprzetworzone ujęcia 01-14 z widoku gry Godot w trybie OpenGL Compatibility, llvmpipe, 960 × 540, profil wysoki, stały zimowy zmierzch. Parametry kamer i renderera zapisuje plik `views.jsonl`. W trakcie przeglądu nie korzystałem z opisu wdrożenia. Podgląd EGL nie jest dowodem ani punktem odniesienia do oceny wersji gry. Ocena dotyczy obrazu na badanym profilu. Pojedyncze piksele i ząbkowanie wymagają dodatkowej kontroli w wyższej rozdzielczości. Nie oceniałem płynności spaceru, zachowania opadu, migotania, sprzętowego Forward+, eksportu Windows ani regresji względem wcześniejszej gry.

Wzorzec artystyczny „Blue Hour Café Tram in Tarnów.png” łączy miękkie, chłodne światło nieba z cieplejszym horyzontem po lewej. Złote lampy zachowują czytelną oprawę, odbite światło pada na mur i śnieg. Ciemne okna mają chłodne refleksy. Śnieg zalega na gzymsach i dachach, ma zagłębienia na pierwszym planie, a bruk dzieli smugi światła spoinami. Czerwony lakier łapie niewielkie odbłyski. Przez szkło widać wyposażenie na różnych głębokościach.

W szczegółach przestrzennych pierwszeństwo mają zdjęcia z Tarnowa. [Widok dawnego starostwa na wprost](https://upload.wikimedia.org/wikipedia/commons/0/0e/Pa%C5%82ac_Sanguszk%C3%B3w_w_Tarnowie_-_1.jpg) pokazuje okno pod środkowym balkonem, bankomat w prawym łuku, trzy osie skrzydła pomiędzy ryzalitami, trójkątny otwór w tympanonie i kominy. [Wagon od strony wejścia](https://www.hotelgaltarnow.pl/images/cafe-tramwaj.jpg) oraz [od przeciwległej strony](https://www.trasadlabobasa.pl/image/10525.jpg) ma płaskie, ścięte narożniki, kremowy pas nad oknami, ciemny dach ze świetlikami, herb oraz numer 7 na boku i czole. [Zdjęcie wnętrza](https://www.busemprzezswiat.pl/wp-content/uploads/2017/12/tramwaj-cafe.jpg) pozwala rozpoznać ławy, małe stoliki i ladę. Fotografie stanowią odniesienie dla widocznych elementów. Nie zastępują inwentaryzacji ani pomiarów placu.

## Ocena obrazu w grze

| Kryterium | /100 | Uzasadnienie i numer kadru |
|---|---:|---|
| Zgodność architektoniczna | 61 | 01, 06, 10. Dobrze rozpoznawalny szczyt, obramowania i trzy osie lewego skrzydła. Pod balkonem otwór wygląda jak drzwi sięgające posadzki. Uproszczone dachy. Brakuje potwierdzenia położenia pozostałych pierzei. |
| Szczegółowość geometrii | 52 | 06-07. Głębokie okna i balkon, ale schodkowe łuki, przekroje gzymsów jak stos płyt, płaskie dekoracje. W 11-12 główne bryły po drugiej stronie ulicy prawie pozbawione detalu. |
| Realizm materiałów | 40 | 05-07. Podział paneli lakieru widoczny, jego faktura jednolicie ziarnista. Na glifach poziome smugi. Ostry przeskok od plamistej elewacji do gładkich prostokątów kamienia. |
| Realizm oświetlenia | 44 | 01, 10-11. Latarnia rozjaśnia ścianę i grunt. W witrynach nasycona czerwień, w bocznej ulicy jaskrawa żółta ściana z granicą światła jak przy pełnym słońcu. |
| Jakość cieni | 32 | 03, 08, 11, 14. Znikomy styk pod stopniami i torem, słabe oparcie ławki na bruku, twardy uskok cienia na żółtej kamienicy. |
| Realizm śniegu | 31 | 08-09, 14. Widoczny bieżnik butów, lecz bez przekonującego zagłębienia. Niebieskie plamy dominują nad reliefem. Zygzak dużych trójkątów pod tramwajem. |
| Realizm bruku i nawierzchni | 43 | 08-09, 11. Spoiny przerywają refleksy, ale kamienie tworzą powtarzalny dywan. Efekt wilgoci urywa się przy prostych granicach. |
| Realizm szyb i odbić | 35 | 03-05, 10. Czoło wagonu z dwiema płaskimi szarymi płytami, prawie czarne nieoświetlone okna. Przez bok wagonu widać elewację, trudno oddzielić transmisję od odbić. |
| Jakość wnętrz | 39 | 07, 10, 13-14. Kilka poziomów oświetlenia i przedmioty w wagonie. Za oknami parteru kule na jednolitym czerwonym tle, bardzo podobne sylwetki stołów, powielone rośliny. |
| Jakość tramwaju | 55 | 03-05, 14. Proporcje rozpoznawalne, numer 7 widoczny na czole, są listwy i lampki. Reflektor jak płaski dysk, podwozie schowane w jednolitym pasie. Na boku szyld zamiast herbu i numeru. |
| Jakość roślinności | 26 | 02, 09, 13. Z lewej strony placu łamane pręty zamiast rozgałęzień. W skrzynkach ostre, prawie identyczne kępki. Ocena tylko widocznych fragmentów. |
| Atmosfera sceny | 48 | 01, 02, 11. Czytelny niebieski zmierzch i ciepłe punkty, rozciągnięte chmury, niespójny kontrast odległych kamienic i bardzo nasycona czerwień parteru. Wyłączony ruch opadu poza oceną. |
| Naturalność otoczenia | 36 | 11-13. Widoczne ławki i słupki, lecz bez osadu na poziomych detalach. Po lewej 12 postać wygląda jak część fotografii sklepu. |
| Eliminacja proceduralnego wyglądu | 28 | 09, 11, 13. Powtórzenia odcisków, wyposażenia czterech sąsiednich witryn i całych osi okiennych na fasadach. |
| Ogólne podobieństwo wizualne | 47 | 01. Bardzo zbliżona kompozycja. W stosunku do wzorca brak gradacji ciepłych i chłodnych półtonów, światła odbitego w szkle, nieregularności w śniegu oraz detalu w ciemnych partiach. 02 i 11-14 potwierdzają utratę wiarygodności poza głównym kadrem. |

Suma 617 na 1500, **średnia 41,13/100**, minimum 26, podobieństwo 47. Wszystkie 15 kategorii poniżej 90. Wymagania to średnia co najmniej 95, minimum 90, podobieństwo co najmniej 95, pełna weryfikacja, brak regresji oraz zamknięcie problemów krytycznych i istotnych. Wyniki nie uzasadniają odbioru.

## Usterki i wymagania do powtórki

P0 oznacza problem krytyczny, P1 istotny. Przyczyny to hipotezy postawione na podstawie obrazu. Każdy punkt pozostaje otwarty.

| Priorytet, miejsce | Co widać i czego brakuje | Możliwa przyczyna | Oczekiwany efekt i test |
|---|---|---|---|
| P0, 07, 10, 13, witryny | Jaskrawe czerwone ściany, jasne kule, sylwetki mebli zlewają się z tłem. We wzorcu widać lampy, półki i dalszy plan. | Zbyt silna i nasycona emisja lokalna, mało światła pośredniego, identyczne wyposażenie. | Zachować oprawy, drewno i cienie za szybą, różne plany i funkcje kolejnych lokali. Powtórzyć 07, 10, 13 oraz ruch równoległy przy parterze z 2 i 6 m. |
| P0, 03-05, 10, przeszklenia | Szare płyty czoła i czarne kwatery bez refleksu nieba. Brak optycznego rozdziału szkła i głębi. | Jednolity materiał lub przesłona, ograniczenia odbić na danym profilu. | Rozróżnialna szyba, rama i wnętrze albo rzeczywisty panel dekoracyjny. Sprawdzić ujęcie prostopadłe, obrót do 60° i przejście wokół obu końców. |
| P0, 08-09, 12, 14, śnieg | Pod wagonem odsłonięte trójkąty, poza nim plamy i ostre szwy. Odciski wyglądają jak nadruki. Brak zmiennej akumulacji znanej ze wzorca. | Zbyt rzadka siatka lub przecięcie powierzchni, mała zmienność wysokości, nadmiar kontrastu barwy. | Ciągłe miękkie brzegi, nierówne zagłębienia i spiętrzenia przy donicach, szynach i krawężnikach. Powtórzyć wskazane kadry, spojrzeć z poziomu butów i przejść przez granicę zasypania. |
| P0, 03, 08, 11, 14, kontakt i światło | Koniec toru i schodki wyglądają na zawieszone, brak cienia pod ławką. Żółta kamienica ma ostrą granicę światła dziennego, chociaż wzorzec pokazuje miękkie niebo. | Nieciągłe podparcie lub niewystarczający cień kontaktowy, za silna składowa kierunkowa. | Czytelny styk i półcień pod obiektami, spójny zmierzch na całym placu. Sprawdzić nisko z boku toru i zza wagonu, następnie 11 i 14 przy stałej ekspozycji. |
| P1, 08-09, 11, nawierzchnia | Prosty pas powtarzalnej kostki, połysk skupiony w wąskich smugach. Brak kałuż o zmiennym zasięgu. | Równomierna siatka i szorstkość, wspólne granice śniegu oraz zwilżenia. | Nieregularny rozkład śniegu, wilgoci i odbić w zagłębieniach. Porównać 08-09 z widokiem równoległym do spoin i przesunięciem o metr. |
| P1, 01, 06-07, 10, fasada | Środkowy otwór zbyt wysoki względem fotografii, białe krawędzie, smugi na glifach, tępe gzymsy, brak wyraźnej pokrywy dachu. | Uproszczone przekroje i mapowanie powierzchni bocznych, możliwe powielenie błędu koncepcji. | Odtworzyć podziały okien, cokoły i profil detali według fotografii. Sprawdzić też pełny widok na wprost oraz zbliżenie glifów i balkonu z obu stron. |
| P1, 03-05, 14, konstrukcja wagonu | Podwozie jak ciemny pas, dysk zamiast oszklonego reflektora, odmienny szyld oraz uproszczone nadoknie i dach. | Uproszczenia bryły i oznaczenia wzorowane na obrazie koncepcyjnym. | Zachować prawdziwe ścięte narożniki, numer na czole. Przywrócić charakterystyczne detale boku i wejścia. Powtórzyć obie strony i zbliżenie reflektora z odległości 1,5 m. |
| P1, 02-03, 11-13, obrzeża | Gładkie kamienice obok rozmytej fotografii sklepu z postacią. Wzdłuż Krakowskiej w głębi zostają jasne kontury. We wzorcu plany stopniowo tracą kontrast. | Nierówny poziom szczegółu, cień i postać utrwalone w obrazie elewacji, redukcja szczegółów w oddali. | Spójny materiał i przestrzenne witryny bez utrwalonych przechodniów. Sprawdzić obie ulice w ruchu, zbliżając się do tych samych witryn. |
| P1, 02, 09, 13, roślinność | Nieliczne odnogi i kanciaste kwiaty. Niemal takie same rośliny również za drzwiami. | Jeden szablon i mało wariantów. | Drobne odgałęzienia, czytelne kępki, śnieg na liściach i odrębne aranżacje. Dodać kadr z całym drzewem na tle nieba i widok donic z góry. |
| P1, 01-02, 11, niebo i krawędzie | Smugi chmur zbiegają się promieniście. Na cienkich detalach ostre schodki. | Projekcja nieba i rozdzielczość próbki, potencjalny brak wygładzania. | Zróżnicowana struktura chmur, barwa bliżej horyzontu, stabilne kontury. Powtórzyć 01 w 960 × 540 oraz wyższej rozdzielczości i nagrać obrót o 180° z aktywnym opadem. |

Przy kolejnej ocenie zachować 14 pozycji i ustawień. Dodać przejście wzdłuż szyn oraz widok z niskiego punktu po drugiej stronie wagonu. Sprawdzić, czy ograniczenie czerwieni nie wygasza wnętrz wagonu, czy mniejszy kontrast śniegu nie usuwa czytelności śladów i czy zniknięcie trójkątów pod podwoziem utrzymuje się poza kadrem 14.

## [WIP64g](AUDIT-64g.md)

C odrzucił wersję po 37 kadrach i obu spacerach. 1109/1500. Najniższa ocena 63, podobieństwo 80. W próbkach HD bez opadów na Katedralnej widać drobne ramy pod ostrym kątem. Nie ma rozstrzygnięcia co powoduje przeskoki na laptopie.

## [WIP64h](AUDIT-64h.md)

C odrzucił wersję po 39 kadrach i obu spacerach. 1116/1500. Minimum 65, podobieństwo 82. W trzech sąsiednich wycinkach szyb wagonu mediana jasności wynosi 93, 116 i 102, we wzorcu 56, 60 i 64. Na bruku 74 wobec 85. Oceniać zmiany lokalnie bez globalnej korekcji ekspozycji.

## [WIP64i](AUDIT-64i.md)

42 kadry, 38 próbek spaceru. FAIL, 1125/1500. Minimum 65, podobieństwo 82. Boczna ściana przecina przeszklenie, niedostateczne cienie przy meblach i na stopie latarni. Na 17 wspólnych ujęciach brak zmian pikseli.

## WIP64j, pomiar częściowy

W 01 mediana Y' w trzech szybach 46,11 / 62,64 / 53,58. Wzorzec 56,21 / 59,56 / 64,33. Średni błąd bezwzględny tych trzech próbek zmniejszył się z 43,4 do 8,0 poziomów. Na fragmencie bruku pozostaje 74,40 wobec 85,44. Miarą nie ocenia się geometrii, kolorystyki ani ruchu. Prostokąty wzorca i gry mają różne rozmiary i odpowiadają sobie jedynie w przybliżeniu.

W 21 C zmierzył pod stopą latarni Y' 197 wobec 220 na wcześniejszym obrazie. W obszarach bocznych 227 i 225. W 14 nadal czytelne lampy i sprzęty na ciemnym tle. Jest to przegląd częściowy.

## WIP64j po pełnej ocenie C

[Recenzja i pomiary](AUDIT-64j.md). Średnia 76,87, minimum 68, podobieństwo 80. Mimo poprawy kontaktu latarni z podłożem i lepszego dopasowania mediany jasności szyb w 01, w 05, 13 i 14 giną szczegóły skrajnych okien. W 43 nowa kamera pokazała kliny przy progu i rysy na suficie. Brak danych pozwalających ustalić datę ich powstania. Oceniono 45 widoków i 38 próbek ruchu. Werdykt FAIL.

## 2026-12-28 | WIP64k i WIP64l

[WIP64k](AUDIT-64k.md) uzyskał 77,40/100 przy wymaganych 95, minimum 68 i podobieństwo 81. 15 porównywalnych kamer i 19 próbek bocznej trasy względem 64j. W 43 skoki jasności sufitu powyżej 50 poziomów Y′ spadły ze 146, 127 i 88 do zera w trzech polach. W 29 mediany pod przednimi nogami krzesła zmieniły się ze 102 i 101 na 77 i 79. W 01 brak zmiany. W 64l na 52 można przeczytać obie karty, na 53 sprawdzić styk śniegu ze ścianą, a w 50 i 51 widać kolejne ubytki przy innej elewacji.

Zrzuty pochodzą z Viewport. Na potrzeby szybszej rejestracji nieruchomych kamer bez TAA użyto jednego rysowania zamiast trzech. Na 64j w kontrolnych ujęciach 01 oraz 13 otrzymano identyczne pliki PNG w obu procedurach. Zachowano trzy rysowania dla 22 z opadem. Czas rysowania ze zrzutem nie jest pomiarem wydajności laptopa. Metadane, wyniki i werdykty są w [stanie prac](STATUS.md).

## WIP64m | 28.12.2026

[WIP64l](AUDIT-64l.md) zakończyła się oceną 77,60. W 53 zniknęły ubytki przy restauracji. W 52 gablota ma już czytelne karty. Nie udało się usunąć 11 pikseli oderwanego elementu nad rośliną w 29.

W 64m średnia po sprostowaniu oceny architektury wynosi 77,80, minimum 68, podobieństwo 81. W 50 i 51 śnieg pokrywa płytki, potwierdzają to 59 i 60. Na 50 pozostała ostra ukośna krawędź cienia, na 56 i 57 pasy przy granicy kamieni. W 01 poprawka nie zmieniła kolorów ani światła. Porównanie kadrów 01, 13, 22, 44, 49, 50, 51 w 64l oraz 64m z progiem zmiany >2 jednostek w co najmniej jednym kanale dało 0, 80, 0, 0, 648, 3494 i 4322 zmienionych pikseli.

Sprostowanie do oceny 64l. Na [zbliżeniu](https://s.inyourpocket.com/img/background/5650-800x1024.jpg) piony rur oddzielają oba ostatnie okna Targowej od dekoracji pałacu. [Pełna elewacja](https://www.hotelgaltarnow.pl/images/cafe-tramwaj.jpg) i [druga perspektywa](https://mir-s3-cdn-cf.behance.net/project_modules/max_1200/198caf27742283.5636a015e23f6.png) potwierdzają kolejność od lewej. Trójkąt, łuk, trójkąt, łuk, trójkąt, gzyms prosty. Zachować formę skrajnego gzymsu.

## WIP64n | 28.12.2026

[Raport C](AUDIT-64n.md). FAIL, 78,13/100, minimum 69, podobieństwo 83. 70 widoków i 57 próbek ruchu, w tym 10 nowych kamer bez odpowiednika w poprzedniej wersji.

W ujęciu 01 mediany RGB nieba po lewej zmieniły się z 107/124/163 w M do 113/127/163 przy 115/128/161 we wzorcu. Śnieg z 118/135/173 przez próbę 121/140/176 do 110/130/166 przy celu 111/130/165. Mediany Y′ w trzech oknach wagonu z 43,6/64,8/54,6 przez 52,2/69,1/64,4 do 55,4/62,0/62,4 przy 56/60/64. W prawej szybie p95 wynosi jednak 135 przy 114. Okno pałacu 91,9 przy 105, bruk 74,4 przy 85. Te próbki opisują miejscową jasność, nie są miarą realizmu.

Zmalały skoki luminancji w 50, 56 i 57. Widoczne pogorszenia w 30 i 03. Testy po trasach nie mierzą stabilności czasowej Forward+ ani pracy obu GPU.

## WIP64o | 28.12.2026

[Raport C](AUDIT-64o.md). Ocena negatywna. 70 widoków i 57 próbek ruchu. Podczas pracy nad następną wersją dołożono 3 ujęcia kontrolne tej samej wersji przy Batorego, nieuwzględnione w punktacji.

Mediana Y′ w pierwszym oknie pałacu w 01 wynosiła 91,9 w N, w pierwszej próbie 117,2 i po korekcie 104,2 przy 105,3 we wzorcu. Percentyle 5 i 95 to 67 i 184 przy 32 i 170, nadal brakuje cieni. W 67 na etapie strojenia przy prawej podstawie łuku na obszarze 26 × 23 od (595,475) liczba pikseli o luminancji co najmniej 72 spadła z 534 do zera. W 36 mały klin z lewej zniknął. W 10 i 15 pod kątem widać więcej pustej ściany. Różne trasy oraz godziny nie zastąpią próby na GPU docelowego laptopa.

## WIP64p | 28.12.2026

[Raport C](AUDIT-64p.md). 73 widoki i 57 próbek ruchu. Podczas pracy nad następną wersją dodano osobno widoki 74-87 z tego samego PCK.

W 01 percentyl 95 luminancji Y′ dla wycinków szyb od lewej wynosił w O 105/153/135, po pierwszej zmianie 105/130/127, po korekcie 105/129/117. Mediany w P 55/62/62. W drodze do tramwaju w 150 i 160 ekspres wyraźnie widoczny, w 170 zasłaniany przez słupek.

W 30 w dziewięciu kolejnych punktach od (20,521) do (100,505) różnica między średnią pionowych sąsiadów a środkiem wynosiła od 17,3 do 32,5 w O. W P maksymalna różnica bezwzględna spadła do 2,5. W 12 pozostała krawędź przy ławce. W 73 cienkie podpory przecinają osłonę i wymagają poprawy.

## WIP64q | 28.12.2026

Porównanie z P w 960 × 540. W 10 pod kątem na obszarze x=792..818, y=357..421 mediana Y′ spadła ze 189 do 91, odchylenie wzrosło z 22 do 47. W 01 pierwsza witryna pałacu zachowuje medianę 105 wobec 104 w P. Słaby kontrast cieni i powtarzalność pozostają widoczne na kolejnych szybach. W 15 nad bramą przy x=108, y=203 i 204 wartości 28/113 zastąpiono 37/37. W 33 przy x=327, y=472 i 473 dawny uskok 125/47 wynosi teraz 49/46. Dalsza krawędź sklepu w 76 i śnieg obok Efesu w 89 nadal wymagają osobnego dopasowania.

W górnej lewej części 01 mediana RGB zmieniła się z 94/117/164 na 91/116/160, we wzorcu 81/109/150 przy tym samym znormalizowanym wycinku. Po prawej niebo jest zbyt jasne. W 22 w strefie y=180..399 liczba pikseli jaśniejszych od 01 o ponad 95 poziomów średniej kanałów spadła ze 160 do 25. To pomiar kontrastu na jednej klatce, ruch wymaga oddzielnej oceny. [Pełna niezależna ocena](AUDIT-64q.md).

## WIP64r | 28.12.2026

Kadry 76, 89 i 91 potwierdzają usunięcie ostrych trójkątów przy ścianach. W 88-91 widać odrębne stoliki i blat, lecz słabszy odblask na szybie. W 01 obszar do y=364 nie zmienił się. Na trasie Batorego wszystkie 19 obrazów jest identycznych z Q. Zwiększenie ilości śniegu na różach uwydatniło kanciaste krawędzie. W 92 w wycinku 380,100 do 730,250 przy Y′ powyżej 150 liczba pikseli wzrosła z 3376 do 6240. To nadal wymaga pracy nad krzywizną i oświetleniem. W 30 widoczny drobny odsłonięty fragment obrzeża. [Pełna niezależna ocena](AUDIT-64r.md).

W 94-96 i 104-105 sprawdzono wysokość półkoli w bramach po obu stronach pałacu. W 97-99 przez szybę drugiego gabinetu widać dużą jasną płaszczyznę. W 100-103 sklep ma płaskie ekrany, pustą ścianę i uchwyt wizualnie oderwany od drzwi. Te dodatkowe ujęcia są bazą następnego porównania.

## WIP64s | 28.12.2026

[Niezależna ocena S](AUDIT-64s.md) przed porównaniem z R nie osiąga wymaganych progów. W parze R i S boczne wjazdy mają właściwsze proporcje, w 01 widać więcej detali wnętrza, a 100-103 pokazują różne urządzenia i okucia. Nie przyjęto tych zmian jako nowego wzorca dla całości.

Regresje lokalne obejmują 40 jasnych pikseli powyżej Y′ 150 na parapecie w 23, spadek kontrastu mapy w 97 i mniejsze napisy w 104. Zachowano R jako punkt porównania. Na potrzeby następnej próby wykonano 11 nowych widoków S. W 106-109 można sprawdzić środkowe arkady i spód balkonu, w 110-112 styk obrzeża lipy ze śniegiem, w 113-114 roślinność pod kątem i w 115-116 ościeże Efesu.

## WIP64t | 28.12.2026

[Niezależna ocena T](AUDIT-64t.md) dotyczy 116 kamer i 57 próbek ruchu. Powtórzenie ujęcia 87 po wznowieniu renderowania dało identyczny obraz. W 106 i 109 zniknął jasny prześwit pod balkonem. W 27 na skrajach cokołu przy x=355 i 602 średnia zielonego kanału na wysokości y=400-449 spadła z 55 i 50 w pierwszej próbie do 27 i 24 w kolejnej.

Kontrola S i T w 960 × 540. W 23 w obszarze (102,407)-(168,423) liczba pikseli o Y′ powyżej 150 spadła z 40 do 0, w 97 odchylenie Y′ w obszarze (485,219)-(535,281) wzrosło z 7,23 do 16,55. W 30 w punkcie (475,459) odsłonięty kamień RGB 76,77,90 przykrył śnieg RGB 105,122,147. W 92 w wycinku (380,100)-(730,250) z 6240 jasnych pikseli powyżej 150 zostało 2805. W 91 w prawej szybie, (650,107)-(793,371), ten sam próg przekroczyło 3401 pikseli zamiast 979. Są to miary lokalnych zmian, nie oceny realizmu.

## WIP64u | 28.12.2026

[Niezależna ocena U](AUDIT-64u.md) obejmuje 125 kamer i trzy trasy po 19 próbek. Poprawa podparcia progu, czytelności napisu i szczegółów przedsionka. W 121 pod ostatnim stopniem w polu (291,338,620,347) mediana Y′ wzrosła z 32,5 do 100,8. W 123 szerokość napisu zwiększyła się z 259 do 326 pikseli. Pierwsze piętro Targowej wciąż ma za jasne okna. W 124 widać śnieg za cienką ścianą kamienicy. W 69 trzeba sprawdzić, czy poprawa styku schodów z chodnikiem nie zatarła fug w bocznej okładzinie. Pomiary lokalne nie zastępują oceny całej sceny.

## WIP64v | 28.12.2026

[Niezależna ocena V](AUDIT-64v.md) obejmuje 134 kamery i trzy trasy po 19 próbek. W 01 mediana Y′ w polach nieba z lewej, w środku i z prawej zmieniła się ze 113,5 / 110,5 / 115,4 na 105,7 / 107,9 / 97,7. We wzorcu to 108,1 / 113,1 / 91,5. Pozostał turkusowy odcień chmur. Próg najjaśniejszych 5% okien piętra za tramwajem spadł ze 171 do 122 przy 120 we wzorcu. W 116 uchwyt i szkło mają mediany 59,8 oraz 161,8 wobec 113,0 i 161,9 w U. Zniknął prześwit przy cokole w 124, ale w 125 ściana przecina jasną listwę. Trzeba przywrócić ciągłość profilu.

Test ruchu względem U potwierdził identyczne pozycje, kąty, podparcie i odległość w każdej z 57 próbek. Jest to kontrola toru, nie płynności obrazu. Plik syntetycznego testu rejestratora miał 48 klatek MJPEG, 640 × 360, 2 s według ffprobe. Nagranie na urządzeniu użytkownika jest nadal potrzebne do oceny migotania.

## WIP64w | 28.12.2026

[Niezależna ocena W](AUDIT-64w.md) obejmuje 139 kamer i 57 próbek ruchu. W kadrze 69 w wycinku (670,94,825,317) odchylenie Y′ bocznej ścianki wróciło z 1,7 do 6,4 po odtworzeniu spoin. Widoczność uchwytów i oparcia dolnej krawędzi zweryfikowano też w 137-139. W 105 i 125 jasna listwa jest ciągła, w 124 nie ma prześwitu za tynkiem.

Wykonano dodatkowe cztery sprawdzenia obrazu restauracji. Przewód był widoczny w 29/29 punktach, trzy odcienie obrusów można rozróżnić w pięciu ostatnich próbkach spaceru wzdłuż Batorego. W 130 część stołów nadal przesłaniają słupki. Powtarzalność torów potwierdzono przez porównanie 57 pozycji, obrotów i odległości z V. Podparcie we wszystkich próbkach. Test rejestratora zapisał plik MJPEG 640 × 360, 48 klatek w 2 s. Ta próba syntetyczna nie mierzy płynności gry.

## WIP64x | ocena w toku

[Noty i obserwacje C](ITERATIONS.md). Wstępnie 1284/1500. Objęto 147 widoków w 960 × 540 i próbki podejścia do tramwaju 000-080 w 768 × 432. Przy zmianie położenia zachowana paralaksa wagonu względem elewacji. Nie można z tych próbek potwierdzić ciągłości obrazu między klatkami, wydajności GPU ani braku regresji na pozostałych trasach. Nie wydano pozytywnego odbioru.
