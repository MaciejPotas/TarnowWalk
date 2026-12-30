# E191 przy domu handlowym Świt

[Procedura nadrzędna QA](../README.md). Testuj najmniejszy potrzebny fragment. Najpierw testy bez okna, potem lokalny podgląd detalu. Pełne miasto tylko do uzasadnionej integracji i odbioru. GPU wyłącznie przez qa/engine660.py --mode preview na dodatkowym prawym ekranie. Nigdy interactive. Jeden przebieg naraz. Poniższe polecenia stosuj tylko w zgodnym trybie.

Test wykorzystuje źródło `ref/kr650.json`, bazę gry oraz osobny PCK w `qa/frontage/bin`. Uruchamiaj go z katalogu projektu. Poczekaj na zakończenie innych prób w tym samym katalogu roboczym.

```powershell
python game/qa/e191/run.py
```

Wariant `python game/qa/e191/run.py --H` odtwarza wersję H na podstawie jej manifestu, historii Git i sumy PCK. Jest kontrolą ujemną, powinien zgłosić brak dachu. Skrypt tworzy tylko jeden PCK. Najpierw zapisuje jego sumę SHA-256, następnie podpina sondę w miejsce skryptu diagnostycznego i oblicza oddzielną sumę kopii testowej. Uruchomienie nie korzysta z renderowania.

Wyniki są w `qa/e191/<numer próby>`. Analizę istniejących danych można powtórzyć przez `python game/qa/e191/assess.py qa/e191/<numer próby>`. Każda ocena zapisuje skrót skryptu w `result.json`.

## Kryteria

- Zebrane trójkąty widocznych MeshInstance3D i MultiMeshInstance3D przecinają prostopadłościan wokół działki. `scene` podaje ich liczbę i zakres wysokości. `all_meshes_including_adjacent_and_trim` obejmuje też sąsiednie ściany, obróbki i gzymsy. Nie należy dodawać ich powierzchni do powierzchni konstrukcji.
- Rzędne GUGiK są przeliczane względem bazy 199,04 m i odczytanego poziomu terenu. Każda z ośmiu ścian zewnętrznych oraz czterech ścian nadbudówki jest mierzona w jej płaszczyźnie. Dopuszczalny odstęp wierzchołków od płaszczyzny wynosi 3 mm. Pole projekcji poziomej głównego dachu pomija otwór pod nadbudówkę. Jej pokrycie jest sprawdzane oddzielnie. Pomiar sprawdza rzędne wszystkich narożników dachu z dokładnością 3 mm i kierunek trójkątów.
- Porównanie trójkątów przyciętych do docelowych wielokątów obejmuje różnicę pola do 0,006 m² na powierzchnię, nakładanie do 0,003 m² i zakrycie otworu do 0,003 m². Wymagane są 24 trójkąty ścian oraz 14 dachu w `E191_Envelope`.
- Z 285 pionowych promieni na siatce 279 leży w obrysie GUGiK. Wszystkie muszą trafić w dach należący do `E191_Solid`, do 4 mm od odpowiedniej powierzchni siatki. Każda ściana ma dziewięć promieni poziomych. Raport odróżnia pierwszy kontakt od pomiaru samego `E191_Solid`. Obca kolizja przed bryłą, brak trafienia i odchylenie punktu kontaktu z bryłą o 3 mm lub więcej skutkują niezaliczeniem.
- Wynik dotyczy E191 i geometrii jego obrysu. Nie rozstrzyga o wyglądzie materiałów, historycznej zgodności detali ani sąsiednich budynkach poza badanym obszarem.
