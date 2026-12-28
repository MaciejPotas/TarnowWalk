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

## WIP63i - ślady na śniegu i cienie

Po włączeniu zimy przejdź kilka metrów po zaśnieżonym chodniku i spójrz za siebie. Mapa śladów ma bok 10 m i pamięta do 18 ostatnich kroków gracza. Odciski wpływają na kolor, szorstkość i normalne śniegu. Nie zmieniają kolizji. Przeskok do drugiego punktu startowego oraz wyłączenie zimy czyszczą ślady. Piesi i samochody otrzymali miękkie cienie pod modelami. Na uskokach i stromych pochyłościach płaskie cienie mogą częściowo znikać.

Testy WIP63i wykonano w Godot 4.8 bez GPU. Łącznie 171 sprawdzeń w test.sh oraz skryptach winter, route20 i stairs20. Liczba obejmuje punkty pośrednie i kontrole poszczególnych modeli. Obraz w Forward+ i wydajność wymagają oceny na sprzęcie gracza.

## WIP63j - modele i stabilność obrazu

Zmienione siatki zachowują szkielet i wagi postaci. Zmieniono linię ramion, talię i łydki, położenie dodatków oraz kształt maski i narożników samochodów. Korekta obręczy i wypełnienia nadkoli uwzględnia położenie osi.

F8 włącza próbny profil stabilności obrazu. W Forward+ włącza TAA, na pozostałych ścieżkach wybiera FXAA. Zwiększenie parametru texture_mipmap_bias może zmiękczyć drobne tekstury. Drugie naciśnięcie przywraca poprzedni stan. Porównuj w ruchu na tej samej trasie, w tej samej rozdzielczości, przy stałej porze dnia. Sprawdź też smużenie za autami. F6 nadal odpowiada za profil fotograficzny.

## WIP63k - zabudowa w tle

Dziesięć ścian budynków tła otrzymało podziały okien, obramowania, parapety i gzymsy. Położenie pochodzi z siatki miasta. Układ okien i kolory są przybliżone. Modele nie zmieniają kolizji ani wejść.

W Godot 4.8 bez GPU przeszło 194 sprawdzeń, w tym 17 profilu zdjęciowego, 45 zimy i modeli, 120 na trasie i 12 na schodach. Widoki kontrolne z siatek sceny umożliwiają ocenę kształtów. Weryfikacja migotania, wyglądu materiałów i płynności wymaga uruchomienia gry z GPU.
