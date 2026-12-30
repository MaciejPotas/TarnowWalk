# QA Tarnów Walk 3D 6.6.0

## Rejestr wejść od C132

Przy zmianie otworów do entrance_points i survey_doors przekazuj środek drzwi w 3D. Rzędna środka to wysokość progu plus połowa wysokości otworu. Dla weks17, weks19 i weksjoin próba lokalna korzysta z check_thresholds z gry. Dla kolejnych adresów korzystaj z tej samej funkcji. Sprawdzaj trzy odległości od fasady i pięć punktów na szerokości progu. Brak kontaktu z nawierzchnią we wszystkich trzech próbach pojedynczego wejścia zatrzymuje odbiór całej paczki w historic_check.py. Dotyczy też obiektów poza listą kamer. Log C131 zachowaj jako bazę obrazów oraz negatywny przypadek pomiarowy.

## Wybór testu

Generuj wyłącznie to, co jest potrzebne do rozstrzygnięcia konkretnej zmiany. Przed startem zapisz cel, identyfikatory obiektów, wymagane ujęcia i kryterium powodzenia. Ustal aktualne SHA main, sprawdź najnowszy checkpoint, [stan odbioru](../docs/v660/historic_state.json) i uwagi niezależnego recenzenta. Zachowuj poprzednie dowody. Każdy agent zgłasza własne rendery do wspólnej kolejki. Publikacje koordynuje jedna osoba.

1. Dane, geometria, zakres, skrypty i logika. Najpierw test Pythona lub próbnik bez okna. Nie uruchamiaj GPU do sprawdzania liczb.
2. Jeden detal lub budynek. Użyj najmniejszej sceny z generatorem gry, fragmentem terenu i właściwymi kamerami. Nie buduj miasta dla testu szyldu, bramy, okna lub lokalnej połaci. Jeżeli obiektu brakuje, dodaj wąski zakres w spot660.gd lub dedykowany próbnik. Sprawdź liczbę brył i pokrycie kamer. Sam parametr --only w pełnej grze ogranicza zdjęcia, ale wciąż wczytuje całe miasto.
3. Relacja z sąsiadem, prześwit, ciągłość zabudowy. Dodaj tylko potrzebne sąsiedztwo. Łącz ujęcia w jednym procesie i wykorzystuj wcześniejszą bazę przy identycznych ustawieniach oraz znanej rewizji. Nie powtarzaj identycznych prób.
4. Pełne miasto jest potrzebne do odbioru w otoczeniu, zintegrowanej fizyki i ruchu, oświetlenia świata, regresji wspólnych systemów lub kontroli paczki wydania. Grupuj takie testy po dopracowaniu lokalnym. Zapisz przyczynę, identyfikatory i wynik. Lokalny brak geometrii albo zdjęcia nie daje PASS.

Agenci mogą otwierać widoczne okno 384 × 216 z fokusem na dodatkowym prawym monitorze przez `--mode preview --right-window`. Nie wymuszaj aktywacji. Nie używaj pełnego ekranu ani głównego monitora. Gdy nie ma prawego ekranu, kontynuuj testy bez okna i oznacz obraz jako `PENDING_VISUAL`.

Do testu wnętrza użyj [próbnika kościoła](parish/README.md). Nie uruchamiaj pełnej gry z flagami `--spot660` ani `--parish-local`.

## Kolejka GPU

Każdy agent na tym samym komputerze korzysta z aktualnego `qa/engine660.py` z main. Wywołanie `engine660.run` lub `engine660.process` oraz polecenie podglądu poniżej automatycznie rezerwują jedno miejsce na render. Kolejność wyznacza rejestracja biletu (FIFO). Czekający nie uruchamia Godota ani nie tworzy ustawień okna. Po zakończeniu poprzednika rusza automatycznie. Osobne procesy używają własnych wersji gry.

