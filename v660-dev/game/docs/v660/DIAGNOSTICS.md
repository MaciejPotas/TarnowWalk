# W660C105-DIAGNOSTICS

Wersja do porównania obrazu, stan 30.12.2026. Baza 73f1fbc na main. Pozostawiono domyślny profil C103. Identyfikator badania zapisuje się niezależnie od wersji 6.6.0-dev bazowego projektu. Po dostarczeniu pakietu obowiązuje przerwa do decyzji użytkownika.

## Test ręczny

Rozpakuj ZIP do zapisywalnego folderu, otwórz TarnowWalk.exe i wybierz start pieszo przy Bastei, na zakręcie lub za zakrętem. Wybór samochodu prowadzi do najbliższego dostępnego pojazdu. F1 pokazuje pomoc. F2 otwiera panel, F3 przechodzi dalej, Shift+F3 wraca, F4 przełącza między 00 a wybranym ustawieniem, Shift+F4 przywraca 00. Ocena 1-5 z górnego rzędu działa z otwartym panelem. 1 oznacza bardzo mocne migotanie, 5 stabilny obraz.

Wybierz najpierw 00, 02, 08 i 20. Po zmianie poczekaj kilka sekund na ustalenie obrazu i kompilację shaderów. Porównuj te same okna, gzymsy, śnieg i drobne elementy w powolnym obrocie. Przy problemie ograniczonym do detali sprawdź 10, 14-16. Przy znikających powierzchniach porównaj 11 i 19. Przy podejrzeniu cieni lub odbić porównaj 12, 13 i 17. Oceniaj też rozmycie i smugi.

Zachowaj cały folder Diagnostics z results.json, results.csv, screenshots i report.html. Porównanie offline korzysta z obrazów względnych. Po F7 oryginalny AVI i oś czasu zostają obok gry, a kopia w Diagnostics/recordings. Nagranie trwa do 20 s. Gdy katalog gry nie pozwala zapisywać, gra używa folderu danych użytkownika Godota. Nagranie i zrzut są kosztowne i wpływają na płynność. Wysyłaj wyniki po zakończeniu rejestracji.

## Zakres wariantów

Każde przełączenie cofa zmienione właściwości do poprzedniego stanu przed zastosowaniem nowej konfiguracji. Panel raportuje odczyty silnika. Brak zmiany względem 00 jest oznaczony. Odczyt parametru nie dowodzi wykorzystania każdego trybu przez sterownik. Przy zmianie pogody lub profilu przez F5, F6, F10 i menu konfiguracji eksperyment kończy się. F8 stosuje oryginalny zestaw, ponowne F8 przywraca wcześniejszy wariant. F9 i F12 pozostają w bazowym pakiecie.

