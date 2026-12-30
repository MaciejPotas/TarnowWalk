## 2026-12-30 - Przerwa po W660C105-DIAGNOSTICS

Poczekać na oceny użytkownika i folder Diagnostics. Nie wznawiać kampanii ani nie rozpoczynać przebudowy za Basteją i zmian ruchu przed odrębną decyzją. Lokalne devC104 pozostaje osobno. Po zgodzie zacząć od aktualnego main i porównać odczyty GPU oraz powtarzalne pary 00/B.

## 2026-12-30 - Przerwa po W660C103

Prace wstrzymane na prośbę użytkownika. Po wznowieniu zacząć od aktualnej gałęzi `main`. Zmiany C102 i C103 są w kodzie gry. Wcześniejsza łatka devC102 jest archiwalna i nie wymaga stosowania.

Do sprawdzenia po wznowieniu pozostają działanie po integracji w Windows, wyniki kampanii C98, pięć dojść do drzwi, rozbieżności mapy D647 i krawędzi Bastei oraz odbiór wizualny. Plan dalszych zmian w galerii przy Wałowej pozostaje poza C103.

## Historia prac

## 2026-12-30 - W660C103, Basteja przy Wałowej 25

Poprawić osiem przęseł od strony Wałowej i przeszklenie wejścia do galerii. Sprawdzić nową geometrię, zachować pomiary powłoki i porównać ujęcia. Nie zmieniać głównego projektu w trakcie kampanii C98.

## 2026-12-30 - W660C102, schody na Bernardyńskiej

Przeliczyć proporcje Bastei przy Wałowej 25, odtworzyć blachę dachu i strzelnice. Zachować osobną kopię do końca pomiaru tras. Do wyjaśnienia pozostało 5 przypadków dojść do drzwi.

## 2026-12-30 - W660C101, paczki i analiza ścian przy schodach

Pracować od devC101 w devC102. Przed zmianami potwierdzić rzeczywisty zasięg obu murów w silniku. Sprawdzić sumę powierzchni i maksymalne wystawanie detali, alternatywne wejścia i ścieżki piesze. Osobno obsłużyć weryfikację wyłączeń w access_index.py i test_door_stance.py oraz porównanie do C98 w test_tarnovia_bank.py. Zachować zmierzone pozycje i pełny zestaw profili do porównań. Po zakończeniu kampanii C98 zachować niezależny raport, nie modyfikować w trakcie kodu głównego.

## 2026-12-30 - W660C101, synchronizacja zdjęć deskorolki

Do zakończenia kampanii 1798605992449930500 nie zmieniać głównego kodu ani pilota. Po zapisaniu wyniku porównać devC98 i devC101, włączyć sprawdzone pliki district.gd, geometry_cache.gd, inspect.gd, tarnovia_bank.json, verify.gd, views.gd i zydowska.gd z v660. Następnie ponowić offline targeted.py W660C101. Kontynuować analizę progu DB7B przy GrandStair_011 i GrandWall_035 oraz dojść D63D i DC6E w osobnej kopii. Nadal wymagana niezależna weryfikacja budynków.

## 2026-12-30 - W660C100, Żydowska 4

W devC101 trwa test synchronizacji pięciu ujęć deski. Zweryfikować 5 zdjęć i zgodność z surową telemetrią, pomiary D76E, DD3D i sąsiednich progów. Nie zmieniać głównego kodu do zakończenia kampanii 1798605992449930500. Dalsza kontrola DB7B, D63D oraz DC6E ma uwzględnić schody i ściany starszych obiektów.

## 2026-12-30 - W660C99, skarpa przy DD3D i rozbieżność zdjęcia skoku

Pozostaw devC99 osobno. Trwa kontrola elewacji Żydowskiej 4 w devC100. W devC101 sprawdzić zgodność zdjęć i próbek fizyki podczas jazdy na desce bez zmiany dynamiki i wymagań testu. Zachować wyniki kampanii C98 po zakończeniu. Zbadać schody DB7B oraz przesłonięte wejścia D63D i DC6E.

## 2026-12-30 - W660C98, dojścia i ponowny test tras

Trwa kampania 1798605992449930500 na torze 98, jobs 1. Po zakończeniu zachować wynik niezależnego raportu. Oddzielnie zbadać pozostałe osiem dojść i konflikty w planie, uwzględnić schody i wysunięte cokoły. Nie nadawać odbioru architektury na podstawie testu dojścia.

## 2026-12-30 - W660C97, potwierdzony przejazd na Krakowskiej

Po zakończeniu pełnej kampanii C86 zachowaj jej wyniki i wprowadź sprawdzony wariant pilota z devC97. Oczekiwany skrót 66857be4101c2455ebcc253036b108535fcd1f5cc46c6d1a2915c044172abee6. Przed przyjęciem zmian terenowych C98 sprawdź stan sześciu progów, 64 dodatkowe pomiary i brak regresji.

## 2026-12-30 - W660C96, wysokość terenu przy 1161

Kontynuuj od devC96. Drzwi 1161/3/0 mają poprawny poziom podłoża, ale zbyt duże nachylenie poprzeczne. Zbadaj podesty w 7 miejscach na stromym gruncie. W tle C97 z kierowcą testowym podchodzącym ostrożniej do odcinków zawężonych przez parkowanie. Wynik C86 zachowaj oddzielnie. Sprawdzone zmiany devC96 to dziesięć plików względem devC86, w tym district.gd.

## 2026-12-30 - W660C95, niezaliczona próba mijania na Krakowskiej

Prowadź dalej pomiary wysokości 1161 w devC96. Zbadaj pierwszeństwo przed zajętym odcinkiem zawężonym przez postój, bez osłabiania reguł hamowania i limitów. Zachowaj pierwotny zapis jazdy C86 i oddzielny raport C95.

## 2026-12-30 - W660C94, obie tarcze zegara ratusza

Nie modyfikuj głównego kodu ani pilota testów do zakończenia kampanii 1798602624658213900. Po zakończeniu zapisz wyniki C86, porównaj kopię główną z devC86 i przenieś sprawdzone zmiany z devC94. Względem C90 dochodzą zmiany hall.gd, hall_clock.gd, views.gd i geometry_cache.gd. Zbadaj zmianę toru o 0,9 m na Krakowskiej w kierunku powrotnym po około 3 m. Sprawdź rzeczywiste obrysy zaparkowanych samochodów, manewr i miejsce przy krawędzi. Bez omijania wymagań testu i usuwania przeszkód. Wróć do 15 wskazań z pavement.for_review.

## 2026-12-30 - W660C93, pomiar od poziomu chodnika

Kandydat devC94 od devC93. Sprawdź tarcze zegara D7D1 i dokumentację zdjęciową. Do 15 pozycji z pavement.for_review w stances-W660C93.json wróć bez ingerencji w historyczne pomiary. Kontynuuj testy zbiorcze oraz porównanie kampanii C86.

## 2026-12-30 - W660C92, prześwit dla pieszego i przekrój galerii

Pracuj w devC93. Zachowaj pomiary dla C92. Rozróżnij kolizje ze stopniem lub chodnikiem od ścian DF7D, E16E i osm-999704096. Sprawdź ustawienie na faktycznej wysokości podłoża, dojście w poprzek oraz zachowane wejścia. Po kampanii C86 zbierz wynik i włącz wyłącznie potwierdzone zmiany z kopii roboczej.

## 2026-12-30 - W660C91, drzwi przy cokołach i pomiar prześwitu

Kontynuuj w devC92 na podstawie devC91. Sprawdź 15 promieni na każde z 2076 badanych miejsc na drzwi. Pieszy ma promień 0,31 m według jawnego pomiaru qa/frontage, podczas wysiadania gra sprawdza promień 0,35 m. Uwzględnij rzeczywistą obwiednię galerii przy Wałowej 25 i geometrię fundamentu Rynku 6. C86 pozostaje zamrożone do ukończenia kampanii 1798602624658213900.

## 2026-12-30 - W660C90, pełna inspekcja w jednym uruchomieniu

Główna kopia C86 pozostaje bez zmian podczas kampanii 1798602624658213900 na torze 86. Kolejne zmiany na kopii devC90. Dopiero po zakończeniu kampanii zapisz wyniki, sprawdź różnice względem devC86 i włącz poprawki. C90 zmienia closed_doors.gd, hall_crest.gd, inspect.gd, verify.gd i yards.gd. Dalsze kontrole po przygotowaniu i zmianie nazwy ZIP rób przez qa/capture_districts.py W660Cxx --unpacked --combined --inspect-city --daylight --only=lista. Potem access_index.py z --original W660C74, targeted.py z --candidate, edge_index.py, frame_audit.py i test_service_garages.py przy ujęciach trzech garaży. Sprawdź pozostałe wskazania planu, dojście do E24E, sąsiednie oficyny i dokumentację pozostałych zapleczy. Nie zakładaj wejścia z Przecznicy Strusińskiej bez fotografii.

