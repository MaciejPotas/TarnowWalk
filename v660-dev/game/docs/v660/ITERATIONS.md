## AT - zamknięcie kontroli budynków

Pierwotny kod lokalny 30ce070. SHA-256 pakietu AT wynosi 557f6dd77ce946ffd59cd6f572e7d46ff29211822d88c5e9d8b10fdff23d212f. Weryfikacja 4925 standardowych ujęć, 91 dodatkowych i 21 z testu uruchomienia. Zachowano trzy niezależne oceny per sektor oraz rozdzielne uzasadnienia odbioru. Osiem prób silnika, 74 testy narzędzi oraz 6 testów floty. Nowy tryb łączony przeszedł testy harmonogramu, kompletności, wznowienia podziału i odrzucania błędnych danych. Zdjęcia AT pochodzą jeszcze z osobnych uruchomień. Odtworzenie raportu wymaga zachowanych lokalnych kadrów i pomiarów AT.

    python -B game/qa/progress.py AT RynekAT sectorFixAT sectorCenterAT sectorCathedralAT sectorKrakowskaAT sectorAdditionalAT sectorBemaAT sectorRest01AT sectorRest02AT sectorRest03AT sectorRest04AT sectorRest05AT sectorRest06AT sectorRest07AT sectorRest08AT sectorRest09AT sectorRest10AT

