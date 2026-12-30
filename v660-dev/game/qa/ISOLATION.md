# Testy Godota na Windows od W660C112

## Małe okno na prawym monitorze

W trybie preview opcja `--right-window` pozwala zostawić widoczny podgląd 384 × 216 na ekranie po prawej stronie głównego. Należy ją podać przed ścieżką do rozpakowanej gry. Obowiązuje wyłącznie po zgodzie na widoczność i możliwość przejęcia fokusu. Program pozostawia no_focus i nie żąda aktywacji okna. Przypadkowe przejęcie fokusu przez zweryfikowane małe okno trafia do raportu i nie kończy próby.

Podgląd wymaga sprawdzenia dostępności stanowiska przed startem i braku drugiego renderu. W tym wariancie launcher nie wysyła żądania ponownego ukrycia. Kontroluje widoczne okna procesu również na wątkach pomocniczych, monitor i prostokąt roboczy. Granica z ramką wynosi 520 × 360. Utrata prawego monitora, wyjście poza obszar lub aktywacja niezweryfikowanego okna gry przerywa próbę. Kontrola jest próbkowana. Po przerwaniu zachowaj logi i weryfikuj, czy pozostał override.cfg. Nie zastępuj niepełnego zapisu izolacji.

W isolation.json wariant ten oznaczają right_window, right_samples i right_focus_samples. game_focused nadal zapisuje rzeczywiste wykrycie aktywacji. Brak potwierdzonego widocznego okna wyklucza zaliczenie tej próby. Bez dodatkowej opcji obowiązuje poniższa procedura ukrywania.

## Mały podgląd na dodatkowym monitorze

Wybór jawny od W660C112. Bez drugiego monitora lub przy istniejącym override.cfg próba zostanie przerwana. Testuj w rozpakowanym katalogu QA. Zapisz bieżące captures, isolation.json i log przed kolejnym uruchomieniem.

```powershell
python -B game/qa/engine660.py --mode preview run --log-file historic.log --quit-after 4500 -- --qa660 --views=0 --count=3 --revisit --only=D7D1,D719,E7C8 --historic --inspect
```

Okno 384 × 216 trafia na dodatkowy monitor o najdalej wysuniętej prawej krawędzi. Silnik renderuje wewnętrznie 1920 × 1080. Tymczasowe ustawienia no_focus i viewport obowiązują przed powstaniem okna. Launcher usuwa plik po zakończeniu, jeżeli jego treść nie została zmieniona. Po awarii samego launchera sprawdzić pozostawiony plik ręcznie. Bez --wid. Uruchomienie z SW_HIDE. Jeśli silnik pokaże swoje okno, launcher ponownie zleca ukrycie przez HWND_BOTTOM z SWP_NOACTIVATE i SWP_HIDEWINDOW. Przy ponownym pokazaniu sprawdza jego położenie. Może pojawić się na krótko. Aktywacja gry lub ponad dwie sekundy oczekiwania na ukrycie przerywają próbę. Wymagany rzeczywisty WS_EX_NOACTIVATE i położenie w obszarze roboczym wybranego monitora. Zmiana monitora, aktywacja gry lub utrata stylu przerywają próbę. Okno może być widoczne na pustym pulpicie. Nie używać podczas odłączania monitorów.

Wynik preview zapisuje położenie i zmianę aktywnego okna. Oceniana jest aktywacja procesu gry. Przełączanie innych aplikacji przez użytkownika jest dozwolone i rejestrowane. Kontrola próbkowana nie gwarantuje wykrycia zdarzeń krótszych od okresu próbkowania. Na stanowisku RTX 500 Ada pierwsze dwie próby wykazały 2832 i 1799 próbek bez przejęcia fokusu. Rzeczywisty prostokąt z ramką miał 400 × 255 pikseli na prawym monitorze. W późniejszym teście SW_SHOWNA nastąpiła aktywacja po 14,8 s. Po zmianie na SW_HIDE dwie kolejne próby ukończyły się bez aktywacji (1903 i 2166 próbek). Flaga widoczności pojawiała się na 29 i 46 odczytach. Liczniki dotyczą jedynie rozpoznanych okien i nie mierzą czasu wyświetlania. Pierwsze otwarcie nadal może długo kompilować shadery.

## Tryb bez obrazu i osobny pulpit

Z katalogu v660-dev, w Pythonie 3.11 lub nowszym, uruchom test po przygotowaniu eksportu. Pierwsze dwa polecenia sprawdzają 72 kombinacje startowe i pomiary Ratusza bez otwierania okna.

```powershell
python -B game/qa/engine660.py run --log-file matrix111.log --fixed-fps 60 --quit-after 6000 -- --qa-startup --historic
python -B game/qa/test_hall_east.py run/matrix111.log
python -B game/qa/engine660.py --mode background run --log-file survey.log --quit-after 3600 -- --qa660 --views=0 --count=3 --revisit --only=D7D1,D64B,E7C8 --historic
```

Ostatnie polecenie wymaga osobnego, nieaktywnego pulpitu Win32. Launcher przed utworzeniem procesu gry tworzy pulpit o losowej nazwie. Przypisuje do niego wątek testowy i uruchamia grę na nim przez STARTUPINFO.lpDesktop. Nie wywołuje SwitchDesktop. Po zakończeniu przywraca przypisanie wątku i zamyka swoje uchwyty. Gdy CreateDesktopW odmawia dostępu, próba kończy się z wynikiem PENDING_VISUAL w isolation.json przed startem EXE. Brak automatycznej próby na pulpicie gracza. Na stanowisku roboczym W660C111 potwierdzono odmowę z WinError 5. Ścieżka pozytywna wymaga jeszcze rzeczywistej próby na stanowisku z dostępem.

Powód zmiany zauważono w dwóch próbach przed korektą w W660C111. Przy --wid Godot 4.7.2 może utworzyć okno z właścicielem i wywołać aktywację. Pole embedded potwierdza relację z właścicielem lub rodzicem. Sama ta relacja i pozycja poza ekranem nie gwarantują izolacji. Szczegóły w [main.cpp](https://github.com/godotengine/godot/blob/ed1daf0bf/main/main.cpp#L3290-L3298) oraz [obsłudze okien Windows](https://github.com/godotengine/godot/blob/ed1daf0bf/platform/windows/display_server_windows.cpp#L2891-L2898).

W trybie graficznym utrzymano Vulkan, 1920 x 1080, niższy priorytet, osobne preferencje, sterownik dźwięku Dummy, ograniczenie do 30 FPS i pojedynczą sesję. Sprawdź private_desktop, wynik focus_test, log bieżącego procesu i komplet świeżych obrazów. Zmiana aktywnego okna z dowolnej przyczyny dyskwalifikuje próbę ścisłą. Brak obrazów oznacza oczekiwanie na weryfikację. Nie używaj tych pomiarów do porównań z benchmarkiem pełnoekranowym.

Normalne otwarcie EXE oraz Diagnostyka.cmd pozostają interaktywne. Nie służą do automatycznego zastępowania odrzuconych testów.