## 2026-12-30 - W660C89, wspólne uruchomienie i granica E24E

Sprawdź W660C90 z --inspect-city. Wpis E24E/1/1 dochodzi do 87 potwierdzonych drzwi zablokowanych, druga ściana E24E na odcinku 10 jest wspólna z E18F. Nie zakładaj istnienia alternatywnego wejścia. W trzech podwórzach zweryfikuj 19 bram i osprzęt. Trwa pełny przebieg C86.

## 2026-12-30 - W660C87 i C88, scalanie testów

Sprawdź W660C89, --combined --inspect-city --daylight. qa/compare_capture_modes.py W660C86 W660C89 dopiero po pełnym odbiorze pomiarów. W devC90 trwa praca nad bramami na trzech zapleczach bez zdjęć. W tle C86 1798602624658213900. Nie zastępuj głównego środowiska do czasu zakończenia kampanii.

## 2026-12-30 - W660C86, integracja i przekazanie

Trwa kampania 1798602624658213900, tor 86, wersja a2d4d37d97182946. Osobno devC87 bada --inspect-city. Zachowaj główną kopię na C86 do zakończenia kampanii, dalszy rozwój na kopiach. Następnie zapisz wyniki, uwzględnij test Krakowskiej. C83 i C85 pozostają odrzucone. Nie przeliczaj dawnych ocen jako nowych odbiorów.

## 2026-12-30 - W660C86, pokrycie dachu i widok rotundy

Pozostań na devC86 do końca kampanii C76. Bez zmiany ruchu C83 i C85. Przed włączeniem sprawdź stan głównej kopii względem devC76. C87 osobno sprawdzi opcję wspólnego uruchomienia inspekcji, hotelu, prób i ujęć na bazie C86. Trzeba porównać obie metody z niezależnym przebiegiem C86, w szczególności wykrywanie kolizji i geometrię. Nie zmieniaj kryteriów odbioru.

## 2026-12-30 - W660C84 i C85, odrzucone próby

Kandydat devC86 z C84 przenosi 453 trójkąty bez zmiany ich pozycji do osobnej siatki i sprawdza widoczny materiał podczas zdjęć, koryguje położenie drzewa przy rotundzie. Wykonaj porównanie obrazów przed przyjęciem. Bez zmian ruchu C83 i C85. Sprawdź końcówkę kampanii 1798599938031584800.

## 2026-12-30 - W660C83, pierwsza próba mijania

Zweryfikować C84 na bazie C82, w tym 453 trójkąty dachu i zdjęcia ogrodu. C85 testuje ten sam kod mijania na zamrożonym mieście C76. C76 nadal bada pełne trasy.

## 2026-12-30 - W660C82, ogród seminarium

W następnej kopii skoryguj nasadzenia przy zachodniej rotundzie. Sprawdź mechanizm zatrzymania na przejściu 210018534, zachowaj 13 s i pierwszeństwo. Przed integracją potwierdź zamknięcie kampanii C76. Dla Bastei porównaj tower, drum i context z surowym pomiarem. Ostatnie wydanie C78.

## 2026-12-30 - W660C81, kontrola dzienna

devC82 powstaje z devC81. Odtworzyć ogród przy DDB9, zbadać Basteję, zachować kontrolę niezależną. Kampania C76 1798599938031584800 trwa. Nie zmieniaj głównej sceny przed zamknięciem kampanii. Ostatnie wydanie C78.

## 2026-12-30 - W660C81, rozpoczęto kontrolę dzienną

Po zakończeniu sprawdź docs/v660/evidence-yardW660C81.json, access-W660C81.json i grafiki z ../qa/yardW660C81/views. Zlecono też kontrolę offline po pojawieniu się logu. W razie błędu sprawdź log przed ponowieniem. Kampania C76 1798599938031584800 nadal analizuje kierunek powrotny. Główna kopia ma niezmienioną scenę C76. Ostatni pomyślny kandydat to devC80. Ostatnia wersja w Bibliotece to C78 wraz ze źródłami, galerią Zakątnej i osobnym skryptem cleanup660.py.

## 2026-12-30 - W660C80, spadek chodnika i prześwit

Kontynuacja na kopii devC80. C76 zakończyła kierunek do przodu z 740/741, trwa powrót. Gdy kampania 1798599938031584800 skończy oba kierunki i próby dodatkowe, użyj raportu i włącz poprawki względem devC76 po sprawdzeniu zmian. Kolejna kontrola powinna objąć dziewięć dominant z zaległości AT w dziennym świetle. Nie przenoś ocen między wersjami. Sprawdź również 49 pozostałych wskazań. Nie przywracaj zmiany ruchu C79.

## 2026-12-30 - W660C79, przekazanie C78 i próba ruchu na przejściu

Dalszą pracę rozpoczynaj z devC78. Nie włączaj zmian ruchu devC79. Kampania C76 ma identyfikator 1798599938031584800 i tor 76. Po zakończeniu zapisz wyniki, włącz udaną wersję z devC78, następnie zweryfikuj zgodność z grą. W trakcie kampanii używaj kopii. Kolejny krok to ograniczenie błędów wejść oceniając rzeczywistą przestrzeń dla pieszego przy 62 pozostałych wskazaniach oraz poszukiwanie zdjęć dla Zakątnej.

## 2026-12-30 - W660C78, 74 zasłonięte wejścia i Zakątna

Kampania C76 trwa na niezmienionym kodzie. Po jej zakończeniu porównać devC78 względem devC76 i włączyć sprawdzone pliki. C79 osobno bada zator na przejściu dla pieszych. DC33 wymaga zdjęcia od strony ulicy. Południowe ujęcia pokazują 2 okna, uskok cokołu i brak wejścia. Nie wyznaczać fikcyjnego portalu. Zbadać pozostałe wskazania planu.

## 2026-12-30 - W660C77, pomiar pełnej szerokości drzwi

Sprawdzić C78 z osobną nazwą zmiennej kamery, pomiarem także za pominiętymi drzwiami i kontrolą widoku Zakątnej od południa. Kampania C76 powtórzyła zatrzymanie auta na 210018534.

## 2026-12-30 - W660C76, ściany graniczne i wejścia sklepów

Trwa kampania 1798599938031584800 na kopii C76. Sprawdź DC33, E0B4 i 136 wskazań planu. Weryfikuj wejścia ręcznych modeli oddzielnie od wygenerowanych. Zachowaj historię wyników. Dalsze zmiany gry w osobnym katalogu.

## 2026-12-30 - W660C75, kontrola ścian i widoków sklepów

C76 - sprawdzić krótsze współliniowe ściany, zachować widoczne piętra. Uzupełnić pomiar oddzielnie wykonanych wejść przy Żydowskiej i placu Rybnym. E0B4 ma pasaż w basztowa.gd, nie dostawiać drzwi.

## 2026-12-30 - W660C74, pomiar stolarki na granicach

Sprawdzić wysokość dolnej i górnej krawędzi oraz pełną szerokość otworów, zachować otwory wystające ponad dach i ściany bez jednoznacznego sąsiada. Skontrolować różnicę w rejestrze wejść i potwierdzić zewnętrzne kadry pomiarem po zmianie.

## 2026-12-30 - W660C73, osiem par wspólnych ścian

Nie powtarzać C73 w Godocie. Sprawdzić pozostałe styki obrysów z inwentaryzacji i położenie otworów, przede wszystkim CEBA, E4CB i Krakowska 12. Zachować warunki odbioru. Oddzielnie rozwiązać zator 210018534, nie powtarzać zmiany pilota. Wykonać ponowny test po zmianie ruchu.

## 2026-12-30 - W660C72, dojścia przy wspólnych ścianach

C73 ma objąć osiem par ścian i kontrolę przestrzeni przed drzwiami E931 i 10F0 oraz trzy obligatoryjne ujęcia Burku. Sprawdzić również ujęcia DBC1 i różnicę między wysokością zmierzoną a geometrią dachu.

## 2026-12-30 - Udostępniono W660C71

C72 - CEBA ma wejście na wspólnej ścianie E931. Sprawdzić również 10F0. DBC1 to ośmioboczny budynek przy ciągu pieszym 926328138. Porównać obrys i wysokości, nie kwalifikować do przybliżonej akceptacji.

## 2026-12-30 - W660C71, Wałowa 10 i wejścia

Dokończyć weryfikację archiwum źródeł C71. Pozostają 1246, 0EFA, CEBA, 128F, osm-221182514 i DBC1. Sprawdzić przebieg granicy CEBA przy E931 i elewację Krakowskiej 12. Do osobnego testu 210018534 po zmianie ruchu, bez powtarzania identycznej próby. Bez przenoszenia zaliczeń C56 na C71.

## 2026-12-30 - W660C70 korekta okien i kontrola odległości

