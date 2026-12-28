# Następna czynność

Oceń 31 ujęć Y oraz 19 próbek spaceru. Po niezależnym porównaniu ze wzorcem zweryfikuj różnice względem X. Sprawdź styki śniegu z brukiem w 09, 16, 20 i 25, przekroje obramowań oraz niebo w 01, 06 i 22. Oceń łuki w 07 i 27. Kamery 30 i 31 obejmują nasadę drzewa z poziomu bruku i okna hotelu pod kątem prostym. Następny krok po testach to korekta szyn względem czoła wagonu i weryfikacja odbić otoczenia w szybach w 03, 05 i podczas spaceru.

Z katalogu repozytorium po zbudowaniu PCK uruchom ze środowiskiem graficznym

```bash
export PHOTO_OUT="$PWD/frames/static"
godot --audio-driver Dummy --rendering-method gl_compatibility --resolution 960x540 --windowed --fixed-fps 60 --main-pack test.pck --script "$PWD/work/tests/photo_survey.gd" -- --sobieski-high
export PHOTO_OUT="$PWD/frames/walk"
godot --audio-driver Dummy --rendering-method gl_compatibility --resolution 768x432 --windowed --fixed-fps 60 --main-pack test.pck --script "$PWD/work/tests/photo_walk.gd"
```

Dla profilu sprzętowego na Windows uruchom proces z właściwym GPU w trybie Forward+. Do pomiaru FPS potrzebna jest osobna próba bez blokady zegara i odczytu PNG. Pole mean_ms opisuje średni czas z oczekiwaniem na rysowanie po zmianie kamery. draw_readback_ms zawiera pobranie obrazu z urządzenia. Te czasy nie są pomiarem FPS laptopa.

Uruchom również `photo_benchmark.gd` zamiast `photo_walk.gd` z opcją silnika `--disable-vsync`. Zegar symulacji jest ustalony dla powtarzalnej trasy. Pomiar dotyczy rzeczywistych odstępów między 180 kolejnymi zdarzeniami końca rysowania po 45 klatkach rozgrzewki. Bez przechwytywania obrazu i zapisu na dysk w trakcie. Flaga użytkownika `--short-run` służy wyłącznie do próby technicznej, 4 + 12 klatek.

## Decyzje o rendererze

[Możliwości rendererów Godota](https://docs.godotengine.org/en/stable/tutorials/rendering/renderers.html) i [LightmapGI](https://docs.godotengine.org/en/stable/tutorials/3d/global_illumination/using_lightmap_gi.html). Najpierw porównaj ten sam kadr na docelowych GPU. Forward+ umożliwia kontrolę SSIL i TAA. Compatibility w zarejestrowanych widokach działa bez TAA, SSIL i SSR. Wypiekanie LightmapGI wymaga środowiska RenderingDevice i statycznych siatek z UV2. Etap wykorzystuje lokalne mapy widoczności generowane z geometrii na CPU. Nie są one rozwiązaniem pełnego transportu oświetlenia. Przygotowanie map światła dla sceny budowanej podczas startu wymaga wcześniejszego zapisania jej statycznej wersji z drugim zestawem UV. Nie dodawaj równocześnie globalnej zmiany ekspozycji i GI bez pomiarów.