- Wybierz unikalny katalog dla każdej próby. Nie współdziel zapisywalnego PCK, profilu, logów ani captures. W trakcie oczekiwania nie przebudowuj zgłoszonej kopii. Grupuj powiązane ujęcia. Nie rezerwuj kilku miejsc na tę samą próbę.
- Testy Pythona i headless omijają kolejkę. Można je wykonywać równolegle w osobnych katalogach. Nie sprawdzaj dostępności GPU przez Get-Process. Użyj aktualnego launchera, również w nowym skrypcie QA. W aktualnym eksporcie Windows start graficzny QA lub z procesu Codex wymaga pierwszego aktywnego biletu i zgodnego PID. Odmowa `TW_QUEUE denied` kończy próbę kodem 73 przed wczytaniem świata. Użyj bieżącego kompletu gry i launchera. Starsze paczki nie mają tej ochrony. Osobne komputery mają osobne kolejki.
- Log na stderr podaje PID, numer biletu, pozycję i czas oczekiwania. Pierwsze miejsce może jeszcze czekać na zwolnienie blokady starszego launchera. Stan odczytasz z katalogu gry poleceniem `python -B qa/engine660.py --queue-status`. Zwrócona lista zawiera bilety w kolejności obsługi z numerem, PID launchera, trybem i identyfikatorem. Pusta lista oznacza brak zgłoszeń nowego launchera.
- Domyślnie kolejka czeka bez limitu. Opcjonalne `--queue-timeout 900` przed ścieżką do gry ogranicza oczekiwanie do 900 sekund. W Pythonie użyj `queue_timeout=900`. Osobne `--timeout` dotyczy uruchomionej gry. Dostosuj też limit zewnętrznego zadania, aby narzędzie nie zabiło czekającego launchera. Ctrl+C przerywa własną próbę. Brak renderu po anulowaniu lub przekroczeniu limitu nie daje PASS.
- Po błędzie stosuj [zasady izolacji](ISOLATION.md). Nie usuwaj ręcznie biletów ani blokad. Podczas oczekiwania możesz prowadzić analizę lub przygotowywać inną scenę.

Test współbieżności bez okien i budowania miasta uruchom z katalogu gry poleceniem `python -B -m unittest discover -s qa -p test_render_queue660.py`. Sprawdź również `python -B qa/probe_render_guard660.py` na Windows z bazą. Próba w tymczasowej kopii używa silnika headless do sprawdzenia warunków startu GPU, w tym odrzucenia cudzego PID.

## Minimalne sceny

