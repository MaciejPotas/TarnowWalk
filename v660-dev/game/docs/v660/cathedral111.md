# D719 - orientacja kruchty i dojście od wschodu

Punktem odniesienia jest gra W660C111, commit 605db58. Zdjęcia [kruchty](https://images.polskaniezwykla.pl/user/item/280908.jpg), [dojścia](https://visittarnow.com/images/zdjecia/Katedra2.jpg) oraz [całego południa](https://upload.wikimedia.org/wikipedia/commons/5/5e/Tarn%C3%B3w_-_Bazylika_katedralna_01.jpg) rozstrzygają orientację. Patrząc na półkolisty portal, mamy po prawej ścianę nawy. Od placu widać ostrołuk z figurą. Potwierdzone niezależnie przez B na podstawie zdjęć i obrysu. Dotychczasowy kadr D719-detail pokazuje południe, gdzie obecnie stoją stopnie i płycinowe drzwi.

Współrzędne w układzie świata gry, w metrach. Obrys parcels.json, wierzchołki od 80 do 83, wyznacza prawie metrowe cofnięcie. Środek otworu X=146,565 Z=-128,938. Lico węgarów X=147,555 Z=-129,048. Wektor na zewnątrz w płaszczyźnie XZ wynosi około (0,994, -0,112). Początek przyszłego ujęcia X=156,006 Y=9,537 Z=-129,999. Cel X=147,555 Y=10,689 Z=-129,048. Sprawdzić również ujęcia przesunięte o 0,48 m w obie strony i kadr całej ściany.

## Wynik próby z silnika

W 72 punktach odnaleziono grunt. Trzy linie o rozstawie 0,48 m, po 24 punkty od 1 do 12,5 m co 0,5 m. Oko na wysokości 1,63 m. Różnica wysokości sąsiednich próbek maksymalnie 1,84 cm. Brak przecięć pionowych od 0,39 do 1,95 m nad podłożem. Wszystkie 144 dolne promienie osiągnęły obrys we wnęce na warstwie kolizji 1. Na wysokości 5,43 m aż 69 z 72 promieni nie dało trafienia. Geometria kolizji nie potwierdza widoczności górnej części. To nie jest przejście kapsułą gracza ani ocena wizualna.

## Odtworzenie

Z katalogu v660-dev w bieżącym main. Skrypt tworzy tymczasową kopię modułów gry z obserwatorem fizyki podpiętym do testu startowego. Korzysta z tej samej bazy i usuwa kopię po próbie. Wymaga nowej ścieżki wynikowej. Plik cathedral111.json zachowuje wszystkie pomiary i można go ponownie sprawdzić bez silnika.

```powershell
python -B game/qa/cathedral_survey.py new-survey.json
python -B game/qa/cathedral_survey.py --replay game/docs/v660/cathedral111.json replay-survey.json
```

## Następna zmiana

Pozostawić ocenę FAIL. Z wydzielonego stanowiska GPU najpierw zebrać aktualny kadr wschodu. Rozdzielić południową wnękę i wschodnie wejście wraz z ich kolizjami. Sprawdzić zasłanianie przez importowaną siatkę i schody. Przy zmianie drzwi skontrolować trzy uskoki ceglanego łuku, kamienny cokół, brązowe skrzydła, relief i latarnię. Powtórzyć pomiar dojścia po dopasowaniu schodów, a każdą zmianę dopuszczalnej wysokości stopnia uzasadnić pomiarem. Odrębnie poprawić dolne okna nawy, wschodni szczyt i przypory. Dopiero po nowym renderze przekazać do odbioru.
