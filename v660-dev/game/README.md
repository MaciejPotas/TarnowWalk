# Tarnów Walk 3D 6.6.0-dev

[Zasady dla agentów i polecenia](qa/README.md). Testuj najmniejszy potrzebny fragment. Najpierw testy bez okna, potem lokalny podgląd detalu. Pełne miasto tylko do uzasadnionej integracji i odbioru. GPU wyłącznie przez qa/engine660.py --mode preview na dodatkowym prawym ekranie. Nigdy interactive. Jeden przebieg naraz.

[Aktualny stan](docs/v660/historic_state.json) i [odtwarzanie źródeł](../README.md).

Nakładka źródłowa na oryginalny eksport Godot 4.7.2 dla Windows x64. Projekt w toku, bez odbioru końcowego. Nie wymaga instalacji edytora. Uruchamiaj polecenia z katalogu nadrzędnego zawierającego game, base oraz qa. Wymagany Python 3.11 lub nowszy.

```powershell
python game/build660.py base run
if ($LASTEXITCODE -ne 0) { throw 'Błąd budowy' }
```

W base umieść oryginalny TarnowWalk.exe, TarnowWalk.pck, CREDITS.txt oraz katalogi licenses i music z WIP64l-Photo01-Windows-x64. Kompilator weryfikuje sumę bazowego PCK i tworzy oddzielny pakiet. Katalog v660 zawiera także gotowe dane, więc odtworzenie eksportu nie wymaga ponownego zbudowania geometrii.

W archiwum Sources z serii W660C18 katalog base jest już dołączony. Rozpakuj całość i wykonaj powyższe polecenia z katalogu, w którym są foldery game i base. Do zbudowania gry wystarcza standardowa biblioteka Pythona. Zestaw zawiera kod nakładki i binarny eksport bazowy. Nie zawiera projektu bazowego do edycji w edytorze Godota ani całego archiwum danych geograficznych.

## Krótka weryfikacja zmian

Z katalogu game uruchom polecenia poniżej. Testy Pythona nie uruchamiają gry.

```powershell
python -B -m unittest discover -s qa
python -B -m unittest test_fleet_evidence660
```

W trybie --all-places po wyborze miejsc wykonywane są próby ruchu. Program zapisuje 21 zdjęć podstawowych oraz 9 ujęć dodatkowych w podkatalogu drive. W sesji łączonej zdjęcia aut pozostają w katalogu combined z numerem wersji. Ocenę ruchu wykonuje qa/drive_audit.py podczas weryfikacji paczki. Komunikat QA660 END w logu silnika dotyczy jedynie podstawowych kontroli.

## Porównanie obrazu

[Diagnostyka](docs/v660/DIAGNOSTICS.md) obejmuje F2, F3, F4, Shift+F3, Shift+F4 i oceny 1-5. Dokładne polecenia odtworzenia serii znajdują się w podlinkowanej instrukcji.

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

Wykonuj te próby wyłącznie jako kontrolę integracyjną zgodnie z procedurą QA. Asercje bez obrazu wykorzystują rzeczywistą scenę i kontroler. Nie służą do oceny wydajności GPU. Parametry po podwójnym myślniku w EXE to --qa660 --all-places do prób menu oraz --qa660 --views=0 --count=765 do kampanii zdjęć. W każdym cyklu używać osobnego folderu wynikowego.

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
