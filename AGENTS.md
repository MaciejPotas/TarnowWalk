# Tarnów Walk

Jedyną gałęzią roboczą i docelową projektu jest `main` w `MaciejPotas/TarnowWalk`.
Zaczynaj od aktualnego zdalnego `main` i zapisuj zweryfikowane zmiany bezpośrednio na `main`.
Przed publikacją sprawdź, czy zdalny `main` nie zmienił się w trakcie pracy. Uwzględnij równoległe zmiany i zachowaj lokalne pliki robocze. Nie używaj force push.

Nie twórz dodatkowych gałęzi do pracy nad grą. Wzmianki o `tarnow-walk/winter` w historii i raportach dotyczą wcześniejszych wersji.

## Obowiązkowa procedura QA 6.6.0

Testuj najmniejszy potrzebny fragment. Najpierw testy bez okna, potem lokalny podgląd detalu. Pełne miasto tylko do uzasadnionej integracji i odbioru. GPU wyłącznie przez qa/engine660.py --mode preview na dodatkowym prawym ekranie. Nigdy interactive. Jeden render GPU naraz na komputerze.

Agenci mogą otwierać widoczne okno 384 × 216 z fokusem na dodatkowym prawym monitorze przez `--mode preview --right-window`. Nie wymuszaj aktywacji. Nie używaj pełnego ekranu ani głównego monitora. Gdy nie ma prawego ekranu, kontynuuj testy bez okna i oznacz obraz jako `PENDING_VISUAL`.

### Wspólna kolejka Godota dla agentów

- Przy starcie gra sprawdza aktualny bilet i PID procesu. Kod 73 oznacza odmowę. Odśwież launcher i paczkę z main, zachowaj log, nie usuwaj zabezpieczeń ani zmiennych środowiska. Zwykłe uruchomienie przez gracza i benchmark interaktywny nie są trybami QA dla agentów.

- Każdy agent zgłasza uzasadniony render przez aktualny `qa/engine660.py` z main. [Kolejka FIFO](v660-dev/game/qa/README.md#kolejka-gpu) jest wspólna dla katalogów roboczych. Nie uruchamiaj EXE bezpośrednio, nie rezygnuj z próby tylko dlatego, że ktoś renderuje i nie ponawiaj zgłoszenia w trakcie oczekiwania.
- Użyj własnego katalogu próby, logów i profilu. Łącz zgodne kadry w jednym krótkim zadaniu. Gdy czekasz, wykonuj niezależne prace. Testy Pythona i headless bez GPU mogą działać równolegle. Nie zmieniaj zgłoszonej paczki ani jej danych przed zakończeniem testu.
- Sprawdzaj stan przez `python -B qa/engine660.py --queue-status` z katalogu gry. Nie kasuj biletów, nie ubijaj cudzych procesów i nie omijaj kolejki po błędzie. Aktualizuj starsze kopie launchera i jego moduły razem przed następną próbą.

- Przed pracą przeczytaj [procedurę](v660-dev/game/qa/README.md), [izolację](v660-dev/game/qa/ISOLATION.md), najnowszy checkpoint, historic_state.json i uwagi recenzenta w v660-dev/game/docs/v660. Zachowaj scalony kościół Świętej Rodziny. Nie powtarzaj pozytywnie zamkniętych prac.
- Nie buduj ani nie renderuj całego miasta dla kamienicy, fasady lub detalu. Dodaj tylko niezbędne sąsiedztwo. Dla wnętrza kościoła użyj [lokalnego testu](v660-dev/game/qa/parish/README.md). Wybierz minimalną scenę spot660. Gdy brakuje zakresu, dodaj go lub użyj odpowiedniego próbnika. Zapisz listę utworzonych obiektów, wymagane kadry, czasy i wynik. Nie myl ograniczenia listy kamer z ograniczeniem budowy świata.
- Badacz referencji i niezależny recenzent to odrębne role. Uruchomienia agentów porządkuje kolejka. Tylko koordynator integruje zmiany i publikuje. Ujęcia lokalne nie wystarczają do odbioru. Bez monitora wykonuj pozostałe prace. Nie zaliczaj nieudokumentowanych prób.
- Bieżący kierunek to Wałowa prosto od Rybnej do Lwowskiej, bez odgałęzienia do Bastei. Potem wszystkie uliczki przy Rynku i okolice dawnej synagogi z Bimą. Bez zmian płyty Rynku i Ratusza.
- Bez równoległych publikacji. Publicznie tylko zweryfikowane źródła i wyniki, bez danych prywatnych, surowych referencji, EXE, bazowego PCK i cudzej muzyki. Weryfikuj Windows i odtworzenie z Sources. Paczki i atlas prywatnie, zachowaj trzy lokalne wydania.
