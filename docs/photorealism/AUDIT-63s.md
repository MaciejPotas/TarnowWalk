# Tarnów Walk 3D | Niezależna ocena C | WIP63s

## Wrażenie przed porównaniem z poprzednią wersją

Przy oglądzie kadru 01 względem „Blue Hour Café Tram in Tarnów.png” największe znaczenie mają dwie różnice. Na prawo od czerwonego wagonu prawie nie widać mokrej nawierzchni ani złotych smug światła na spoinach. Z lewej strony ciemne trójkąty pod tramwajem nie przypominają kontaktu kół z gruntem. Bliski kadr 05 pokazuje ostro wycięte wielokąty o niemal zerowej jasności. Odczyt nieprzetworzonego obrazu 960 × 540 w punkcie (390, 475), liczonym od lewego górnego rogu, to RGB (2, 2, 2). W 5568 pikselach ujęcia 05 żaden kanał RGB nie przekracza 2. To pomiar sygnału, nie dowód konkretnego błędu technicznego.

Cenne są stopniowanie oświetlenia wnętrz, chłodne okna na piętrach i podział wagonu. [Fotografia od strony wejścia](https://www.hotelgaltarnow.pl/images/cafe-tramwaj.jpg) i [drugi widok tramwaju](https://www.trasadlabobasa.pl/image/10525.jpg) potwierdzają ścięte naroża, herb i siódemkę, podwyższony dach ze świetlikami i nieduże podparcie pod obrysem pojazdu. Fotografie nie uzasadniają wysunięcia drabiny podkładów przed czoło widocznego w 03. [Fasada na wprost](https://upload.wikimedia.org/wikipedia/commons/0/0e/Pa%C5%82ac_Sanguszk%C3%B3w_w_Tarnowie_-_1.jpg) potwierdza okno pod balkonem i boczne tralki. Trudno odnaleźć w grze odpowiednik kominów, zmiennych przebarwień cokołu i indywidualnych podziałów poszczególnych otworów.

Oceniłem rzeczywiste kadry Godota w trybie OpenGL Compatibility, llvmpipe 960 × 540, ustawienie wysokie, zimowy zmierzch. Wnioski dotyczą obserwowanych miejsc na tym profilu. Odczyt z obrazów nie zastępuje pomiarów architektury ani testu wydajności na sprzęcie docelowym.

## Wynik

| Kryterium | /100 | Dowód wizualny |
|---|---:|---|
| Zgodność architektoniczna | 70 | 01, 06, 10. Właściwe cechy ryzalitu i podziały środkowej części budynku, numer i herb. W 03 tor wychodzi przed czoło, w 17 witryny mijają się z właściwymi osiami. |
| Szczegółowość geometrii | 60 | 03-07. Świetliki na dachu tramwaju, wnęki, uchwyty, reflektor, tralki. Kanciaste łuki i grube belki pod tralkami, proste budynki przeciwległego narożnika. |
| Realizm materiałów | 49 | 05-07. Rozróżnialne listwy, drewno i przetarcia muru. Lakier ma słabe odbłyski, przy cokole głównie powtarzalne pasy. Rozmyta faktura w 17. |
| Realizm oświetlenia | 60 | 07, 10, 13. Ciepłe światło w witrynach, widoczny zasięg latarni. W 11 i 16 bardzo wyraźny dzienny cień na oliwkowej kamienicy. W 08 prawie nie widać odbitego światła na gruncie. |
| Jakość cieni | 26 | 03, 05, 09. Czarne ostre zęby pod pojazdem. 14-15. Wokół stopni czarny rozmyty pas bez czytelnej struktury nawierzchni. |
| Realizm śniegu | 45 | 08-10, 16. Osad na detalach, odciski i spiętrzenie na krawędzi. Od jednej krawędzi placu do drugiej w 01 prawie ciągła warstwa bez wystarczających przetarć. Ślady w 11 prowadzą pod ławkę. |
| Realizm bruku i nawierzchni | 33 | 01, 08, 16. Zanik pasa mokrych płyt w strefie latarni. 12-13. Widać podziały bruku, ale miejscami giną w czerni. |
| Realizm szyb i odbić | 49 | 03, 05, 10. Rama i zawartość kabiny są czytelne, szkło niemal znika. Słaby zarys odbić u góry. W dalszej zabudowie 11-12 nieprzezroczyste jasne tafle. |
| Jakość wnętrz | 61 | 03, 07, 10, 13. Widać naczynia, półki, oprawy i przedmioty za przednią szybą. Niewiele wariantów układu wyposażenia, bryły książek i wazonów uproszczone. |
| Jakość tramwaju | 69 | 03-05, 14. Detale świetlików, łamane czoło, reflektor, oznaczenie i lampy są rozpoznawalne. Niewiarygodne osadzenie względem szyn i cienia, dość matowa czerwień. |
| Jakość roślinności | 27 | 02, 09. Nieliczne odnogi z ostrymi załamaniami i szeregi kanciastych, niemal dwubarwnych kępek w donicach. |
| Atmosfera sceny | 59 | 01, 02. Czytelny zmierzch i ciepłe okna, lecz bez silniejszej odpowiedzi otoczenia na światło. 11, 12. Białe okna i dzienna plama na końcu placu. |
| Naturalność otoczenia | 39 | 11-13. Ławki, odciski na śniegu i słupki dają skalę. Umiejscowienie śladów i postać na ścianie w 17 psują wrażenie rzeczywistej przestrzeni. |
| Eliminacja proceduralnego wyglądu | 35 | 04, 05, 09. Powtarzalne trójkąty podłoża. 10-13. Podobne układy wystaw, geometryczne pasy na placu, wyraźne granice poziomów szczegółu. |
| Ogólne podobieństwo wizualne | 57 | 01. Zbieżność geometrii kadru i barw okien. Wzorzec przekonuje zmiennością faktury poboczy, przeszkleniami i światłem przechodzącym na mokry grunt. Te cechy są zdecydowanie słabsze w grze, szczególnie w 08 i 16. |

**Werdykt FAIL.** 739 na 1500, średnia 49,27/100, minimum 26, podobieństwo 57. Warunki średniej 95, minimum 90 i podobieństwa 95 nie zostały spełnione. Otwarte P0 i P1 oraz niepełna weryfikacja również wykluczają odbiór.

## Kolejka poprawek i powtórek

P0 oznacza problem krytyczny, P1 istotny. Przyczyny są przypuszczeniami z obserwacji obrazu.

| Priorytet, miejsce | Problem i możliwa przyczyna | Wynik oczekiwany i próba kontrolna |
|---|---|---|
| P0, 03-05, 09, 14-15, podwozie | Czarny zygzak od jednej strony oraz gładka plama od drugiej. Możliwe nałożenie kilku warstw zaciemnienia lub widoczność granic dużych trójkątów pod śniegiem. | Półcień z widoczną powierzchnią pod spodem, najciemniejszy przy styku. Obejść pojazd z obu stron, w 05 i 15 sprawdzić także pod kątem w stronę kół. |
| P0, 01, 08, 11-13, 16, nawierzchnia | Mokre płyty ukryte pod śniegiem, na drugim końcu placu zbyt ciemne. Możliwe przesunięcie maski lub wysokości warstw terenu. | Widoczne mokre płyty pod latarnią z ciepłymi odbiciami poprzecinanymi fugami. Sprawdzić 01 i widok wzdłuż krawędzi 16, następnie przejść do 12. |
| P0, 12, 17, Wałowa | Na fotografii ściany ucięta postać. Wstawione otwory odcinają napisy i rozmijają się z obrysem właściwych ościeży. | Dopasować elewację do płaszczyzn muru, wyodrębnić wejścia i witryny. Przejść wzdłuż ściany, obejrzeć pod kątem prostym i w 17. |
| P1, 03, 08, 09, tramwaj | Wystający odcinek toru sugeruje niedopasowanie długości podpory. Na zdjęciach mieści się pod wagonem. | Przywrócić właściwe podparcie bez utraty widocznych kół i stopni. Obejrzeć każde czoło z przodu i z boku z 0,4 oraz 1,6 m. |
| P1, 02, 11-12, 16, dalsze fasady | Na płaskich bryłach białawe pola i twarde odcięcie żółtej ściany. Możliwe nadmierne uproszczenie detali albo stały cień w teksturze. | Czytelne wnęki i zachowane półtony, zgodny kierunek światła. Podejść pod narożnik z 11 i spojrzeć z powrotem na plac. |
| P1, 06, 07, 10, dawne starostwo | Ciężkie belki, proste cięcia gzymsu, mało szczegółowy cokół i dach. Możliwe uproszczenie profili. | Uzyskać właściwe grubości i naturalne ślady zużycia według zdjęcia. Widok całej pierzei na wprost i skośnie pod balkonem. |
| P1, 03, 05, 10, 13, witryny i lakier | Słaby odblask na kabinie, zbliżone matowe szyby i podobne półki. Możliwe małe zróżnicowanie odbić i powielenie wyposażenia. | Zachować czytelne światło i nadać szybom odblask zależny od kąta. Porównać kąty 0°, 30° i 60° z odległości 2 i 6 m oraz ruch wzdłuż boku. |
| P1, 02, 09, drzewo i donice | Nieliczne gałęzie i powielone płaskie kępki. Możliwe zbyt duże uproszczenie sylwetek i materiału liści. | Widoczne drobne odnogi, zróżnicowanie form, śnieg na roślinach. Potrzebny kadr całego drzewa, rzut na donice z góry i zbliżenie z boku. |
| P1, spacer 090-170 | Pieszy o uproszczonej głowie i sylwetce, ciemny klin widoczny od wewnątrz pod dachem na styku skośnej ściany. Możliwe uproszczenie modelu oraz szczelina na połączeniu elementów. | Sprawdzić sylwetkę i chód przy mijaniu pieszego. Obejrzeć podsufitkę z wnętrza i z boku w świetle lampy. |

## Ruch

Obejrzałem 19 próbek walk-s, 768 × 432 od 000 do 180, co 10 kroków symulacji na trasie o długości 6,73 m. W 000-070 widać drobiny śniegu na tle nieba i ruch przechodnia za pojazdem. Na ziemi na prawo od donicy pozostaje nikła pomarańczowa smuga. W 080-120 po obrocie kamery widać czarne trójkąty pod szynami, potem w 130-180 wzdłuż całego boku. Nawet przy dużym zbliżeniu efekt nie znika. W 140-170 czytelne wyposażenie kawiarni przy szybie, ciemny klin pod sufitem po prawej oraz płaskie wielokątne rośliny. Test wymaga uzupełnienia ciągłym nagraniem z normalną prędkością. Próbki nie pozwalają wykluczyć migotania ani stwierdzić płynności gry.

## Porównanie po wydaniu werdyktu niezależnego

We wszystkich 17 wspólnych ujęciach r i s są zgodne pozycje, obroty, FOV, wymiary oraz pola settings. W 19 próbkach spaceru pozycje i FOV są takie same, natomiast zapis rotation_rad jest różny. Kadry wizualnie pokazują tę samą trasę, bez gwarancji zgodności obrotów na podstawie metadanych.

- **Poprawa lokalna.** W 06, 07 i 10 detale pod oknami i śnieg na gzymsach lepiej rozdzielają płaszczyzny. Parter jest cieplejszy, wnętrze pozostaje czytelne. W 03 i spacerze 140-170 odróżnia się więcej wyposażenia kawiarni.
- **Regresja krytyczna.** W 01, 08 i 16 zamiast zbyt intensywnych odbić w r znikają w s prawie całe płyty chodnika. Na lewym brzegu podwozia w 05 i 09 pojawił się zygzak. Po przeciwnej stronie, 14-15, dawna granica płyt i śniegu ginie w czerni. Liczba pikseli o każdym kanale RGB ≤8 w 05 wzrosła z 52 do 9801, w 14 z 0 do 14 717, w 15 z 0 do 14 002. W spacerze 180 odpowiednio z 100 do 3658. Pomiar potwierdza widoczną utratę szczegółów.
- **Wciąż otwarte.** Ucięta postać i okna w 17, długość toru w 03, płaska odległa zabudowa 11, uproszczone drzewo w 02 i klin w kabinie podczas spaceru. Nie wybierać s jako całościowego następcy r do prezentacji. Zachować zmiany w bryłach i oświetleniu wnętrz, ponownie sprawdzić nawierzchnię i cienie we wszystkich 17 ujęciach oraz na obu bokach tramwaju.

Testy sprzętowego Forward+, wersji Windows, kolizji i wydajności pozostają poza tym werdyktem wizualnym.
