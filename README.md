# Tarnów Walk 3D

[Obowiązkowa procedura QA 6.6.0](v660-dev/game/qa/README.md). Testuj najmniejszy potrzebny fragment. Najpierw testy bez okna, potem lokalny podgląd detalu. Pełne miasto tylko do uzasadnionej integracji i odbioru. GPU wyłącznie przez qa/engine660.py --mode preview na dodatkowym prawym ekranie. Nigdy interactive. Jeden przebieg naraz.

Aktualny etap [6.6.0-dev](v660-dev/README.md) zawiera źródła, instrukcję odtworzenia pakietu i [wyniki audytu budynków](v660-dev/game/docs/v660/STATUS.md). [Porównania F2-F4 i instrukcja diagnostyki](v660-dev/game/docs/v660/DIAGNOSTICS.md). Wersja rozwojowa dla Windows x64. Do zbudowania potrzebna jest baza WIP64l-Photo01.

Rozwój gry i publikacja zmian odbywają się wyłącznie na `main`. [Zasady pracy w repozytorium](AGENTS.md).

## Photo01 - wcześniejsza wersja

Źródła nakładki do gry Tarnów Walk. Zmiany obejmują rekonstrukcję Krakowskiej, materiały, pogodę, oświetlenie i dodatki do animowanych modeli. Bazowa scena, modele i animacje wymagają osobnego pakietu gry. To nie jest samodzielny projekt edytora Godot.

## Jak sprawdzić grafikę

Do grania wystarczy rozpakować cały ZIP i otworzyć TarnowWalk.exe. Zostaw plik PCK obok niego. Spacer-Sobieski.bat uruchamia ten sam program przy tramwaju, z zimowym zmierzchem i wysoką jakością. Nadal można swobodnie chodzić. Żaden test nie jest wymagany do uruchomienia gry.

Jeśli obraz drży w ruchu, nagraj przez F7 ten sam fragment przed i po F8. Dla każdej próby zacznij spacer od nowa i włącz F8 tylko w drugiej. Unikaj zmiany pogody i rozdzielczości. Drugie naciśnięcie F7 kończy nagranie. Porównaj okna, gzymsy i krawędzie chodnika.

Do osobnej próby płynności służy Stabilnosc-Sobieski.bat. Uruchom go przy zamkniętej grze. Folder z wynikami otworzy się po obu przejściach. Skrypt zapisuje czasy klatek bez nagrywania obrazu. W każdym podfolderze znajduje się benchmark.json. Przy porównywaniu kart na laptopie sprawdź pole `adapter` w każdym pliku.

Opcjonalne sprawdzenie danych przez Node.js z katalogu źródeł, po podstawieniu rzeczywistej ścieżki zamiast KATALOG_PARY.

```sh
node work/tests/timing_pair.cjs "KATALOG_PARY/01-Zwykly/benchmark.json" "KATALOG_PARY/02-Stabilizacja/benchmark.json"
node work/tests/test_timing_pair.cjs
```

Dodatnia wartość `p95_delta_ms` oznacza dłuższy czas klatki w 95. percentylu po F8. Pole `filtersChanged` pokazuje, czy parametry filtrów rzeczywiście się zmieniły. Pojedyncza para nie rozstrzyga o przyczynie różnic. Ocena migotania wymaga obejrzenia obrazu w ruchu.

## Plac Sobieskiego - WIP64x

Kadry 140-142 to dodatkowe kamery techniczne nad pałacem do kontroli obróbek kominów i śniegu na dachu. Ujęcia 143-145 pokazują śnieg na placu, 146 i 147 uchwyty pod telefonami w witrynie. W tramwaju zachowano numer, godło, wejście i układ okien. Lampki na słupkach są interpretacją wystroju. Kolor nieba, śnieg na placu oraz odbicie światła na mokrych płytach można porównać w 01, 08 i 22.

## Plac Sobieskiego - WIP64w

