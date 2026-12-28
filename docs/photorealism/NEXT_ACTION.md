# Następna czynność

Zbuduj i uruchom wariant z poprawionymi wnętrzami oraz zmierzchem. Najpierw porównaj 01, 06, 07, 11, 12 i 13. Po integracji wagonu i śniegu wykonaj pełną serię i spacer. Przekaż obrazy do C bez opisu zmian. Sprawdź 15 i 16 wymagane po pierwszym przeglądzie. Oceń szczególnie szyny, styk donic, odbicia w ruchu oraz brak szwów w 14.

Z katalogu repozytorium po zbudowaniu PCK uruchom ze środowiskiem graficznym

```bash
export PHOTO_OUT="$PWD/frames/static"
godot --audio-driver Dummy --rendering-method gl_compatibility --resolution 960x540 --windowed --fixed-fps 60 --main-pack test.pck --script "$PWD/work/tests/photo_survey.gd" -- --sobieski-high
export PHOTO_OUT="$PWD/frames/walk"
godot --audio-driver Dummy --rendering-method gl_compatibility --resolution 768x432 --windowed --fixed-fps 60 --main-pack test.pck --script "$PWD/work/tests/photo_walk.gd"
```

Dla profilu sprzętowego na Windows uruchom proces z właściwym GPU w trybie Forward+. Do pomiaru FPS potrzebna jest osobna próba bez blokady zegara i odczytu PNG. Pole mean_ms opisuje średni czas z oczekiwaniem na rysowanie po zmianie kamery. draw_readback_ms zawiera pobranie obrazu z urządzenia. Te czasy nie są pomiarem FPS laptopa.
