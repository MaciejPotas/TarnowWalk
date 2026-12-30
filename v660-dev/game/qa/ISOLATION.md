# Testy Godota na Windows od W660C112

[Wybór najmniejszej sceny i polecenia](README.md). Testuj najmniejszy potrzebny fragment. Najpierw testy bez okna, potem lokalny podgląd detalu. Pełne miasto tylko do uzasadnionej integracji i odbioru. GPU wyłącznie przez qa/engine660.py --mode preview na dodatkowym prawym ekranie. Nigdy interactive. Jeden render GPU naraz.

## Izolacja między agentami

[Wspólna kolejka FIFO](README.md#kolejka-gpu) działa przed sprawdzaniem monitora, utworzeniem override.cfg i startem procesu. Na Windows wszystkie kopie korzystają z katalogu `%SystemDrive%\workspace\TarnowWalk-RenderQueue` na lokalnym dysku. Każdy agent potrzebuje tam prawa odczytu i zapisu. Nie używaj katalogu projektu, APPDATA ani prywatnego TEMP do koordynacji. Brak dostępu przerywa próbę, aby uniknąć dwóch niezależnych kolejek.

Krótka blokada rejestracji chroni kolejność wpisów. System utrzymuje otwarty bilet przez czas oczekiwania, renderowania i sprzątania. Proces renderujący dziedziczy uchwyt biletu. Gdy agent zakończy się awaryjnie, następny czeka również na wyjście osieroconego procesu. Kolejny odczyt automatycznie usuwa zwolnione wpisy. Dawny mutex Windows nadal chroni przed starszym launcherem w tej samej sesji. Nie usuwaj plików kolejki ręcznie.

Mechanizm obejmuje tryby preview, background i interactive uruchamiane przez launcher. Obowiązujące ograniczenia widoczności pozostają w mocy. Dozwolony render QA to wyłącznie mały podgląd na dodatkowym prawym ekranie. Po oczekiwaniu launcher ponownie sprawdza ekran. Headless pozostaje niezależny.

Wspólny start `v660/boot.tscn` przed wywołaniem `_ready()` właściwej sceny sprawdza nazwę pierwszego zablokowanego biletu i plik z PID procesu utworzony przez launcher. Samo ustawienie zmiennej środowiska nie wystarcza. Dotyczy też prywatnych eksportów spot i kościoła. Kod 73 kończy próbę przed budową świata. Silnik może zainicjalizować okno przed skryptem, więc nigdy nie próbuj bezpośrednio uruchamiać graficznego EXE.

## Małe okno na prawym monitorze

W trybie preview opcja `--right-window` pozwala zostawić widoczny podgląd 384 × 216 na ekranie po prawej stronie głównego. Należy ją podać przed ścieżką do rozpakowanej gry. Agenci mają zgodę na widoczność i fokus w tym małym oknie. Program pozostawia no_focus i nie żąda aktywacji okna. Przypadkowe przejęcie fokusu przez zweryfikowane małe okno trafia do raportu i nie kończy próby.

Podgląd wymaga dostępności stanowiska i przydziału z kolejki. W tym wariancie launcher nie wysyła żądania ponownego ukrycia. Kontroluje widoczne okna procesu również na wątkach pomocniczych, monitor i prostokąt roboczy. Granica z ramką wynosi 520 × 360. Utrata prawego monitora, wyjście poza obszar lub aktywacja niezweryfikowanego okna gry przerywa próbę. Kontrola jest próbkowana. Po przerwaniu zachowaj logi i weryfikuj, czy pozostał override.cfg. Nie zastępuj niepełnego zapisu izolacji.

W isolation.json wariant ten oznaczają right_window, right_samples i right_focus_samples. game_focused nadal zapisuje rzeczywiste wykrycie aktywacji. Brak potwierdzonego widocznego okna wyklucza zaliczenie tej próby. Bez dodatkowej opcji obowiązuje poniższa procedura ukrywania.

## Wcześniejszy podgląd ukrywany na dodatkowym monitorze

Opis historyczny od W660C112. Bieżące polecenia z opcją --right-window są w [QA](README.md). Bez drugiego monitora lub przy istniejącym override.cfg próba zostanie przerwana. Testuj w rozpakowanym katalogu QA. Zapisz bieżące captures, isolation.json i log przed kolejnym uruchomieniem.

```powershell
python -B game/qa/engine660.py --mode preview run --log-file historic.log --quit-after 4500 -- --qa660 --views=0 --count=3 --revisit --only=D7D1,D719,E7C8 --historic --inspect
```

Okno 384 × 216 trafia na dodatkowy monitor o najdalej wysuniętej prawej krawędzi. Silnik renderuje wewnętrznie 1920 × 1080. Tymczasowe ustawienia no_focus i viewport obowiązują przed powstaniem okna. Launcher usuwa plik po zakończeniu, jeżeli jego treść nie została zmieniona. Po awarii samego launchera sprawdzić pozostawiony plik ręcznie. Bez --wid. Uruchomienie z SW_HIDE. Jeśli silnik pokaże swoje okno, launcher ponownie zleca ukrycie przez HWND_BOTTOM z SWP_NOACTIVATE i SWP_HIDEWINDOW. Przy ponownym pokazaniu sprawdza jego położenie. Może pojawić się na krótko. Aktywacja gry lub ponad dwie sekundy oczekiwania na ukrycie przerywają próbę. Wymagany rzeczywisty WS_EX_NOACTIVATE i położenie w obszarze roboczym wybranego monitora. Zmiana monitora, aktywacja gry lub utrata stylu przerywają próbę. Okno może być widoczne na pustym pulpicie. Nie używać podczas odłączania monitorów.

Wynik preview zapisuje położenie i zmianę aktywnego okna. Oceniana jest aktywacja procesu gry. Przełączanie innych aplikacji przez użytkownika jest dozwolone i rejestrowane. Kontrola próbkowana nie gwarantuje wykrycia zdarzeń krótszych od okresu próbkowania. Na stanowisku RTX 500 Ada pierwsze dwie próby wykazały 2832 i 1799 próbek bez przejęcia fokusu. Rzeczywisty prostokąt z ramką miał 400 × 255 pikseli na prawym monitorze. W późniejszym teście SW_SHOWNA nastąpiła aktywacja po 14,8 s. Po zmianie na SW_HIDE dwie kolejne próby ukończyły się bez aktywacji (1903 i 2166 próbek). Flaga widoczności pojawiała się na 29 i 46 odczytach. Liczniki dotyczą jedynie rozpoznanych okien i nie mierzą czasu wyświetlania. Pierwsze otwarcie nadal może długo kompilować shadery.

## Próba bez obrazu po integracji

Z katalogu v660-dev w nowym, rozpakowanym wydaniu z folderem run.

```powershell
python -B game/qa/engine660.py --mode headless run --log-file menu.log --fixed-fps 60 --quit-after 6000 -- --qa-startup --historic --inspect
if ($LASTEXITCODE -ne 0) { throw 'Błąd startu' }
```

Sprawdź TW_START END, liczbę startów, pustą listę błędów oraz cały log silnika. Test interfejsu nie wystarcza do odbioru fasady. Tryby background i interactive oraz bezpośrednie EXE są wyłączone z tej procedury.