Kadry 135 i 136 pokazują przedsionek banku po obu stronach słupka. Kadry 137-139 służą do kontroli bocznych ścian schodów i styku kamienia z chodnikiem. W 65 i 66 widać spód pokrywy śniegu na parapecie, a w 39 i 114 mocowania na krawędzi tramwaju. Ujęcia 29, 47, 48 oraz spacer wzdłuż Batorego obejmują stoliki i lampy w restauracji.

Sprawdzenie rozpakowanej gry i zgodności skryptów z bieżącym kodem przez `python work/tests/launcher_check.py KATALOG_GRY --source .` w katalogu repozytorium. Test odczytuje EXE, PCK i pliki BAT. Start aplikacji, sterowanie i renderowanie trzeba sprawdzić osobno na Windows.

## Plac Sobieskiego - WIP64v

Zwykły spacer można uruchomić przez TarnowWalk.exe. Spacer-Sobieski.bat wywołuje ten sam program z gotowym ustawieniem pory, miejsca i jakości. Testy automatyczne są opcjonalne. Aby porównać migotanie, przejdź obok tramwaju, nagraj 10 sekund klawiszem F7, zatrzymaj nagrywanie tym samym klawiszem. Powtórz po F8 z tej samej pozycji. Stabilnosc-Sobieski.bat porównuje czasy klatek. Nie rozpoznaje migotania na obrazie.

Ujęcia 126-128 obejmują opaski pałacu i obróbkę dachu, 129-131 pokazują piętra Targowej 1, a 132-134 zimowe niebo w trzech kierunkach. Kontroluj również 116 (uchwyt) i 124 (styk Krakowskiej 2 z pałacem).

## Plac Sobieskiego - WIP64u

Widoki 117-119 obejmują przedsionek przy schodach banku. Terminal, stojak z ulotkami, zegar oraz układ wnętrza są interpretacją. Ujęcia 120-122 sprawdzają styk progu i stopni z pochyłym chodnikiem, a 123-125 mocowanie tabliczki przy bocznym wjeździe pałacu. Plik Hotel-Sobieski.bat zapisuje 19 próbek podejścia i wejścia po schodach.

## Plac Sobieskiego - WIP64t

Ujęcia 106-109 pokazują środkowe arkady i spód balkonu pałacu. Widoki 110-112 pozwalają ocenić śnieg na obrzeżu lipy, 113-114 płatki róż i liście przy tramwaju, a 115-116 wejście do Efesu. Przejdź również wzdłuż elewacji i spójrz na ościeża pod kątem.

## Plac Sobieskiego - WIP64s

WIP64s obniża łuki obu bocznych wjazdów pałacu, zmienia oświetlenie i odbicia w gabinetach oraz dodaje okucia i wyposażenie w salonie na placu Sobieskiego 2. Ujęcia 94-96 i 104-105 sprawdzają oba wjazdy, 97-99 drugie okno gabinetu, a 100-103 salon. W PHOTO_VIEWS podaj pełny numer ujęcia przed pierwszym łącznikiem, np. 01,35,100.