W C71 skontrolować odległość od uskoku, pełną projekcję i marginesy przejść na obrysach E4AC, 1291 i 12D7. Nie zmieniać obrysów. Przygotować porównanie zdjęć z gry.

## 2026-12-30 - W660C69 Wałowa 10

W C70 przenieść tablicę między oknami i sprawdzić rzuty na faktyczne szklenie. Sprawdzić trzy wąskie przejścia i wejście do kiosku. Zachować blokadę CEBA na styku z E931.

## 2026-12-30 - W660C68 pomiar Wałowej 10

Zbudować cokół z wnękami i uzupełnić portal od Wałowej. Zachować istniejące otwory, podziały parceli i pomiar wejścia. Obejrzeć pięć ujęć w jednej sesji.

## 2026-12-30 - C67 Krakowska

Zachować oryginalnego pilota. Kontynuować niezależnie prace nad Wałową 10 i obserwację kampanii C56.

## 2026-12-30 - W660C66 Głowackiego 6

Trwa kampania C56. Nie zmieniać jej wejść. Sprawdzić 210018534 i cokół E167.

## 2026-12-30 - W660C65, ponowna kontrola wejść

Rozpoczęto C66 z rejestracją obu portali przy Głowackiego 6. Sprawdzić głębokość stopni, położenie zadaszeń i projekcję. Kampania C56 po zakończeniu kierunku podstawowego (740/741) sprawdza powrót. Bez równoległej drugiej kampanii.

## 2026-12-30 - W660C64 i pomiar W660C65

Trwa kampania 1798595544841124800 (56, 1 pracownik) i freeze_report.py --watch. Nie ponawiać. Trwa też C65 w ../qa/devC65/game, 105 obiektów. Po zakończeniu uruchomić qa/targeted.py W660C65 --candidate devC65, qa/edge_index.py W660C65 oraz qa/frame_audit.py yardW660C65. Sprawdzić D65C, 1161 i dodatkowe powierzchnie wejściowe w ../qa/probeW660C65/surfaces.json, zwłaszcza w DDF5. Główna wersja C56, zintegrować później wyłącznie sprawdzone pliki v660/courtyards.gd, door_audit.gd i geometry_cache.gd.

## 2026-12-30 - W660C60 do W660C63, próby na przejściu

C64 w ../qa/devC64/game, nowe sterowanie wymijaniem, test 76 prób na pasie 64. Zachować limity i kontrole, nie przenosić nieudanych wariantów. C64 ma również zmiany door_audit.gd z pomiarem wejścia D65C i przeciwnym wejściem 1161, do sprawdzenia w kolejnym rozpakowanym eksporcie.

## 2026-12-30 - W660C58 i W660C59, odtworzenie i wejścia od podwórek

C60 odtwarza zator z rejestracją otoczenia pierwszego auta. C56 kontynuuje pełną kampanię. Pracować na kopii devC59, zachować główne pliki. 1161 sprawdzić inne drzwi. DDF5 odtworzyć położenie z istniejących otworów, uniknąć tworzenia wymyślonych drzwi.

## 2026-12-30 - W660C56 opublikowany, C57 i odtworzenie C58

C56 w toku. C58 odtwarza 76 prób z zapisem położeń ruchu, ../qa/streets/prefix/58/bin/961a8935c5ea41. C59 rejestruje dojścia od strony drzwi dla 27 ścian sprawdzonych na planie. Zweryfikować 9 punktów terenu i kadry. Nie uznawać samych zbliżeń za odbiór.

## 2026-12-30 - W660C56, Bernardyńska, dojścia i ruch pieszy

Kampania 1798595544841124800 na pasie 56, runtime 25fce64d269d547f, trwa. Nie zmieniać głównych skryptów do zakończenia. Uruchomiono osobno freeze_report.py --watch. W ../qa/devC57/game sprawdzić rejestrację istniejących wejść courtyards.gd bez korekty spadku. Uzupełnić wyniki i obejrzeć kadry.

## 2026-12-30 - W660C54 i W660C55, pomiary po zamknięciu C43

W660C56 w ../qa/devC56/game koryguje CEA8-right. Trwa wspólna kontrola 175 obiektów. Po weryfikacji obrazu i danych przenieść zmiany do game, ponownie sprawdzić zgodność i uruchomić kampanię 56.

## 2026-12-30 - W660C53, przegląd wejść i trasy C43

C54 (devC54) sprawdza poprawionych pięć kamer oraz wejścia przy wspólnych ścianach E86A/C/D. C55 (devC55) dodatkowo sprawdza ograniczenie prędkości ruchu przy graczu pieszym, jeden test obu kierunków 12 dróg na pasie 55. Nie zmieniać głównego projektu przed zamknięciem C43. Raport freeze_report.py --watch już uruchomiony.

## 2026-12-30 - W660C52, przerwany test wejść

Kontynuować ../qa/devC53/game. Po zakończeniu pomiaru probeW660C53 uruchomić jedną sesję 105 obiektów. Odczytać 96 wpisów threshold view i sprawdzić reprojekcję drzwi, widoczność progów, kamery oraz kadry. Wyjątki bez potwierdzonego wejścia zachować jako otwarte.

## 2026-12-30 - W660C51, Bernardyńska i ściana przy dojściu do Sikorskiego

W660C52 działa z kopii ../qa/devC52/game. 105 obiektów, w tym 96 do pomiaru wejść. Pozostałe cztery z listy 100 mają indywidualnie ustawione kadry. Zweryfikować ujęcia i raporty, nie zmieniać statusów z AT na podstawie samych testów. C43 w toku, seria powrotna 571/741. Integracja dopiero po kampanii.

## 2026-12-30 - W660C49 opublikowany, pomiar W660C50

Następna kopia ../qa/devC51/game z C50. Poprawić przesłonięte przez tynk przeszklenie i narożniki cokołu E86D. Przywrócić szerszą listę kadrów przy następnym dużym eksporcie. Kampania C43 w drugim kierunku, zachować główne skrypty.

## 2026-12-30 - W660C49, seminarium i Muzeum Diecezjalne

Po zakończeniu bieżącej kampanii C43 1798592623771690100 zachować raport i przed zmianą głównych plików sprawdzić porównanie z freeze.json. Siedem zmienionych skryptów devC49 względem C43 w v660 to extensions.gd, geometry_cache.gd, inspect.gd, motion_academy.gd, seminary.gd, verify.gd i views.gd. Następna praca w ../qa/devC50/game. Poprawić twB24, twB24a oraz kamery E86D. Po integracji ponowić qa/targeted.py bez --candidate.

## 2026-12-30 - W660C48, kadr portalu i kontrola renderów

W660C49 z ../qa/devC49/game. Po teście sprawdzić trzy lampy w logu z grafiką, dziewięć parapetów i portal. Uruchomić qa/targeted.py W660C49 --candidate devC49, qa/edge_index.py W660C49, qa/frame_audit.py yardW660C49 oraz qa/compare_academy.py W660C49. Testy C43 mają pierwszy kierunek 741/741, trwa drugi. Nie przenosić wyniku na C49.

## 2026-12-30 - W660C47, latarnie i portal DD1B

W660C48 trwa w ../qa/devC48/game. Nowa kamera DD1B-detail od strony placu. Sprawdzić test_academy i test_garden, gallery compare_academy, wyniki układu sąsiednich budynków oraz położenia kamer. Zachować główne skrypty C43 i qa/streets/pilot.gd do zakończenia kampanii.

## 2026-12-30 - W660C46, wejście od ogrodu

Pracować w ../qa/devC47/game. Sprawdzić występy nadproża i parapetów oraz cztery latarnie na podstawie MultiMesh. Sprawdzić 5 ujęć każdej z dwóch elewacji. Nie naruszać kampanii C43 podczas dalszych testów.

## 2026-12-30 - Pomiary W660C44 i W660C45, ogród WSD

Trwa test W660C46 z ../qa/devC46/game. Dopasowanie stopni do 51 próbek gruntu i 39 dodatkowych testów kontaktu na szerokości wejścia. Zachować C43 w głównych plikach do zakończenia kampanii 1798592623771690100. Sprawdzić także ujęcia DD1B.

## 2026-12-30 - Udostępniono W660C43, pomiar DDB9

Kampania 1798592623771690100 trwa w lane 43 (pierwszy kierunek 42d4f3dd11a7c2), pozostawić główne v660 oraz pilot.gd bez zmian. Osobno trwa pojedynczy pomiar --probe W660C44 z ../qa/devC44/game. Nie powtarzać. Wczytać ../qa/probeW660C44/surfaces.json i surfaces.bin przez mesh_audit.surfaces. Wyodrębnić City/Survey backdrop -1 4, OldTownEast/WSD_Garden_DDB9, obejrzeć trójkąty obrysu 47-62. Do dalszych zmian skopiować devC44/game do devC45/game. Powiązać odsadzenie i podpory z fizyką oraz sprawdzić w jednym przebiegu również DD1B. Lista celów jak C43 plus DDB9,DD1B.

