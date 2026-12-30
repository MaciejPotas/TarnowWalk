# Próby modeli, ulic i zieleni

[Procedura nadrzędna QA](../README.md). Testuj najmniejszy potrzebny fragment. Najpierw testy bez okna, potem lokalny podgląd detalu. Pełne miasto tylko do uzasadnionej integracji i odbioru. GPU wyłącznie przez qa/engine660.py --mode preview na dodatkowym prawym ekranie. Nigdy interactive. Jeden przebieg naraz. Poniższe polecenia stosuj tylko w zgodnym trybie.

Z katalogu roboczego z folderami `game` i `base` uruchom wybrany zestaw, podając nowy katalog wyników. `base` to paczka bazowa przyjmowana przez `game/build660.py`. Pierwszy przykład uruchamia tylko mikrotest modeli i przejazdy. Drugi dodaje próby przełączenia pory roku oraz zdjęcia kontrolne obrzeży.

```powershell
python game/qa/vehicles/run.py base qa/vehicles/proba01 models street
python game/qa/vehicles/run.py base qa/vehicles/proba02 groves
python game/qa/vehicles/east_overlap.py
```

Dostępne są też tryby `swit`, `north`, `east`, `west`, `south`, `trees`, `museum`. Brak nazwy trybu zleca całą serię po kolei. Każda sesja graficzna używa pełnego ekranu oraz najwyższego profilu. Sesje z tego samego pulpitu uruchamiaj kolejno, aby inna instancja nie przejęła aktywnej kamery. Skrypt tworzy tymczasową kopię kodu gry z kamerą kontrolną i osobny profil APPDATA. Zachowuje użyte pliki wykonywalne, dziennik silnika i obrazy. Dla ujęć dynamicznych zapisuje też parametry kamery, pozycje i telemetrię w `captures/telemetry.jsonl`.

## Interpretacja wyników

Poprawność zapisu obrazów nie rozstrzyga o zgodności z dokumentacją miasta. Oceniający sprawdza na oryginalnym kadrze widoczność obiektu, zasłonięcia, geometrię, głębię, proporcje, materiały i dopasowanie do zdjęcia. Brak przypisanej fotografii albo kamera wewnątrz muru pozostawiają obiekt bez potwierdzonej oceny. Po poprawce należy odświeżyć materiał z odpowiedniej wersji i ponownie skierować go do niezależnego audytu.

- `models` obejmuje indeksy samochodów 0 do 7 oraz obie strony deski. `street` rozszerza kontrolę o rzeczywiste położenie, skręt, toczenie, światła i kamerę kierowcy.
- `north`, `east`, `west`, `south` pokrywają pierzeje Rynku, boczne ulice i Pasaż Tertila. Dodatkowe kąty w `museum` obejmują wejście od Kapitulnej.
- `groves` bada fizyczne osadzenie pni, ściany budynku D9C6 oraz stan sezonowy zieleni i pojazdów. Obrazy porównawcze zaczynają się od `avenue_` lub `grove_`. Wartości 0, 1 i 2 odpowiadają latu, jesieni i zimie.
- `east_overlap.py` mierzy powierzchnię przecięcia pomiędzy każdą parą zarejestrowanych obrysów twLE. Dla 12 obrysów jest 66 par. Wspólna krawędź ma zerowe pole. Zakrycie okien przez sąsiedni balkon wymaga osobnego sprawdzenia na renderze.

## Pochodzenie geometrii

`groves.py`, `edge_trees.py`, `east_lots.py` i `south_parcels.py` zapisują reguły rejestracji punktów i szacowanych nasadzeń. Opis siatki, przyjęte rzędne i zasięg przybliżeń uzupełnia `game/docs/v660/east.md`. Dla dawnych drzew przy Krakowskiej skrypt `trees.gd` rozpoznaje osobno każdą część korony po dwóch sześciokątnych pierścieniach, dwunastu trójkątach boków i czterech trójkątach pokrywy. Nieprzypisane trójkąty zostają w oryginalnej siatce. Powtórzenie zmian w rozkładzie drzew wymaga ponownego pomiaru liczby rozpoznanych koron oraz oceny przy gruncie w każdej porze roku.

## Północne skrzydła i skwer

W zestawie `groves` prefiks `wing_` oznacza dziesięć kadrów DDC1 oraz D72A. Geometria GUGiK 1263 zachowuje wszystkie punkty obrysu, wysokość od podstawy i nachylenie obu pulpitowych dachów. Wysokość osadzenia wyznacza aktualna nawierzchnia przy środku obiektu. Wymiary otworów, kolor elewacji i wyposażenie bocznego dziedzińca to przybliżenia. Sprawdzenie zewnętrznych współrzędnych korzysta bezpośrednio z archiwum źródłowego.

```powershell
python game/qa/vehicles/check_wings.py ref/TarnowWalk/geodata/horizon.json.gz qa/vehicles/proba02/groves
```