- Po wykryciu różnicy między sceną lokalną i wydaniem odtwórz przyczynę w najmniejszym możliwym zakresie. Do cofniętego wejścia wczytuj z poprzednich modeli tylko trójkąty przecinające otwór. Testuj usunięcie zasłony i widoczność drzwi niezależnie od kolizji. Przykład dac2gate wykorzystuje dwie kamery, sprawdza trzy trójkąty i działa bez tworzenia węzłów reszty miasta. Dla małych szyldów używaj dwóch ujęć w przeciwnych kierunkach, jak w dbabsign. Po zmianie warstw wspólnych nadal wymagana jest weryfikacja w kontekście wydania.
- dac2front sprawdza widok od Wałowej, portal i skos narożnika. dac2roof obejmuje dwie perspektywy ulicy i zbliżenie lukarny. dac2 łączy te widoki z balkonem od Goldhammera. Wszystkie trzy próby mają jedną parcelę, pomierzoną powłokę i dziewięć pomiarów przy dwóch wejściach. Sprawdź `python -B qa/gold_gate.py LOG_INSPECT` przy odbiorze. Dla pierwszego porównania C120 z C121 dodaj --c121-details do historic_check.py. Osiem nowych ujęć uzupełnia materiał, bez zastępowania obowiązkowych par.
- dbab generuje wyłącznie Wałową 29, pięć ujęć od Wałowej i Rybnej, 15 próbek dojścia do pięciu wejść. Kontroluj styk zakrzywionego narożnika i gzymsów, profil wykusza, jego boczne okna i oprawy obu witryn. Przy odbiorze wydania dodaj `python -B qa/rybna29.py LOG_INSPECT` i `python -B qa/test_walowa27.py LOG_INSPECT`. Bez pełnej sceny nie oceniaj sąsiedztwa ani dachu.
- shop47 buduje E093, sprawdza trzy kadry od Wałowej oraz sześć pomiarów stopni, drzwi i chodnika. Samego malowidła dotyczy e093.
- roof47 służy do sprawdzania szczytów, okapów i połączeń z dachem. Buduj tylko E093. Z istniejącego modelu pobierz osiem trójkątów dachu przez odczyt stanu zasobu. Nie twórz instancji dzielnicy. Sprawdź równy wysięg rynien przy czterech narożnikach, zarys południowego szczytu i zachowanie wejść. Porównaj E093-square, E093-right, E093-eaves i E093-front. Lokalny materiał połaci jest zastępczy. Śnieg i docelowe oświetlenie oceń przy integracji. W pełnym logu od C123 użyj qa/test_walowa117.py z kontrolą obu wejść, pustych pięter południowej ściany i zieleni.
- lwshop obejmuje tylko front i skos od prawej przy sklepie Lwowska 2. Używa tych samych dziewięciu pomiarów co lwfront. Stosuj po zmianie prawej witryny, gdy nie zmienia się brama ani narożnik.
- lwfront generuje tylko twL02 i trzy ujęcia parteru od Lwowskiej z pozycjami kamer C119. Kontroluje dziewięć pomiarów dojścia, położenie trzech wejść i odstęp listwy od rury. Dla pełnego wydania uruchom dodatkowo `python -B qa/lw_front.py LOG_INSPECT`. Do odczytu próby lokalnej dopisz --local. Test walowa119 porównuje wszystkie 38 zachowanych okien z poprzednim logiem od C118 włącznie.
- db74 buduje DB74, dd15 buduje DD15, e093 buduje E093, twL02 buduje narożnik przy Lwowskiej.
- walowa łączy DB74 i DD15. corner łączy E093 i twL02. square i street dodają obramowanie placu. street łączy kamery kilku grup, gdy zmiany wymagają sprawdzenia całego tego odcinka.
- Generator przygotowuje prywatną kopię zasobów w PCK. Dopiero przy uruchomieniu tworzy bryły objęte próbą. Nigdy nie publikuj ani nie dystrybuuj tej kopii. Własne światło dzienne i 1280 × 720 ułatwiają kontrolę detalu. Nie ma m.in. części importowanych dachów E093 i DB74, dalszych pierzei, ruchu i pełnej pogody. Wskaż jawnie, których elementów nie można ocenić.
- Dla nowego zakresu dodaj do SCOPES unikalne identyfikatory, środek terenu i wyłącznie potrzebne kamery z views.gd. Podłącz rzeczywisty generator. Sprawdź fizyczną obecność docelowych węzłów i cech obiektu. Dodaj test odrzucający niekompletne wykonanie i porównaj pierwszy wynik z istniejącym kadrem pełnej sceny.

