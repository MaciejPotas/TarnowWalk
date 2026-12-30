# Tarnów Walk 3D 6.6.0-dev

## W660C390230 - Windows x64 - 30.12.2026

Migawka W660C39 z poprawkami ładowania dzielnicy i pomiarami Ratusza. [Wyniki i instrukcja](qa/W660C390230.md). Wersja robocza, bez odbioru Windows. Aktualne sumy plików zawiera [manifest660.json](manifest660.json). Po pobraniu repozytorium wykonaj z katalogu v660-dev polecenie `python game/restore660.py`.

## W660C04 - Windows x64 - 29.12.2026

W660C03 zawiera poprawkę kamery koła z 9a57ef4. W660C04 dodaje podświetlenie podziałek i cyfr zegarów. Obie paczki sprawdzono oddzielnie w Godot 4.8 na Linuksie bez obrazu. Uruchomienie EXE i odbiór graficzny na Windows pozostają otwarte. [Wyniki i instrukcja testów](qa/W660C04.md).

Starsze pliki restore.py i manifest.json w katalogu nadrzędnym dotyczą wydania 010e11b i zgłoszą różnice w aktualnych źródłach. [Archiwalne wyniki W660C02](qa/W660C02.md).

Nakładka źródłowa na oryginalny eksport Godot 4.7.2 dla Windows x64. Projekt w toku, bez odbioru końcowego. Nie wymaga instalacji edytora. Uruchamiaj polecenia z katalogu nadrzędnego zawierającego game, base oraz qa. Wymagany Python 3.11 lub nowszy.

```powershell
python game/build660.py base run
Start-Process -FilePath "$PWD\run\TarnowWalk.exe" -ArgumentList '--fullscreen'
```

W base umieść oryginalny TarnowWalk.exe, TarnowWalk.pck, CREDITS.txt oraz katalogi licenses i music z WIP64l-Photo01-Windows-x64. Kompilator weryfikuje sumę bazowego PCK i tworzy oddzielny pakiet. Katalog v660 zawiera także gotowe dane, więc odtworzenie eksportu nie wymaga ponownego zbudowania geometrii.

## Sterowanie

WASD porusza postacią. E pozwala wejść do auta i wysiąść, B włącza lub odkłada deskę. C przełącza kamery jazdy, L światła. R odzyskuje samochód. S z A lub D pozwala obrócić deskę przy małej prędkości. Spacja to skok, ollie lub hamulec ręczny. F1 pokazuje sterowanie. Po każdym uruchomieniu obowiązuje pełny ekran i najwyższy profil.

## Reprodukcja

```powershell
python game/qa/motion/run.py
python game/qa/motion/run.py --routes
python game/qa/streets/run.py --all --modes walk board car
python game/qa/vehicles/run.py --help
python game/report660.py run fifth
```

Nie uruchamiać jednocześnie kilku renderów pełnoekranowych. Asercje bez obrazu wykorzystują rzeczywistą scenę i kontroler. Nie służą do oceny wydajności GPU. Parametry po podwójnym myślniku w EXE to --qa660 --all-places do prób menu oraz --qa660 --views=0 --count=765 do kampanii zdjęć. W każdym cyklu używać osobnego folderu wynikowego.

Pakiet ref/TarnowWalk/geodata jest źródłem do ponownego importu. Polecenia odtwarzające dane wymagają bazowego scene.tsv i skanu terrain.bin z --tw-probe --wide przed dodaniem rozszerzenia.

```powershell
python game/survey660.py ref/TarnowWalk/geodata qa/wideGround
python game/infill660.py qa/structuresBase/parcels.jsonl
python game/facets660.py qa/structuresP/facets.jsonl
python game/cameras660.py
python game/camera_repair660.py
python game/camera_repair660.py --retry
python game/terrain660.py qa/wideGround/terrain.bin
```

Geometria z GUGiK i OpenStreetMap na zasadach podanych w CREDITS.txt. Kontroluj aktualne wyniki w docs/v660 i zachowaj oryginalne uwagi w ref/audit. Import ponownie generuje rejestry, następnie odtwórz raport.

## Kontrola archiwum

Użyj nowego, unikalnego identyfikatora zamiast test01. Próba wymaga grafiki sprzętowej i uruchamia grę w pełnym ekranie.

```powershell
python -X utf8 game/package660.py test01 --stage all
```

Powstają trzy archiwa z grą, źródłami oraz dowodami. Sprawdź manifest, wyniki walidacji i logi silnika. Nowy eksport wymaga odrębnego odbioru. Wyniki poprzednich prób nie są przenoszone na nowy pakiet jako weryfikacja wersji końcowej.