## 2026-12-30 - W660C43, Krasińskiego 8 i flota

Kampania 1798592623771690100, lane 43, już uruchomiona. Nie startować ponownie. Chronić bieżące v660 i qa/streets/pilot.gd. Po zakończeniu wykonać freeze_report.py, zweryfikować 1500 śladów i zapisać campaign-W660C43.json. Kontynuować w ../qa/devC44/game, kopii devC43. DDB9 obejrzeć podcień i okrągłą klatkę schodową. DD1B poprawić oświetlenie, wsporniki latarń i nadproża. Nadal potrzebne niezależne oceny.

## 2026-12-30 - Krasińskiego 8, W660C42

C43 ma dodatkowy pas cegły w poziomie górnych okien wieży i niższy odcinek przy dachu skrzydła. Sprawdzić również 354 próbki północnej ściany, obejrzeć pięć zdjęć, zweryfikować kontrolę położenia kamer. Po kontroli przejść z wersji głównej C39 do devC43.

## 2026-12-30 - Krasińskiego 8, W660C41

Trwa weryfikacja C42. Sprawdzić ciągłość cegły, obecność ogrodzenia, detal wieży oraz wszystkie pięć kamer D678. Porównać ze zdjęciami p1090371, 372, 374, 377, 381, 382 z serii z lipca 2021. Po kontroli zintegrować dziewięć plików względem W660C39 i powtórzyć targeted.py, edge_index.py i testy Python.

## 2026-12-30 - Pełne trasy C37 i koła C40

Trwa eksport W660C41, kopia devC41 powstała z devC40. Sprawdzić D678 i D677 oraz trasę 1036991616, 210018542 i 1037212953. Włączyć zmiany z devC41 po sprawdzeniu zmian względem devC39. W oznaczeniu Swit_gate doprecyzować lokalizację, C40 pokazuje ulicę i narożnik, nie widać samej bramy.

## 2026-12-30 - W660C39, samochody i deskorolka

Trwa badanie C40 w izolacji. Porównać felgi, czytelność całego auta, zdjęcie bramy przy Świcie. W razie powodzenia dograć zbiorczy test rozgrywki i budynków. Wciąż chronić zamrożoną kampanię C37.

## 2026-12-30 - W660C39, odbudowa i analiza krawędzi

Sprawdzić wynik fleetW660C39 i powiązać z przebiegiem 1362 próbek jazdy. Zakończyć analizę 1798589663780444300 na C37. Do tego czasu nie zmieniać głównego v660. Następnie połączyć dziewięć plików devC39, zweryfikować ponownie targeted.py oraz edge_index.py.

## 2026-12-30 - W660C39, pawilony i kontrola widoków

Kampania 1798589663780444300 nadal bada C37. Nie zmieniać głównego v660 do jej zakończenia. Eksport C39 przygotowany przez --candidate devC39. Potwierdzić odtworzenie EXE i PCK z paczki źródłowej. Zestawić 57 odchyleń z pomiarami dodatkowymi na tej samej wersji i wybrać te, które wymagają dalszych prac w modelu. Po kampanii przenieść wyłącznie zmienione pliki gry, chroniąc bieżące QA.

## 2026-12-30 - W660C38, Burek i Żydowska

Pracować w ../qa/devC39/game, kopii devC38. Poprawić ujęcia E424, E3B3, E2B5 i DDB2. Sprawdzić ekspozycję w kioskach i detale stoisk. Przygotować porównanie z wcześniejszymi ujęciami. Po zakończeniu kampanii 1798589663780444300 zweryfikować ślady i włączyć sprawdzone zmiany do gry. Nie przepisywać wyników na kolejne rewizje.

## 2026-12-30 - Udostępnienie W660C37 i początek C38

Kontynuować 1798589663780444300, lane 37, pierwszy kierunek 3bbf793afb50fb. Po zakończeniu wykonać freeze_report.py, zachować wynik w docs/v660 i przeanalizować błędy. Zmiany C38 w ../qa/devC38/game/v660/swit.gd i market_collision.gd. Nie przenosić ich w trakcie kampanii. Dodać sprawdzenie nawierzchni EastDrive i porównać DE03-control, DD51 w kolejnym eksporcie. Powtórzyć test_shop_offsets.py, test_drum_offsets.py i pozostałe kontrole. Obrys Wałowej 25 odcinek 5 wyjaśniony geometrycznie w mapped-W660C37.json. Osobno zbadać pozostałe odbiory architektoniczne.

## 2026-12-30 - W660C37, Ratusz, Wałowa, brama i Świt

Nie powtarzać kampanii 1798589663780444300. Sprawdzić jej raporty oraz wszystkie 1500 śladów po zakończeniu. W czasie kampanii rozwijać zmiany oddzielnie. Przy Świcie poprawić wygląd styku asfaltu ze śniegiem. Dla Wałowej 25 zbadać odcinek 5 oraz dla Rynku 2 odcinek 3 DD51. Dokończyć ocenę elewacji Ratusza i Baszty. Nie nadawać PASS na podstawie samego dopasowania kolizji.

## 2026-12-30 - W660C36, kontrola diagnostyczna

Weryfikować W660C37 po rozpakowaniu. W logu graficznym sprawdzić 237 transformacji. W logu bez grafiki sprawdzić wszystkie 85 próbek podjazdu pod warstwą terenu i osobno wierzch. Wykonać targeted.py, edge_report.py, shared_edges.py, survey_context.py, test_west_aliases.py, test_mapped_edges.py, test_tower_join.py, porównanie compare_c36.py W660C37. Sprawdzić DE03-control.

## 2026-12-30 - Pełny test W660C35 i integracja W660C36

Trwa eksport W660C36 w głównych źródłach. Sprawdzić nowy profil rampy, bramę, położenie rzeźb, siatki, przejazdy i porównania na 66 obiektach. Nie powtarzać kampanii C35. Po potwierdzeniu źródeł rozpocząć pełną kampanię z poprawionym pilotem i sprawdzić także podcienia w obu kierunkach.

## 2026-12-30 - C36b, powtórka Targowej i Katedralnej

Powtórka a4c3c4b414d32d sprawdzona. Dokończyć ocenę pełnej kampanii C35 i przenieść tylko 11 wskazanych niżej plików. Zachować aktualne paired.py, review.py, README.md i run.py z głównego projektu. Po eksporcie sprawdzić geometrię i rzeczywiste kadry C36.

## Po próbie C36b

Wyniki 1cfe458df7d319 w paired-C36b.json sprawdzone. Sprawdzić prefix/136/bin/a4c3c4b414d32d i uruchomić dla niego review.py --run po zakończeniu. Sprawdzić drugi kierunek c60212e80f8d29 oraz wyniki łączników, menu i parkowania w kampanii 1798586971500638000. Pierwsze 8 problemów w drugim kierunku C35 obejmuje Targową, Katedralną, Krakowską, Powstańców Warszawy, Katedralny 3 i szkołę na Bema.

Po zakończeniu kampanii porównać z freeze.json pliki gry, dołączyć zmiany z ../qa/devC36/game wyłącznie w qa/streets/pilot.gd oraz v660/bastion.gd, district.gd, hall.gd, hall_crest.gd, inspect.gd, lime.gdshader, masonry.gdshader, square.gd, swit.gd i views.gd. Nie przenosić README.md ani run.py z katalogu roboczego. Zachować zmiany QA w głównych źródłach. Wykonać eksport W660C36 i grupowaną weryfikację, rozszerzyć poprzedni zestaw 63 obiektów o E16F, E16E i DE03. Sprawdzić przebieg test_c36_access.py, test_tower_join.py, test_mapped_edges.py i pozostałe pełne kontrole. Porównać zdjęcia Ratusza, Wałowej 25 i Baszty. Nie nadawać odbioru na podstawie samych testów tras.

## Po próbie C36a

Sprawdzono serię 5e7a69d1682807, patrz paired-C36a.json. W ../qa/devC36/game pozostają do przeniesienia qa/streets/pilot.gd, v660/district.gd, v660/square.gd i v660/swit.gd. Nie przenosić starszego README. Trwa drugi kierunek C35, c60212e80f8d29. Zbadać błędy tego kierunku. W międzyczasie na kopii roboczej dopracować detale attyki Ratusza i elewacji północnej. Przed kolejnym eksportem włączyć do kontroli wizualnej E16F, DE03 i D7D1.

## C36 w przygotowaniu

