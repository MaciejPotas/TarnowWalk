# Tarnów Walk 3D 6.6.0-dev

To wersja robocza dla Windows x64. Źródła nakładki i testy są w katalogu game.
Gra wykorzystuje bazową scenę i silnik Godot 4.7.2 z WIP64l-Photo01.
Repozytorium nie zawiera bazowej gry ani lokalnego archiwum dowodów QA.

## Odtworzenie wersji

W katalogu base umieść z WIP64l pliki TarnowWalk.exe, TarnowWalk.pck,
CREDITS.txt i katalogi licenses oraz music. Wykonaj w v660-dev z Pythonem 3.11 lub nowszym

```powershell
python restore.py
python game/build660.py base run
Get-FileHash run/TarnowWalk.pck
```

Skrypt restore.py odtwarza dane terenu z archiwum XZ i sprawdza każdą sumę SHA-256 źródeł gry.
Nie nadpisuje istniejącego terenu. Własne poprawki wprowadzaj po pierwszym odtworzeniu.
Porównaj wynik PCK z polem files w [manifeście](manifest.json).
Do gry uruchom run/TarnowWalk.exe. [Opis sterowania i testów](game/README.md).

## Wynik testów

Lokalna rewizja 010e11ba9f576cab1670a52f7380a38c1d7d61a4, Windows x64.
Wypakowany ZIP przeszedł 17 prób w trybie pełnoekranowym Forward+ na najwyższym profilu,
w tym start w 13 miejscach, deskorolkę i samochód. Szczegóły kontroli technicznej zawiera manifest.
Weryfikacja jakości wizualnej, budynków i wszystkich tras dla tej wersji pozostaje otwarta.

Dane mapy i zabudowy pochodzą m.in. z [OpenStreetMap](https://www.openstreetmap.org/copyright)
(© autorzy OpenStreetMap, ODbL) i GUGiK LoD2 (CC BY 4.0).

## Powtórki i kontrola raportu

[Wyniki pomiarów](checks.json) zawierają oba przebiegi. Pierwszy nie uzyskał dostatecznie różnych
częstotliwości wyświetlania. W drugim samochód i deskorolka zachowały stałą drogę po 72 krokach
fizyki przy trzech limitach. Limit 120 FPS nie oznacza uzyskania 120 FPS.
Osobna próba w scenie z kontrolerem testowym potwierdziła przejazd ul. Bema
(173042191) w obu kierunkach bez kontaktu. Pełny test sieci pozostaje otwarty.

Testy walidacji wyników pojazdów działają w katalogu game przez
`python -m unittest test_fleet_evidence660`. Do odtworzenia zbiorczego raportu
potrzebne jest lokalne archiwum pomiarów i inwentarzy projektu.
