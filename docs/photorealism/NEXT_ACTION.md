# Następna czynność

Sprawdzić stan lokalnej kompilacji WIP64k i wyniki kontroli po utracie połączenia. Powtórzyć przekroje 43 według [oceny C](AUDIT-64j.md). Zweryfikować 29, 41-43 i 46-48, kontakt mebli z podłogą, próg i sufit w ruchu od Batorego. Potem ponownie sprawdzić detale wagonu 05, 13, 14 i ekspozycję w Targowej. Odbiór wymaga osobnego testu Windows na obu GPU.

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