Dokończyć kontrolę prób w ../qa/devC36/qa/streets/paired/36/bin. Sprawdzić 1036649397, 1036649386 i 1036649387 oraz brak regresji przy Katedralnym 3 i szkole. Odczytać oba kierunki kampanii 1798586971500638000. Po jej zakończeniu porównać skróty z freeze.json przed przeniesieniem zmian z ../qa/devC36/game do gry. Sprawdzić ulicę Bandrowskiego w różnych fazach ruchu. Zachować osobne dowody dla każdego wydania. Wykonać kontrolę wizualną bramy, Świtu, Ratusza i Baszty oraz ocenę niezależną.

## Kontynuacja po udostępnieniu W660C35

Trwa kampania 1798586971500638000 w ../qa/streets/campaigns na kopii f6d8e142a583a10c. Sprawdzać worker-*.log, pliki routes.jsonl i issues.json w ../qa/streets/35/bin oraz osobno links, potem results.json. Pierwszy katalog a286259baa8486, 741 prób. Nie wydawać tych samych prób ponownie. Zweryfikować status zarówno wykonania, jak i przeglądu torów. Zbadać błędy publicznych tras na tej wersji, kontrolować miejsca startowe i parkowanie. Kontynuować analizę sylwety Ratusza, kolizji z sąsiadem na odcinku 7 Baszty, ujęć porównawczych oraz niezależnej oceny. Nie mieszać wyników różnych wersji.

### Historia po C35

Wykorzystać zachowane przekroje E16D i E16E do porównania z osm-213811558. Ustalić rzeczywiste odchylenia przy bokach 8 i 12 oraz przy zapleczu i Wałowej 25. Przeanalizować oddzielnie promienie Baszty względem obrysu OSM, w tym 4 i 5. Zachować rozbieżności źródeł. Sprawdzić możliwość grupowania testów drogowych na jednej kopii gry, kontynuować ocenę zdjęć i niezależną walidację.

### Historia po C34

Domknąć 16 trójkątów na podwórzu Rynku 5, wyrównać trzy końce dwóch wspólnych krawędzi i zweryfikować punkty podparcia. Dostosować kolizję Baszty do dwóch zwężających się części. Zmierzyć połączenie z murem. Zgrupować testy na eksporcie, w tym widoki kierowcy. Sprawdzić E16D i rozbieżności rejestracji przed podsumowaniem. Nadal otwarte są odbiór i kampania drogowa.

### Historia po C33

Zapisać powierzchnie dwóch cylindrów wieży bez zależności od serwera graficznego. Sprawdzić przebieg widocznego lica wokół osi na czterech poziomach, zachowując wyniki z pierwotnego obrysu OSM. Rozstrzygnąć różnice na zapleczu i w rejonie E16D. Zbadać powierzchnię podwórza Rynku 5, w tym widoczne ubytki, dopasowanie do poziomu kolizji i styk z brukiem. Dalsze cele obejmują kampanię drogową i niezależną ocenę.

### Historia po C32

Porównać obrys Multimedialnego Centrum Artystycznego osm-913610792 ze ścianami DDDE. Sprawdzić zaplecze i boczne przeszklenie, zachować wolny plac po D647. Oddzielnie zbadać radialny przekrój Baszty osm-910126414, narożnik E16D i nawierzchnię Rynku 5. Pozostawić pierwotne pomiary OSM. Kontynuować niezależny odbiór i pełną kampanię drogową.

### Historia po C31

Sprawdzić pozostałe niewyjaśnione ściany, najpierw małe rzuty osm-1034601500 i osm-942539756 w komórkach 795 i 1591. Odczytać zasięg właściwej zabudowy, przebieg przyziemia, materiał i wysokość. Nie dodawać bryły przed sprawdzeniem, czy obrys wyznacza detal większego obiektu. Następnie wrócić do trzech wpisów przy placu po D647 i nawierzchni Rynku 5. Uwzględnić qa/test_west_aliases.py z numerem rewizji po wygenerowaniu edges i kontekstu. Zachować niezależną ocenę i pełną kampanię drogową jako warunki odbioru.

### Historia po C31

Porównać obrys osm-221182520 z D749 i odcinkami 8-12 na zachodzie miasta. Zweryfikować również osm-221183206 i osm-221182652 względem zapisu powierzchni i sąsiednich parcel. Zidentyfikować podwójne wpisy bez dopisywania pozornych ścian do istniejących budynków. Oddzielnie sprawdzić nawierzchnię podwórza Rynku 5. Przy kolejnym eksporcie zachować testy C31 oraz zgrupować nowe ujęcia i jazdę.

### Historia po C30

Dopasować kontakt szyldów do szesnastokątnego obrysu, dodać mocowania i markizę oraz potwierdzić prześwit. Sprawdzić przebieg styku wieży z ratuszem dla końcowych dwóch stanowisk na odcinku 4. Zachować rozbieżności względem obu map. Kontynuować analizę zapleczy ulicy Krakowskiej.

### Historia po C29

Dopasować kolizję trzech witryn, szyldów i drzwi do geometrii florian() w west.gd. Powtórzyć test 140 punktów i zachować jako osobne zadanie różnicę między linią OSM i obrysem CityGML DD51 na odcinku 3. Następnie sprawdzić D7D1 i pozostałe ściany.

### Historia po C28

Obniżyć sam górny profil gzymsu A944 tak, by nie przecinał nowej połaci. Powtórzyć 890 prób na pasie szerokości 40 cm. Przenieść kamerę DD51-control poza obrys D88A. Sprawdzić profil frontu Rynku 2 na wysokości człowieka i zachowane kolizje wcześniejszej wersji kamienicy.

### Historia po C27

Sprawdzić warstwy pokrycia Rynku 2 na zapisie geometrii DD51, zwłaszcza wysokość poziomej płyty tile60 nad oficyną w stosunku do ścian A944. Rozdzielić rozbieżności obrysu 9, 11 i 13 od cofnięcia przy podcieniu na 3. Zachować kontrolę połączenia Rynku 5 z dachem. Zbadać nawierzchnię podwórza widoczną u dołu DD20-control.

### Historia po C26

Zmierzyć na zapisanych siatkach rozbieżności DD51 i DD20. W DD51 zbadać zakończenie odcinka 11, przyziemie przy 3 oraz ściany 9 i 13 w stosunku do A944. W DD20 sprawdzić narożnik 13 i 16 na siatce A608. Porównać obie warstwy z dokumentacją obiektów. Otwartych pomiarów nie zaliczać na podstawie samej bliskości. D889-control powtórzyć bez przechodnia na skraju kadru przy następnej połączonej sesji. Zachować kontrole pasażu i możliwość powtarzania pomiarów powierzchni bez Godota.

### Historia po C25

Połączyć ścianę A609 z tylną ścianą podcienia na odcinku od -4,177 do -3,443 m w lokalnej osi poprzecznej, zachować cały prześwit i sprawdzić bezpośrednio trójkąty oraz kolizję. Następnie wykorzystać zapis powierzchni do sprawdzenia Rynku 2 i 5.

### Historia po C24

Zidentyfikować starą warstwę bruku na osi pasażu i odsłonić płyty bez podnoszenia gracza. Powtórzyć ujęcie lamp bez przechodnia na pierwszym planie. Wykorzystać zapis geometrii do kontroli pozostałych krawędzi bez uruchamiania Godota dla pojedynczej ściany.

### Historia po C23

Zlokalizować brakującą próbkę Rynek 4. Zachować indeks i współrzędne punktu oraz sprawdzić, czy nad nim znajduje się siatka innego obiektu, zwłaszcza approaches/A609 Rynek 4 i Passage vaults piers and glazed gallery. Zbadać lewą stronę przy wejściu od dziedzińca w D887-control. Na D889 porównać cofnięte przyziemie z elewacją na piętrze wzdłuż krawędzi 2, 3 i 4. Potwierdzić przypisanie obu części A602 po wierzchołkach obrysu i próbkach górnej warstwy, nie utożsamiać jednego węzła z jednym budynkiem. Nie zamykać przejścia ścianą. Bez nowych uruchomień silnika można ponowić obliczenia narzędziem qa/survey_context.py W660C23. Dla kolejnego eksportu zachować próby jazdy i 80 kontroli kamer w jednym przebiegu graficznym.

### Historia po C22

Zmierzyć pasaż D888, D889 i D887 na całej długości od wejścia do wyjścia. Wyznaczyć położenie otworów względem obrysów, przebieg przyziemia, prześwit i trójkąty wyższych kondygnacji. Zachować ściany cofnięte względem pięter, oddzielić przejścia od ubytków, nie dopisywać kolizji w świetle pasażu. Ponownie użyć jednego przebiegu graficznego do nowych pomiarów, samochodów, deskorolki i zdjęć. Wrócić do brakujących materiałów o zapleczach Krakowskiej 20 i narożniku Bema.

### Historia po C21

Naprawić dwa punkty wysokości starej kasy i pas przy jezdni. Zweryfikować pełną siatkę widocznej nawierzchni w eksporcie, obejrzeć pięć zdjęć. Zachować C21 jako dowód błędu.

### Historia po C20