WIP64r wprowadza wyposażenie sali Efesu na podstawie [galerii lokalu](https://efestarnow.pl/?strona=galeria), zmienia zimowe gałęzie lipy, donice i śnieg na roślinach. Wygładza styk śniegu z chodnikiem przy Efesie, Targowej i narożniku hotelu. Ujęcia 88-91 sprawdzają witryny lokalu, a 92-93 rośliny przy tramwaju.

WIP64q uzupełnia boczne ściany gabinetów, ościeża, opaski okienne i bramę pałacu. Poprawia oparcia daszku, styk śniegu z cokołem sklepu i przejście z chodnika na bruk przy ławkach. Widoki 74-77 pokazują progi, 78-79 granicę bruku, 80-82 szyby pod kątem, 83-87 bramę i obramienia.

WIP64p usuwa przecięcia gzymsu z nadokiennikami przy Targowej i kropki na śniegu, zmienia wyposażenie tramwaju i witrynę za przejściem przy Batorego. Wystawa grafik i model ekspresu są interpretacją. Widoki 71-73 sprawdzają układ przedmiotów za szybą z trzech kierunków.

WIP64o dodaje przestrzenne zdobienia i spoiny arkad, różnicuje wnętrza na parterze przy placu oraz cieniowanie schodów banku. Wyposażenie gabinetów jest interpretacją. Widoki 61-64 pokazują okna z różnych stron, 65-67 zdobienia łuków, 68-69 cokół i podstawy balustrady, 70 narożnik przy Katedralnej.

WIP64n obejmuje wyposażenie i szkło wagonu, obramienia Targowej, styk śniegu z brukiem i cień za narożnikiem pałacu. Widoki 54-55 sprawdzają nadokienniki, 56-58 pokazują roztopy i pokrywę śniegu, 59-60 sprawdzają parter z obu stron. Wymaga PCK z nową mapą powder.rgba.

WIP64m dopasowuje śnieg do spadku chodnika przed pięcioma witrynami przy Targowej 1. Sprawdź widoki 49-51, w tym styk pod prawym oknem od strony wyższego końca chodnika.

Batorego-Sobieski.bat zapisuje trzeci spacer wzdłuż bocznego wejścia restauracji, bez opadu. Ujęcia 46-48 pokazują próg przy ziemi, zbliżenie sufitu i narożnik. Kadry 49-53 sprawdzają witryny przy Targowej, gablotę i wnękę w sąsiedniej elewacji.

[Stan prac](docs/photorealism/STATUS.md) | [Oceny wizualne](docs/photorealism/VISUAL_AUDIT.md) | [Odtworzenie kamer](docs/photorealism/NEXT_ACTION.md)

WIP64g pozwala powtórzyć trasę bez cząsteczek śniegu. Dodaj `--no-flakes` po `--sobieski-high` w wywołaniu skryptu `photo_walk.gd`. Porównaj z próbą przy tym samym profilu zimowym. Sprawdź najpierw pozycję i obrót kamery dla każdego numeru klatki w obu plikach `motion.jsonl`.

WIP64c dodaje drugą trasę przez schody do banku w pliku Hotel-Sobieski.bat.

W Windows uruchom `Spacer-Sobieski.bat`. F5 przywraca ustawienia pogody, F6 przełącza profil fotograficzny, F7 zapisuje AVI, F8 zmienia stabilizację obrazu, F9 przełącza zestaw detali. `Porownaj-Sobieski.bat` porównuje dwa tryby tego samego pakietu. Prawdziwe porównanie rewizji wymaga dwóch różnych PCK.

`Widoki-Sobieski.bat` zapisuje 147 ujęć w WIP64x (139 w WIP64w, 134 w WIP64v, 125 w WIP64u, 116 w WIP64t, 105 w WIP64s, 93 w WIP64r, 87 w WIP64q, 73 w WIP64p, 70 w WIP64o, 60 w WIP64n, 53 w WIP64l i WIP64m), w tym ujęcie 22 z aktywnym opadem. `Trasa-Sobieski.bat` zapisuje 19 próbek spaceru gracza, a `Pomiar-Sobieski.bat` mierzy czas klatek bez zapisu PNG. `Stabilnosc-Sobieski.bat` od WIP63y wykonuje dwa pomiary 1920 x 1080 z tymi samymi poleceniami ruchu. Pierwszy bez stabilizacji, drugi z ustawieniami F8. Przed porównaniem sprawdź nazwę adaptera i tryb renderowania w obu plikach benchmark.json. Wyniki pozostają w oddzielnych katalogach w screenshots. W razie ograniczeń eksportowanego EXE uruchom odpowiedni skrypt w standardowym Godocie za pomocą `--main-pack` według opisu w NEXT_ACTION.md. Starsze rozdziały poniżej dotyczą historii projektu.

## Budowanie

Wymagany Linux, Bash, g++ z obsługą C++17, Python 3.11+, NumPy, Pillow, fonty Liberation i Godot 4.8 dostępny jako godot. Rozpakuj wydanie Windows WIP63x Photo01 do win. Z katalogu głównego uruchom kolejno

```bash
python work/recover.py win/TarnowWalk.pck base.pck
bash capture.sh dump base.pck
OPENBLAS_NUM_THREADS=1 python work/facade.py dump
bash test.sh
sha256sum -c sha256.txt
```

Jeśli masz już bazowy pakiet WIP62w Photo01, użyj go jako base.pck i pomiń odzyskiwanie. Generator tworzy layout.bin, layout.json i signs.dat. Pliki te, eksport Godot oraz fotografie referencyjne pozostają poza repozytorium. Do uruchomienia gry zastąp TarnowWalk.pck w osobnej kopii wydania Windows plikiem test.pck.

## Kontrola zmian

```bash
bash qa.sh
bash capture.sh fresh test.pck
python work/check_bore.py fresh
python work/roofs.py fresh
```

Testy bez GPU sprawdzają logikę sceny i trasę. Porównaj też grafikę na Windows w Forward+, zwłaszcza zimą nocą z opadami, pieszymi i ruchem. F6 przełącza profil fotograficzny. Materiały źródłowe i autorzy są opisani w CREDITS.txt.

## WIP63i - ślady na śniegu i cienie

Po włączeniu zimy przejdź kilka metrów po zaśnieżonym chodniku i spójrz za siebie. Mapa śladów ma bok 10 m i pamięta do 18 ostatnich kroków gracza. Odciski wpływają na kolor, szorstkość i normalne śniegu. Nie zmieniają kolizji. Przeskok do drugiego punktu startowego oraz wyłączenie zimy czyszczą ślady. Piesi i samochody otrzymali miękkie cienie pod modelami. Na uskokach i stromych pochyłościach płaskie cienie mogą częściowo znikać.

Testy WIP63i wykonano w Godot 4.8 bez GPU. Łącznie 171 sprawdzeń w test.sh oraz skryptach winter, route20 i stairs20. Liczba obejmuje punkty pośrednie i kontrole poszczególnych modeli. Obraz w Forward+ i wydajność wymagają oceny na sprzęcie gracza.

## WIP63j - modele i stabilność obrazu

Zmienione siatki zachowują szkielet i wagi postaci. Zmieniono linię ramion, talię i łydki, położenie dodatków oraz kształt maski i narożników samochodów. Korekta obręczy i wypełnienia nadkoli uwzględnia położenie osi.

F8 włącza próbny profil stabilności obrazu. W Forward+ włącza TAA, w Mobile wybiera FXAA. W Compatibility zmienia wyłącznie dobór mipmap. Zwiększenie parametru texture_mipmap_bias może zmiękczyć drobne tekstury. Drugie naciśnięcie przywraca poprzedni stan. Porównuj w ruchu na tej samej trasie, w tej samej rozdzielczości, przy stałej porze dnia. Sprawdź też smużenie za autami. F6 nadal odpowiada za profil fotograficzny.

## WIP63k - zabudowa w tle

Dziesięć ścian budynków tła otrzymało podziały okien, obramowania, parapety i gzymsy. Położenie pochodzi z siatki miasta. Układ okien i kolory są przybliżone. Modele nie zmieniają kolizji ani wejść.

W Godot 4.8 bez GPU przeszło 194 sprawdzeń, w tym 17 profilu zdjęciowego, 45 zimy i modeli, 120 na trasie i 12 na schodach. Widoki kontrolne z siatek sceny umożliwiają ocenę kształtów. Weryfikacja migotania, wyglądu materiałów i płynności wymaga uruchomienia gry z GPU.

## WIP63l - F7 nagrywa spacer

F7 rozpoczyna i kończy zapis samego obrazu gry. Film AVI (MJPEG) trafia do folderu z programem. Gdy nie ma tam praw zapisu, gra pokazuje ścieżkę w folderze danych użytkownika. Nazwa pliku zawiera lokalną datę i godzinę. Zapis zatrzymuje się po 20 sekundach lub po osiągnięciu 320 MiB. Obraz zachowuje proporcje w granicach 1920 x 1080. Nagranie zawiera wskaźnik REC, czas, stan F8, FPS i nazwę karty zgłaszaną przez silnik.

Plik ma 24 klatki na sekundę. Odczyt ekranu może obniżyć wydajność. Kompresja JPEG przebiega w osobnym wątku. Przy opóźnieniach rejestrator powtarza klatki, żeby zachować tempo. Nie rejestruje pulpitu, mikrofonu ani dźwięku gry. Nie wysyła plików. F9 i F12 pozostają dostępne do zrzutów.

Test zapisu wykonaj poleceniem `bash run.sh recording`. Test tworzy dwusekundowy plik w katalogu danych użytkownika lub we wskazanym istniejącym folderze CLIP_TEST_DIR. Używa obrazu testowego generowanego w pamięci.

## WIP63m - zimowy wieczór

Włącz zimę, noc, opady i wnętrza. Przy Krakowskiej obejrzyj klosze latarni, mokrą jezdnię i oświetlenie witryn. F6 przełącza profil fotograficzny. F8 pozwala ocenić stabilność krawędzi. Do porównania nagraj krótki spacer wzdłuż tej samej elewacji, raz przy wyłączonym F8 i raz przy włączonym.

- Poświata zależy od pogody, pory dnia i odległości od 51 kloszy. Światła architektoniczne kościoła są pominięte.
- W nocy zmienia się kolor nieba, mgły i oświetlenia wnętrz. Dziesięć elewacji w tle korzysta z ustawienia gęstości oświetlonych okien.
- Dziewięć siatek asfaltu na Krakowskiej ma zmienną szorstkość i mikrorzeźbę przy opadach. Po zmianie na suchą pogodę wracają materiały bazowe.
- Płatki reagują na światła, zachowują zmienną skalę i miękną blisko kamery. Drobne ziarno pokrywy śnieżnej wygasa wraz ze wzrostem powierzchni zajmowanej przez piksel.
- W Godot 4.8 na Linuksie bez GPU przeszły 223 sprawdzenia (17 profilu, 13 rejestratora, 61 zimy i modeli, 120 trasy, 12 schodów). Dekodowanie AVI zweryfikowano przez FFmpeg. Przechwycenie klatki z karty, wygląd shaderów, jakość obrazu w ruchu i wydajność wymagają oceny w grze na Windows.

## WIP63n - filtrowanie detali w ruchu

Po uruchomieniu profilu fotograficznego gra uzupełnia brakujące poziomy mipmap na 27 mapach materiałów i 14 teksturach miasta. Mapy normalnych są ponownie normalizowane. Materiały korzystające z tych obrazów używają filtrowania anizotropowego. Gotowe tekstury są współdzielone i ponownie używane po zmianie pogody lub profilu. F8 pozostaje osobnym przełącznikiem.

Uruchom `bash run.sh mipmaps` po zbudowaniu pakietu. Test sprawdza długość łańcuchów, aktywne materiały i zachowanie pamięci podręcznej po F6, F8 i zmianie pory roku. Łącznie 269 kontroli bez GPU w Godot 4.8, w tym 46 dotyczących tekstur. Do porównania na Windows obróć kamerę powoli od tramwaju w stronę pałacu na placu Jana III Sobieskiego. Powtórz z F8. Wpływ na migotanie wymaga oceny na sprzęcie gracza.

## WIP63o - plac Sobieskiego o zmierzchu

Po rozpoczęciu spaceru włącz F5. Skrót tymczasowo ustawia zimowy zmierzch, opady i wnętrza. Drugie naciśnięcie przywraca warunki z menu. W zwykłym cyklu dnia nowe oświetlenie pojawia się również przy zimowym zmierzchu. F6 wyłącza i włącza profil fotograficzny.

W folderze z TarnowWalk.exe i nowym TarnowWalk.pck umieść także Porownaj-Sobieski.bat. Uruchom ten plik przy zamkniętej grze, aby zapisać dwa widoki z nieruchomej kamery. Tryb uruchamia się też przez `TarnowWalk.exe --windowed --resolution 1600x900 -- --sobieski`. Używa istniejącej sceny z wyłączonym ruchem, interfejsem i ruchomymi płatkami śniegu. Drugie ujęcie zmienia ustawienia oświetlenia i materiały w tej samej sesji. Pierwsze odtwarza poprzedni profil w aktualnej wersji gry.

Gra otwiera folder wyników w screenshots i kończy pracę. W razie braku prawa zapisu sprawdza katalog danych użytkownika. Porownanie.html używa obu sąsiednich plików PNG. Można je oglądać bez połączenia z internetem.

Test `bash run.sh sobieski` sprawdza oświetlenie tramwaju, zmianę materiałów i odwzorowanie trzech punktów w kadrze 1280 x 720. Łącznie 295 kontroli z wcześniejszymi testami w Godot 4.8 na Linuksie bez GPU. Tryb headless pomija odczyt obrazu z GPU. Jakość renderowania i zapis z ekranu wymagają sprawdzenia na Windows.

## WIP63p - zimowy plac Sobieskiego

Po wybraniu miejsca startu F5 włącza zimowy zmierzch. W widoku spod tramwaju widać ślady butów, pas mokrej kostki, podświetlony łuk pałacu oraz nowy wystrój kawiarni. F5 przywraca ustawienia z menu. F6 wyłącza i przywraca profil fotograficzny.

Porownaj-Sobieski.bat zapisuje teraz 01-WIP63o.png oraz 02-WIP63p.png przy tym samym czasie, stałej kamerze i bez ruchomych płatków, pieszych i aut. Oba ujęcia powstają w aktualnej wersji gry. Pierwsze wyłącza lokalne zmiany z WIP63p. Włącz Porownanie.html w katalogu ujęć, aby przesunąć granicę między obrazami.

- D658 i DC6D mają lokalne materiały z reliefem, cieniami pod gzymsami i we wnękach. Pokrywy śnieżne na parapetach, gzymsach, dachu tramwaju i donicach są połączone w jedną siatkę.
- Oświetlenie uwzględnia 46 otworów, ich wymiary, głębokość wnętrz i położenie wyposażenia. Stan siedmiu witryn pałacu steruje też odbiciami na mokrej kostce. Odbicia są przybliżeniem widoku z kamery, ograniczonym do tych źródeł i latarni.
- Warstwa śniegu na placu odbiera cienie. Lokalne cienie przy donicach, latarni i tramwaju uzupełniają oświetlenie sceny. Cztery ścieżki starszych odcisków powstają raz przy pierwszym wejściu w zimę. Gracz nadal zostawia własne ślady.

Kontrole w Godot 4.8 na Linuksie obejmują test.sh i skrypty uruchamiane przez bash run.sh z nazwami sobieski, plac_windows, plac_snow, winter, recording, route20, stairs20 i mipmaps. Testy obejmują m.in. stany warstw, przypisania szyb, dane oświetlenia i zgodność kadru. Test bez wyświetlania obrazu nie sprawdza działania sterownika ani wyglądu w Forward+.

Zimowy zmierzch ma własną panoramę chmur. Generator w work/twilight.py przygotowuje ją podczas budowania PCK. Tryb z automatycznym upływem czasu zachowuje panoramę pogody. W stałym kadrze przy ustawieniu okien na 65% świeci 11 z 12 witryn oraz 17 z 34 okien na piętrach. Na średniej i wysokiej jakości cztery światła przy pałacu rozjaśniają chodnik, gdy świecą odpowiadające im witryny. Gasną poza placem.

W wydaniu WIP63p przeszło 614 kontroli w dziewięciu skryptach. Wliczono testy poszczególnych wierzchołków szyb i punktów na trasie. Po wypakowaniu PCK udało się odtworzyć bazę i zbudować ponownie identyczny pakiet.

## WIP63q - plac Sobieskiego z poziomu spaceru

Po rozpakowaniu wersji Windows uruchom `Spacer-Sobieski.bat`. Gracz staje przy tramwaju, w pozycji używanej do porównań. Skrót włącza zimowy zmierzch i wysoki poziom efektów otoczenia bez zmiany zapisanych ustawień. F5 przywraca pogodę i jakość z menu. W trybie fotograficznym F9 przełącza zmiany z WIP63q. F6 przełącza cały profil fotograficzny.

`Porownaj-Sobieski.bat` prosi o okno 1920 x 1080 i uruchamia porównanie w wysokiej jakości. Ujęcia 01-WIP63p.png i 02-WIP63q.png powstają w jednej sesji, z wyłączonymi i włączonymi zmianami na placu, przy tej samej kamerze. Pierwsze ujęcie przybliża poprzedni wygląd. W folderze screenshots/Sobieski_... gra zapisuje również Porownanie.html i Render.json z nazwą aktywnej karty, sterownikiem, rozmiarem okna, skalą obrazu i stanem efektów. Dane pozostają na komputerze.

- Fasady pałacu i Targowej 1 mają przestrzenne profile, gzymsy i ościeża. Łuki, stolarka i wejścia pod balkonem korzystają z nowych siatek. Szyby odbijają latarnię zależnie od kierunku patrzenia. Światło witryn na śniegu reaguje na włączanie wnętrz.
- Tramwaj dostał podparcie toru na spadku placu, oprawy szyb, okucia i detale podwozia. Szkło uwzględnia położenie lamp i obserwatora. Zaspy przy skrzyniach mają własną geometrię. Warstwa wydeptanego śniegu zachowuje odciski gracza.
- `work/bake.py` kompiluje `work/occlusion.cpp` na czas budowy i czyta trójkąty z katalogu dump z wcześniejszego kroku. Na podłożu próbkuje 96 kierunków nieba i 32 pozycje na obu kloszach łącznie. Na elewacjach mierzy przesłonięcie światła w 24 kierunkach. Mapy obejmują stałe elementy bazowej sceny. Są wczytywane przy pierwszym użyciu zimowego profilu. Ruchome obiekty i nowo dodane detale korzystają z oświetlenia czasu rzeczywistego.
- W wysokiej jakości Forward+ włączone są także miękkie cienie kierunkowe i redukcja pasm kolorów. Na wydajność wpływają też SSIL i SSR. Przy porównywaniu kart sprawdź nazwę adaptera i aktywne efekty w Render.json.

Kontrole wersji na Linuksie po zbudowaniu test.pck

```bash
export CLIP_TEST_DIR="$(mktemp -d)"
for t in hotel_route plac_planters plac_banks hotel_entry coach_entry sobieski plac_windows plac_snow recording photographic_profile winter route20 mipmaps stairs20 plaza route
do
  bash run.sh "$t" || exit 1
done
godot --headless --fixed-fps 60 --main-pack test.pck --script "$PWD/work/tests/sobieski_walk.gd" -- --sobieski-walk
godot --headless --fixed-fps 60 --main-pack test.pck -- --sobieski --sobieski-high
```

W Godot 4.8 w trybie bez wyświetlania obrazu przeszło 646 kontroli w 10 skryptach, w tym kontrole wierzchołków szyb, trasy i powrotu do wcześniejszych ustawień. Dodatkowo sprawdzono cykl obu ujęć. Podgląd programowy EGL przybliża światło i materiały. Ostatecznej jakości na Windows i płynności na konkretnym GPU nie da się ustalić z tych testów.
