# Tarnów Walk 3D 6.6.0-dev

## AT + W660C04 - 29.12.2026

[Podsumowanie etapu](docs/v660/STATUS.md) i [raport budynków](docs/v660/buildings.html) dotyczą AT. Odbiór uzyskało 136 z 985 wpisów (134 z 972 obiektów). Plik HTML można otworzyć lokalnie. Podglądy obrazów wymagają folderów z kadrami. W repozytorium są oceny i sumy kontrolne z AT. Zdjęcia, poprzednie serie audytów i surowe logi testów pozostają lokalne. Projekt jest w toku.

Uruchom w katalogu v660-dev z pakietem bazowym WIP64l opisanym poniżej. Pierwsze polecenie przywraca teren i sprawdza 194 zasoby. Drugi krok buduje zintegrowane źródła z [kamerą wheel01](qa/wheel01.md) i [podświetleniem zegarów C04](qa/W660C04.md). Trzeci odtwarza oddzielny pakiet sprzed obu zmian, zgodny z wynikami kontroli AT. Kompilacja nie otwiera okna gry.

```powershell
python -B game/restore660.py
python -B game/build660.py base run
python -B game/build660.py base audit-AT --audit-at
```

[Manifest](manifest660.json) podaje obie sumy SHA-256. Oba warianty zbudowano. Kontrola 5037 kadrów obejmuje wyłącznie AT. Zintegrowany wariant wymaga jeszcze uruchomienia na GPU. Dla nowego oznaczenia domyślne wykonanie qa/capture_districts.py łączy wszystkie 17 sektorów fotograficznych w jedną sesję. Test startów i osiem prób pomiarowych są osobne. Użyj --per-sector do odtworzenia starszego trybu.

[AU3](qa/drafts/AU3.patch) zawiera rozpoczęte prace nad następnym etapem. Nie jest ładowany w czasie gry. [Zakres i otwarte kwestie](docs/v660/NEXT_ACTION.md).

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