Uzupełnić chodnik i wiatę obok kasy na Plantach. Zweryfikować dojścia do okien, wejścia i ławki oraz ciągłość nawierzchni. Przy Krakowskiej 20 szukać zdjęć podwórza. Siatka dachu nie potwierdziła całego skrzydła.

### Historia po C19

Krakowska 48, osm-1570125472. [Zdjęcie kasy na stronie miasta](https://tarnow.pl/Dla-mieszkancow/Aktualnosci/Miasto/Przerwa-techniczna-w-otwarciu-kasy-ZDiK) i [adres ZDiK](https://komunikacja.tarnow.pl/kontakt/) potwierdzają front i boczne drzwi. Zastąpić model, zachować obrys, zweryfikować dojścia. Poprawić kamery DE05 i CEA2. Przy Krakowskiej 20 i narożniku Bema porównać trójkąty dachów z obrysami. Same promienie pionowe trafiają w podłoże i nie rozstrzygają o widocznej geometrii bez kolizji.

### Historia po C18

Po odtworzeniu EXE i PCK z gotowego archiwum sprawdzono dwa wpisy w danych lokalnych. W east.osm i krakowska.osm obiekt 1034601500 ma tylko building=yes. Obrys 3,519 m² styka się z wnęką między Krakowską 28 a Bema 29. Obie sąsiednie ściany są jawnie w kr650.json. Nieznana wysokość i funkcja obiektu. Próg 75 wyklucza przybliżenie. Widok C18 pokazuje wysoką szybę w głębi, nie przesądza o bryle.

W building_inventory.csv obiekt 221182652 ma physical_id CEA2. Krakowska 20 to jedna kamienica. Obrys GUGiK ma 543,832 m², OSM 569,218 m². W spatial_review.csv orientacyjne pokrycie wynosi odpowiednio 99% i 94,7%. CEA2 ma 21/21 kontaktów, alias 16/19. Szczegółowo sprawdzić różnicę w głębi podwórza, w tym odcinek CEA2 między (-225,47, 161,59) i (-220,75, 159,23). Włączyć CEA2 do zestawu kadrów i dodać ujęcie podwórza. Zachować surowe pomiary obu obrysów.

1. Korzystając z [pomiarów C18](context-W660C18.json) rozstrzygnąć narożnik przy CD2C i 0EF9. Obiekt osm-1034601500 ma cztery krawędzie. Dwie widoczne w pomiarze należą do sąsiadów na siatce wall650_795, dwie są bez trafień. Sprawdzić opis obiektu w archiwalnym OSM oraz położenie gruntu i dachów. Następna jest Krakowska 20, osm-221182652, krawędzie 8, 9 i 10.
2. Zachować kontrolę po zderzeniu, test kąta widoku kombi i pomiar wszystkich 45 położeń kamer. Weryfikować 17 sektorów z oryginalnym dziennikiem. Dla całego miasta nadal potrzebna jest pełna seria i niezależne odbiory.
3. Przejrzeć pozostałe niepotwierdzone odcinki, w tym Ratusz, D887, DD51, DE05, D888, D889 i podcienia. Nie wstawiać brył na historycznym obrysie D647. Nie przyznawać ocen wizualnych na podstawie samych pomiarów.

### Historia po C17

Usunąć zasłonięcie kombi przy Świcie przez gałęzie i porównać obie pozycje kamery w tym samym miejscu. Powtórzyć test kroku po zejściu z deski. Zweryfikować zestaw do odtworzenia EXE i PCK. Wrócić do brakujących odcinków.

### Historia po C16

Powtórzyć test zejścia z deski przy aucie Car_00_0. Wymagać zatrzymania, wolnej pozycji, aktywnych kolizji pieszego i schowanej deski. Zweryfikować 8 modeli, kamery i wszystkie wcześniejsze testy w jednej sesji graficznej. Następnie kontynuować analizę styków w centrum.

### Historia po C15

1. Użyć [wyników C15](evidence-yardW660C15.json) oraz [podziału odcinków](context-W660C15.json). Przesunąć kamerę D749-left z (-346,118, -6,206, 120,823) w stronę elewacji, zachowując widok całego budynku. Sprawdzić nową pozycję kulą 0,23 m i promieniami. Zachować bliższe kadry wejść D749 oraz D760. W D7CC-control zmieścić także próg przy Kapitulnej. E154-control i D889-left poprawiono.
2. Na podstawie porównania OSM i modelu GUGiK odróżnić wnęki od zduplikowanych pomiarów, zachowując surowe odcinki. Sprawdzić obiekt osm-1034601500 w narożniku między CD2C i 0EF9 oraz Krakowską 20 (osm-221182652). Nie dodawać bryły wyłącznie dla trafień. Pozostały też D887, DD51, DE05, D888, D889, Ratusz i inne wpisy. Kapitulna 13 ma 4 potwierdzone ściany, a krawędź 7 pod frontem Rynku 19 nadal pozostaje otwarta. Rejestr C15 zawiera 65 niepotwierdzonych odcinków.
3. Rozszerzyć testy jazdy i deskorolki w tym samym przebiegu, sprawdzić ocenę modeli i dotychczasowe dowody. Kontynuować niezależne odbiory według progów 85/80/75/70 dla obu ocen. Przed pełnym raportem sprawdzić, czy pomiary kamer ze wszystkich sektorów są wczytywane również poza trybem wybranych obiektów.

### Historia po C14

1. Rozpocząć od [podziału 71 odcinków](context-W660C14.json) i [surowych pomiarów](edges-W660C14.json). Sprawdzić zwłaszcza pięć kolejnych braków w osm-221182520 przy Krakowskiej oraz D760, DD51, D887 i D7CC. Zestawić aktualne powierzchnie z mapą. Zachować wolną przestrzeń na placu, wiaty oraz przejścia Rynek 19 i 21. Nie przeliczać historycznego obrysu D647 na współczesne ściany.
2. W C15 przenieść E154-control ponad dach sąsiada i wycelować w styk obu skrzydeł. Sprawdzić rzeczywiste prześwity kamer przy D889-left i na dawnym obrysie D647. Ujęcia C14 pozwalają ocenić widoczność, jednak pomiar sąsiednich przekrojów nie wystarcza do określenia odległości od ściany. Kadr Ratusza D7D1-left w C14 jest czytelny.
3. Powtórzyć testy 17 wspólnych ścian, podcieni i prześwitu przy Basztowej. Kontynuować niezależne odbiory według progów 85/80/75/70 dla obu ocen. Pozostają testy funkcjonalne pojazdów i deskorolki oraz pozostałe punkty sekcji 23.

### Historia po C13

1. Kontynuować od C13 w TW660/game. Dla C14 dopracować Rynek 14 i 15 od strony podwórek. Porównać obrysy z aktualną siatką przed dobudową ścian. Dwa wspólne odcinki DDB4 i E154 nie mają trafień po żadnej stronie, więc sama rejestracja sąsiada nie rozwiąże problemu. Sprawdzić również podcień Rynek 21. Zachować ruch pieszy w podcieniach i Pasażu Tertila.
2. Wykorzystać [82 niepotwierdzone odcinki](edges-W660C13.json), [pomiary wspólnych ścian](shared-W660C13.json) oraz [zdjęcia](buildings-W660C13.html). Nie zmieniać statusów na podstawie szerokich promieni. Do uzgodnienia trzy odcinki Ratusza, kadr D7D1-left z przechodniem i 11 ostrzeżeń kamery na planie. Sprawdzić możliwość powtórzenia pojedynczego ujęcia w tej samej sesji bez ukrywania pieszych w grze.
3. Przy kolejnym przebiegu ponowić także test drożności Basztowej i potwierdzić brak regresji 15 wspólnych ścian. Uruchomić `qa/edge_report.py` i `qa/shared_edges.py` dla nowej paczki. Testy rozgrywki i ujęcia łączyć w jednej sesji graficznej. Poprzednie ujęcia są odniesieniem, nie odbiorem nowej wersji.

### Otwarte zadania z C11

1. Do oceny użyć najpierw ujęć i pomiarów bieżącego pakietu. Niezależnie sprawdzić architekturę, wygląd i technikę. Traktować oficyny oznaczone APPROXIMATE jako propozycje do oceny. Sprawdzić opis szukania zdjęć, obrys, wysokość, dach i otoczenie. Zachować odrębne wyniki. Nie przepisywać dawnych decyzji do nowej wersji.
2. Zachować pomiar wszystkich krawędzi i osobne wyniki podpór. Na podstawie AT ponownie sprawdzić DB16, 0755, DB86 i D72B, których poprzednie oceny nie osiągają nowego minimum 85.
3. Przed kolejnym pełnym raportem sprawdzić aktualizację obrysów twB24 i twB24a oraz liczby pięter i wysokości twWR9. Generator sprawdza te dane względem paczki. Testy schodów przy 11F6 nie zastępują osobnej kontroli E01B.

### Testowanie nowej paczki

Uruchamiać z katalogu gry. Każdy zmieniony pakiet otrzymuje osobny identyfikator. Przykład przebiegu dla C16.

```powershell
python -B package660.py W660C16 --stage prepare
if ($LASTEXITCODE -ne 0) { throw 'Błąd budowania paczki' }
Rename-Item -LiteralPath '..\qa\W660C16\TarnowWalk-6.6.0-dev-Windows-x64.zip' -NewName 'TarnowWalk-6.6.0-dev-W660C16-Windows-x64.zip' -ErrorAction Stop
python -B qa/capture_districts.py W660C16 --unpacked --probe
if ($LASTEXITCODE -ne 0) { throw 'Błąd pomiarów' }
python -B qa/capture_districts.py W660C16 --unpacked --combined --only=D749,CD2C,0EF9,osm-1034601500,osm-221182652,osm-221182520,D760,DD51,D887,D7CC,DDB4,E154,D7CE,D7D1,E0B4,D888,D889,D647,osm-910126414,osm-913610792
if ($LASTEXITCODE -ne 0) { throw 'Błąd rejestracji ujęć' }
python -B qa/targeted.py W660C16
python -B qa/edge_report.py W660C16
python -B qa/shared_edges.py W660C16
python -B qa/survey_context.py W660C16
```

Ostatnia komenda korzysta z istniejących danych, bez uruchamiania Godota. Sprawdza też zgodność plików gry ze źródłami, dlatego wykonać ją przed dalszymi zmianami w grze. Pełny przebieg zdjęciowy wywołać na osobnej wersji bez opcji `--only`, po pomiarze `--probe`. Domyślnie nowy przebieg łączy rozgrywkę z fotografowaniem, a potem dzieli wyniki na 17 sektorów. Opcja `--no-combined` rozdziela sesje. Testy harmonogramu obejmują 985 wpisów i 91 dodatkowych ujęć. Pełny przebieg nadal wymaga weryfikacji na GPU.

## Po AT - prace odłożone

1. Poprawić zdublowany szyld EFES na D88B i sprawdzić D717-right, D4D4-right, 1120-detail, E810-control i CEA7-right. Potwierdzić podłoże 11B0 i E80E. Przejść osobiście w grze po schodach E01B.
2. Przejrzeć osobną łatkę AU3 przed zastosowaniem. Zawiera szkic Bernardyńskiej 24 i apsydy, Goldhammera 3 i 5, wejścia E86F, stopnia DDD5 i kamer D717. Granica brył klasztoru i wysokości są szacunkowe. Kamera DABC-front wymaga przesunięcia. W ostatniej próbie AU3 zapisano tylko 5 z 25 kadrów. Przed oceną uzgodnić oba obrysy z rejestrem i sprawdzić dachy, dostęp do wejść i położenie względem dróg.
3. Zastąpić model mieszkalny 11F6 kościołem św. Maksymiliana Kolbego. [Zdjęcia frontu i drzwi, s. 76-77](https://repozytorium.ur.edu.pl/server/api/core/bitstreams/a2b7d030-968b-43d3-be95-27491efd3db2/content#page=77). Front od zachodu, boczne arkady od Bema. Uzupełnić klasztor 11FA i ceglaną wieżę Krasińskiego 8 (D678).
4. Przed następnym pełnym audytem sprawdzić nowy tryb grupowania na GPU i przetestować wheel01. Nie wznawiać zakończonych prób AT automatycznie.

## Po komplecie AS

Sprawdzić E01B po zmianie wysokości wejść i stopni na zboczu, D772 od podwórza oraz wnękę D88B. Zweryfikować 1242, 11B0 i ślepe kamery z raportów Rest. Kontynuować od zdjęć Kaczkowskiego 6, Bema 17, Krakowskiej 11, otoczenia Oskara i dwu części zespołu przy Bernardyńskiej 24. Trzymać oddzielnie oficjalny pomiar i testy w draftAT. Po wprowadzeniu zmian wykonać nowe pomiary i niezależną ocenę. Zachować bazę oraz qa/export-AS.twd. Odtworzenie gry z delty opisuje qa/pack_delta.py.

## Po komplecie AR

Dopracować draftAS i sprawdzić w grze po zmianach. Dotychczas wprowadzono poprawki WSD, Kociego Zamku, Bernardyńskiej 4, Plac Katedralny 6, Bema 12, Krakowskiej 14, Urszulańskiej 27, Wałowej 4 i Rynku 3. Zmienić także twL05. Ocenić błędy z kamer w technical-sectorRest*AR.csv. Weryfikować numery według źródeł, nie wyprowadzać adresu z samego ID. Zachować run i qa/export-AR.twd do zakończenia prób kandydata.

## Po pierwszych siedmiu sektorach AR

Sprawdzić pozostałe 720 budynków. Podczas audytu pracować w draftAS. Przed przeniesieniem zmian sprawdzić D718, DB7A, DDB9, D7D2 i E174 w grze, dopisać testy progów i kolizji. Tymczasowa ścieżka do podglądów qa/previewAR. Nie podmieniać run przed końcem bieżącej serii.

## Po AQ

Usunąć nieaktualne kolizje D718, potwierdzić ściany przy okapie i linię narożnika D717. Wykorzystać nową dokumentację seminarium DDB9, uzupełnić bramę Bema 18. Zbadać przypadki E170, DD4F, DDC1 i D4D1. Nie zastępować zdjęcia numeru 18 widokiem sąsiadów. Dla kontroli jeszcze nieocenionych widoków używać wyników camera_clearance w plikach evidence. Są to sygnały do obejrzenia danego kadru. Weryfikacja nadal wymaga pomiaru i oceny na obrazie.

## Po AN

Zacząć od witryny Bema 20, skraju elewacji Bema 16, D64C i kamer w sectorBemaAN. D400 (Bema 18) wymaga własnego potwierdzenia. Zweryfikować D933, D1C1, D71C, D720, D707, DD04, DD00, E09F, DDB9, E3BD. Sprawdzić 12DA, D7CA, D7C9 i DD3E. Dalsze prace obejmują Oskara, dach E813, D718, DB7A i E174. Nie przenosić statusów z poprzedniej wersji.

## Po AM

Trwa robocze AN w draftAN. Szkoła miejska przy Kopernika 5 ma trzy kondygnacje i siedem osi części środkowej, a nie pięć poziomów jak w AM. Przy placu Katedralnym 1 sprawdzić wypełnienie 0,82 m² między A483 i połacią nad podwórzem. Sprawdzić D721-right, DDC1, E424, E3B4, DD4E, DE0A, 0F78 i DF81. Brakuje zejścia D8A3, przybudówki E813, jasnego dołu DB7A, dwóch blend D718, właściwej głębokości E174 i wykusza DC4C. Otwarta weryfikacja wspólnych ścian D773, DECB, D946. Trzymać oddzielnie wyniki poprzednich wersji.

## Po AL

Przejścia Krakowska 2, 4, 8. DF82 środkowy bieg schodów, próby z rampą fizyczną. Zablokowane kamery 0F37-right, DC47-control, wykusz DC4C. Zmienić wejścia DD66, DF7D, DF7E, DDB7, D6B6, poprawić fasady D8A3, D72B, DC60, E813 i DB7A. Brak pełnego zdjęcia Wałowej 21. Zidentyfikować źródła parterów i dachów. Kolejne adresy Bema 16-20. Sprawdzić sprzężone granice D773 / D63B / D63C oraz DECB / E023, nie zamykać przejść. Dla każdej nowej wersji ponowić niezależne oceny.

Na dysku C pod koniec AL pozostało ok. 480 MB. W zapisie zachowane oryginały zatwierdzonych zestawów. Skróty nowszych odpowiedników i starszych plików roboczych znajdują się w katalogach QA.

## Po AK

Sześć elewacji przy Żydowskiej i Krętej, Wałowa 21, tabliczka Waryńskiego 10, dojścia i brama DB16. Sprawdzić D7C9 i DD3E z uwzględnieniem wysokości, zmienić kadry DF81, D825, D827 i DE09. Zweryfikować lukarny oraz pomiar wejść. Na Bema 20 ustalono wygląd samej witryny. Potrzebne dalsze ujęcia dla nr 16-20. Brak dowodów na pełne odwzorowanie pozostałych adresów.

## Po AJ

Odsłonić i sprawdzić osiem stopni głównego wejścia DD3F. Skorygować ciemne koła w oknach placu 3a, dom Konckich i blok nr 6 przy Powstańców Warszawy według nowych referencji. Nowe elewacje Kupieckiej i Waryńskiego, następnie dalsze porównania na aktualnym pakiecie. D773 i DECB wymagają dalszych kontroli ścian wspólnych, DF82 pierwszego stopnia.

## Po AI

Krótka 6 ma szczeliny pod ścianą, Rynek 6 podwójny szyld. Poprawić uchwyty rur, bramę Batorego 3, kolizje placu, kamery hotelu i placu, fasadę 3a oraz klin E190. Ponowić niezależne oceny i pomiary. Kontynuować identyfikację pozostałych adresów.

## Po AH

Najpierw Wałowa 20, wystawy na Lwowskiej, okap nr 2, arkady nr 12, szyld Soprano i wspornik nad szyldem gabinetów. Następnie Narutowicza 22, Krakowska 53, Batorego 3, plac Kazimierza Wielkiego, problem DECF i ciągłość ściany przy D7CE. Każdy nowy pakiet wymaga ponownego potwierdzenia aktualnych ujęć. Kontynuować identyfikację pozostałych adresów na podstawie zdjęć.

## Po AE

W AF sprawdzić 10 pakietów elementów stolarki DDF4, kadr kina i jego daszek, zegar DA65 oraz elewacje narożnika Rybnej i Żydowskiej 6. Późniejsze priorytety obejmują Sowińskiego 11 i 13, Bema 13 i 14, Lwowską 2-4,10,12,14, Narutowicza 22, Krakowską 53, Batorego 3, E190, E0D4 i podwójną stolarkę E9B7. Nie odrzucać słabszej oceny tylko dlatego, że inne ujęcie tego samego budynku jest czytelne.

## Po AB

Skorygować rzędne terenu w rejonie Krasińskiego, zmierzyć widoczność wszystkich kondygnacji E193 i oba dojścia. Wymodelować uskoki D4D4, DC7E i E9F4 oraz wejście E0D1. Rozszerzyć serię od indeksu 343. Oddzielać nowe zdjęcia od odbioru poprzednich paczek.

## Po Z2

Usunąć poprzednią dekorację narożnika Żydowskiej 2 z north.gd, która przecina portal optyka. Przy Targowej uwzględnić trzy okna na prawo od ryzalitu, przesunąć szyld nad skrajną parę oraz dodać bramę w szczelinie. Sowińskiego 2, DH Oskar, Rybna 2 i Krasińskiego 4 mają rozpoznane źródła w ocenach Y2. Dalsza seria bez dotychczasowych zdjęć od indeksu 293.

## Po Y2

Zrekonstruować Targową 12 łącznie z Tarasem 5 i 5a. Zmniejszyć wysokość stopni D945 na kierunku poprzecznym do biegu schodów. Skontrolować chwilową utratę podparcia w 4 torach. Odtworzyć na podstawie MZB witrynę optyka i dwie bramy przy narożniku od Rynku.

## Po X2

Skorygować kolizję parapetu i skrzydeł D945. Poszerzyć stopnie wnęki D892, wyrównać noski schodów i sprawdzić te same 200 punktów oraz 12 podejść. Przywrócić widoczne progi D946 i D1B0. Zmienić kadry Krótkiej 6 i Tarasu. Sprawdzić pustą ścianę E08B od Żydowskiej. Pierwsza jeszcze niewyrenderowana grupa zaczyna się od indeksu 243.

## Po W

Pierwszeństwo mają progi D892 i D945 oraz testy wysokości i kolejna ocena zdjęć. Dla sektora W odróżnić przypadki dawnego obrysu D647 od rzeczywistych zasłonięć przez budynki. Następna nowa grupa zaczyna się od pozycji 243 w revisit.json.

## Po T

Wielkie Schody 1 i 3 wymagają po trzy osie. Dla nr 1 trzeba uwzględnić skręt od Krótkiej i stare powierzchnie A768. Dla nr 3 dosunąć próg do podejścia. Nr 5 i 7 oprzeć wyłącznie na potwierdzonych fragmentach. Kontynuować według widocznych braków i kolejki revisit.json. Pozycje 0-192 obejmują 193 obiekty z T. Pozostałe ID są w tej samej kolejce bez duplikatów.

## Po R

Uzupełnić oba poziome odcinki poręczy, powtórzyć test ruchu po schodach, poprawić cokół E9B5 i widok szkoły od zachodu. Odtworzyć Kopernika 4, 6, 8 z rzeczywistych zdjęć. Dodać do oceny pozostałe adresy w okolicy oraz Bernardyńską i Wielkie Schody.

## Po P

Skorygować schody i okna Rynek 22, zamknąć szczyt D888, sprawdzić cokół DECF oraz wejścia na pochyłościach. Sprawdzić D72A, D7C9 i E937 z niezablokowanych kamer i E162 od głównych schodów oraz dziedzińca. Kontynuować inspekcje poza 144 obiektami. Brak zdjęcia oznaczać osobno.

## 2026-12-29 - Seria lokalna M, N i O

Skorygować przyziemie, okna i poziom wejść w oficynach na pochyłości. E9B5 ma starsze panele w k63/backdrop.gd oraz nowe ściany w v660/yards.gd. Skorygować przesłonięte kadry, w szczególności E16F-right. Testować po każdym eksporcie. Nie przypisywać dawnych decyzji nowej paczce.

## 2026-12-29 - RynekH i RynekL

Poprawić E191, DAC2, DF82 oraz skrzydło E16F, witrynę DB95 i front DDB5. Powtarzać testy dla każdego eksportu i dokończyć weryfikację materiałów źródłowych.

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

# Kontynuacja

# Tarnów Walk 3D 6.6.0-dev

Cel aktywny. Brak akceptacji wydania.

- Rejestr roboczy obejmuje 985 obrysów (13 par pokrywa się w obu źródłach) i 318 odcinków. W osobnym pliku pozostają obrysy OSM możliwe do połączenia z budynkami GUGiK.
- Budynki z czterema lub większą liczbą zapisanych kadrów w kampanii 985/985. To liczba plików, bez oceny ich zawartości.
- W badanym eksporcie jest 985 obrysów. Niezależny PASS powiązany z tym eksportem ma 0/985. We wszystkich sprawdzonych wersjach potwierdzono 62 różnych obiektów.
- Test uruchomienia i wyboru lokalizacji w profilu wysokim PASS, 17/17. NVIDIA RTX 500 Ada Generation Laptop GPU forward_plus.
- Grafika w badanym eksporcie. Zaliczone kategorie 0/26. Zarejestrowano 0 ocen z tego pakietu.
- Brak raportu sterowania dla tej wersji źródeł.
- Testy kontrolera na osobnych kompilacjach. Niezależne asercje zaliczone 468, błędne 0. Deweloperskie zaliczone 1206, błędne 0.
- Macierz punktów wejścia i trybów 0/39. Kontrole miejsc postojowych 0/10. Ostatnie wyniki zarejestrowano oddzielnie dla każdej próby.
- Próby tras z ruchem gracza na źródłach pakietu 1798511041449511400 (RUNNING). Zaliczone 97/1482, błędne 0, bez wyniku 1385. Zaliczone w zakończonych przebiegach dla wybranej rewizji 0. Wartości historyczne nie stanowią odbioru bieżącego eksportu.
- Przejścia bez ponownego ustawienia postaci 0/18. Niezależnie ocenionych odcinków 125/318. Zapisano 980 ujęć wzdłuż ulic.
- Geometria badanych odcinków odpowiada trasom w rejestrze.
- Weryfikacja granic kadru, pełny zakres testów i niezależny odbiór końcowy są otwarte.

Pierwsze pozycje do obsługi

- car0 - verify - Czytelne lampy po zmianie kamery. Śnieg bez ząbków. Wiarygodne koło i działające oświetlenie. Drobne kanty słupków.
- car1 - verify - Dwa zestawy soczewek lepiej osadzone. Łagodne krawędzie śniegu. Widoczna zmiana położenia szprych. Radio podobne do auta 0.
- car2 - verify - Krata i soczewki w poprawnych proporcjach. Powierzchnia bagażnika częściowo zaśnieżona. Naturalne światła hamowania. Ciemny kokpit.
- car3 - verify - Podłużne tylne światła i relingi pasują do bryły. Widoczne szprychy w ruchu. Układ siedzeń widoczny przez tylne szyby. Osobny problem pozycji parkowania.
- car4 - verify - Chrom i okrągłe reflektory oraz starsza kierownica odróżniają sylwetkę od pozostałych. Osobny problem parkowania.
- car5 - verify - Wysoka krata i progi stopniowane oraz koła w dobrych proporcjach. Widać zarys zagłówków w szybach i rozkład świateł. Powtórzona mapa.
- car6 - verify - Usunięto srebrny występ na poszyciu nad kołem i zbędną tylną klamkę. Sylwetka dwudrzwiowa spójna z opadającą linią dachu. Ciemny kokpit.
- car7 - verify - Korygowana kamera ujawnia boczne drzwi wysoką szybę i tylne zawiasy na pełnym nadwoziu. Kontakt przedniej opony częściowo poza kadrem. Przednia szyba bardzo ciemna.
