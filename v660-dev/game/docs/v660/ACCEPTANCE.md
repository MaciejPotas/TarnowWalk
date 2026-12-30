# Odbiór wersji 6.6.0

**Wydanie zablokowane.** Obowiązują warunki z sekcji 23 pliku GOAL.md. Wynik liczbowy jest wymagany dla każdego obiektu. Nie wolno zastępować brakującej decyzji samą oceną ani uśredniać wyników.

- Obie oceny budynku muszą osobno osiągnąć minimum określone w [sekcji 18](GOAL.md). Dla zabytków i dominant to 85, głównych ulic i placów 80, pozostałych budynków 75, a zapleczy 70. Do PASS wymagane jest potwierdzenie obiektu, adresu, źródła, kadru, geometrii, otoczenia i bieżącej wersji. Jednoznaczne identyfikatory zapleczy oraz dominant definiuje qa/building_policy.py. Wstępną klasyfikację pozostałych adresów oparto także na kandydatach OSM. Po zmianie klasy trzeba ponowić ocenę.
- Tylko dla zaplecza bez zdjęć dopuszcza się APPROXIMATE PASS. W arkuszu architektury podaj architecture_gate=APPROXIMATE, opis poszukiwań w photo_search, podstawę w reference_urls i evidence oraz ustalenia w footprint, height, roof i context. Oceniający opisuje dopasowanie do obrysu, wysokości, dachu i otoczenia. W decyzji muszą znaleźć się approximate=true, context_reviewed=true i reason. Nie przyznawaj punktów za sam brak materiału. Decyzja wymaga kompletu ujęć, podpisanych ocen, pozytywnej kontroli technicznej oraz poprawnych pomiarów jak przy zwykłym PASS.
- [Klasyfikacja i przeliczenie punktów](building_policy.csv) powstaje po wywołaniu python -B qa/building_policy.py. Wyniki historyczne do AT włącznie zachowują próg 80. Plik pokazuje wpływ nowych minimów na oceny z oznaczonej serii, bez zmiany jej decyzji.
- Dla każdego samochodu, deski i wszystkich pozycji graficznych z GOAL.md wymagane są ocena minimum 80 i pozytywna decyzja po obejrzeniu renderów.
- Przejście trasy nie potwierdza wierności ulicy. Asercja ruchu nie potwierdza wyglądu pojazdu. Dane z trybu bez wyświetlania są wyłącznie dowodem wykonania logiki.
- Brak danych, ujęcie zasłonięte przez inny budynek, błędy silnika lub niepełne testy wykluczają odbiór.
- Do zamknięcia potrzebne są kompletne wyniki z rozpakowanego eksportu, pełne porównanie zakresu mapy oraz niezależny końcowy przegląd. Zestawienie aktualnych wyników zawiera validation_results.json.

Dane wejściowe do raportu są oddzielone od narzędzi wykonawczych. Utrwalone decyzje walidatora pozostają wiążące do ponownego przeglądu.