- bp4west obejmuje samą BP4. Pięć ujęć sprawdza załamanie zachodniej połaci, obróbki, próg i oprawy. Moc lamp i cienie oceń w działającej dzielnicy.
- waska8, waska10, waska12 i waska14 sprawdzają po jednej posesji z dwoma ujęciami. Używaj ich przy poprawianiu detalu. Do styków i widoczności wszystkich galerii służy waska z czterema tylnymi elewacjami i dziewięcioma ujęciami. Próbnik pobiera z zasobu oryginalne połacie nad wybranymi budynkami, łącznie 39 trójkątów. Nie buduje elewacji handlowych ani Bimy. Materiał dachu w próbie lokalnej jest zastępczy. W qa/waska.py zweryfikuj siedem płyt na trzech osiach każdej, podparcie i prześwit przy sześciu progach oraz dwie trasy na chodniku (546 pozycji). Przy DB72 dołączaj dwie płaszczyzny kolizji narożnika DC5F bez budowy tej kamienicy. Próba kontrolna na przedłużeniu fasady musi trafić w DC5F, a obydwie ścieżki łagodnie omijające narożnik muszą być drożne. Przy innych stykach dołączaj analogicznie tylko geometrię sąsiada, która może przecinać tor kapsuły. Na pełnej scenie powtórz walidację, sprawdź w szczególności wymagane wcześniej dojścia i sylwetki od Wałowej.
- kreta10 obejmuje tylko DCF3. Sprawdzaj geometrię, cztery wejścia i siedem stopni na trzech torach przed otwarciem podglądu. W pliku qa/kreta10.py porównaj osie, podparcie, 11 otworów strychowych i 33 próbki wolnej przestrzeni nad stopniami. Próbki kapsuły mają zapas jednego stopnia przed progiem. To test prześwitu, nie symulacja chodu. Użyj siedmiu kadrów w tym pełnego widoku bordowych drzwi. Oryginalny dach ocenia się dopiero w pełnej scenie.
- weks19 tworzy jedynie DC36, cztery widoki narożnika, ściany od ulicy, markizy i latarni. Sprawdź obie elewacje w qa/wekslarska19.py. Od C130 wymagane są TW_19_SIDE i TW_19_APPROACH. Do oceny wcześniejszych wersji zachowaj ich walidatory.
- weks17 tworzy DC35, trzy ujęcia i sześć trójkątów oryginalnego dachu. Użyj qa/wekslarska17.py do sprawdzenia czterech osi, poziomu progów i 94 pozycji wzdłuż chodnika. Sprawdź przybliżony szyld i czy połać nie przenika przez lukarny.
- gable12 wczytuje wyłącznie nr 12 (E08F), w tym 27 trójkątów dachu. Kadr eaves obejmuje uskok połaci nad daszkiem i rynną, gallery pokazuje położenie galerii względem rury. Sprawdź 47 otworów, 218 pozycji kapsuły, 3 dojścia i 5 pomiarów progu w qa/zydowska12.py. Stosuj ten sam walidator do logu pełnego przebiegu. Osiem ujęć ma bazę lokalną sprzed zmian. Dla par Windows zachowaj 7 kamer od wschodu. Ujęcia dodatkowe z innych stron oceniaj osobno.
- innroof sprawdza sam styk połaci nr 16 w trzech ujęciach. lanepair dodaje nr 12 do kontroli wzajemnego przesłaniania ścian i drogi 909984881. Kamera E090-join musi pokazać domknięty uskok dachu. Skontroluj 447 pozycji między skwerem a ulicą w qa/skwer.py. Przy pełnym przebiegu wykonaj też qa/zydowska12.py i qa/zydowska16.py. Tylko przy pierwszym przejściu od C134 dodaj --c137-skwer oraz --baseline-only DCF7 w historic_check.py. Zachowaj wszystkie 328 par C134, osobno 25 nowych kamer i siedem dla DCF7.
- inn buduje tylko Żydowską 16 (E090), w tym 36 trójkątów przedniej połaci. Sześć ujęć sprawdza lukarny, oznaczenie, obie bramy i dojścia. Wymagaj 104 pozycji kapsuły, 6 trafień w ścianę, 6 pomiarów podejścia i 10 próbek progu. W pełnym logu uruchom `python -B qa/zydowska16.py LOG_INSPECT` i porównaj dodatkowo E090-link na styku z nr 18. Kontroluj kadry w qa/test_street_framing.py przed uruchomieniem silnika.
- florence wczytuje Dom Florencki i Żydowską 18, kontroluje dachy, 3 tory pod łukiem, 7 arkad i otwory. florencejoin włącza dodatkowo fasadę nr 22 i widok styku, bez budowy ogrodu. florenceroof ogranicza kontrolę do pięciu kadrów połaci i styku. Pomiary dostępu i brak otworów na wspólnej ścianie muszą przejść również w pełnym logu przez qa/florence.py. Dla całej trójki sprawdź też qa/zydowska19.py i qa/test_street_framing.py.
- stylframe ogranicza próbę do dwóch szerokich kadrów DCF6. W test_street_framing.py kontroluj położenie kamer względem wszystkich obrysów, w tym niewczytanych budynków.
- styl obejmuje tylko Żydowską 19. Sprawdź dwa czerwone stopnie, rozstaw okien, parter, cokół od północy oraz wysokości drzwi. styljoin dodaje Krętą 10, dwa ujęcia i kontrolę progu po drugiej stronie rury. Stosuj do styku budynków i widoku w osi ulicy. Lokalne sceny nie zawierają oryginalnego dachu. Ujęcie DCF6-walk uzupełnia zasłoniętą starszą kamerę pedestrian.
- weksjoin tylko dla styku obu ścian i dachów. Dwie kamienice, dziesięć trójkątów i osiem widoków łącznie. Kontroluj ciągłość gzymsów przy narożniku, przerwy w cokole przy drzwiach, brak szyb i lamp na wspólnych ścianach oraz odstęp witryny od ościeżnicy. W pełnym przebiegu porównaj wcześniejsze kamery z C129 i sprawdź oba walidatory.
- court wczytuje E7C8 z podium, murem, zachodnim przejściem, schodami i małą architekturą na jednym wycinku terenu o boku 48 m. Sprawdza brak kolizji z innymi korektami progów. Nie uruchamia pełnego przygotowania sąsiednich dzielnic. Najpierw --probe i qa/bima_court.py, potem tylko podgląd prawego monitora, --verify i dziesięć ujęć. Sprawdź 1369 pozycji kapsuły, 30 kontaktów pochylni i sześć kolizji wyposażenia. Nie zaliczaj tego jako spaceru gracza w ruchu.

