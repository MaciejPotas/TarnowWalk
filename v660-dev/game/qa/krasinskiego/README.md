# Krasińskiego 4, E193

[Procedura nadrzędna QA](../README.md). Testuj najmniejszy potrzebny fragment. Najpierw testy bez okna, potem lokalny podgląd detalu. Pełne miasto tylko do uzasadnionej integracji i odbioru. GPU wyłącznie przez qa/engine660.py --mode preview na dodatkowym prawym ekranie. Nigdy interactive. Jeden przebieg naraz. Poniższe polecenia stosuj tylko w zgodnym trybie.

Samodzielny pomiar wysokości terenu, podparcia i odsłonięcia elewacji. Dane obrysu pochodzą z rekordu `ID-1263-289CB8DD-E193-049C-E053-CC2BA8C00B14` w `ref/kr650.json`. Trzy ściany mają 38,041 m od wschodu, 11,136 m od południa i 38,158 m od zachodu. Wybrano je na podstawie wierzchołków GUGiK i odwrócono znak drugiej współrzędnej poziomej przy przejściu do układu Godota.

## Uruchomienie

Z katalogu TW660 uruchom na wyłączność po zwolnieniu `qa/frontage/bin`. Podaj niezależnie zatwierdzoną sumę SHA-256 badanego pliku `run/TarnowWalk.pck`. Skrypt porównuje sumę oryginału i kopii. W jednej tymczasowej kopii wstawia własny wpis `v660/probe.gd`, sprawdza jego paczkę przed i po pomiarze, po czym zwalnia miejsce. Wykorzystuje istniejący eksport bez kompilacji. Silnik działa w trybie headless.

```powershell
python -B game/qa/krasinskiego/run.py $sha256
python -B game/qa/krasinskiego/assess.py $katalog $sha256
python -B game/qa/krasinskiego/test_assess.py $katalog $sha256
```

Pierwsze wywołanie zapisuje wyniki w `qa/krasinskiego/<czas>`. Kolejne dwa używają wyłącznie zapisanych danych. Kod 0 oznacza zaliczenie badanych warunków. W razie niepowodzenia sprawdź `assessment.json`, `engine.log` i `console.log`. Ocena odtwarza plan ze źródła i porównuje go z zapisanym `source.json`. Dostępne są również sumy kontrolne w `manifest.json` i pomiary `scene.json`.

## Kryteria

- Rzędna podstawy ścian wynosi 203,000 m n.p.m. Po odjęciu 214,676 m daje Y = −11,676 m. Poziom chodnika jest osobnym parametrem. Raport pokazuje liczność w nominalnym zakresie od −11,4 do −11,2 m oraz w zakresie technicznym od −11,4 m do −11,112 m, uwzględniającym styk z ulicą przy południowym narożniku. Tolerancja pomiarowa wynosi 2 mm. `nominal_all` i `in_range` dotyczą pierwszego zakresu, `ok` i `within_road_limit` drugiego.
- Na 177 przekrojach co najwyżej 0,5 m badane są trzy odległości od obrysu (0,396 m, 0,759 m i 1,327 m). W każdym z 531 punktów próbnik przecina trójkąty widocznej siatki Public i odpytuje fizykę po wczytaniu świata. Porównuje rzeczywistą wysokość kolizji z trójkątem, identyfikuje bryły nad nim i sprawdza położenie względem poziomu odniesienia. Wyłączenie wcześniej trafionego ciała dotyczy tylko kolejnego promienia. Pomiary pod wejściami zachowują pierwszy kontakt i niżej położony grunt.
- Dwa południowe promienie przy głębokości 1,327 m przecinają stary chodnik. Próbnik v2 mierzy również trójkąty widocznych siatek `Krakowska/ground650650_*` i `sidewalk650_*`. Wymaga zgodności starego chodnika z jego własną kolizją i z Public w granicach 2 mm. Oba punkty muszą zachować oryginalną wysokość zmierzoną w AC1 (−11,214909 i −11,207657 m). Dodatkowe 55 pomiarów obejmuje odcinek przy północno-wschodniej dobudówce do 3,257 m od ściany. Te punkty są raportowane osobno.
- Dla każdej elewacji sprawdzane są oba trójkąty lica ściany i ciągłego cokołu. Dwa poziomy poziomych promieni na przekrój dają 354 kontrole kolizji. Raport porównuje projektową górną krawędź lica z rzędnymi obu końców ściany GUGiK. To informacja o różnicy względem źródła, bez oceny całego dachu.
- Oczekiwane są 123 okna w pięciu rzędach. Na wschodzie po 12 na kondygnację, na południu po jednym. Na zachodzie są dwa portale zamiast okien parteru, stąd 10 dolnych okien i po 12 powyżej. Weryfikowane są po dwa trójkąty przedniej powierzchni każdej ramy i fizyczne zamknięcie ściany na jej osi. Dla parteru 69 pomiarów obejmuje oba ościeża i środek pod każdym parapetem. Oba zachodnie wejścia mają osobny pomiar progu, stopnia i dojścia.
- `test_assess.py` wprowadza 19 pojedynczych usterek w kopiach w pamięci, w tym przesunięcie terenu i kolizji o 5 m równocześnie, ubytek ramy, przesunięcie progu oraz rozbieżność kolizji z siatką. Wymaga poprawnego zapisu bazowego i zgodności sum.

Pomiary próbkowane nie dowodzą ciągłości wszystkich powierzchni między stacjami. Test nie obejmuje pełnego obwodu północnej dobudówki, ruchu postaci, zgodności fotograficznej ani widoczności obiektów z odległego punktu obserwacji.
