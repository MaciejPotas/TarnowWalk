# Atlas centrum i Burku, C109

[Obowiązkowa procedura QA](../../qa/README.md). Testuj najmniejszy potrzebny fragment. Najpierw testy bez okna, potem lokalny podgląd detalu. Pełne miasto tylko do uzasadnionej integracji i odbioru. GPU wyłącznie przez qa/engine660.py --mode preview na dodatkowym prawym ekranie. Nigdy interactive. Jeden przebieg naraz. Odbiór wymaga zgodnych par obrazów z pełnej sceny.

## Mapa i zakres

Współrzędne X i Z w metrach. Wyznaczenie ramki dotyczy widocznej części załączonej mapy 936 × 663 px. Dopasowanie podobieństwa w qa/historic.py wykorzystuje dziesięć ręcznie wskazanych punktów. Błąd RMS dopasowania 3,15 m. Krawędzie są orientacyjne. Użyto konserwatywnego prostokąta z zapasem 12 m z każdej strony, dwóch dodatkowych prostokątów obejmujących Targową i Burek oraz modelu DDB7 z obrysem OSM w tym zapasie. Zdjęcie satelitarne służy wyłącznie do pomiaru zakresu.

Podstawą są źródła GUGiK i [OpenStreetMap](https://www.openstreetmap.org/copyright) z projektu. Rejestr jest wyliczany z building_inventory.csv, building_policy.csv, archiwalnych kart architecture-*AT.csv, parcels.json, aliases.json, ways.json oraz dwóch plików historic_* w tym katalogu. Z 311 rekordów scalono trzy aliasy OSM z D706, D825 i E16D. Dawny obrys D647 pozostaje w historii (context-W660C103.json). Obecnie 307 modeli, w tym 24 w sektorze A, 23 w B, 46 w C, 74 w D, 51 w E, 32 w F i 57 w G. Nazwa lub adres przy 208 modelach, w tym uzupełnienia z węzłów adresowych. Jedna działka może mieć kilka adresów. 3 obiekty klasy A+, 77 klasy A, 219 klasy B i 8 klasy C. Klasy C dotyczą tylko obiektów dopuszczonych już wcześniej do przybliżenia.

To wstępna liczba fizycznych obiektów. W porównaniu z 272 zamkniętymi obrysami budynków OSM w lokalnych materiałach 264 wskazują po jednym modelu, 6 przecina kilka modeli. 34 modele wiążą się z kilkoma obrysami OSM, w tym odcinki pawilonów. 2 małe budynki OSM 924935616 i 925730183 w północnym buforze nie mają pokrycia w parcels.json. Oba pozostają w oddzielnej kolejce kontroli razem z modelami, lecz nie powiększają mianownika odbioru. Metoda próbkuje siatkę 12 × 12 we wnętrzu obrysu OSM i wskazuje pokrycia powyżej 12%. Nie rozstrzyga styków, rozbiórek ani składu kompleksów. Odświeżenie wykorzystuje opcję --gis ze ścieżką do lokalnego ref/TarnowWalk/geodata. Domyślna reprodukcja używa małego wyniku historic_osm.json.

## Trasa i materiały

- Wałowa. Punkt gracza przy Bastei (213,57, -234,47) i środek budowli (207,96, -215,43) są rozdzielone. Od osi przy rozwidleniu (213,57, -239,916) w kierunku rosnącego X po odwróconych drogach OSM 173046745 i 173042486. Po zakręcie i Rybnej dalej aż do Szerokiej (419,39, -124,501). Cztery odcinki mają łącznie 265 m. Strony według rzutu środka obrysu na trasę. Lista uwzględnia otoczenie do 32 m od wierzchołków.
- Bima. Węzeł [4960518857](https://www.openstreetmap.org/node/4960518857) leży w E7C8. [Zdjęcie boczne](https://neshomaproject.org/about) i [widok osiowy](https://ricardo1.flog.pl/wpis/12304908/bima-synagogi-starej-w-tarnowie) pokazują osobny dach na stalowych słupach ponad ruiną. [TCI](https://www.it.tarnow.pl/object/bima/) datuje dach na 1987 r.
- Ratusz D7D1. [TCI](https://www.it.tarnow.pl/atrakcje/tarnow/zabytki-i-atrakcje/tarnow-renesansowy/) podaje 18 m do attyki i 30 m do szczytu wieży. Odróżnić pomiar ścian od wysokości całej budowli. Zweryfikować 28 blend, 14 maszkaronów i zwieńczenie.
- Burkowi odpowiada teren handlowy [1013386040](https://www.openstreetmap.org/way/1013386040), osobno od budynków. Oś z burek.gd (182,39, 116,1) leży wewnątrz. [Zdjęcia hali i pawilonów](https://www.inyourpocket.com/tarnow/burek-square_96044v) pokazują łukową kratownicę, deski i stalowe podpory oraz pasiaste markizy. Asortyment wymaga potwierdzenia osobno.
- [Wałowa 30](https://commons.wikimedia.org/wiki/File:Tarnow_kamienica_Walowa_30.jpg) i [32](https://commons.wikimedia.org/wiki/File:Tarnow_kamienica_Walowa_32.jpg) z 24.09.2015. Cechy architektoniczne zapisano w rejestrze, stan sklepów wymaga nowszych zdjęć.

## Kolejka i wznowienie

Z katalogu v660-dev/game uruchom polecenia

```powershell
python -B qa/historic.py --export ../queue-current.json --report ../atlas.html
python -B -m pytest -q qa/test_historic.py
```

Dodatkowe opcje --before i --after wskazują katalogi z view-0000.jsonl, views/*.jpg i historic-*.jpg. Pełne kadry zostają osadzone w HTML. Kontrola zestawia pozycję, orientację, pole widzenia, rozmiar, oświetlenie, profil, jakość i renderer. Rozbieżność lub brak danych oznacza porównanie poglądowe. --commit i --version przyjmują identyfikatory publikacji. Nie umieszczaj wygenerowanego wielomegabajtowego atlasu w repozytorium.

Pierwsze zadanie wskazuje next. Po każdej zmianie zapisuj zdarzenia opcją --record z plikiem zawierającym tablicę JSON. Akceptowane są wyłącznie spójne zdarzenia, następnie nowa historia zastępuje plik atomowo. Każde zdarzenie zawiera ids, action, note. Dodatkowe pola opisuje test_validation w qa/test_historic.py.

1. research wymaga refs, baseline wymaga evidence. finding zapisuje uwagi niezależnego odbiorcy także przy niepełnym materiale, bez możliwości PASS.
2. change wymaga author i nowej revision. test wymaga tej samej revision, evidence i ok. render wymaga revision, evidence, matched i sześciu rodzajów ujęć views. Osoby przygotowujące zdjęcia muszą potwierdzić ich zawartość.
3. review wymaga revision, evidence, reviewer innego niż autor, blockers, decision i dziewięciu pól scores. Minimalne oceny według klasy to 90, 85, 80 i 70. Błąd blokujący zawsze wyklucza odbiór. Wyłącznie rzeczywista kontrola niezależna może dostarczyć te dane.
4. FAIL wraca do kolejki z uwagami. Po trzech kolejnych próbach bez postępu wymagane jest nowe strategy. invalidate otwiera ponowną kontrolę po zmianie wspólnego komponentu. best wskazuje najlepszą odebraną wersję do przywrócenia. repeated grupuje powtarzające się błędy. blocked w pliku stanu odkłada czasowo zablokowane identyfikatory na koniec. State jest odtwarzany z pełnego dziennika, bez importowania dawnych PASS.

W pliku historic_state.json pola published, last_build, blocked i active utrzymuje koordynator przy checkpointach. Wstępną ocenę bazową oparto na 75 kadrach i uwagach niezależnego walidatora z 30.12.2026. Ocena 0% oznacza brak pełnych odbiorów według nowych kryteriów.