Porównanie pełne C131 z C129 wymaga 24 dotychczasowych obiektów i --c131-court. Zostaw 296 kadrów parowanych i dodaj dokładnie 14 ujęć uzupełniających. Stare Waska-bima i DB73-gallery są nisko po podniesieniu terenu, porównuj je wraz z nowymi Waska-upper i DB73-lane. Sprawdź również qa/wekslarska17.py, qa/wekslarska19.py i qa/bima_court.py na pełnym logu. Flagi poprzednich migracji nie dotyczą tego przejścia.
- z22 tworzy samą E092 do kontroli ściany, wejścia i szczytu. Od C126 pięć ujęć obejmuje obydwa piętra, wysoki portal, tynk muru, drzwi i bramkę. Dla wysokiego szczytu i styku z murem BP4 użyj garden. Próbnik pobiera 22 trójkąty dachu i 42 ścian z oryginalnego modelu. Wymaga 40 kluczy wierzchołków. Nie wycinaj skosu, nie twórz instancji dzielnicy. W tym zakresie nie oceniaj zamknięcia ogrodu od wschodu.
- garden dodaje do E092 tylko BP4. W jednym procesie sprawdza obie strony furtki, dwa mury, styk z sąsiadem oraz letnią koronę klonu w ostatnim z 11 ujęć. Lokalny kadr letni służy wyłącznie ocenie ogrodu. W pozostałych ujęciach obowiązuje zima. Zakresy z E092 wymagają kompletu pomiarów qa/ogrod22.py. Trzy kraty muszą zatrzymać promienie, trzy punkty prześwitu muszą być wolne. Sprawdź kontakt z pniem, ławką i otwartym skrzydłem oraz 130 pozycji kapsuły od wejścia kamienicy przez furtkę. Powtórz walidację na historic.log razem z qa/pilznenska4.py.
- bp4 tworzy jedną kamienicę z bramą, murem i ogrodzeniem. Pokazuje sześć kadrów, w tym zbliżenie progu. bp4join jest potrzebne wyłącznie do kontroli połączeń z E092 i E093. Obejmuje te trzy posesje, osiem trójkątów dachu E093 i pięć kadrów. Sprawdź lukarny, ciągłość ceglanego muru, łuk, cokoły i ościeża. Bez okna i w podglądzie qa/pilznenska4.py sprawdza próg względem płaszczyzny drzwi cofniętej o 20,5 cm, 5 promieni przez ogrodzenie i 219 pozycji kapsuły na czterech trasach. Sam bp4 nie dowodzi drożności przy ścianach sąsiadów. W wydaniu powtórz kontrolę na historic.log.

