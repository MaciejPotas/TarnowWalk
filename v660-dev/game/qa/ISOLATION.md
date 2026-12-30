# Testy Godota na Windows od W660C111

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
