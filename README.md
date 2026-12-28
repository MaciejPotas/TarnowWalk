# Tarnów Walk 3D - Photo01

Źródła nakładki do gry Tarnów Walk. Gałąź robocza to `tarnow-walk/winter`. Zmiany obejmują rekonstrukcję Krakowskiej, materiały, pogodę, oświetlenie i dodatki do animowanych modeli. Bazowa scena, modele i animacje wymagają osobnego pakietu gry. To nie jest samodzielny projekt edytora Godot.

## Budowanie

Wymagany Linux, Bash, Python 3.11+, NumPy, Pillow, fonty Liberation i Godot 4.8 dostępny jako godot. Rozpakuj wydanie Windows WIP63h Photo01 do win. Z katalogu głównego uruchom kolejno

```bash
python work/recover.py win/TarnowWalk.pck base.pck
bash capture.sh dump base.pck
OPENBLAS_NUM_THREADS=1 python work/facade.py dump
bash test.sh
sha256sum -c sha256.txt
```

Jeśli masz już bazowy pakiet WIP62w Photo01, użyj go jako base.pck i pomiń odzyskiwanie. Generator tworzy layout.bin, layout.json i signs.dat. Pliki te, eksport Godot oraz fotografie referencyjne pozostają poza repozytorium. Do uruchomienia gry zastąp TarnowWalk.pck w osobnej kopii wydania Windows plikiem test.pck.

## Kontrola zmian

```bash
bash qa.sh
bash capture.sh fresh test.pck
python work/check_bore.py fresh
python work/roofs.py fresh
```

Testy bez GPU sprawdzają logikę sceny i trasę. Porównaj też grafikę na Windows w Forward+, zwłaszcza zimą nocą z opadami, pieszymi i ruchem. F6 przełącza profil fotograficzny. Materiały źródłowe i autorzy są opisani w CREDITS.txt.