## Przykład kontroli fasady

Windows, Python 3.11+, Pillow, katalog v660-dev/game i prywatna baza w ../base. Po każdej zmianie źródeł używaj nowej nazwy. Nie kontynuuj po błędzie. Nie otwieraj próbnego EXE bezpośrednio.

```powershell
$area = 'db74'
$name = "test-$area-$([guid]::NewGuid().ToString('N').Substring(0,8))"
$dir = "../qa/spot/$name"
python -B -m unittest discover -s qa -p test_spot660.py
if ($LASTEXITCODE -ne 0) { throw 'Błąd testów narzędzia' }
python -B qa/spot660.py $name --probe $area
if ($LASTEXITCODE -ne 0) { throw 'Nieudana kontrola geometrii' }
```

Zakończ na tym etapie, gdy wynik bez okna rozstrzyga pytanie. Jeśli potrzebny jest obraz, po sprawdzeniu dostępności prawego monitora kontynuuj w tej samej sesji PowerShell. Dla tej pracy dozwolony jest wyłącznie [mały podgląd](ISOLATION.md) na dodatkowym prawym ekranie. Nigdy interactive, pełny ekran ani background. Nie żądaj aktywacji okna. Brak monitora oznacza oczekiwanie na obraz i kontynuację pozostałych prac.

```powershell
if (!(Test-Path "$dir/probe.json") -or (Test-Path "$dir/isolation.json") -or (Test-Path "$dir/override.cfg")) { throw 'Sprawdź katalog próby' }
python -B qa/engine660.py --mode preview --right-window --timeout 65 $dir --log-file "preview-$area.log" --quit-after 600 -- --spot660 "--area=$area"
if ($LASTEXITCODE -ne 0) { throw 'Błąd podglądu' }
python -B qa/spot660.py $name --verify $area
if ($LASTEXITCODE -ne 0) { throw 'Niepełne dowody' }
```

Sprawdź oba logi, zapis izolacji i obrazy spot-NAZWA. Zapisz czas pierwszej klatki i całego procesu osobno od budowy pakietu. Brak błędów w logu i poprawne pliki to warunki techniczne. Obejrzyj kadr i porównaj go z referencją. Osobny badacz dokumentuje pochodzenie, datę, kierunek zdjęcia i niepewność. Niezależny od autora recenzent wskazuje różnice. Popraw uwagi i ponów tylko dotknięte próby.

## Odbiór i przekazanie

Lokalne próby mają local_only. Bez wpisów render, review lub PASS na ich podstawie. Dla odbioru [pełnej sceny](../docs/v660/historic.md) wymagane są sprawdzone logi i izolacja, sześć publicznych widoków obiektu, zgodność kamer i niezależna ocena. W historic_check.py wymagaj braku missing i mismatches oraz matched == frames == baseline dla całej pary. Dodatkowe kamery wymagają dopasowanej bazy. Próg A+ wynosi 90, A 85, B 80, C 70. Bloker wyklucza PASS.

Wykonaj odpowiednie testy funkcjonalne, przy wydaniu zweryfikuj Windows i odtworzenie EXE oraz PCK z Sources. Utrzymuj [retencję trzech wydań](RETENTION.md). Zapisz checkpoint, pomiary, uwagi i kolejny krok. Sprawdź ponownie SHA zdalnego main i zachowaj równoległe zmiany. Tylko zweryfikowane źródła i publiczne wyniki trafiają na main. Prywatne paczki i atlas zapisuj raz w bibliotece projektu. Nie publikuj surowych referencji, danych prywatnych, EXE, bazowego PCK ani cudzej muzyki.

## Oddzielny pomiar animacji na Burku

