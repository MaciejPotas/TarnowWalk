# Próby przejść i przejazdów

[Procedura nadrzędna QA](../README.md). Testuj najmniejszy potrzebny fragment. Najpierw testy bez okna, potem lokalny podgląd detalu. Pełne miasto tylko do uzasadnionej integracji i odbioru. GPU wyłącznie przez qa/engine660.py --mode preview na dodatkowym prawym ekranie. Nigdy interactive. Jeden przebieg naraz. Poniższe polecenia stosuj tylko w zgodnym trybie.

Uruchamiaj polecenia w PowerShellu z katalogu zawierającego `game` i `base`. Ślady i logi trafią do `qa/streets`. Próby korzystają z fizyki gry i rzeczywistych kolizji. Silnik otrzymuje opcje `--headless --fullscreen`, a w scenie obowiązuje profil jakości 2. Próby bez obrazu nie potwierdzają wyglądu sceny, wydajności GPU ani stabilności tekstur w ruchu.

## Pełna kampania jednej rewizji

```powershell
python game/qa/streets/campaign.py --jobs 2
```

Skrypt zamraża pliki gry, kontroler i dane mapy. Dwa procesy wykonują oba kierunki wszystkich dróg, sprawdzają menu oraz postój floty. Oprócz prób poszczególnych odcinków przechodzi w obu kierunkach całe ciągi Basztowej, Pasażu Tertila i Podcieni Przyrynkowych bez ponownego ustawiania postaci na granicach budynków. Wariant `--jobs 1` ogranicza zużycie pamięci. Skrypt rezerwuje kolejne katalogi robocze od 20, po jednym na proces. W razie kolizji numerów wybierz inne przez `--lane`. Nie uruchamiaj kilku wersji w tych samych katalogach roboczych jednocześnie.

Wynik znajdziesz w `qa/streets/campaigns/<numer>/results.json`. Pole `full` rozróżnia pełną sieć i próbę wybranych odcinków. Pole `current` porównuje pliki ze stanem projektu po zakończeniu symulacji. Każda partia ma `source.zip`, `source.json`, `manifest.json`, `engine.log`, `issues.json` i dziennik prób. Ślady ruchu zawierają pozycję i telemetrię co dziesięć kroków fizyki. Plik `trace_review.csv` podaje skróty SHA-256 śladów i wynik kontroli ich spójności.

## Przykładowe powtórki

W trakcie prac można połączyć oba kierunki w jednej sesji bez grafiki. Poniższe polecenie obejmuje pieszych i deskorolkę na schodach oraz wszystkie trzy tryby na Bandrowskiego.

```powershell
python game/qa/streets/run.py --paired --lane 36 --ids 173047168 1568617970 --modes walk board car
python game/qa/streets/review.py --run paired/36/bin/IDENTYFIKATOR
```

W drugim poleceniu użyj nazwy katalogu wypisanej przy rozpoczęciu serii. Pliki z prefiksami fwd_ i rev_ trafiają do osobnego drzewa paired. Przegląd porównuje listę prób z manifestem i kopią w archiwum, odtwarza kierunek każdej trasy i bada ciągłość ruchu. Takie serie służą do wykrywania błędów i pozostają poza statystyką pełnej kampanii.

Gdy problem występuje tylko po określonej kolejności przejazdów, użyj razem opcji --frozen, --supplementary, --prefix-run, --through oraz --candidate-pilot ze ścieżką do testowanego pliku pilot.gd. Wyniki tej powtórki trafiają osobno do prefix. Gra i kolejność pochodzą z archiwum. Inny czas przejścia któregoś z poprzednich odcinków może zmienić fazę ruchu na skrzyżowaniu.

