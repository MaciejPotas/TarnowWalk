# Tarnów Walk 3D 6.6.0-dev

[QA małych scen](game/qa/README.md) i [stan odbioru](game/docs/v660/historic_state.json). Testuj najmniejszy potrzebny fragment. Najpierw testy bez okna, potem lokalny podgląd detalu. Pełne miasto tylko do uzasadnionej integracji i odbioru. GPU wyłącznie przez qa/engine660.py --mode preview na dodatkowym prawym ekranie. Nigdy interactive. Jeden przebieg naraz.

To wersja robocza dla Windows x64. Źródła nakładki i testy są w katalogu game.
Gra wykorzystuje bazową scenę i silnik Godot 4.7.2 z WIP64l-Photo01.
Repozytorium nie zawiera bazowej gry ani lokalnego archiwum dowodów QA.

## Archiwum W660C108 - 30.12.2026

[Izolacja okna](game/qa/ISOLATION.md). Pełny ekran pozostaje dostępny po otwarciu EXE. Ekran ładowania wykorzystuje render Rynku z gry. Animowane menu pozwala obejrzeć 24 miejsca i rozpocząć spacer, jazdę na deskorolce lub samochodem. Panel F2 i porównania C105 pozostają dostępne.

Archiwalny test startów po integracji

~~~powershell
python -B game/qa/engine660.py run --fixed-fps 60 --log-file menu.log -- --qa-startup
python -B game/qa/engine660.py --mode preview --right-window run --log-file startup.log -- --qa-startup
~~~

Wyniki C108 na RTX 500 Ada, 1920 x 1080, Forward+, QA do 30 FPS. Przeszły 72 kombinacje bez obrazu oraz trzy starty z obrazem. Ruch 13 pieszych i 2 pojazdów w menu. Pierwsza klatka ładowania 3,012 s od startu zegara silnika, gotowe menu po 35,725 s, najdłuższa przerwa 1,662 s przy Krakowskiej. Pierwsze sterowanie po 40,208 s obejmuje automatyczny test podglądów. W 1341 próbkach nie zmieniło się aktywne okno. Odbiór architektury pozostaje otwarty.

## W660C105-DIAGNOSTICS - 30.12.2026

[Instrukcja testów, obsługa F8 i ograniczenia pomiarów](game/docs/v660/DIAGNOSTICS.md). Wybierz start przy Bastei albo na Wałowej. Profil 00 zachowuje ustawienia C103. Projekt oczekuje na ocenę obrazu z laptopa. Żaden wynik nie zmienia statusu odbioru architektury. W archiwum Sources baza i teren są już dołączone.

## W660C103 - 30.12.2026

[Stan projektu](game/docs/v660/STATUS.md) obejmuje C102 i C103 na `main`. Wprowadzono poprawki schodów na Bernardyńskiej oraz [Bastei przy Wałowej 25](game/docs/v660/basteja-walowa.md). Poprzednie poprawki zgodności z Godot 4.8 pozostają w grze.

Po integracji zaliczono 232 testy Pythona i dwukrotnie uzyskano identyczny PCK. Sprawdzono 230 zasobów nakładki, 1656 wpisów PCK i 18 plików eksportu. [Próby C102](game/docs/v660/buildings-W660C102.html) i [próby C103](game/docs/v660/buildings-W660C103.html) pochodzą z osobnych pakietów przed integracją. Odbiór wizualny pozostaje otwarty.

## Odtworzenie wersji

W katalogu base umieść z WIP64l pliki TarnowWalk.exe, TarnowWalk.pck,
CREDITS.txt i katalogi licenses oraz music. Wykonaj w v660-dev z Pythonem 3.11 lub nowszym

```powershell
python -B game/restore660.py
python game/build660.py base run
Get-FileHash run/TarnowWalk.pck
```

Skrypt game/restore660.py odtwarza dane terenu z archiwum XZ i sprawdza każdą sumę SHA-256 źródeł gry.
Nie nadpisuje istniejącego terenu. Własne poprawki wprowadzaj po pierwszym odtworzeniu.
Porównaj wynik PCK z polem files w [manifeście](game/manifest660.json).
Do gry uruchom run/TarnowWalk.exe. [Opis sterowania i testów](game/README.md).

## Archiwum AT + W660C04

Poniższe polecenia dotyczą wyłącznie [historycznej rewizji 0a6b33e](https://github.com/MaciejPotas/TarnowWalk/tree/0a6b33eb71a073f8072d8fc7535884bc800b25f5/v660-dev). W osobnym katalogu tej rewizji najpierw uruchom `python -B game/restore660.py`. Ten wariant łączy poprawki AT ze zmianą kamery testowej i podświetleniem zegarów z gałęzi winter. Oba warianty przeszły kompilację i weryfikację plików. W celu odtworzenia dokładnego pakietu AT, na którym powstały zdjęcia, wykonaj osobno

```powershell
python -B game/build660.py base audit-AT --audit-at
Get-FileHash audit-AT/TarnowWalk.pck
```

Porównaj wynik z polem audit_at.pck w [manifeście](game/manifest660.json). [Podsumowanie](game/docs/v660/STATUS.md) obejmuje 985 wpisów i 5037 kadrów. 136 wpisów ma pełny odbiór. Ostateczny odbiór gry pozostaje otwarty. Kod z łatki AU3 pozostaje poza grą. Pliki restore.py i manifest.json w tym katalogu dotyczą historycznej rewizji 010e11b.

## Wynik wcześniejszych testów 010e11b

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