Przy odbiorze wydania zachowaj oryginalne logi obu prób w jednym katalogu unpacked. Szybka seria kamer może opuścić Burek przed drugą próbką ruchu. Jeżeli w historic.log brakuje wyłącznie wpisu TW660 Burek animated, użyj historic_check.py z opcją `--startup-market` po udokumentowanym teście startów tej samej paczki. Skrypt wymaga zgodności SHA256 EXE i PCK z manifestem, kopii historic.log w captures, identycznych pomiarów sceny, 75 startów i potwierdzonego ruchu wszystkich 12 osób w menu.log. Zapisz osobno źródło pomiaru. Nie przypisuj ruchu testowi GPU. Opcja odrzuca istniejący wynik ruchu w historic.log, nawet jeśli jest nieudany. Nie uzupełniaj logów ręcznie. Bez dowodu pozostaw wynik otwarty.

## Wspólny przebieg odbioru i zbieranie bazy

Jeśli trwa odbiór wydania i następne obiekty nie mają zestawu porównawczego, dopisz ich identyfikatory na końcu --only i zwiększ --count o tę samą liczbę. W historic_check.py podaj je wyłącznie po `--baseline-only`, rozdzielone przecinkami. Narzędzie wymaga każdej dotychczasowej pary i dokładnie siedmiu nowych widoków na każdy wskazany obiekt. Weryfikuje ustawienia, kompletność i obrazy. Dodatkowe kadry służą wyłącznie jako baza do następnej iteracji. Nigdy nie licz ich jako par ani jako odbioru. Bez tej opcji zestawy muszą być identyczne. Dla C120 oczekuj 113 par C119, 14 nowych kadrów DBAB i DAC2, razem 127. Nie generuj bazy ponownie po uzyskaniu prawidłowych zdjęć.

C129 po C125 (C127 odrzucono przy kontroli narożnika, C128 tylko bez okna przed rewizją konsol) wymaga --c126-returns --c127-waska --baseline-only E7C8,DC35,DCF6,DD16,E08D,E08F i dotychczasowych 18 identyfikatorów. Cztery elewacje od Wąskiej, podejście i dachy oraz cztery widoki placu uzupełniają poprzednią bazę. Nowe ujęcia wymagają późniejszego porównania. Zachowaj wszystkie trzy pary Waska-west, east i bima z C125. Sprawdź TW_WASKA_STAIR i oba rzędy wsporników przy szybach D7A6. Po zmianie kamer sprawdzaj też ujęcie DB74-gallery pod kątem zasłonięcia przez E090.

Przy pierwszym dodaniu dziesięciu szczegółów C126 względem C125 użyj --c126-returns. Wymagane są poprzednie widoki wszystkich trzech posesji, łącznie z nową pozycją E092-detail z C125. Późniejsze porównania muszą uwzględniać również te dziesięć kadrów jako pary. Zbadaj log wydania za pomocą tych samych trzech walidatorów co lokalnie.

Tylko w porównaniu C124 z C125 użyj --c125-garden i --baseline-only DCF3,DC36,E6DF,DDB3. Stary widok views/E092-detail wypadł w murze. Nowy pokazuje istniejące wejście od Żydowskiej. Sprawdzaj obie pozycje, pole widzenia i profil. Zachowaj stary obraz w atlasie, wyłącz E092 z odbioru w tym przejściu. Przy kolejnych porównaniach uwzględnij siedem kamer E092 i wszystkie widoki dodatkowe. Każda niezadeklarowana zmiana kamery zatrzymuje walidację.

Przy przejściu z C122 do C124 kamera historic-twL02-junction znalazła się w obrysie nowej kamienicy. Tylko przy dodawaniu BP4 do bazy użyj jednorazowo --bp4-junction łącznie z --baseline-only. Wymaga to usunięcia dokładnie tej kamery z nowego zestawu i dodania historic-twL02-junction-east. Zachowaj oryginalny kadr w archiwum. Bez pary pozostają oba widoki skrzyżowania. Wszystkie pozostałe kamery muszą się zgadzać. Od porównania z C124 obowiązuje nowy kadr.