- Katedralna 2 (D88A) - pięć osi od placu, dwa szerokie balkony, osobny krótki balkon i siedem otworów od ulicy. 18 pomiarów przy progach. Katedralna 3 (D772) - sześć osi, romby, kraty oraz zamknięcie przerwy pod okapem od podwórza. 25 pomiarów. [Plac](https://tarnow.pl/var/ezwebin_site/storage/images/4/1/8/8/1248814-2-pol-PL/PlacKazimierza-koniecremontu.jpg) i [ulica](https://tarnow.pl/var/ezwebin_site/storage/images/7/5/1/9/1289157-1-pol-PL/zImage4.jpg).
- Katedralna 4 (D88B) - trzy łuki i wejście we wnęce na krótkiej ścianie ku Wałowej. Profil sprawdzony w 42 punktach. Nakładające się litery EFES wymagają poprawy. [Widok od Wałowej](https://commons.wikimedia.org/wiki/File:Ulica_Wa%C5%82owa_w_Tarnowie_(2021).jpg).
- Głowackiego 10-14 (E01B) - obie pary drzwi wysokie na 2,199 m, poprawione daszki, 48 pomiarów na sześciu podejściach. Zbocze częściowo przysłania stopnie.
- [Kaczkowskiego 6](https://commons.wikimedia.org/wiki/File:Tarnow_kamienica_Kaczkowskiego_6.jpg) - odbiór narożnika z dwiema półokrągłymi płytami balkonowymi i układem pięciu i czterech osi. Bema 17 (0EFC) pozostaje przybliżeniem, zdjęcie pokazuje fragment.
- Nowe witryny przy Oskarze (E86F) i bank na narożniku Krakowskiej 11 (DDD5). Pozostają do sprawdzenia wysokość otworu i stopień przy niskim brzegu. Poprawiono widoki m.in. dla 1242 i odpowiednika Wałowej 21. Nie przenoszono ocen ze starych zdjęć.
- Wariant po scaleniu z kamerą wheel01 i podświetleniem zegarów C04 ma SHA-256 db6b6d1f63fe1be72b1a4eaed385541cc20f9a448c17a2eef67880eb46c54ccc. Osobny wariant kontrolny odtwarza bajt w bajt pakiet AT. Poprawki AU3 nie wchodzą do żadnego z tych pakietów.

## AS - pomiar po zmianach fasad

Kod 9bb4d45. SHA-256 98dfcf11d35e1d41c15aba56c5ad7e2b8a8bd72d866ff0b23fc57c06afb18af3. 17 sektorów, 4925 ujęć podstawowych, 91 dodatkowych i 21 kontrolnych. 8357 pomiarów gruntu i 3265 prób ruchu. Oceny na podstawie renderów, w części na miniaturach. Wynik wszystkich trzech kontroli i uzasadnienia znajdują się w CSV poszczególnych sektorów. Weryfikacja z gotowych danych w katalogu TW660

    python -B game/qa/progress.py AS RynekAS sectorFixAS sectorCenterAS sectorCathedralAS sectorKrakowskaAS sectorAdditionalAS sectorBemaAS sectorRest01AS sectorRest02AS sectorRest03AS sectorRest04AS sectorRest05AS sectorRest06AS sectorRest07AS sectorRest08AS sectorRest09AS sectorRest10AS

Rynek 3 otrzymał korektę filaru nad wystającym cokołem. Sprawdzono 16 punktów. Na Wałowej 4 dwa trójkąty pełnej ściany zastąpiło osiem otaczających wnękę z cofniętym wejściem i szyldami. Sprawdzono 24 przekroje. W seminarium dodano 57 przeszkleń na załamaniach rotundy. Poprawiono kraty Biblos, wieżyczkę i portal Kociego Zamku, parter Bernardyńskiej 4 oraz ujęcia m.in. DD4F i D4D1. Nie zweryfikowano całości Bernardyńskiej ze zdjęcia fragmentu.

Urszulańska 27 ma cztery osie, 15 otworów i trzy balkony. Przy twL05 skorygowano osiem osi na podstawie fotografii Centropy. Z Krakowskiej 14 zniknęły zdublowane otwory i balkony. Widoczny na zdjęciu fragment nie wystarcza do pełnego odbioru. Na Głowackiego 10-14 układ dwóch klatek i 11 poziomów oparto na modelu i rejestrze, układ okien i balkonów jest roboczy. E01B wymaga korekty posadowienia. Szczegóły i odnośniki do zdjęć w architecture-*AS.csv.

Dla sześciu lokalnych wyciągów mapy otrzymano 204 propozycje przypisania adresu. Odrzucono pięć wcześniejszych dopasowań po sprzecznościach w numeracji. Propozycje i konflikty są rozdzielone w osm_address_candidates.csv oraz osm_address_conflicts.csv. Propozycja adresu nie oznacza potwierdzenia wyglądu.

Zapis ujęć korzysta ze wspólnej kopii gry. Archiwa kolejnych wersji PCK są lokalnymi deltami względem niezmienionej bazy. Do sprawdzenia użyć polecenia python -B game/qa/pack_delta.py verify AS. Sprawdzanie wpisu Bernardynska wymaga osobnego rekordu tablicy, dzięki czemu wpis dla numeru 4 nie zastępuje testu całej ulicy.

## AR - pełny audyt 17 sektorów

Dla wszystkich 720 pozostałych pozycji sprawdzono SHA-256, nazwy identyfikatorów, pięć kadrów w 1920x1080 i Forward+, a także logi testów. Dwie pary D706 z osm-213811614 oraz 128D z osm-221182618 opisują po jednym budynku. Dla każdej pozycji zachowano oddzielny pomiar i dowód.

Odtworzenie raportu z już wykonanych pomiarów

    python -B game/qa/progress.py AR RynekAR sectorFixAR sectorCenterAR sectorCathedralAR sectorKrakowskaAR sectorAdditionalAR sectorBemaAR sectorRest01AR sectorRest02AR sectorRest03AR sectorRest04AR sectorRest05AR sectorRest06AR sectorRest07AR sectorRest08AR sectorRest09AR sectorRest10AR

Zdjęcia dla 128D i 128C oraz brak podstaw do balkonów przy 128E https://commons.wikimedia.org/wiki/File:Tarnow_Krakowska_03.jpg . Fotografia podważająca poprzedni odbiór twL05 https://audiowalks.centropa.org/pl/stacja/9-lwowska-street-7-madritsch/ . Referencje pozostałych budynków w plikach architecture-*.csv. Dla Rest01-10 brakujące dowody wyszczególniono w plikach braki-architektura-*.csv.

## AR - Plac Katedralny, Bema i seminarium

Usunięto dwie stare płaszczyzny kolizji. Narożnik D717 i D718 potwierdzony 380 pomiarami i 19 pustymi próbami na starej linii. Lico księgarni potwierdzone 190 razy. Na Bema 18 ciemna brama z domofonem według https://pahatar.wixsite.com/patrykhajdo/kopia-miejsce-i-kontakt . Położenie niepotwierdzone. D4D1 fryz ze zdjęcia Bema 14. DDB9 otrzymał 13 szczytów i stolarkę na 22 płaszczyznach w oparciu o wcześniej zmierzoną bryłę, zdjęcie RDN i https://www.wsd.tarnow.pl/seminarium/aktualnosci-art/451-zakonczenie-jubileuszu-200-lecia-seminarium . Sprawdzono 63 testy jednostkowe, osiem prób w silniku i zgodność odtworzonego pakietu. Polecenia kontroli z katalogu TW660

    python -B game/qa/buildings.py AR 1798560073293029900 56 91 1798560105317698300 1798560135544057700 1798560166282295300 1798560043059040600 1798560013136732700 1798559986671540400 1798559963021196900
    python -B game/qa/progress.py AR RynekAR sectorFixAR sectorCenterAR sectorCathedralAR sectorKrakowskaAR sectorAdditionalAR sectorBemaAR

Po przygotowaniu wszystkich zdjęć należy dopisać sektory sectorRest01AR do sectorRest10AR. Każdy po 72 identyfikatory według select("remaining", start, 72) z district.py, start od 0 do 648 co 72. Podczas renderowania tych sektorów użyto parametru --only i każdy ma view-0000.jsonl.

## AQ - Bema i Brodzińskiego

D277. Witryna porównana z https://www.bema20.pl/o-nas/ oraz Bema20-z-zewnatrz-1024x683.jpg, środkowe przęsło jest założeniem. CEA4. Oś wejścia na styku z nr 14 wg https://commons.wikimedia.org/wiki/File:Tarnow_kamienica_Bema_14.jpg. D64C. Przyziemie z łukami, medaliony i balkony na dwóch piętrach wg https://commons.wikimedia.org/wiki/File:Tarnow_kamienica_Walowa_24.jpg. Pozycję niższego balkonu należy jeszcze sprawdzić. D718. Wnęki i latarnie od placu wg https://commons.wikimedia.org/wiki/File:Kamienica_przy_placu_Katedralnym_6_w_Tarnowie_-_4.jpg oraz zdjęcia 2. D6B6. Przesunięto numer 5 na filar, poprawiono konsole nad bocznymi wejściami i podziały bramy.

W sectorBema liczba widoków w odległości poniżej 1,2 m od obrysu spadła z 75 do 59. Usunięta para identycznych pozycji D933. Wykryto niewidzialną przeszkodę D718[8] 0,521 m przed środkiem elewacji. Osiem prób technicznych, 59 testów jednostkowych. Odbiory Rynek 36, poprawki 41, centrum 12, katedra 8, Krakowska 10, dodatkowa 19, Bema 2. Zachowywać eksport jako przyrost przez pack_delta.py. Próby korzystają z jednego tymczasowego katalogu plików wykonywalnych, oddzielnego od gry.

## AN - Kopernika 5, Plac Katedralny i przejście na Burku

Kopernika 5, D6B6. Przebudowa ryzalitu i skrzydeł, opaski, łuki, wejścia, napis i data 1874. Porównanie z https://commons.wikimedia.org/wiki/File:Tarnow_szkola_miejska_4.jpg i zdjęciami 1-3 z tej samej serii. Wejścia osadzone w pięciu osobno zmierzonych punktach. Oceny 87 i 90. Przy dalszych poprawkach pogłębić wnęki oraz konsole. Na zapleczu Placu Katedralnego 1 domknięty brakujący trójkąt na połaci przy szczycie. 1225 sprawdzonych punktów. Na granicach D773, D946, D7CA i DECB potwierdzono sąsiednie ściany pomiarami w obie strony. Dziewięć odcinków, 19 stacji i pięć poziomów. Na Burku E424/E3B4 badamy ściany pod wystającymi okapami. Rozstaw 2,64 m, 78 pomiarów ścian, 119 podłoża i 21 torów przejścia. Całość odtwarza qa/test_shared.py na logu gry.

56 testów, 8 prób instrumentowanych i 7 niezależnie ocenionych grup. Odbiory Rynek 36, poprawki 39, centrum 13, katedra 8, Krakowska 11, dodatkowa 19, Bema 0. Pozostałe oceny i zastrzeżenia są w raportach z końcówką AN.

## AM - 29.12.2026

54 testy jednostkowe, 985 obrysów, 8357 pomiarów gruntu, 3265 przebiegów, 17 scenariuszy gry. Osiem prób instrumentowanych i 1202 ujęcia produkcyjne. Cztery stopnie kościoła DF82 wystają ponad chodnik, dolny o co najmniej 71 mm. Przejazd przy Krakowskiej 8 badany w 148 punktach. Wnęki przy nr 2 i 4 po 45 prób, głębokości 3,29 i 4,08 m. Kamery 0F37 i DC47 odsłonięte. Przy Mościckiego 18 wykonano 24 odcinki kamiennej podstawy. Portale nr 18 i 20 oraz Powstańców Warszawy 5 są przybliżone.

[Zdjęcie dawnego Hotelu Krakowskiego](https://tarnow.ikc.pl/wp-content/uploads/2024/07/Monika-Batko-Hotel-Krakowski_w-1024x683.jpg) potwierdza oddzielne schody w drugiej osi i aptekę pod balkonem. [Mural przy Bernardyńskiej](https://kultura.tarnow.pl/mural-przy-bernardynskiej/) oraz [widok od strony skweru](https://visittarnow.com/images/zdjecia/Fontanna_przy_Bernardyskiej.jpg). Autorska grafika składa się z 2292 kresek. Pod pergolą dodano dziewięć tafli. Oba obiekty otrzymały po 84 za architekturę. Przy szkole [widok środkowego ryzalitu](https://commons.wikimedia.org/wiki/File:Tarnow_szkola_miejska_4.jpg) i [cała elewacja](https://commons.wikimedia.org/wiki/File:Tarnow_szkola_miejska_1.jpg) wyznaczają wzór dla AN.

## AL - kontrole i odbiór

Weryfikacja DECF wykryła dodatkowe puste pole gate_41 dla DECE i DDF4. Porównanie ze starszym schematem dopuszcza wyłącznie pustą wartość tego nowego pola. Wszystkie pozostałe wartości są identyczne. W powtórzeniu 24 próby i 181 wspólnych trójkątów bez zmian. Po utracie połączenia odzyskano pięć serii, dokończono Krakowską oraz trasę dodatkową. Niezależni kontrolerzy ocenili wszystkie 218 wpisów. Zestawienia i decyzje acceptance-*.json są związane ze skrótami PCK i trzech ocen. Poprzednie robocze zdjęcia bez odbioru zastąpiono tylko dla kompletnych piątek nowszych, zapisując ich skróty. W aktualnej wersji nie policzono ponownie starszych decyzji.

## AL - Żydowska, Kręta, Wałowa i przejazd przy kościele

- [Zdjęcia MZB](https://mzb.tarnow.pl/strona/39-zydowska). Żydowska 11 / Kręta 2 [północ](https://www.mzb.tarnow.pl/uploads/z11_po_polnoc.jpg) i [południe](https://www.mzb.tarnow.pl/uploads/z9_11_po_poludnie.jpg). Dwa rzędy okien nad parterem, na północy ukośne deski w łukowej bramie, na południu balkon oraz kute kraty. Nr 13 / Kręta 4 ma [trzy poziomy](https://www.mzb.tarnow.pl/uploads/z13_po_polnoc.jpg) i [dwa od Krętej](https://www.mzb.tarnow.pl/uploads/z13_po_poludnie.jpg). Napis nad sklepem jest przybliżony. Nr 15 / Kręta 6 ma [szyld i latarnię](https://www.mzb.tarnow.pl/uploads/z15_po_polnoc.jpg), a z [drugiej strony](https://www.mzb.tarnow.pl/uploads/z15_po_poludnie.jpg) widoczne są dwa stopnie oraz krata pod oknem. Kontrola wszystkich sześciu krawędzi obejmuje długość, okap i piętra, z osobnymi ujęciami południowymi.
- Wałowa 21. [Zdjęcie od północy](https://investmap.pl/_i/gallery/200/72/650440_1200x.jpg) i [z ukosa](https://investmap.pl/_i/gallery/201/73/650441_x800.jpg) pokazują ochrową fasadę o czterech osiach. Zbudowano zwieńczenie do rzędnej 21,531 m. Parter i wyposażenie przybliżone. [Wałowa 19](https://commons.wikimedia.org/wiki/File:Ulica_Wa%C5%82owa_w_Tarnowie_-_2.jpg) oraz [dalsza część](https://commons.wikimedia.org/wiki/File:Ulica_Wa%C5%82owa_w_Tarnowie_3.jpg). Na obu piętrach zielony tynk, skorygowane profile 13 osi, wyjścia do balustrad, odrębne witryny. Zachowano archiwalne oznaczenia i przybliżony układ lokali.
- Waryńskiego 10. Tablica między ostatnimi oknami. Nowe ujęcia boczne przy DD3E, D825 i D827, przejazd DB16, wejście DF81 oraz widok wysokości ścian D7C9. Przy Legionów 4 i placu Kościuszki 3 ustalono łącznie 11 szczytów lukarn z rzeczywistych wierzchołków siatek. Profile okien przybliżone. Pięć promieni w miejscu ciemnej prostokątnej płaszczyzny wskazało fragment ściany D677 szerokości 5,16 m. Uzupełniono tynk i obróbkę blacharską.
- DB16. Dwa wcześniejsze pomiary wpadały w światło przejazdu. Zamiast dostawiać przegrody, sprawdzono oba filary, dwa nadproża i puste środki otworów, na siatce kolizji brick650_1493_col. Wymagane 18 prób, 15 przelotowych promieni na pięciu torach i trzech poziomach oraz 85 niezależnych próbek podłoża. Pomiary fizyki nie stanowią próby jazdy autem.
- AL3 zatrzymano po błędzie kolejności deklaracji w skrypcie świateł. Powtórzenie na AL4 i AL bez błędu. 35 testów jednostkowych. Zapisano skróty i usunięto 414 roboczych plansz kontaktowych niepodlinkowanych w raportach. Nie zmieniano oryginalnych zdjęć użytych do odbioru.

## AK - weryfikacja

Pomiar wykazał 853 odcinki zamiast 858 w starszym generatorze. Wyłączone odcinki 156-160 domu Konckich pokrywają się dokładnie z pięcioma indywidualnymi płaszczyznami, odwróconymi w kierunku ulicy. Test wymaga kompletu punktów końcowych, loggii na 158, 12 kontaktów i łącznego wyniku co najmniej 858. Celowe usunięcie kontaktu lub obniżenie liczby ścian wywołuje błąd. Pakiet i jego źródła sprawdzono bajt po bajcie.

Z uwagi na miejsce na dysku zastąpiono starsze nieodebrane zestawy robocze zdjęciami nowszych wersji tych samych obiektów. Zapisano skróty i powiązania, zachowano oryginały odebranych budynków oraz ujęcia bazowe. Po potwierdzeniu zgodności list zdjęć usunięto 115 roboczych ujęć yardAK0 i yardAK2. Kompresja kolejnych 27 plików nie zmieniła ich skrótów.

## AK - Kupiecka, Waryńskiego, Powstańców Warszawy i hotel

- [Kupiecka](https://www.mmtarnow.com/2012/07/ulica-kupiecka.html), fotografia DSC01463. Nr 1 otrzymał pięć osi i dwa małe balkony, nr 3 środkowy portal i odrębne przyziemie, nr 5 okulus, kraty oraz głowice okien. Na fotografii części narożnika nie widać. Rozstaw skrajnej osi i rozmieszczenie wyposażenia lokali na dalszych ścianach są przybliżone.
- [Waryńskiego](https://www.mmtarnow.com/2012/06/ulica-ludwika-warynskiego.html), fotografie DSC04957, 003 i 004. Przy nr 9 poprawiono liczbę kondygnacji, dach nad dziedzińcem, klatki schodowe, pola między oknami i kolor cokołu. Ustawienie zieleni i ławek jest rekonstrukcją. Na zdjęciu nr 10 widać tylko fragment. Nie potwierdzono pozostałej części długiej elewacji.
- [Dom Konckich](https://www.it.tarnow.pl/atrakcje/szlaki-tematyczne/galicyjskim-szlakiem-po-tarnowie-2/) i [widok archiwalny](https://i.pinimg.com/736x/cc/b9/21/ccb9217dd6d7eaf496d9420aaedc63a6.jpg). Ryzalit od południa i dach zachowano według pomiarów. Na wschodzie dwie kondygnacje, kolumny loggii, kamienna balustrada i profilowany szczyt z oknem. Kolory są hipotezą. [Powstańców Warszawy 6](https://www.mr.nieruchomosci.pl/_pop.php?akcja=drukuj&id_oferty=305), strony 1 i 2. Pięć kondygnacji, żółty parter, piwnice, odrębne okna klatek i trójdzielna stolarka od ulicy. Dziedziniec wymaga osobnego źródła.
- DD3F. Skorygowano teren pod schodami i dodano ciągłą kolizję prowadzącą do podestu na Y -12,0069 m. Próba AK0 wykazała przejście powierzchni gruntu przez stopnie, AK1 potwierdziła kolizję, ale pokonany odcinek wyniósł tylko 2,72 m. W AK2 zwiększono czas przejścia bez zmiany prędkości. Pięć kopii kształtu gracza dociera do podestu i wraca. Test sprawdza utratę kontaktu z podłożem, wysokość, drogę i koniec zejścia. Bez symulacji obsługi klawiaturą.
- Półkoliste naświetla placu 3a wykonano z powierzchni przyciętych do linii poprzeczki, dodano pręty. Obniżono też opaskę nad drzwiami księgarni przy Wałowej 20.
- Weryfikacja obejmuje 11 odcinków nowych elewacji, zgodność obrysów, kondygnacji i wysokości, wszystkie kontrolowane odcinki ścian nowych pięciu budynków oraz przejścia przy hotelu. 26 testów jednostkowych. Kompresja NTFS 553 plików roboczych zweryfikowana przez porównanie skrótów przed i po operacji.

## AJ - Podstawy ścian i detale elewacji

Krótka 6 otrzymała 11 podstaw pod A585. Powtórzenie pomiarów w próbie AJ3 dało trafienia na 360 z 360 odcinków na 4 wysokościach przy ziemi, lecz dla krawędzi 12-14 ściana należy do sąsiada. W pakiecie AJ 15 z 18 bezpośrednio potwierdzonych. W pasażu D888 potwierdzono powroty 6, 7 i 9, zachowano 16 kontroli przekroju i nie dodawano kolizji w przejściu.

[Plac Kazimierza 3a](https://commons.wikimedia.org/wiki/File:Tarnow_20080708_4162.jpg) ma pięć arkad, podwójne okna w skrajnych lukarnach, trzy mniejsze dachy i centralne naczółki. Widok od pomnika i kolory według [zdjęcia placu](https://www.mmtarnow.com/2020/10/plac-kazimierza-wielkiego.html). Podziały stolarki są przybliżone. Przebudowano kolizje cokołu i witryn na placu, nadświetle bramy Batorego 3, uchwyty rur przy Narutowicza 22, szyldy Rynku 6 i Wałowej 20.

Przecięcia promieni z trójkątami wskazały płytę zaplecza Świtu pod E190. Skrócono ją o 4,28 m i powiązano wysokości chodnika przy ogrodzeniu z terenem. Przed [hotelem Tarnovia](https://opencaching.pl/upload/37178DD5-C483-C28C-D135-99AE4B604697.jpg) poprawiono widoki [mozaiki](https://opencaching.pl/upload/1F1C14F0-03DD-21E1-3CA1-BDD88AF8013C.jpg). Korekta 914 punktów gruntu przywróciła 30/30 kontaktów, ale nadal zakrywa schody i dolną część szyb. Dom Konckich i E191 do przebudowy po ustaleniu architektury z nowych źródeł.

Kontrola raportu wczytuje sprawdzony plik techniczny przed porównaniem jego sumy z podpisem. Zachowano wszystkie ostatnie i odebrane ujęcia. Zastąpiono nowszymi duble robocze yardAI5, yardAJ2 i yardAJ4 oraz 140 ponownych ujęć AH i 180 AI bez odbioru. W katalogach pozostały logi i sumy kontrolne.

## AI - Plac Kazimierza Wielkiego, Lwowska, Wałowa i południowe elewacje

Plac Kazimierza 3, 4, 5 ma odtworzone rytmy pięter i balkonów, wyłamanie lica pałacu, naczółki, pilastry, witryny i attyki. Usunięto 584 i 1310 trójkątów na dawnych wysuniętych elementach. [Nagłówek wpisu o placu](https://www.mmtarnow.com/2020/10/plac-kazimierza-wielkiego.html), [zdjęcie od pomnika](https://visittarnow.com/images/zdjecia/Plac_kazimierza3.jpg), [dom Tertila](https://commons.wikimedia.org/wiki/File:Tarnow_kamienica_Kazimierza_Wlk_2_1.jpg). Na nr 2 powiększono profil szczytu. Nazwy i barwy historycznych lokali przybliżone.

[Wałowa 20](https://obk.pik.org.pl/print/102) ma cztery węższe witryny, wysoki cokół z otworami piwnicznymi, kraty oraz czerwone litery na białym tle. Wystawy Lwowskiej mają niezależne płaszczyzny szyby, wyposażenia i ściany, osiem wariantów. Dodano okapy i rynny, właściwe położenie obuwia w nr 1, PLAY na nr 8, pieczywo na nr 10, czwartą arkadę z parapetem na nr 12. Część sklepów dobrana na podstawie szyldów i kontekstu. [Zdjęcie nr 8 i 10](https://commons.wikimedia.org/wiki/File:Tarnow_kamienica_Lwowska_10.jpg). Przy Soprano usunięto 404 trójkąty markizy, odtworzono szyld i gabloty.

[Narutowicza 22](https://commons.wikimedia.org/wiki/File:Tarnow_dom_Narutowicza_22.jpg) ma wysuniętą loggię, profilowaną lukarnę i podziały trójdzielne. [Batorego 3](https://commons.wikimedia.org/wiki/File:Tarnow_kamienica_Batorego_3_1.jpg) ma lokal w przyziemiu i wejście po trzech stopniach. Osiemdziesiąt cztery trójkąty ekranów zastąpiono ażurowymi poręczami. Na [Krakowskiej 53](https://commons.wikimedia.org/wiki/File:Tarnow_Krakowska_04.jpg) są cztery kondygnacje i podział na żółtą górę i szary parter. Część od podwórza oraz liczba okien na prawo od kadru szacowane.

Próby AI0 do AI5 wykryły niezdefiniowany kolor i dwa niedoświetlone pierwsze kadry. Naprawiono stałą, dodano 12 pełnych klatek rozgrzewających przed zapisem. Produkcja 3c61597a8c9534a6c6e4358782272e9bdd2da9bd60a6e2e3b45d7ed65e353dca. 19 testów jednostkowych, 8357 pomiarów, 3265 przemiatań, 9795 próbek, 22 powtórki schodów, 17 testów funkcjonalnych, 591 ujęć budynków. W kontroli ręcznej pozostają przenikanie gzymsu w drzwi D655, trzy uchwyty ponad dachem 112A, przerwy pod murem D773, 3a na placu i zbyt szerokie bariery na nr 4 i 5.

Po wyczerpaniu miejsca usunięto ze starszych powtórek AC3, AE, AF i AG 825 zastąpionych plików JPG pozycji bez odbioru. Ich sumy pozostały w archived-retests-sha256.txt poszczególnych sesji. Zachowano wszystkie ujęcia z pełnym odbiorem, kadry uzupełniające i nowsze zdjęcia. Kontrola zestawu na dysku potwierdziła pięć ujęć każdego z 985 wpisów. Dotyczy to różnych wersji, historyczne powtórki bez zdjęć nie są dziś w pełni odtwarzalne z samych raportów.

## AH - Lwowska, Krakowska i Mościckiego

Każdy z dziesięciu frontów Lwowskiej ma własny podział osi i osobny parter. Kalenice biegną równolegle do ulicy. [Pierzeje](https://commons.wikimedia.org/wiki/File:Ulica_Lwowska_w_Tarnowie.jpg), [druga perspektywa](https://commons.wikimedia.org/wiki/File:Tarn%C3%B3w,_centrum_m%C4%9Bsta,_ulica_Lwowska.JPG), [nr 4](https://commons.wikimedia.org/wiki/File:Tarnow_kamienica_Lwowska_4.jpg), [nr 10](https://commons.wikimedia.org/wiki/File:Tarnow_kamienica_Lwowska_10.jpg) oraz [nr 12 i część 14](https://commons.wikimedia.org/wiki/File:Tarnow_kamienica_Lwowska_12_2.jpg). Nazwy lokali, kolory oraz część balkonów pozostają przybliżone. Przesunięcie końca ściany między 12 i 14 wynika z liczby osi, bez potwierdzenia pomiarem geodezyjnym. Na próbnym AH0 zabrakło trafienia w tył nr 14. Przywrócono tylny wierzchołek obrysu i sprawdzono 55/55 kontaktów na dziesięciu działkach.

Krakowska 15 i Mościckiego 6. Filtr usunął 2586 trójkątów na dawnych planszach. Nowe szyldy są osobnymi elementami. Drugie skrzydło bramy wypełnia otwór pod łukiem. [Wejście do Soprano](https://s.inyourpocket.com/gallery/124938.jpg) wymaga jeszcze korekty wystroju i drewna. Zmieniono też oświetlenie optyka oraz kadry DC43, DD3F i D63D.

Pakiet e5ccc67b3124c572bdebb25b27739e4f0e266ff5624afb46e7279b8271d6f298, 177 plików nadpisanych, 8357 pomiarów terenu, 9795 próbek siatki, 3265 przejść, 22 ponowne pomiary stopni, 17 testów startu i funkcji. Zapisano 175 i 371 ujęć na dwóch trasach. Testy rozróżniają m.in. niewłaściwą liczbę kondygnacji, zły zakres usuniętych trójkątów oraz skróconą krawędź przy Lwowskiej 14.

## AG - Sowińskiego 11 i 13, Bema 13 i 14, Kościuszki 9 od podwórza

Willa Świtezianka ma dwa poziomy nad piwnicą, okna na narożnej wieży, obramienia, dwie loggie i łukowy szczyt. Rzut wieżyczki odpowiada pięciu fragmentom bryły Survey. W nr 13 odtworzono wykusze, trzy łuki i balustrady. Bema 13 ma siedem osi, kraty oraz wejście w lewej osi. Bema 14 ma siedem osi, dwa kartusze, szyld i latarnię dachową. Podział bocznej ściany willi, profile ościeży, wygląd herbów i odległość latarni od okapu są szacowane.

Zdjęcia [domu Szczepanika](https://tarnow.net.pl/articles/s/i/467949) i [od strony ulicy](https://www.radiokrakow.pl/aktualnosci/tarnow/co-dalej-z-kamienica-szczepanika-renata-labedz-przekonuje-ze-to-nieodpowiednie-miejsce-na-dom-dziecka/), [nr 13](https://commons.wikimedia.org/wiki/File:Kamienica_Tarn%C3%B3w_ul_Sowi%C5%84skiego.jpg), [Bema 13](https://commons.wikimedia.org/wiki/File:Tarnow_kamienica_Bema_13.jpg), [Bema 14](https://commons.wikimedia.org/wiki/File:Tarnow_kamienica_Bema_14.jpg). Neon Marzenie zbudowano z 497 odcinków rurki i osobnego materiału emisyjnego. Zmieniono barwę odbicia.

Przy szkole usunięto sztuczne wyniesienie podłoża (3969 wierzchołków, maks. 4,240 m). Dwa pomijane dotąd odcinki są ścianami niskiej przybudówki. Przy tych samych sondach z 15/17 uzyskano 17/17. DD40 ma 9/9 i dolną krawędź na -12,901 m. Dla żadnego z 985 obiektów nie spadła liczba bezpośrednich trafień. Wyniki w qa/DA65-AG.json. Zachowano sześć oryginalnych przeszkleń na długiej ścianie DD3F, wyłączono powtórną stolarkę z generatora. E9B7 nie otrzymuje już dwóch warstw z wcześniejszej wersji. AG0 było pomiarem roboczym z błędnym przypisaniem skryptu nr 2. W AG1 przywrócono osobną elewację nr 2. Skontrolowano zestaw produkcyjny AG, nie przenoszono ocen roboczych.

## AF - kino Marzenie, Kościuszki 9, Rybna i Żydowska

Wymieniono front kina przy Staszica 4 i oba skrzydła z ryzalitem szkoły. Poprawiono narożnik przy Rybnej i łuk, kraty oraz podziały okien Żydowskiej 6. Na Głowackiego 2 pozostała wcześniej ukryta stolarka. Usunięto 48 382 trójkąty z 10 współdzielonych siatek, dodano kontrolę liczebności na każdej z nich. Barwy bloków pozostają szacunkowe. Zestawy robocze yardAF0 i yardAF1 mają indeksy SHA256, wszystkie ich kadry ponownie wykonano w sectorFixAF.

Eksport Windows przeszedł 17 testów, 8 357 próbek podłoża, 9 795 próbek frontów oraz 3 265 przebiegów kapsuły. Obejrzano 455 ujęć i 91 ujęć dodatkowych. Otwarte są m.in. konflikty stolarki DD3F i E9B7. Wynik ogólny OPEN.

## AE - pomiary i przywrócone elewacje

Usunięto trzeci, automatyczny próg przy Krasińskiego 4. Powtórzenie 1798541622159181300 przeszło, w tym północny wschód 55/55 oraz obie bramy zachodnie. Kontrola archiwum potwierdza 22 przywrócone ściany i 291 otworów, łącznie 52 ściany przeliczone względem terenu. Przy Krótkiej 3 interpolacja między pasami nawierzchni objęła 71 punktów E810. Zachowano przekrój ulicy i ten sam materiał. Ocena niezależna w qa/E810-AE.md.

Świętego Ducha 7 według [zdjęć 2, 3 i 5](https://www.mmtarnow.com/2014/06/ulica-sw-ducha_22.html). Szkoła na placu Rybnym 8 według [sąsiedniej Żydowskiej 4](https://mzb.tarnow.pl/strona/39-zydowska). D65B, D65D, DC48 i E4AC otrzymały elewacje podwórzowe według obrysów i okapów. Układy otworów są hipotezami. Wieżowce Głowackiego 2 i 6 korzystają z dwóch szybów wind z modelu GUGiK oraz [zestawienia TSM](https://www.tsmtarnow.pl/wp-content/uploads/2023/02/2023-Swiadectwa-Zalacznik-nr-5-wykaz-budynkow.pdf#page=2). Zdjęcia ujawniły także starą stolarkę Głowackiego 2 w pakietach render650, oak650, lime650, rooms650 i metal650. Do usunięcia wyłącznie powielone detale tej posesji.

Zachowano skróty SHA256 zastąpionych prób smoke od E do AB oraz gradeAD0 i RynekE. Zdjęcie DD20-cafe, niemające nowszego odpowiednika o tej nazwie, zostało na dysku. Serie AC3 oraz AD są zachowane.

## 2026-12-29 - AC3 i AD

AC3, PCK 2d4c6ee28ed4fa019477fc07d2388506eea451437efa251c9cec7fd8f73f0e9c. Pełne pięć widoków dla 307 identyfikatorów oraz 91 ujęć pomocniczych. Zapisano 22 indywidualne decyzje po pozytywnych ocenach architektury, obrazu i geometrii. Zostają powiązane z pierwotnym eksportem, bez automatycznego przenoszenia. Łącznie 445 identyfikatorów z obrazami w historii na tym etapie.

AD, PCK 2723c4c34e622d1b2ede3e139c4b2fcaa3ffb140dbac86d7d7df95ca89e094f7. Próba odtworzenia fasad po obniżeniu ulicy. 54 ściany po korekcie, 22 przywrócone z 291 otworami. Na Batorego 5 wprowadzono pojedyncze okna poniżej łukowego balkonu i poszerzono pasy przyziemia. Targowa 12 ma obie linie napisu nad przedostatnim wejściem. Test 1798540824333753900 odrzucił AD. Dodatkowy próg EntrySill_E193_391_0 na północnym wschodzie koliduje z czterema pomiarami. Nie dopuszczać do odbioru.

W katalogu qa starsze klatki robocze z zastąpionymi widokami mają indeksy SHA256. Dotyczy to RynekR, streetsX2, sectorY2, sectorNextY2, RynekZ2, sectorW, districtL, outerN, streetsT, sectorAC2, sectorNextAC1, sectorZ2, sectorNextAB, sectorAB, sectorMoreAB, sectorOskarAA, sectorBackAA, sowiAB0, RynekAB, outerR, districtP, streetsY2. Oryginały decyzji AC3, ujęcia i dane pomiarowe są zachowane.

## 2026-12-29 - AC1 i AC2

- Podstawą korekty terenu są wysokości przyziemi GUGiK w lokalnym układzie o początku pionowym 214,676 m. Siatka pośrednia nawiązuje do profilu ulicy. To interpolacja między punktami, bez dokładnego pomiaru każdej płyty chodnika. Krasińskiego 4 w AC1 miała 2 rozbieżności względem dawnego chodnika. AC2 zachowuje obie powierzchnie z różnicą do 0,05 mm. Próbnik wykrył 19/19 celowo wprowadzonych błędów. Weryfikacja obejmuje trzy ściany, 123 okna i 2 portale. Pełny dach wymaga osobnego sprawdzenia.
- Cofnięte ściany Wita Stwosza 2, Narutowicza 15, Sokoła 5 i 7 oraz E9F4 wynikają z wierzchołków ścian GUGiK w infill.json. Rytm otworów i materiały tych budynków są przybliżone. Dla E0D1 od strony oficyny przy Mościckiego ustawiono możliwe dojście od zachodu. Plac Rybny 8 ma układ z fotografii MZB nr 4 od północy oraz dwuspadową krawędź z pomiaru. Na schodach przy Tarasie 2 odtworzono boniowanie z fotografii Urzędu Miasta Detale (97).
- W AB próg wizualny osiągnęły 124/208 budynków, architektoniczny 43/47 ocenionych i oba progi 39. Zastąpiono nowszymi ujęciami robocze zdjęcia RynekR, streetsX2, sectorY2 i sectorNextY2. Sumy i raporty pozostały na miejscu.
- [Adresy do weryfikacji](osm_address_candidates.csv) służą wyłącznie do wyszukiwania źródeł. Geometria i adresy © OpenStreetMap contributors, ODbL, https://www.openstreetmap.org/copyright. Skrypt qa/osm_candidates.py używa tych samych lokalnych wycinków east.osm i krakowska.osm. Kontrola identyfikatorów 102/102 na obiektach z wcześniejszym przypisaniem. Skrypt odrzuca wieloznaczne wyniki. Nie modyfikuje głównego rejestru.

## 2026-12-29 - AA, AB0, AB

- AA. Rozdzielono ściany obu części DH Oskar, zachowano oryginalne obrysy. Zlikwidowano nakładającą się fasadę na Żydowskiej 2, poprawiono bramę i szyld Targowej 12.
- AB0. Zmniejszono skok stopnia z 109 do 88 mm po wykryciu podziemnego podnóżka, dopasowano słupy daszku. Test zadziałał na schodach, ale wykrył 0/105 zderzeń na górnej powierzchni. AB dodał 18 brył kolizji. Po zmianie 105/105 od góry, 30/30 od dołu, 22/22 zasymulowane błędy odrzucone.
- AB. Odtworzono narożnik Sowińskiego 2, ceramikę i otwory Rybnej 2 i elewacje Krasińskiego 4. Ostatni budynek ma widoczną skarpę niezgodną z poziomami GUGiK. Widoki 0671, D7F4, D8A3, DC4D, E011 oraz DDF6 przesunięto poza przesłaniające ściany. E0D1 nadal wymaga dostępnego wejścia.
- Zdjęcia porównawcze w kolumnie reference_urls arkuszy architecture-sectorAB, architecture-sectorNextAB, architecture-sectorOskarAB. Wygląd bram na zapleczu Oskara pozostaje hipotezą. Brak zdjęć potwierdzających niektóre elewacje wyklucza odbiór.
- Po wykonaniu nowszych zdjęć tych samych identyfikatorów pozostawiono sumy SHA-256 roboczych JPG, logi oraz oceny serii RynekX2, RynekY2, RynekH, RynekL, RynekN, RynekP, outerP, districtN i streetsW. Usunięto wyłącznie ich tymczasowe JPG.

## Z i Z2 - Targowa 12, Taras 5 i 5a

Wersja Z pozwoliła zobaczyć tylko górne piętro. W Z2 zmniejszono wysokość parterowego budynku z domyślnych trzech kondygnacji do wysokości tarasu 3,553 m w lokalnym układzie świata. Wartość jest dopasowaniem do dwóch zdjęć, nie pomiarem geodezyjnym. Strona od ulicy ma osiem otworów, kamienną balustradę i dwie tablice. Układ lewego krańca pod drzewem jest szacunkowy. Odtworzono też obie elewacje ponad tarasem, ryzalit z półkolistym balkonem i ceglaną ścianę na zapleczu A585. Kadr detalu D63B i D63C wykonano ponad chodnikiem, z wysokości Y=6,704. Cztery pozostałe ujęcia są z poziomu obserwatora. [Zdjęcie 1](https://commons.wikimedia.org/wiki/File:Tarnow_kamienica_Targowa_12_1.jpg) i [zdjęcie 2](https://commons.wikimedia.org/wiki/File:Tarnow_kamienica_Targowa_12_2.jpg).

Niezależna kontrola obliczeniowa siatki gruntu wykazała wznios do 108 mm przy ruchu na wprost i boczną krawędź do 303 mm przy wejściu 8. Najwęższy widoczny odcinek chodnika obok schodów ma 1,545 m. Wymaga jeszcze sprawdzenia w ruchu. Historyczne kadry robocze Z przechowywane jako sumy SHA-256. Z2 ma pełne ujęcia, dziennik oraz sumy kontrolne.

[Wielkie Schody](grand-Z2.json) po dodaniu niskich stopni między poziomami gruntu i podestu. Zamiast 35 taktów bez podparcia w Y2 w Z2 wszystkie 1740 próbek ma podparcie, 12/12 bezpośrednich kontaktów z drzwiami lub witryną. Brak oceny zejścia i podejścia ukośnego. Przy Żydowskiej 3 poprawiono kolejność długości stopni.

```
python -B game/qa/buildings.py Z2 1798537808477156000 56 91 1798537834659679500 1798537859965901300 1798537888055800100 1798537782246687800 1798537755549845500
python -B game/qa/district.py streetsZ2 144 49 RynekZ2
python -B game/qa/district.py sectorZ2 193 50 RynekZ2
python -B game/qa/district.py sectorEastZ2 464 1 RynekZ2
python -B game/qa/district.py sectorFrontZ2 756 1 RynekZ2
python -B game/qa/progress.py Z2 RynekZ2 streetsZ2 sectorZ2 sectorEastZ2 sectorFrontZ2
```

## Y i Y2 - Żydowska, Krótka i Wielkie Schody

Y odrzucono z powodu błędu wcięcia w district.gd. Y2 uzupełnia cztery budynki przy Żydowskiej, w tym trzy elewacje narożnego E08B, i zastępuje wydłużone okna przy Krótkiej 6 pięcioosiową fasadą z bramą. [MZB](https://mzb.tarnow.pl/strona/39-zydowska) udostępnia południe i zachód nr 2, północ nr 3 i nr 5-7 oraz obie strony nr 4. Widok nr 4 od północy pokazuje lewy fragment elewacji nr 2 od placu. Rozmieszczenie krat na środku tego frontu nadal jest przybliżeniem. [Pomiary i niepotwierdzone obszary](grand-Y2.json).

Przesunięto stolarkę D1B0 na zewnątrz istniejącego cokołu render650_696. W D946 podniesiono próg na spadku. Przy Wielkich Schodach 1 wydłużono trzy stopnie do 367 mm, dodano osobną kolizję drzwi, a przy numerze 3 również kolizję witryny. W próbie 1798537021048844100 rejestrowanie co 8 taktów pominęło fizyczny kontakt z drzwiami D892. Dla tej samej paczki próbnik grand.v2 rejestruje wszystkie 145 taktów dla każdego z 12 przejść. Bezpośrednie trafienia po 3 na każde zamknięcie. Łącznie 200 punktów zgodnych do 1 mm. Podczas wejścia na stopnie w 4 próbach D945 zanika flaga podparcia. Materiał nie potwierdza jeszcze wygodnego zejścia i podejścia ukośnego.

```
python -B game/qa/buildings.py Y2 1798537070331310800 56 91 1798537094617687000 1798537119334551000 1798537145140619500 1798537046768629400 1798537230591639600
python -B game/qa/district.py sectorEastY2 464 1 RynekY2
python -B game/qa/district.py sectorY2 193 50 RynekY2
python -B game/qa/district.py streetsY2 144 49 RynekY2
```

Dla wersji roboczych sectorY i districtI oraz zastąpionych serii RynekT, RynekW i districtR zachowano sumy kontrolne, dane ujęć i dostępne oceny. Usunięto ich tymczasowe JPG. Nie służą do potwierdzania oceny aktualnej wersji.

## X i X2 - Wielkie Schody i Krótka

Odrzucono eksport X z błędami parsera schody.gd i motion_grand.gd. X2 przebudowuje wejścia pod numerami 1 i 3, balustradę i kolor elewacji numeru 5, witryny pod numerem 7, parter i piętro A868 (Krótka 4) i podest DECF. Zachowano obrys i dach Krótkiej 4. Rozstaw trzech okien piętra jest rekonstrukcją roboczą. Szyld w oparciu o dawny widok, bez ustalania aktualnego najemcy. Źródła i ograniczenia [porównania W](architecture-streetsW.csv). Brakujące potwierdzenia nie są zaliczone. [Testy porównawcze progów](grand-X2.md).

```
python -B game/qa/buildings.py X2 1798536393459024300 56 91 1798536420785560900 1798536446376699200 1798536472651012000 1798536368728867100
python -B game/qa/district.py streetsX2 144 49 RynekX2
python -B game/qa/progress.py X2 RynekX2 streetsX2
python -B game/qa/grand/run.py 4c5ceac0d77d5f95e93d6a9bf95726d81d7035e89cbf82329fad36fa53906acd
```

Dla oszczędności miejsca w katalogach RynekM, RynekO, districtO pośrednie obrazy robocze zastąpiono spisami SHA-256. Dzienniki i pomiary pozostały na miejscu. Przebiegi W i X2 mają oddzielne zapisy.

## 2026-12-29 - U, V i W

U nie przeszło kompilacji ze względu na konflikt nazwy stałej w klasie pochodnej. Wprowadzono sprawdzanie dziedziczenia przed pakowaniem. W V powstały elewacje Wielkie Schody 1, 3 i 7. Próby wskazały cztery kamery wewnątrz sąsiednich obrysów. [Test V](E191-V.json) wykrył sześć trafień we wspólną ścianę E190 zamiast w E191. W W pozostawiono geometrię widoczną obu budynków, ograniczono trzy nakładające się trójkąty kolizji E190 do pasa poniżej podstawy E191. Pozostałe 34 trójkąty pozostały bez zmian. Poprawiono cztery ujęcia i odsunięto szyld przy Wałowej 11 od podpór balkonu. Pliki roboczych renderów westE oraz odrzuconych streetsS i streetsV zastąpiono ich manifestami, pozostawiając dzienniki i pomiary.

```
python -B game/qa/buildings.py W 1798535654327072200 56 91 1798535679864236000 1798535702993244300 1798535730574129100 1798535630304108900
python -B game/qa/district.py streetsW 144 49 RynekW
python -B game/qa/district.py sectorW 193 50 RynekW
python -B game/qa/progress.py W RynekW streetsW sectorW
```

## 2026-12-29 - S i T

S odtworzyła fronty Kopernika 4, 6, 8. Kamera od ulicy przecinała budynek D6B6. Test schodów S ujawnił zmianę identyfikatora kolizji między poziomą i ukośną częścią barierki. T integruje obie w jednym obiekcie, poprawia próg po prawej i kierunki kamer. Dodatkowy test obejmuje obydwa wejścia. Wersja T ma 22 miejsca, w których ruch na płasko zatrzymuje się na stopniu przed prawymi drzwiami. Zachowano pierwszy pomiar. Drugi przebieg sprawdza kontakt pionowy z drzwiami i ścianą ponad stopniem. Wymaga zgodności z obrysem ościeża rozszerzonym o promień kapsuły do 6 mm i zgodności z promieniami do 2 mm. Rzeczywiste przejścia gracza są mierzone osobno. Wczesne wyniki 1798534770077676900 i 1798534907364255800 pozostają w archiwum jako niezaliczone. Weryfikacja T z katalogu TW660:

```
python -B game/qa/buildings.py T 1798534967749493200 56 91 1798534795285097800 1798534817892193600 1798534844204922700 1798535027796077400
python -B game/qa/district.py districtT 56 32 RynekT
python -B game/qa/district.py outerT 88 56 RynekT
python -B game/qa/district.py streetsT 144 49 RynekT
python -B game/qa/progress.py T RynekT districtT outerT streetsT
```

## 2026-12-29 - Q i R

Q odrzucone po błędzie kompilacji north.gd, symbol koloru niedostępny w klasie bazowej. R poprawia oprawę medalionu Rynek 19, wejście i okna piwnicy Rynek 22, drzwi i boniowanie przy placu Katedralnym 1, szczyt D888, próg DECF, okna pawilonu przy Krakowskiej oraz kadry m.in. E162, E937, DF83, D718, D7C9, D72A. Szczegóły wnętrza medalionu i stolarka pawilonu pozostają interpretacją. Dla każdej nowej sesji zapisujemy skróty plików zdjęć także dla Rynku.

```
python -B game/qa/buildings.py R 1798534174092913200 56 91 1798534198333936100 1798534221337679900 1798534247589401500
python -B game/qa/district.py districtR 56 32 RynekR
python -B game/qa/district.py outerR 88 56 RynekR
python -B game/qa/progress.py R RynekR districtR outerR
python -B game/qa/stairs22/run.py
```

Oryginalny test R ma identyfikator 1798534368004623400.

## 2026-12-29 - P

Usunięto trzy stare panele E9B5 i zmieniono rozmieszczenie okien oraz progi na stokach. Odsłonięto drzwi w podcieniach i dodano ukierunkowanie zbliżeń na zarejestrowane wejścia. Powtórzenie walidacji wymaga zgodnego eksportu P oraz katalogów pomiarowych.

```
python -X utf8 game/qa/buildings.py P 1798533544085935700 56 91 1798533567954085900 1798533591095164100 1798533618886100100
python -B game/qa/district.py districtP 56 32 RynekP
python -B game/qa/district.py outerP 88 56 RynekP
python -B game/qa/progress.py P RynekP districtP outerP
```

W lokalnym archiwum zachowano pomiary serii pośrednich G, RynekI i districtM bez roboczych zrzutów obrazu tych trzech zestawów.

## 2026-12-29 - Seria lokalna M, N i O

M - progi E191, usunięcie błędów wysokości DF82 na odcinku podejścia, cokół E16F i witryna DB95. Zły kierunek obserwacji DDB5. N - zachodnia fasada Piłsudskiego 3 według F156, dawne koszary Bandrowskiego 6, nowe fronty Wałowej 16 i 18. O - dziedziniec przy placu Katedralnym 3 według F235, większy mural na Bernardyńskiej, drzwi DDB3 i D64B, Wałowa 11, 19, 23 oraz DD15, DDC1, E813. Wykonać `python -X utf8 game/qa/buildings.py O 1798533023769414600 56 91 1798533047419970800 1798533070572799400 1798533096366421100` oraz `python -B game/qa/district.py districtO 56 32 RynekO`. Odświeżyć raport przez `python -B game/qa/progress.py O RynekO districtO`.

## 2026-12-29 - RynekH i RynekL

H poprawia Rynek i narożniki. L uzupełnia dach i obrys E191, wykusz i przejście D888, oficynę D889, DD51 oraz plac Katedralny. Próby J i K odrzucono po błędzie kompilacji. Sprawdzenie z katalogu TW660 przez `python -X utf8 game/qa/buildings.py L 1798531332060057800 56 81 1798531358763075200 1798531383875854300`.

## 2026-12-29 - RynekG

[Kontrola techniczna](evidence-RynekG.json) obejmuje nowy dach DECF, D8DC i DC6E, TCK, Rynek 3 oraz wystawy na Wałowej, Szerokiej, Wekslarskiej i Goldhammera. Wszystkie 3265 prób ruchu, 17 testów uruchomienia i 8357 pomiarów gruntu bez błędu. Brak flag w pojedynczym przebiegu nie zamyka audytu. E191 wymaga dodatkowego sprawdzenia, ponieważ w oddzielnej próbie DECF brakowało dopasowania jego obrysu.
Weryfikacja przez `python game/qa/buildings.py G 1798530241303929500 52 69`.
Nie przenosić ocen E na nowy eksport. Naprawić kamery w uliczkach przy Rynku 6 i DC6E. Zebrać opinie dla kolejnego eksportu.
Wykorzystane fotografie [TCK](https://tarnow.pl/var/ezwebin_site/storage/images/5/6/1/2/1932165-2-pol-PL/TCK_budynek%20Rynek%205_2022.jpg), [Plac Rybny](https://upload.wikimedia.org/wikipedia/commons/0/01/Tarnow_III.JPG) oraz źródła w [ocenie E](architecture-RynekE.csv).

## 2026-12-29 - lokalna seria RynekE

Bieżące wyniki tej serii znajdują się w [evidence-RynekE.json](evidence-RynekE.json).
Zmieniono pierzeje Rynku, elewacje narożne, Ratusz, oświetlenie witryn, faktury i kolizje.
Eksport odtworzony poleceniem `python game/build660.py base run` z katalogu TW660.
Dane prób są obok repozytorium w qa/RynekE, qa/probeE, qa/smokeE i qa/frontage.
Weryfikacja pakietu i wyników przez `python game/qa/buildings.py E 1798529518838437400 52 62`.
Test fasad używa osobnego eksportu z sondą. Ocena 80 w obu kategoriach nie daje automatycznej akceptacji technicznej.
W kolejnej iteracji sprawdzić DECF, narożnik przy placu Rybnym, wejście do TCK, Rynek 3 i dziewięć niskich ocen obrazu.

## Wcześniejsza kampania - dane historyczne

# Dziennik 6.6.0-dev

## 2026-12-28

- Bazowa wersja 64l oraz późniejsze zmiany winter z 64n i 64o. Zapisano oddzielny profil ustawień testowych. Zmieniono tryb rozruchu w project.binary i sterowniku ustawień. Menu pozwala wybrać 13 lokalizacji i 3 sposoby poruszania się. Zdjęcia i telemetria rozruchu w qa/fifth.
- Odrzucony model Świtu zastąpiono indywidualnym modelem opartym na bryle GML i fotografiach, z rozbudowanym podcieniem, wejściami, witrynami, szyldem i kioskiem. Poprawiono attykę oraz parking. Otoczenie i zaplecze pozostają do weryfikacji.
- Po wykryciu przesłonięcia miasta usunięto kolidujące wizualnie fragmenty siatki tła. Zarejestrowano budynki, drogi, dodatkowe obrysy i kamery. Pierwszy cykl qa/survey zapisał 2483 pliki na 3820 planowanych. Brak podłoża oraz zasłonięcia utrudniały ocenę.
- Pierwsze trasy ujawniły uskok na Żydowskiej. Uzgodniono wysokość z płytą Rynku i powtórzono przejścia. Po wykryciu przerw na północy i zachodzie przeskanowano 1440 x 1140 punktów kolizyjnych. Uzupełniono nawierzchnię, połączenia Wekslarskiej i Wielkich Schodów, zmieniono przebieg roboczych P1 i P4 kolidujących z zabudową. Wzdłuż Piłsudskiego wprowadzono ograniczenie spadku od granicy wiarygodnych pomiarów.
- Kontrole w ref/audit wykazały nieprawidłowe kadry, wiszące ściany, uproszczone portale i ukośny wzór cegieł. Poprawiono fundamenty, pomiar odległości od elewacji, portale i materiał muru. Drugi cykl qa/cityG dostarczył 205 zdjęć 41 adresów. Rewizja dokumentuje poprawę i dalsze odrzucenia. Ponowne przejście dla reszty obiektów w qa/cityH.
- Pojazdy i deska przechodzą odrębne testy geometrii i ruchu. Powtórzono pomiary po zmianie miejsc postojowych i nadkoli. Wyniki liczbowe i uzasadnienia znajdują się w visual_scores.csv. Pełne ślady znajdują się w qa/streets, qa/motion, qa/vehicles i ref/audit.

Decyzja o wydaniu pozostaje otwarta. Rewizje odnoszą się do badanych pakietów, a nie do późniejszych zmian.

## Pomiary w rozszerzonej scenie

- Skan 765 rekordów. Zestawienie dwóch niezależnych źródeł wykazało 13 par z ponad 90% wspólnej powierzchni w obu kierunkach. Oryginalne identyfikatory pozostają w rejestrze. Klucz physical_id łączy je z obiektem w grze. Historyczny D647 nie stanowi aktualnego budynku. Ślady porównań zachowano w spatial_review.csv.
- Weryfikacja rzeczywistych trójkątów ścian i dachów oraz kontaktu z podłożem wykryła puste fragmenty miasta i podwójną elewację Wałowej 18. Powstały uzupełnienia na podstawie GML i OSM. Obiekty bez potwierdzenia zdjęciowego pozostają w kolejce. Wykryte braki okien na gładkich ścianach historycznej geometrii mają własny rejestr w facets.json.
- Refleksy, pogoda, detale kamienic i miejsca startu były oceniane w kolejnych kampaniach. Pomiarowa kontrola centralnej części ujęcia zmniejszyła liczbę kadrów bez widocznych detali z 531 do 108 między v2 i v5. To sposób wyboru ujęć do ponownego zbadania. Wymagany jest odrębny przegląd wizualny.
- Ratusz otrzymał przebudowane wejście, schody, gzyms, zmienioną wysokość zegara i układ otworów, dekorację attyki oraz nowy materiał tynku. Przy Bazylice dodano szczyty, kamienny portal, podstawy przypór, ścieżkę dojścia i kolumnę z figurą. Po kontroli adresów oznaczenie Galerii Arteka przeniesiono na Wałową 16. Testy tras obejmują zmianę wysokości nawierzchni na Kapitulnej i przejścia po stronie Świtu.
- Wersja exportC przeszła uruchomienie, ale odtworzenie źródeł wykryło pominięty pusty katalog music. Naprawiono obsługę katalogu w kompilatorze i formacie ZIP. Każdy nowy zestaw źródeł jest rozpakowywany do czystego folderu przed porównaniem plików przez SHA-256.
- ExportD w pełnym ekranie na RTX 500 Ada 1920x1080 i Forward+ przeszedł 17 testów z głównego EXE i 6 prób jazdy z różnymi limitami renderowania. Dystans przy 72 krokach fizyki wynosił 1,699 m dla samochodu i 1,363 m dla deski. Osiągnięty zakres 29,97-58,96 kl./s przy limitach 30/60/120. Nie ma pomiaru dla Intel Arc ani potwierdzenia działania przy rzeczywistych 120 kl./s.


- Rozszerzenie inwentaryzacji o 124 bryły z pomiaru GML wzdłuż dalszych odcinków ulic. Wprowadzono osobną kontrolę przyziemi, dawnych dachów i ścian kolizji. Po korektach kamer seria v10 wykazała 22 ujęcia wymagające ponownej kontroli kontrastu na 4445 zebranych. Oddzielny pomiar wysokości odsłonił na Wałowej błędny drugi chodnik 1,65 m powyżej ulicy. Po naprawie wykonano 14 ujęć w axesH.
- Przejście z Basztowej przez Kapitulną 8 ma otwarty przejazd, ściany, oświetlenie, załamanie i dwa wyloty zgodne z przebiegiem OSM. Usunięto próg przy wieżowcu Kościuszki i przy wejściu w Żydowską, przebudowano kioski i targ Burek. Po audycie obniżono zawieszone nad ziemią bryły i przywrócono zakopane partery.
- Plan Starówki i informacje miejskie o kładce wskazały błędny podpis przejścia P4. Szewska leży na południe od Wątoku. Wprowadzono P1-P8. Przebiegi z planu mają błąd kalibracji rzędu kilku metrów. Po zmianie geometrii poprzednie testy wymagają powtórzenia. Także dojazd OSM 1032365469 do szkoły przy Bema 9 kończy się dokładnie na ścianie (wspólny węzeł 9512080355 z budynkiem 221183089). Potrzebny jest pomiar odstępu zderzaka od wejścia.


- Nowy wschodni sektor dodaje 56 szacunkowych brył, dziedzińce, dachy, pomost z osobną fizyką oraz bieg Wątoku. W cityZA powstało 280 ujęć, w axesK 50. Badanie barierek w obu kierunkach z użyciem deski i pieszo zakończone 32/32. Szczegóły w east.md.
- Przy Bema odtworzono front 0F7E oraz 7 osi starszej części, przygotowano zaplecze, zabezpieczenie wiatrołapu i ponownie zmierzono dojazd. W DD43 skorygowano przesunięcie tynku o 25 cm względem ściany, aby osadzić całe okna zamiast samych szprosów. Ujęcia cityZB obejmują 50 zdjęć.
- Połączono kod wykonywalny WIP64x z 4535a0e15aff8e96494a6d881f62328e33e177a6. Zweryfikowano sumy plików źródłowych z obu rewizji, odrębnie zachowano ustawienia jakości, F10, maskowanie opadów, drzewa i jazdę. Nie zastosowano niewłączonych do kodu propozycji z docs/photorealism/pending. Test renderowania cityZC obejmuje 120 ujęć. Po tym teście wygenerowano nowe niebo według algorytmu WIP64x w sky660.py, z innym generatorem szumu z biblioteki standardowej bez NumPy. Wymaga powtórki na eksporcie.


- Po pomiarze brakujących ścian poprawiono wysokość osadzenia kolejnych 15 obrysów. W czasie zmiany sezonu wykryto rozjazd numerów materiałów po usuwaniu trójkątów. W rebase.gd zachowano oryginalną kolejność powierzchni. Ponowny test grove6 objął trzy zmiany sezonu i 203 podstawy drzew.
- Dla narożnika Szerokiej i Bernardyńskiej zmieniono układ osi, dodano łuki, wspólny balkon oraz opaski. Poprawiono rzędną frontu Rynek 4, podziały ratusza i pozycje kamer. Kontrola cityZG ujawniła gzyms przechodzący przez drzwi, rozdzielono odcinki u podstawy wejścia.
- Wykonano wiatę na obrysie OSM 1032365459. Rozpoznano cztery części istniejącego kiosku oraz cały model muzeum przy Krakowskiej 10. W structuresZF z 945 pomiarów 11 wymagało wyjaśnienia. Wspólne modele wielu adresów wymagają dodatkowego pomiaru wierzchołków.
- Po negatywnej ocenie ławek poszerzono osiem miejsc odpoczynku na P9 i P10. Seria axesO zawiera błędy skryptu i jest wykluczona z raportu. Po naprawie axesP zawiera 36 kadrów i pomiary nóg ławek. Dodatkowe odcinki powiększyły wymaganą macierz testową do 1450 prób.
- Rejestry freezeF, recheckF i recheckG zawierają 33 zaakceptowane indywidualnie obiekty na trzech oddzielnych pakietach. Raport sprawdza kopie fizyki i renderowania, zdjęcia oraz decyzje na podstawie SHA-256. Wyniki nie przechodzą na inny pakiet.


- Eksport F obejmował 945 obrysów, w tym 37 odebranych po porównaniu fotografii z modelem i odrębnym pomiarze geometrii. Badanie tras na d9d1c22345f7dd12 zakończyło się wynikiem 1448/1450, z dwoma błędami. Przeszło 39/39 prób menu, 10/10 prób miejsc postojowych i 18/18 połączeń. Próba 1568617970 wykazała przekroczenie granicy trasy, 210018535 zatrzymanie przy nadjeżdżającym samochodzie.
- Po teście live12 usunięto przywracanie dawnych pozycji słupków na Krakowskiej przez zmianę ustawień tramwaju. Niezależny test live13 zaliczył 26/26 asercji. To lokalna kontrola poprawki, ocena pełnych tras pozostaje osobna.
- W cityZR naprawiono nawierzchnię pasażu między placem Kazimierza a Rynkiem i wykonano ujęcia w obu kierunkach. Przy baszcie zmieniono kształt i spoiny kamieni, wykończenie dachu, lampę, cokół i tablice. Sprawdzono 176 punktów dojścia wzdłuż galerii oraz brak trójkątów dawnego domu. Zaktualizowano odczyt adresu przy Bernardyńskiej 13.
- Eksport G powstał z 4fb446ca89f65eae. Jego archiwum rozpakowano poza katalogiem budowania. Testy 17/17 oraz 6/6 zaliczone. W badaniu stałości ruchu przy limitach 30, 60 i 120 klatek/s samochód pokonał 1,69905 m, a deskorolka 1,36344 m w 72 krokach. Maksymalne faktycznie zmierzone wartości wyniosły odpowiednio 52,80 i 42,89 klatki/s. Ze zgodnym PCK wykonano 967 kontroli geometrii w structuresZO bez błędów technicznych. Ocena brył i fasad z referencjami jest oddzielna.
- Wschodnie skrzydła twLE są szacunkowe. W cityZS kamery w kilku miejscach weszły w ściany. Zmiany po eksporcie G obejmują wydłużenie P6 po osi Lwowskiej, inne osie kamer, witryny Szerokiej, detale szkoły i głębię wnętrz. Wymagają kolejnego renderowania i sprawdzenia.


- W cityZT powstało 130 zdjęć oraz 30 ujęć uzupełniających. Usunięto przesłonięcia kamer na 12 obrysach twLE. Nowe próby P6 w obu kierunkach obejmują 2767 próbek, bez utraty styku z podłożem, kolizji lub interwencji odzyskiwania. Obydwie rewizje mają te same pliki dróg i terenu. Pełny przebieg na jednej paczce jest odrębnym wymaganiem.
- Zbliżenia przy Szerokiej pokazały powtarzalne, zbyt uproszczone wyposażenie witryn. Przebudowano je, dodając profilowane formy krawieckie i osobny regał ekspozycyjny. Na Wałowej odtworzono podziały kondygnacji 16, 18, 20, 22 oraz przygotowano osobne elewacje 24, 30 i 32 według F103 do F107. Brama nr 23 według F102. Ocenę obowiązkowo powtórzyć na renderach. Nazwy i asortyment witryn w grze są orientacyjne.
- Test grove11 wykrył błąd składni w oddzielnej kompilacji dekoracji. Tej próby nie użyto do potwierdzenia jakości. Po naprawie skryptu grove12 zakończył 134 kontrole techniczne. Nowy układ czeka na sprawdzenie razem z przebudowaną Wałową.


- Po wymianie dekoracji balkonów odrzucono cityZW oraz structuresZS z błędem GDScript. Powtórzenie cityZX i structuresZT obejmuje 60 zdjęć fasad, 30 ujęć pomocniczych, 967 czystych pomiarów. Weryfikacja archiwum exportH potwierdza zgodność z tą parą. Ponowny rozruch w Forward+ na pełnym ekranie w rozdzielczości 1920 x 1080 zakończył 17/17 prób i 6/6 testów ruchu przy różnych limitach FPS. PCK 0ebe2cab5ed5d717134d9aca29ee9629f73adb5773044ef1ea211f4d0937d9cb. Trasy z tej rewizji mają osobną serię 1798479452240543800.
- Po eksporcie H zdiagnozowano niekompletną ścianę DD15 na podstawie współrzędnych GUGiK. Dolny okap oficyny na 3,76 m maskował podział frontu sięgającego 9,29 m. eaves660.py dopasowuje wysokości do odpowiadających im krawędzi, z tolerancją 3,1 cm w poziomie. 78 rekordów uzyskało dodatkowe dane, w tym dawny obrys D647, który pozostaje wyłączony po rozbiórce. Zmiany obejmują też odmienne witryny lokali zidentyfikowanych w danych OSM 11368853883 oraz 13814868225. Nowsze zmiany nie są częścią eksportu H.


- Po H rozbudowano rejon Kupieckiej, Waryńskiego i Goldhammera. Źródła F129 i F130 oraz pomiar ulic wyznaczają orientacyjne położenie. Nowe elewacje Wałowej 26, 30, 32, Goldhammera 1 i Wałowej 12 mają oba wyniki powyżej 80 w eksporcie J. W tym samym pakiecie dwa zaliczenia na 26 wizualnych kategorii, 17/17 prób gry oraz 6/6 testów ruchu przy różnych limitach FPS. PCK 0b93b4e4adfec1c4c6dfb277e19b0d21425213f97f161518a318beb161fbc006.
- W J obraz z samochodu na Lwowskiej ujawnił pionowy uskok. Na granicy starej i nowej części siatki wygładzanie krawędzi łączyło punkty z przeciwnych końców sąsiednich wierszy. Ograniczono zakres sąsiedztwa. Największa różnica wysokości w pasie P6 spadła z 7,752 do 0,125 m na 1 m. Nowe obrazy riderD i skan grade_scan.py potwierdzają usunięcie błędu, także w próbach dynamicznych w obu kierunkach. Nie zastępują pełnej kampanii.
- W cityAAE sprawdzono 982 obrysy. Żaden pomiar structuresAAA nie wykrył problemu technicznego. Odbiór wizualny nadal otwarty. Klatka DBAC i kamera twLE10 wymagają korekty. Po teście skyD rozdzielono w river660.py pas chodnika od jezdni, bez zmiany wysokości. Wykonano porównanie bitowe wszystkich wysokości. Ponowne zdjęcia i kontrola geometrii w toku.


- Eksport K, rewizja 8d4f1278b19f633e, PCK 2981baa4cdc2977bbff332f59a9dad27fef509626be7a66c62cf051cd152b29e. Pomiary 983/983. Kontrola cityAAG obejmuje 66 obiektów na 330 zdjęciach i 41 widokach pomocniczych, 55 spełnia oba progi, 11 odrzuconych i 917 czeka na ponowną ocenę. Wśród zaliczonych DH Świt 85/85, DBAC 82/80. Na świeżo wypakowanej grze 17/17 oraz 6/6 testów przy różnych limitach FPS. Wymagane 1482 próby przejazdów i przejść w serii 1798482296372217800, jeszcze bez kompletu wyników. Zatrzymanie na 210018534 skutkuje nowym badaniem momentu startu w ruchu ulicznym.
- Porównanie terenów przed i po separacji chodników potwierdza zniknięcie 157 błędów na granicy asfaltu, niezależna weryfikacja obejmuje cztery obrazy Bernardyńskiej. Dziewięć pól wewnątrz ścieżek, prawdopodobne fragmenty zieleni, wymaga porównania z fotografiami.
- Po K wprowadzono 18 słupków, dwa wsporniki i tarcze D-6 przy dziesięciu przejściach. Są to przybliżone lokalizacje przy punktach OSM. Po kontroli prześwitu skoku deskorolką podniesiono tablice o 107 mm, nowy minimalny prześwit 2,2855 m. Testy ruchu i stan graficzny wymagają sprawdzenia na nowej kompilacji. Dodatkowe ujęcie drzwi E813 potwierdziło 81/80 w cityAAH. Po dołączeniu dwóch obrysów zaplecza ul. Brodzińskiego (DDC1, D72A) wykryto zanurzenie brył w terenie, w tym brak kontaktu z D72A. Wymagana rekonstrukcja wysokości i kolejny test.
