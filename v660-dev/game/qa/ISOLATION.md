# W660C106 - Uruchamianie testów na Windows

Z katalogu v660-dev uruchom skrypt z Pythonem 3.11+. Domyślnie działa bez obrazu. Przykładowe wywołania po zbudowaniu gry

```powershell
python -B game/qa/engine660.py run --fixed-fps 60 --log-file geometry.log -- --tw-probe --expanded --inspect
python -B game/qa/engine660.py --mode background run --log-file survey.log -- --qa660 --views=0 --count=3 --revisit --only=D7D1,D64B,E7C8
```

Tryb background wykorzystuje Vulkan i docelową rozdzielczość 1920 x 1080. Proces ma niższy priorytet, osobne preferencje i sterownik dźwięku Dummy. Nazwany mutex dopuszcza jedną sesję GPU. Godot uruchamia się z --wid, --windowed i pozycją poza monitorami. Niewidoczny właściciel powstaje przed startem procesu. Na Windows okno gry może być własnym oknem typu popup. Dlatego launcher sprawdza jego właściciela, rzeczywiste położenie względem monitorów i proces aktywnego okna. Próba pojawienia się okna na monitorze lub przejęcia fokusu przerywa próbę. Brak potwierdzenia położenia dyskwalifikuje wynik. Nie ma ponowienia na pulpicie gracza.

Skrypt zapisuje isolation.json obok EXE. Test focus_test wymaga także zerowej liczby zmian aktywnego okna. Podczas ręcznego przełączania aplikacji ten warunek może nie zostać spełniony nawet bez przejęcia fokusu przez grę. Sprawdź też log silnika, końcowe znaczniki zadania i aktualne pliki wynikowe. Sam kod wyjścia 0 może oznaczać wyczerpanie limitu klatek.

Limit 30 FPS ogranicza obciążenie w tle. Nie używaj tych pomiarów do porównań z pełnoekranowym benchmarkiem. Świadomy test gracza to normalne otwarcie EXE lub tryb interactive z --fullscreen. Diagnostyka.cmd pozostaje interaktywnym narzędziem gracza.

