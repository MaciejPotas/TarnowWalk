# Próby przejść i przejazdów

Uruchamiaj polecenia w PowerShellu z katalogu zawierającego `game` i `base`. Ślady i logi trafią do `qa/streets`. Próby korzystają z fizyki gry i rzeczywistych kolizji. Silnik otrzymuje opcje `--headless --fullscreen`, a w scenie obowiązuje profil jakości 2. Próby bez obrazu nie potwierdzają wyglądu sceny, wydajności GPU ani stabilności tekstur w ruchu.

## Pełna kampania jednej rewizji

```powershell
python game/qa/streets/campaign.py --jobs 2
```

Skrypt zamraża pliki gry, kontroler i dane mapy. Dwa procesy wykonują oba kierunki wszystkich dróg, sprawdzają menu oraz postój floty. Oprócz prób poszczególnych odcinków przechodzi w obu kierunkach całe ciągi Basztowej, Pasażu Tertila i Podcieni Przyrynkowych bez ponownego ustawiania postaci na granicach budynków. Wariant `--jobs 1` ogranicza zużycie pamięci. Skrypt rezerwuje kolejne katalogi robocze od 20, po jednym na proces. W razie kolizji numerów wybierz inne przez `--lane`. Nie uruchamiaj kilku wersji w tych samych katalogach roboczych jednocześnie.

Wynik znajdziesz w `qa/streets/campaigns/<numer>/results.json`. Pole `full` rozróżnia pełną sieć i próbę wybranych odcinków. Pole `current` porównuje pliki ze stanem projektu po zakończeniu symulacji. Każda partia ma `source.zip`, `source.json`, `manifest.json`, `engine.log`, `issues.json` i dziennik prób. Ślady ruchu zawierają pozycję i telemetrię co dziesięć kroków fizyki. Plik `trace_review.csv` podaje skróty SHA-256 śladów i wynik kontroli ich spójności.

## Przykładowe powtórki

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