- 00 zachowuje profil uruchomienia. Na badanym Forward+ było to MSAA 2x, FXAA, brak TAA, mip bias 0, AF 4x, skala 100%, próg LOD 1 i wyłączona okluzja.
- 01 wyłącza AA 3D. 02 włącza wyłącznie TAA. 03 włącza wyłącznie FXAA. 04-06 włączają wyłącznie MSAA 2x, 4x, 8x. Silnik może wewnętrznie korygować filtrowanie przy aktywnym AA.
- 07-09 ustawiają bias na +0,5, +1,0 i +1,5. 10 ustawia AF na 16x lub wyłącza, jeśli 16x było już ustawione. Dotyczy próbkowania z anizotropią. Ładowarka minification.gd utrzymuje łańcuchy mip dla znanych zdjęć bazowych. Ręczne odczyty textureLod i filtry zapisane w shaderze mogą reagować inaczej.
- 11 ustawia 0,24/850 m na kamerach spaceru i jazdy. Oryginał to odpowiednio 0,075/1600 i 0,045/1600 m. Sprawdza wrażliwość na rozkład precyzji i przycinanie. Nie zmienia formatu bufora ani wzajemnej pozycji powierzchni.
- 12 wyłącza cienie świateł, pozostawiając wypalone zacienienie oraz imitacje kontaktu. 13 przełącza zasięg słońca ze 120 na 80 m i podziały kaskad na 0,10/0,28/0,55.
- 14 ogranicza połysk standardowych materiałów i świateł. Szkło, niezależne shadery, refleksy z próbników i przezroczystości mogą pozostać. 15 wyłącza standardowe mapy normalnych i zaburzenia normalnych w masonry, lime, market_lime, concrete oraz fieldstone. 16 ogranicza ziarnistość powłok śniegu oraz zaburzenia normalnych ośnieżonej nawierzchni w paving. Zmiany dotyczą materiałów dostępnych podczas przełączenia.
- 17 wyłącza SSAO, SSIL i SSR na Forward+. 18 ustawia natywną skalę 1,0 i skalowanie biliniowe. W badanym profilu jest kontrolą bez zmiany. 19 ustawia próg automatycznego LOD siatek na 0. Nie steruje ręcznymi zakresami widoczności ani okluzją.
- 20 łączy TAA, MSAA 2x, bias +1,0 i krótsze kaskady. 21 stosuje TAA, MSAA 2x, bias +0,5 i bazowe cienie. 22 używa TAA, MSAA 2x i AF 16x bez powiększania bufora. Pierwszą próbę 22 w skali 120% odrzucono po zaobserwowaniu ponad 490 ms na klatkę na dwóch pierwszych trasach. TAA z MSAA 4x w skali 100% także przekroczyło 600 ms na pierwszej trasie. Nazwy profili opisują zamierzony efekt. Nie stanowią oceny użytkownika.

## Backend i GPU

Zamknij grę przed użyciem Diagnostyka.cmd. Program oferuje Forward+ Vulkan, Mobile Vulkan, Compatibility OpenGL 3 i opcjonalnie D3D12. Dostępność zależy od eksportu, karty i obsługi w sterowniku. Wybór karty przez --gpu-index dotyczy Forward+ i Mobile. Uruchom z wyborem automatycznym i sprawdź listę urządzeń w GPU.log. Numer może zależeć od backendu. Panel pokazuje faktycznie wybrany adapter i API. W razie problemu wróć do zwykłego EXE. Nie zmieniaj globalnych ustawień systemu. Na Mobile i Compatibility nie ma testu TAA i efektów Forward+. Na Compatibility pomijany jest również tryb FXAA.

## Reprodukcja

Po odtworzeniu i zbudowaniu według README wykonaj w osobnym katalogu eksportu z co najmniej 2 GB wolnego miejsca, używając jednego procesu gry. Testy automatyczne zapisują sztuczne oceny, dlatego oddziel je od folderu do ocen ręcznych.

```powershell
$env:APPDATA = "$PWD\userdata"
Start-Process -Wait -FilePath "$PWD\TarnowWalk.exe" -ArgumentList '--verbose --log-file run.log -- --qa660 --all-places --diag-test --diag-bench'
node diag_metrics.cjs Diagnostics/benchmark
node diag_geometry.cjs Diagnostics/benchmark
```

Samo --diag-bench uruchamia powtarzalny pomiar bez testów skrótów. Opcjonalne --long zwiększa liczbę próbek do 120 czasowych, 30 obrazowych i 32 rozgrzewających na trasę. Wymaga ponad 4,3 GB na dane. Do analizy wystarcza Node.js 22 lub nowszy. Z katalogu game uruchom też polecenia z README oraz node qa/test_diag.cjs ../run/Diagnostics po pełnym teście.

Kontroler photo_walk.gd rejestruje ruch gracza lub jazdę, a pozostałe kamery są opisane matematycznie. Po rejestracji test zatrzymuje symulację, chowa pieszych, auta w ruchu, postać, płatki i interfejs. Powtarza te same transformacje dla każdego wariantu. Czasy w photo_benchmark.gd są mierzone pomiędzy sygnałami zakończenia klatki bez odczytu obrazu i zapisu plików. Jest to koszt odtwarzania widoku, bez pracy AI i pełnej symulacji jazdy. Plik trajectories.json utrwala tor kamery. W benchmark/cases.jsonl znajdują się rzeczywiste parametry, czasy i nazwy prób. Dane .rgb obejmują środkowe 640 × 360 px w natywnej wielkości. Jedna próbka obrazu nie stanowi testu migotania.

