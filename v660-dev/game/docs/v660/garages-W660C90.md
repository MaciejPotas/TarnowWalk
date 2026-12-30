# W660C90 - garaże na zapleczach

Trzy obiekty należą do klasy drugoplanowej w building_policy.py. Próg dla każdej z dwóch ocen wynosi 70/100. Poniższe rozpoznanie nie przyznaje punktów. Liczba, wygląd i kolor bram w grze są przybliżeniem. Model nie ma potwierdzenia fotograficznego dla tych szczegółów.

## Podwórze w rejonie Urszulańskiej

[Obrys 11FD](https://www.openstreetmap.org/way/221182863) ma sześć narożników. Ściana 2 ma 27,06 m. Model zachowuje plan i spadek istniejącego dachu z pomiaru, od 2,82 do 3,48 m. W dziewięciu polach są po trzy bramy dwuskrzydłowe, przeszklone i wentylowane. Podwórze dzieli ok. 38 m od osi Urszulańskiej.

Wcześniejszy przegląd w braki-architektura-sectorRest01AT.csv nie znalazł ujęcia tej ściany. Dodatkowe wyszukiwanie 30 grudnia 2026 po frazie „Tarnów Urszulańska garaże na podwórzu bramy garażowe” wskazało garaże przy Kochanowskiego. Nie stanowią podstawy rekonstrukcji. Do weryfikacji pozostają liczba bram i ich otwieranie.

## Podwórze w rejonie Krakowskiej i Narutowicza

[Obrys osm-1036392811](https://www.openstreetmap.org/way/1036392811) ma dziesięć punktów. Ściany 2 i 3 mierzą 16,39 i 8,46 m. Zachowano załamanie ściany i podział na pięć i trzy bramy. Model ma jedną kondygnację, szacowaną wysokość 3,13 m i płaskie przekrycie. Odległość od osi Krakowskiej wynosi ok. 42 m.

Wcześniejszy przegląd w braki-architektura-sectorRest01AT.csv nie potwierdził wyglądu wjazdu. Dodatkowe wyszukiwanie 30 grudnia 2026 po frazie „garaże Tarnów Krakowska Narutowicza garaż” wskazało dom przy Starowolskiego. Brakuje zdjęcia potwierdzającego liczbę segmentów po obu stronach załamania.

## Podwórze w rejonie Kaczkowskiego

[Obrys osm-1034298929](https://www.openstreetmap.org/way/1034298929) ma pięć punktów. Ściana 4 ma 6,14 m. W dwóch polach są brama dwuskrzydłowa i brama wentylowana. Model ma jedną kondygnację, szacowaną wysokość 3,13 m i płaskie przekrycie. Odległość od osi Kaczkowskiego wynosi ok. 21 m.

Wcześniejszy przegląd w braki-architektura-sectorRest01AT.csv nie potwierdził strony z bramami. Dodatkowe wyszukiwanie 30 grudnia 2026 po frazie „Tarnów Karola Kaczkowskiego garaż w podwórzu brama” dało ogólne ogłoszenie bez możliwości powiązania fotografii z tym obrysem.

## Dowody

Współrzędne i wysokości pochodzą z west_fill.json. Odległości dotyczą środka obrysu i najbliższego odcinka nazwanej ulicy z ways.json. Weryfikacja qa/test_service_garages.py W660C90 sprawdza zamki, uchwyty, zawiasy, otwory wentylacyjne i przeszklenia na podstawie instancji w grze. Wynik w garages-W660C90.json wiąże pomiary z plikiem PCK oraz 15 ujęciami. Kadry znajdują się w ../qa/yardW660C90/views pod identyfikatorami obiektów.