Obrazy `lamps_` obejmują latarnię na Krakowskiej w trzech porach roku oraz po zmierzchu. Oprócz wyglądu oprawy trzeba sprawdzić, czy siatka, źródło światła i poświata są w tym samym miejscu. Seria `detail_` obejmuje żeliwne kraty wokół drzew, fontannę, panele ekspozycyjne przy popiersiu, wejścia do szkoły i kamienic oraz horyzont wzdłuż Mickiewicza. Kamery `park_` obejmują także dach i połączenie skrzydeł szkoły. Współrzędne sześciu uzupełniających obrysów `twGH` oraz metodę ich dopasowania do ortofotomapy zawiera `gold_lots.py`. Materiałami kontrolnymi są [Goldhammera 6](https://commons.wikimedia.org/wiki/File:Tarnow_kamienica_Goldhammera_6_1.jpg) oraz [pomnik Jana Szczepanika](https://commons.wikimedia.org/wiki/File:Jan_Szczepanik_memorial_Tarnow_Poland.jpg). Tekst na planszach i drobne ilustracje są autorskim opracowaniem. Pozycję fontanny, nasadzenia i linię dachów w głębi oszacowano na podstawie tych zdjęć i ortofotomap. Nie potwierdzono indywidualnych adresów `twGH03` do `twGH06`.


## Flota z zamrożonej paczki

```powershell
python game/qa/vehicles/fleet.py qa/exportL/unpacked qa/vehicles/fleetL
```

Skrypt kopiuje wskazany plik PCK i aplikację do nowego katalogu. Zgodność binarną potwierdza przez porównanie sum SHA-256 przed uruchomieniem. Integracja kamer w paczce jest aktywna tylko z opcjami `--qa660 --fleet-views`. Test wymaga pełnego ekranu i najwyższej jakości obrazu, sprawdza każdą zarejestrowaną próbkę i zapisuje sumy zdjęć w `fleet.json`.

Osiem aut ma po trzynaście ujęć na stanowiskach przewidzianych w grze i podczas jazdy. Ujęcia z dwóch stron obejmują rzeczywiste sąsiedztwo budynków i pozostałe pojazdy. Niektóre kierunki mogą być częściowo przesłonięte. Kamera `pilot` śledzi kierowcę przez boczną szybę. Kamera `driver` to widok z fotela w trakcie jazdy. Kierowca jest widoczny jedynie w zajętym pojeździe. W trybie pierwszoosobowym głowa zostaje ukryta, a ręce pozostają na kierownicy. Druga para kadrów przedstawia stan zaparkowanego pojazdu zimą. Osobne pięć zdjęć pokazuje deskorolkę w ruchu i podczas skoku.

Odbiór techniczny przewiduje 109 zdjęć i 72 kontrole obejmujące między innymi zmianę pór roku, kręcenie się kół, zmianę kamery, reflektory i ruch kierowcy. Wynik techniczny nie zastępuje niezależnej oceny wizualnej.

Opcjonalny przełącznik `--fleet-context` dodaje 36 kadrów w folderze `captures/context`. Obejmują one miejsca parkingowe 5 i 6 z góry, podwórze muzeum, bramę i kioski Świtu, trzy sąsiednie elewacje widoki oficyn przy Kapitulnej i placu Katedralnym oraz widoki wzdłuż ul. Goldhammera i Brodzińskiego. Te fotografie wymagają oddzielnej kontroli widoczności i oceny wizualnej.

Podwórze Rynek 20 i Kapitulna 9 tworzy jeden obiekt GUGiK D7CD, odpowiadający dwóm obrysom OSM 213811650 oraz 213811898. W modelu pozostały trzy połacie dachu frontowego, a skrzydło północne otrzymało sześć pozostałych połaci z `geodata/rynek/district.json`. Poziom styku dopasowano do rzędnej istniejącego dachu. Układ stolarki oficyny i jej kolory są przybliżone. Dojście do wejścia muzeum od ul. Kapitulnej zachowano od strony bramy naprzeciwko przejścia na Basztową.

Do dowodu hamowania służą próbki `brake_begin/car0` do `brake_begin/car7` bezpośrednio przed użyciem hamulca, zestawiane z próbkami odpowiadających im zdjęć `fleet/car0_brake` do `fleet/car7_brake`. Na stanowisku przy Świcie między zdjęciem z kokpitu a hamowaniem trwa jeszcze wyjazd spomiędzy sąsiedniego auta i kiosku.

Przekroje Pasażu Tertila można odtworzyć poleceniem `python game/qa/vehicles/passage_profile.py walls-all.jsonl profil.csv 7.6`. Wymagany jest eksport trójkątów danej kompilacji. Skrypt zapisuje próbki z obu stron co pięć centymetrów, od placu Kazimierza po wejście na Rynek. Dotyczy powierzchni widocznych. Przejazd i kolizje sprawdza się oddzielnie.
