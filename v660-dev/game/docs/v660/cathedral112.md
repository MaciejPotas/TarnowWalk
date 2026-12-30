# D719 - przebudowa kruchty i okien dolnej nawy

## Zakres zmian

W C111 drzwi, przeszklenie i schody odtworzono od strony placu. [Widok od południa](https://upload.wikimedia.org/wikipedia/commons/5/5e/Tarn%C3%B3w_-_Bazylika_katedralna_01.jpg) pokazuje tu ostrołuk z figurą. Na [zdjęciu wejścia](https://images.polskaniezwykla.pl/user/item/280908.jpg) i [widoku dojścia](https://visittarnow.com/images/zdjecia/Katedra2.jpg) ściana nawy znajduje się po prawej stronie kadru. Kierunek potwierdzają pomiary opisane w cathedral111.md.

- Ściana południowa ma teraz murowane wypełnienie z osobną kolizją, wnękę z kamienną figurą, kamienny postument i profilowane obramienie.
- Po stronie wschodniej para skrzydeł z brązu znajduje się między węgarami we wnęce wyznaczonej przez wierzchołki 80 do 83 obrysu. Dodano trzy uskoki półkolistego łuku, promienisty podział nad drzwiami, dekorację ceglaną, figurę, sterczyny, krzyż i latarnię.
- Trzy poziomy schodów mają taką samą bryłę widoczną i kolizyjną. Odległość mierzy się od środka wnęki w kierunku wschodnim. Do 1,90 m powierzchnia ma wysokość Y=8,10 m. Następne dwa stopnie o głębokości 36 cm schodzą po 15 cm do Y=7,80 m. Obok dolnego stopnia zmierzono w C111 powierzchnię placu na wysokości około 7,66 m.
- Cztery okna dolnej nawy mają węższe przeszklenia, prostsze podziały, ostrołukowe ościeża i osobne kamienne parapety.

## Kontrola

Z katalogu v660-dev/game uruchomić poniższe polecenia.

```powershell
python -B qa/check_scopes.py
python -B -m unittest discover -s qa -p test_cathedral_model.py
```

Osiem testów porównuje punkty modelu z obrysem, kierunek portalu z osią dojścia oraz stopnie z pomiarem gruntu C111. Sprawdzają także geometrię zwężeń pod ostrołukami, przestrzeń pod półkolistą archiwoltą i orientację wschodniego szczytu. Oba polecenia przeszły. Na nowym modelu powtórzyć pomiar w silniku. Stare kryterium maksymalnej zmiany wysokości 7,5 cm na odcinku 50 cm dotyczyło płaskiego dojścia. W granicach nowych stopni należy porównać wysokości z trzema znanymi poziomami. Poza nimi pozostawić wcześniejsze kryterium.

## Otwarta weryfikacja

Odbiór wizualny nadal otwarty. Zestawić D719-detail, D719-left i D719-right z poprzednią serią. Dodać ujęcia w osi od wschodu z odległości 9,5 oraz 5 m, widok od południa i widok wzdłuż nawy. Sprawdzić wystawanie starej stolarki spod nowych warstw wypełnienia oraz styk z gzymsem. Obejrzeć w ruchu wejście na stopnie i zejście z każdego boku.

Proporcje dekoracji i detale skrzydeł są szacunkowe. Płaskorzeźby są uproszczone, bez pełnej ikonografii. Zastosowano istniejący model figury kamiennej. Przypory przy apsydzie i pozostałe elewacje wymagają osobnego etapu.

## Druga iteracja po zdjęciach z pierwszego przebiegu

Na ujęciach D719-shrine i D719-detail pozostał fragment starego łuku i jasnej płyty przy śniegu. Dodano miejscowe usuwanie trójkątów dawnego południowego wejścia w obrębie nowego muru. W trybie --historic licznik TW_D719_RETIRED wskazuje skalę operacji. Pozycja, schody i bryły kolizyjne wschodniego dojścia pozostają bez zmian.

Na D719-door medaliony były powtarzalne. Według [zdjęcia brązowych drzwi](https://s.inyourpocket.com/gallery/tarnow/2020/08/Drzwi-od-strony-po%C5%82udniowej-ze-scenami-z-%C5%BCycia-Maryi.jpg) odtworzono sześć rzędów uproszczonych scen po każdej stronie, rozbiegające się promienie, środkową wić i uchwyty. Dodano inskrypcję po łuku, kartusz i napis z datą 14 IV 1972 zgodną z [kalendarium Biblioteki Tarnowskiej](https://dlibra.biblioteka.tarnow.pl/Content/692/KALENDARIUM%202017%20%28002%29.pdf?handler=pdf#page=16). W górnej części dodano ostrołukowe zamknięcia trzech wnęk.

Na D719-aisle szyby zlewały się ze szprosami. Rozjaśniono szkło i przesunięto ołowiane podziały przed tafle. Zwiększono wysunięcie przypór i zaprojektowano zwieńczenie w dziesięciu stopniach na krawędzi 76-75, od narożnika ku nawie. Sprawdzić sylwetę i osłonięcie dawnej geometrii na kolejnych renderach.