Analiza ruchu wykorzystuje dopasowanie bloków z precyzją podpikselową i odrzuceniem niespójnego ruchu wstecznego. Dla statycznej Bastei przesunięcie wynosi zero. Zmienność to średnie odchylenie luminancji od średniej dwóch sąsiednich klatek po kompensacji. Wskaźniki zaniku krawędzi, zmian na ciemnych powierzchniach i smużenia są przybliżeniami. Na wyniki wpływają odsłonięcia, rozmycie, przejścia LOD, historia TAA, czas shaderów, inne zadania systemu i krótkie okno pomiaru. Wskaźnik 1% low to odwrotność średniego czasu najwolniejszego 1% próbek po zaokrągleniu liczby próbek w górę.

Skan geometrii wykorzystuje istniejący eksport wybranych siatek. Porównuje trójkąty o powierzchni od 0,02 m². Liczy powtórzenia z dokładnością do milimetra. Szuka też środków trójkątów wewnątrz niemal równoległej powierzchni odległej o maksymalnie 2 mm. Pomija bardzo rozległe pola. Trafienia mogą być dwukierunkowe, dotyczyć wnętrz lub zamierzonych warstw. Skan nie dowodzi wystąpienia Z-fightingu na ekranie.

## Odbiór techniczny

Badany eksport Windows x64 z silnikiem Godot 4.7.2, Forward+ Vulkan 1.4.303, 1920 × 1080. Dwa zbudowane pakiety dały ten sam SHA-256 PCK. Zgodność z manifestem obejmuje 234 zasoby nakładki i wszystkie pliki rozpakowanego eksportu. W PCK jest 1660 wpisów.

Przeszło 226 testów w qa oraz 6 testów test_fleet_evidence660. Gra przeszła kontrolę 13 poprzednich i trzech nowych startów. Audyt jazdy i deski obejmował 1370 próbek ruchu oraz 56 punktów kontroli. Test skrótów obejmował przełączenia wariantów, A/B, powrót Shift+F4, F1, F5, F6, F7, F8 i F10. W logach wcześniejszej próby F6 pojawiły się odwołania do dwóch usuniętych powierzchni. Po przygotowaniu dzielnicy pomijamy indeksy 5 i 12 poza zakresem siatki DDB6. Skrypt test_diag.cjs sprawdza logikę selektorów raportu w Node.js na rzeczywistych danych testowych. Nie wykonano odbioru wyglądu HTML w przeglądarce.

Test GPU potwierdził uruchomienie na indeksie 0. Urządzenie 1 było widoczne na liście Vulkan. Nie mierzono alternatywnych backendów ani innych wersji sterowników. Przełączenie urządzenia i backendu wymaga ponownego uruchomienia. Zebrane wskaźniki nie przesądzają o źródle migotania. Weryfikacja użytkownika pozostaje otwarta.

Kontrola przywrócenia obrazu porównała klatki z tej samej kamery po serii zmian. Średnia różnica kanałów RGB wyniosła 0,416/255 z komunikatem F7 oraz około 0,014/255 po pominięciu górnych 120 pikseli. W środkowym obszarze 1680 × 840 pozostała poniżej 0,001/255. Nie jest to dowód stabilności w ruchu.

Skan objął 73 węzły i 315 powierzchni. Z 851136 trójkątów 260011 spełniło kryterium pola. Znaleziono 46 powtórzeń oraz 6368 trafień testu odległości od płaszczyzny. Jedną z par są OldTownEast/Walowa_10_E167 (powierzchnia 0) i Walowa/Wałowa W10 E167 (powierzchnia 9). Do wskazania konkretnego konfliktu potrzebna będzie analiza widoczności i głębokości w kadrze. Geometrii miasta nie modyfikowano.