Przy szkole na Bema skrypt odczytuje east.osm. Dla archiwum pozbawionego tego pliku dołączono school_node.osm. Wyciąg zawiera węzeł 9512080355 i odwołania wszystkich dróg i budynków korzystających z niego, według kopii east.osm o skrócie SHA-256 f0cbe6fccb00ab7259a76942607fbd31176ba8696e5a6f55af5be96ea6be2a34. Źródłem są dane [OpenStreetMap i współautorów](https://www.openstreetmap.org/copyright) na licencji ODbL. W razie obecności pełnych danych ich treść ma pierwszeństwo. Test nadal wymaga pomiaru zderzaka, odstępu od ściany i zatrzymania samochodu.

```powershell
python game/qa/streets/campaign.py --ids 173048951 913956782 --jobs 1
python game/qa/streets/run.py --lane 4 --ids 173048951 --modes walk board car --reverse
python game/qa/streets/run.py --lane 4 --passages
python game/qa/streets/run.py --lane 4 --passages --reverse
python game/qa/streets/run.py --lane 4 --menu
python game/qa/streets/run.py --lane 4 --parking
python game/qa/motion/run.py --contacts
python game/qa/motion/run.py --models 0 --bench
```

Próba pojedynczej drogi używa współrzędnych początkowych z mapy. Jeżeli pojazd z ruchu ulicznego zajmuje miejsce startowe, kontroler może najpierw odczekać do czterech sekund dla pieszego i deski. Kierowca czeka na wolne miejsce do dwunastu sekund na poboczu. Zapis `traffic_wait_ticks` liczy klatki oczekiwania przed pomiarem. Przy drzwiach szuka miejsca dla kapsuły postaci na zewnątrz. Od pierwszego kroku pomiaru za ruch odpowiadają zwykłe wejścia, fizyka i kolizje gry. Dla dróg zamykających pętlę kontroler śledzi postęp po kolejnych odcinkach. Osiągnięcie celu wymaga przebycia drogi, utrzymania się przy jej osi i dotarcia do końcowego punktu. Dodatkowy pomiar `frontage` przy ścianie zawiera próbę kontrolną z celem po drugiej stronie przeszkody. Samo wykrycie kontaktu nie oznacza zaliczenia trasy. Pomiary wykluczają odzyskanie pozycji i skok położenia przekraczający 90 cm w jednym kroku. Przejazdy dotyczą dróg sklasyfikowanych jako `residential`, `service`, `tertiary`, `living_street` albo `unclassified`. Samochodem testowym przejazdu jest model 0. Zestaw `qa/motion` osobno bada osiem modeli.

## Historia i negatywne wyniki

```powershell
python game/qa/streets/evidence.py
python game/qa/streets/retry.py --seconds 3600
python game/qa/streets/review.py
python game/qa/streets/review.py --reverse
```

Plik `latest.json` zawiera ostatnie znane wyniki według odcinka, trybu i kierunku. Osobny plik `links/latest.json` zawiera przejścia przez wszystkie tunele połączone z sąsiednimi odcinkami. `frontage.json` rejestruje fizyczny kontakt z fasadą przy końcu odcinka. Taki kontakt nie daje zaliczenia, szczególnie gdy mapa wskazuje przejście przez budynek. Wpisy mogą pochodzić z różnych rewizji. Do porównań używaj pól `revision`, `test_revision`, `current`, `current_test` i `engine`. Listy `mixed_outcomes` i `incomplete_runs` zachowują rozbieżności oraz niedokończone serie z błędami. Proces `retry.py` powtarza negatywną próbę raz na kombinację rewizji, odcinka, trybu i kierunku. Po kolejnej porażce pozostawia ją do poprawy w `pending.json`. Zmiana gry lub kontrolera umożliwia następną powtórkę. Historię zleceń zapisuje `replays.jsonl`. Błąd wczytania sceny przed pojawieniem się pierwszej próby wymaga ponowienia całej partii. Wyniki kontroli technicznej nie zastępują niezależnego odbioru.

## Chodniki, skrzyżowania i wysokości terenu

```powershell
python game/qa/streets/clearance.py --all --rails --site 48 -1 -191 6
python game/qa/streets/clearance.py --ids P8 --rails
```

Skrypt uruchamia fizykę rozbudowanej sceny. Wyniki trafiają do `qa/streets/clearance/<numer>`. Odstęp próbek na osi drogi wynosi najwyżej 90 cm. Pomiary wysokości prowadzą od poprzedniego punktu, aby trzymać się pomostu nad rzeką. W przekroju sprawdzana jest wolna przestrzeń dla kapsuły o średnicy 62 cm i wysokości 1,8 m. W teście przeszkód stałych uczestniczą budynki, pojazdy gracza i meble uliczne. Piesi oraz ruch uliczny z warstwy 2 pozostają w oddzielnej próbie przejazdu.

- `summary.csv` podaje liczbę próbek z podłożem, wolnym przejściem na osi i dostępnymi poboczami. Na drogach dla samochodów próbki boczne mieszczą się od 2 do 5 m od osi. Na drogach pieszych stosujemy 0,75 oraz 1,5 m. Dostępne pobocze może być także trawnikiem lub skrajem jezdni. Do potwierdzenia wyglądu i funkcji chodnika potrzebne są ujęcia.
- `observations.csv` wskazuje brak podłoża, przeszkodę na osi, brak miejsca w przekroju lub zmianę wysokości o ponad 30 cm między sąsiednimi próbkami. Taki sygnał należy porównać z przejściem w grze, zwłaszcza na schodach, przed wejściem i przy dwóch poziomach nawierzchni.
- `junctions.csv` sprawdza każdą wspólną współrzędną węzła dwóch lub więcej dróg. Porównuje najbliższe próbki gałęzi. Niezależnie poprowadzone linie przecinające się bez wspólnego węzła wymagają osobnej kontroli.
- `rails.jsonl` zawiera 28 testów ruchu kapsuły przez linię obu barierek i 4 próby na prawdziwej deskorolce, z podskokiem i bez. Rejestruje położenie gracza i liczbę kontaktów w kolejnych krokach fizyki.
- `--site X Y Z R` rejestruje w wybranym miejscu powierzchnię fizyczną i widoczne siatki na siatce co 20 cm w promieniu R. Kolumna `delta` w `site*.csv` podaje różnicę w metrach. Obliczenie obejmuje trójkąty przed przemieszczeniem w shaderze. Do oceny końcowej geometrii potrzebny jest również render.

## Dojazdy i wejścia

Spójność kładki i ciągów pieszych można sprawdzić w obu kierunkach. Do testów bez ponownego ustawiania postaci dołączono obwód placu przed Świtem, obejmujący drogi 177800672 i 177800673. Dodaj `--modes walk board car` do `--passages`, aby oprócz przejść sprawdzić przejazd na placu.

Dojazd 1032365469 przy ul. Bema 9 kończy się w węźle 9512080355 obrysu szkoły 221183089. Plik `dropoff.py` sprawdza wspólny węzeł i klasyfikację w lokalnym źródle `ref/TarnowWalk/geodata/east.osm`. Brak potwierdzenia zachowuje zwykłe kryterium osiągnięcia celu. Próba samochodu pod szkołą ocenia bezpieczne zatrzymanie przed ścianą i wyjazd z miejsca postoju. Zderzak ma być ustawiony przy wskazanym węźle, z luzem całej bryły od ściany pomiędzy 1,2 i 32 cm. Kierowca musi zahamować bez kolizji. Zapisywany jest zarówno rzeczywisty odstęp środka pojazdu, jak i prześwit bryły. Pole `bumper` zachowuje ślad geometrii i skrót źródła, a `review.py` przelicza wyniki. To odrębne kryterium od osiągnięcia celu środkiem samochodu. Wynik pierwotnej próby zostaje w archiwum. Próby piesze i deskorolki pozostają rozdzielone.

Przy wjeździe kierowca może odczekać na przejazd pojazdu z przeciwka. Przy barierce drogi program szuka bezpiecznej pozycji początkowej do 75 cm od zadanego środka, zapisując odchylenie w `start_offset_m`. W trakcie ruchu zator w pustej ulicy powoduje przerwanie próby po sześciu sekundach bez postępu. Przy rzeczywistym pojeździe lub pieszym w promieniu 4,6 m limit wynosi trzynaście sekund.

## Powtarzanie w identycznej kolejności

```powershell
python -B game/qa/streets/freeze_report.py 1798482296372217800
python -B game/qa/streets/run.py --lane 53 --frozen 1798482296372217800 --supplementary --prefix-run 48/bin/94c94cf7433f37 --through 210018534
```

Ten przykład odtwarza 41 prób w kolejności z archiwum. Używa zasobów gry z zamrożonej rewizji, a steruje nimi bieżący pilot. Wcześniejsze przejazdy wpływają na fazę ruchu przy następnym starcie. Dlatego przy porównaniu sprawdź też poprzedzające rekordy. Próba uzupełniająca zachowuje identyfikator oryginału i nie zastępuje negatywnego wyniku pierwszej serii.

Pilot mierzy odchylenie poprzeczne od drogi za pomocą `Curve2D` z krokiem 10 cm. Próg przerwania to 3,1 m. Odległość od łamanej źródłowej policzona poza silnikiem może różnić się o centymetry przy załamaniach i węzłach. Pełny dystans pochodzi z kroków fizyki. Długość cięciw między zapisami co dziesiątą klatkę stanowi przybliżenie.

## Ruch na Krakowskiej

```powershell
python -B game/qa/streets/run.py --lane 5 --encounters 4 --entry-lanes
python -B game/qa/streets/clearance.py --entries --actors --signs
```

Pierwszy zestaw wykonuje po sześć prób w każdej z czterech serii. Odwrócenie kolejności zmienia fazę ruchu. Pilot porównuje oś jazdy z przebiegiem lokalnych pasów CityLife, aby wybrać wolną stronę. Pole `contacts` dotyczy kontaktów podczas jazdy. Pole `deferred_entries` liczy przedłużenia czasu oczekiwania przez aktywny mechanizm bezpieczeństwa, więc kilka przedłużeń może dotyczyć jednego pojazdu.

W drugiej próbie gracz zajmuje miejsce włączenia się pojazdów w ruch, po czym odchodzi, używając zwykłego wejścia sterowania. Plik `entry.jsonl` zachowuje pozycje, stan ochrony i obserwowane pojazdy w każdej klatce. Uruchomienia bez obrazu wykorzystują właściwy silnik i najwyższe ustawienia. Służą do pomiaru fizyki. Wygląd ocenia się odrębnie z pełnoekranowych renderów.

## Znaki D-6

```powershell
python -B game/qa/streets/post_test.py
python -B game/qa/streets/post_clearance.py --input game/v660/signs.json --actors qa/streets/clearance/1798483125054044400/actors.jsonl
```

Podaj katalog z własnego, aktualnego uruchomienia `clearance.py --actors --signs`. Jeśli zmieniły się trasy, modele, teren, znaki lub miejsca parkingowe od pomiaru, wynik JSON zawiera ich listę w `changed_inputs`. Kontrola statyczna sprawdza każdą podstawę względem dróg, obrysów zaparkowanych aut i czterech tras ruchu. Dla każdej tablicy, ramienia i płyty wspornika oblicza najmniejszą wysokość nad trójkątami terenu. Uwzględnia górną granicę skoku deskorolki na równym podłożu. Niezależnie, `signs.jsonl` zawiera rzeczywiste prześwity i pozycje podłoża z raycastów oraz kontrolę kontaktu z każdym słupem.

## Reakcja pieszych na deskorolkę

```powershell
python -B game/qa/streets/clearance.py --rider
python -B game/qa/streets/rider_review.py 1798486287646256700 --negative 1798486338949159400
```

W pierwszym poleceniu można dodać `--frozen` z numerem kampanii. Tę próbę uruchamiaj samodzielnie, aby wcześniejsze poruszanie gracza nie zmieniło położenia pieszych. Postać rusza na Katedralnej wzdłuż zadanego kierunku, po czym hamuje. Analizator przelicza odstęp między dwiema bryłami kolizyjnymi, odczytuje minięcia pieszych po interwencji i weryfikuje pełne zatrzymanie deski. Dla pary prób sprawdza każdą pozycję gracza i porównuje komplet pomiarów pieszych sprzed pierwszej reakcji. Zastąp przykładowe numery rzeczywistymi identyfikatorami bieżącej i wcześniejszej próby. Opcja `--negative` wymaga kontroli ze starszą wersją bez ostrzeżeń. Wynik ujemny tej kontroli oznacza brak reakcji uprzedzającej. Sam w sobie nie świadczy o kolizji.

## Ruch poprzeczny przy końcu ulicy

Do kontroli zmienionego pilota z zachowaniem kolejności prób i tej samej wersji gry służy powtórzenie prefiksu kampanii. Przykład używa historycznych przebiegów Ujejskiego. Po aktualizacji kampanii zmień identyfikatory oraz ścieżki.

```powershell
python -B game/qa/streets/run.py --lane 53 --frozen 1798484701687618300 --supplementary --prefix-run 61/bin/ef5e74ae88ce7b --through 171749787
python -B game/qa/streets/run.py --lane 54 --frozen 1798484701687618300 --supplementary --prefix-run 62/bin/eefc8c9dca6cdb --through 171749787
```

Pierwszy kierunek weryfikuje miejsce oczekiwania kierowcy przed rozpoczęciem jazdy. Drugi bada czy deskarz przepuści ruch poprzeczny przed dotarciem do osi jezdni. Pierwotne wyniki pozostają w kampanii. Powtórzenie uzupełniające nie zmienia jej oceny.

## Przekroje, skrzyżowania i weryfikacja styku

Poniższe polecenia dotyczą przykładowego zamrożenia. Podmień numery na identyfikator kampanii oraz ścieżkę pomiaru wypisaną przez pierwsze polecenie.

```powershell
python -B game/qa/streets/clearance.py --frozen 1798486586786236200 --all
python -B game/qa/streets/profile_motion.py 1798486586786236200 1798486914207161000
python -B game/qa/streets/contact_log.py 1798486586786236200
python -B game/qa/streets/impact_report.py 1798486586786236200
```

Skrypt `profile_motion.py` łączy pomiary statyczne w odstępach do 0,9 m z rzeczywistymi próbami we wszystkich kierunkach i trybach. W `motions.csv` każda próba ma liczbę wolnych przekrojów na osi, z każdej strony i łącznie. W `observations.csv` każda przeszkoda na osi i każda zmiana wysokości powyżej 30 cm zyskuje kontekst z najbliższych pomiarów gracza. Pole `max_step_y_within_2m6` wskazuje największą różnicę wysokości między dwoma zapisami odległymi o 10 kroków fizyki w zakresie 2,6 m przed i za przeszkodą. To wielkość dotycząca ruchu gracza, także przy skoku. Nie określa wysokości krawężnika. Pomiar boczny mówi o możliwości zajęcia pozycji w konkretnym miejscu, a obecność chodnika wymaga dodatkowego sprawdzenia jego geometrii.

Skrypt `contact_log.py` przelicza zapisy kontaktów bezpośrednio z logu silnika, w tym kontakt końcowy, jeżeli wypadł po ostatniej próbce pozycji. Jego identyfikator `ENGINE_ONLY` oznacza brak kolejnej próbki. Plik `impact_report.py` pozostaje odrębnym zestawieniem prędkości i wysokości w dostępnych próbkach.

## Oględziny postojów

```powershell
python -B game/qa/streets/parking_views.py 1798486586786236200
```

Ta kontrola używa pełnego ekranu i najwyższych ustawień graficznych. Buduje odrębny pakiet z kopii źródeł oraz podmienia wyłącznie kamery testowe. Sprawdza ułożenie 10 miejsc postojowych i zapisuje obrazy o dwóch porach roku. Dla miejsc 5 i 6 obejmuje też sąsiedztwo, dojazd, chodnik i kontakt koła z podłożem. W pliku `parked.jsonl` znajdują się współrzędne modeli, położenie kamery i pomiary czterech kół. Ścieżka `evidence.json` zawiera identyfikatory źródeł i plików obrazu. Kontrola jakości wizualnej wymaga niezależnego odbioru.

### Targowa na pochyłości

Argument `--slope` dodaje 388 kolejnych klatek hamowania i ruszania auta 5. Pierwszą i ostatnią pozycję obserwujemy także z kamery znad maski. Ślady nachylenia, wciśnięcia klawiszy, pozycji, kontaktu opon i prędkości zawiera `captures/slope.jsonl`. Osobne skróty zdjęć `hill_hood.jpg` i `hill_held.jpg` są w `evidence.json` w sekcji `slope`. Poligon parkingu ulicznego pochodzi z OSM 1009182540. Układ siedmiu miejsc równoległych stanowi propozycję scenograficzną. `parking_plan.py` pozwala sprawdzić, czy narożniki wszystkich wyznaczonych stanowisk i bryły samochodu pozostają w tym obrysie. `--stall-preview` służy wyłącznie do odtworzenia wariantu z archiwum przed wprowadzeniem oznakowania.

### Podmurówki, poziom gruntu i rzeczywista geometria

```powershell
python -B game/qa/streets/clearance.py --frozen 1798488715785998300 --walls --render-profiles
python -B game/qa/streets/footing_views.py --frozen 1798488715785998300
python -B game/qa/streets/footing_views.py --frozen 1798488715785998300 --cuts
```

W pierwszym poleceniu zapisujemy próbki wzdłuż ścian co najwyżej 47 cm i na wysokościach 18, 87, 164, 252 i 354 cm. Pomiar gruntu wykonujemy 42 cm przed ścianą, z wykluczeniem kolizji z nowymi podmurówkami, ścianami przejść K63 oraz balustradą StairGuard tylko na tym promieniu. Pole `overhead` zachowuje poziomy pominiętych trafień. Poziome promienie biegną do 45 cm w głąb budynku bez ignorowania podmurówek. Plik `lodges.jsonl` zawiera dolne wierzchołki faktycznej siatki, a `plinths.jsonl` narożniki i wysokości wyświetlanych elementów murowanych po wykonaniu wszystkich transformacji. Polecenie `python -B game/qa/streets/plinth_audit.py 1798488715785998300 NUMER_POMIARU` łączy obserwacje geometrii i kolizji. Wymaga zastąpienia ostatniego argumentu numerem katalogu z pierwszego polecenia. Krawędzie bez dopasowania wierzchołków pierwotnego modelu nie wchodzą do oceny styku i są liczone oddzielnie. Pomiary nie zastępują odbioru architektonicznego ani weryfikacji kamerami.

Opcja `--render-profiles` uruchamia pełnoekranowy test graficzny w najwyższym profilu. Jest konieczna do pobrania przekształceń MultiMesh. W wersji bez GPU plik `plinths_stub.jsonl` zawiera dane zastępcze, których nie wolno używać jako dowodu położenia widocznych kamieni.

W tabeli `profiles.csv` porównujemy rzędną dolnej krawędzi oryginalnej elewacji z terenem bezpośrednio pod nią oraz osobno z nawierzchnią 42 cm przed ścianą. `GRADE_RISE` oznacza odsłonięcie na poziomie niższego chodnika, jeżeli grunt przy ścianie sam sięga jej dolnej krawędzi i żaden promień poziomy nie wpada pod bryłę. Pole `max_corner_above_stone` wymaga kontroli obu końców i sąsiedniej posesji, szczególnie przy ścianach wspólnych. Wartość dodatnia wskazuje co najmniej jeden narożnik powyżej przypisanej podmurówki. Sama wysokość narożnika nie rozstrzyga, czy jest tam otwór.

Drugi test zapisuje pełnoekranowe fotografie 18 posesji i pomiary `--inspect` na tym samym pakiecie. Trzeci test wykorzystuje pomocnicze ujęcia niskie. Zmiany dotyczą tylko kamer QA. Położenie podmurówek odtwarzamy z krawędzi źródłowych ścian i bieżącej rzeźby terenu. Podziały stolarki, materiały i wzór kamienia wymagają osobnego sprawdzenia na zdjęciach.

### Chodnik przy słupkach i nawierzchnia na skraju starej sceny

W próbach przejścia wzdłuż rzędu słupków pilot korzysta z jego rzeczywistej osi. Wybiera pas równoległy po sprawdzeniu szerokości chodnika. Podczas zmiany pasa pozostaje włączona fizyka postaci i deskorolki. Zderzenia z pojazdami, meblami i innymi przeszkodami są nadal rejestrowane. Reguła dotyczy sterowania w próbie, bez modyfikacji wejść gracza i progów przerwania próby.

Zastąp `NUMER` identyfikatorem katalogu kampanii. Warianty kierunku należy wykonywać kolejno na zwolnionym stanowisku testowym.

```powershell
python -B game/qa/streets/run.py --lane 44 --frozen NUMER --supplementary --ids 1032365496 --modes walk board
python -B game/qa/streets/run.py --lane 44 --frozen NUMER --supplementary --ids 1032365496 --modes walk board --reverse
python -B game/qa/streets/clearance.py --frozen NUMER --seams
python -B game/qa/streets/footing_views.py --frozen NUMER --joint-cameras
```

Powtórka używa zamrożonej wersji pilota. Przełącznik `--test-pilot` jawnie wybiera jego lokalną wersję roboczą wyłącznie w trybie `--supplementary`. Każdy przebieg przechowuje oryginalny skrypt, dane wejściowe oraz numer wersji. Próba uzupełniająca nie zastępuje negatywnego wyniku kampanii.

W pliku `margin.jsonl` znajdują się trójkąty obwodu powierzchni. W `seams.jsonl` jest 4080 przekrojów w odstępie 25 cm z pomiarami w sześciu punktach. Krawędź wizualna wystaje 112 mm poza granicę fizyczną. Do obliczenia uskoku interpolujemy przylegające płaszczyzny na faktycznej granicy fizycznej. Próby na ścianach budynków, schodach oraz przeszkodach wymagają rozdzielenia od sąsiadujących arkuszy terenu. Lista poprawek `v660/motion_join.json` zawiera nazwę próby bazowej, skrót pierwotnej siatki i wartości przed zmianą oraz po niej. Przed zastosowaniem poprawki silnik porównuje każdy punkt ze spodziewaną rzędną. W przypadku innej wartości zachowuje dany punkt i raportuje rozbieżność.

### Szkoła przy Kopernika 10 i Koci Zamek przy Batorego 13

```powershell
python -B game/qa/streets/run.py --lane 43 --frozen NUMER --supplementary --school --modes walk board
python -B game/qa/streets/run.py --lane 43 --frozen NUMER --supplementary --school --modes walk board --reverse
python -B game/qa/streets/footing_views.py --frozen NUMER --castle-cameras --dry
```

Cztery odcinki OSM 999267226, 999267227, 999267228 i 999267235 sprawdzamy osobno. `SchoolSteps` jest dodatkową linią próbną przez sześć stopni i podest, bez identyfikatora OSM. Oś schodów wynika z końcówki trawnika 999267234 i sąsiedniego węzła obrysu szkoły. Przy zejściu pilot startuje na podeście w miejscu postoju postaci przed drzwiami. Promień ustalający poziom startu leży powyżej stopni i poniżej daszku. Północne dojście ma niższą rzędną niż dziedziniec. Kalibracja względem pozostałych nawierzchni jest przybliżeniem na potrzeby modelu 3D.

Wersja `--castle-preview` służy wyłącznie do porównania kolejnych zmian przed wdrożeniem na źródłach próby P. Uwzględnia rzeczywiste zmiany geometrii oraz terenu. Do oceny wydania służy `--castle-cameras` na nowo zamrożonej wersji. W obu wariantach weryfikowane są pełny ekran, renderer Forward+, najwyższe ustawienia, komplet plików obrazu, skróty i log silnika. Ręczna ocena zgodności i wyglądu pozostaje oddzielnym etapem.

### Plac Katedralny i Katedralna

```powershell
python -B game/qa/streets/clearance.py --frozen NUMER --site 126 5 -80.12 5.2 --site 126 5 -123.12 4.4
python -B game/qa/streets/footing_views.py --frozen NUMER --joint-cameras
python -B game/qa/streets/run.py --lane 44 --frozen NUMER --supplementary --modes walk board car --ids 173045962 173048155 1180140705 1180140706 1180140707
python -B game/qa/streets/run.py --lane 44 --frozen NUMER --supplementary --modes walk board car --ids 173045962 173048155 1180140705 1180140706 1180140707 --reverse
```

Dwa złącza nawierzchni o różnych rzędnych wymagają pomiaru pionowego oraz ujęć z boku. Promienie biegną od Y równego 8, 4,9 i 4 m. W pliku `site*.jsonl` są też rzeczywiste trójkąty z podłoża, ścian i części kolizji. Przy porównywaniu należy pominąć `Rynek/Market stones` powierzchnię 0, którą shader ukrywa wewnątrz dzielnicy. Dolny odczyt może być pusty na samym uskoku, mimo że górny trafia w ścianę. Ścieżki OSM przebiegają obok uskoku, dlatego samo ich ukończenie nie wystarczy do potwierdzenia zamknięcia szczeliny. Zdjęcia `JointCentre`, `JointNorth` i `Batorego` wymagają odrębnej kontroli. Opcja `--joint-preview` modyfikuje zestaw próbny na kopii sprzed wdrożenia. Podczas odbioru należy użyć wersji bez tej opcji.

### Próbne odcinki zachodnie

Parametr `--campus-roads` w `run.py` pozwala powtórzyć trzy ulice poza początkowym zakresem. Dwa z tych odcinków są jednokierunkowe. Przejazd w przeciwnym kierunku sprawdza jedynie fizyczną ciągłość. `campus_review.py NUMER FOLDER1 FOLDER2 FOLDER3 FOLDER4` zestawia dwie próby ulic i dwa przebiegi `--school`. Narzędzie porównuje skróty plików gry i sterownika, osie dróg w OSM, komplet 38 przejść i surowe ślady. Oddzielny pomiar całego układu korzysta z `clearance.py --frozen NUMER --all --campus`. Ta seria nie zastępuje badań obowiązkowych.

### Przebiegi na wspólnej trasie z żywym ruchem

Każdy przebieg kampanii ma własny czas symulacji. Wykryty zator wymaga odtworzenia poprzednich prób w dokładnie tej samej kolejności, a następnie przejścia przez wszystkie drogi na jednym, nowym zestawie plików. Tryb `--prefix-run` korzysta z ciągu nazw i współrzędnych z oryginalnego `pilot.json`. Przepisuje do katalogu roboczego wyłącznie bieżącego pilota i notuje oba skróty w `prefix_source.json`. Podanie `--through` zachowuje wszystkie tryby wskazanego odcinka. Nagranie porównawcze nie nadpisuje pierwotnego wyniku.

```powershell
python -B game/qa/streets/run.py --lane 57 --frozen NUMER --supplementary --prefix-run 60/bin/IDENTYFIKATOR --through 210018534 --trace-crossers
```

Pilot pozwala nadjeżdżającym pojazdom zwolnić skrzyżowanie. Po zatrzymaniu na starcie może sprawdzić inne ustawienie przy tej samej odciętej krzywoliniowej. Punkt startowy nadal musi być bliżej niż 1,46 m od początku linii w zapisie próbki zerowej. Taki pomiar jest obowiązkowy nawet przy braku kolizji. Odrębne reguły dotyczą wyjazdu spod fasady i odjazdu od pieszej kładki. Tam względem granicy mierzony jest obrys karoserii.

### Plac Katedralny

```powershell
python -B game/qa/streets/footing_views.py --frozen NUMER --joint-cameras --cathedral
python -B game/qa/streets/footing_views.py --frozen NUMER --joint-cameras --doors --shop
python -B game/qa/streets/footing_views.py --frozen NUMER --joint-cameras --doors --context
python -B game/qa/streets/footing_views.py --frozen NUMER --joint-cameras --museum
python -B game/qa/streets/footing_views.py --frozen NUMER --joint-cameras --mansions
python -B game/qa/streets/clearance.py --frozen NUMER --site 116 9 -145 23 --site 118 16 -145 23 --site 142 9 -169 16 --site 142 17 -169 16 --site 142 25 -169 16 --site 124 8 -170 11 --site 124 16 -170 11
```

Przy powtórzeniu zdjęć ignorujemy różnice wyłącznie w tabeli kamer i pomocniczym skrypcie wywołującym pomiar. Rejestrujemy odrębnie skróty faktycznie użytych plików. Warianty `--museum-preview` i `--joint-preview` są przeznaczone do oceny jednej poprawki przed wdrożeniem na odizolowanej kopii. Nie zastępują badania wersji zintegrowanej. Fotografie wykorzystują wspólny folder rozruchowy i oddzielny folder dowodów dla każdego zestawu ujęć. Należy uruchamiać je kolejno. `--site` przyjmuje X, Y, Z i promień wyrażone w metrach. Kolejne profile tego samego XZ mają sufiks z wysokością.

Skalę dla katedry D719 i muzeum DD1B sprawdzamy na zewnętrznym obrysie ścian i przy samym narożu. Podpora z fazą narożną może wypaść poza rzut normalny do jednej ściany, dlatego przy narożu sprawdzamy obie płaszczyzny. Prześwity za kamienicami dotyczą rzeczywistych różnic wysokości między dwoma układami rzędnych. Osobną próbą jest rzut dolnej krawędzi okien w tylnej ścianie na skośne połacie oficyn D712 i D713.

W obrysie DD1B są trzy fasady Muzeum Diecezjalnego. Od południa są to Scholasteria, Akademiola i Dom Mikołajowski. Część północna przy Kanonii I, której brakowało w pierwotnych bryłach, należy do OSM 213811549 i przylega do obrysu E170. Przy interpretacji dwóch Kanonii posługujemy się wykazem zabytków BIP, pozycjami 173 i 181. Geometria styku od zachodu i kształt tej części połaci są rekonstrukcją. Po stronie wschodniej odstęp między prostą zastępczą i faktycznym załamaniem ściany GML wynosił 44,7 cm, dlatego kontrolujemy również zgodność warstwy kolizji po obu stronach załamania.

### Wielkie Schody i Krótka

```powershell
python -B game/qa/streets/footing_views.py --frozen NUMER --joint-cameras --stairs
python -B game/qa/streets/clearance.py --frozen NUMER --site 224 -3 34 14 --site 217 1 2 25 --site 209 4 -28 13 --site 207 11 -39 8
python -B game/qa/streets/review_steps.py NUMER_PROFILU
```

Kontrola obejmuje dwa odcinki schodów i pieszy łącznik. Na odcinku południowym przyjęto 27 stopni na podstawie zdjęć F258–260. Na północnym przyjęto 15 stopni według lokalnej różnicy wysokości. Obie liczby są rekonstrukcją. Każdy stopień ma własną bryłę kolizji. Dojście pieszo, najazd deskorolką na podstopnicę, próba ollie i jazda w dół mają być możliwe do odróżnienia na podstawie zarejestrowanych klatek. Uderzenia w stopnie wchodzą do dziennika kontaktów. Pochyły kamienny spocznik od strony Krótkiej łączy ostatni stopień z brukiem. Dla tej geometrii test ocenia wysokości po obu stronach styku, a także obecność każdej podstopnicy w próbce co 20 cm. Kontrola omija słupek, tablicę, próg i elementy kamiennej ławy świadomie wystające ponad stopnie, wymienia je odrębnie w polu blocked.

Dwa odcinki przy katedrze można sfotografować w dzień poleceniem `python -B game/qa/streets/footing_views.py --frozen NUMER --joint-cameras --curia --dry`. D717 i D718 odwzorowano z jednego układu odniesienia GML. Pomiar profili wejścia i ścian wymaga `--site 130 7 -84 16 --site 135 15 -89 17`.
