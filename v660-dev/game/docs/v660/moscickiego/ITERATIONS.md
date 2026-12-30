# Dziennik prób Mościckiego

## MOS-001 • 60ebc65

Pomiary bazowe i granice opisuje [metryka](REFERENCES.md). Odcinek od Nowego Światu do ul. Krasińskiego ma priorytet. Dalej sektory 2–7 kończą się na węzłach X −612, −819, −1154, −1475, −1797 i przy obu wlotach Hodowlanej. 221 kandydatów, w tym 83 rozpoznane w starych danych. Po dopasowaniu BDOT10k i OSM 204 mają liczbę kondygnacji.

## MOS-002 • 4ba15f4

Próbnik mosjoin buduje cztery bryły przy X −880, moswest pięć przy Hodowlanej. Każdy osobno na lokalnych kaflach. Zastosowano wspólną kolejkę preview z prawym oknem. Niezależny audyt pierwszych 7 kadrów mos-join1 i mos-west1 wykazał brak torów, zachodniego wylotu i niewystarczający test granicy. Seria mos-join2 po naprawie ma 17 punktów fizyki na osi i chodnikach, 3 kadry w 4,758 s. Mos-west2, mos-west3 i mos-west4 korygują wloty, oznakowanie, przejazd i artefakty w śniegu. Ostatnie 4 ujęcia do 7,903 s i 22 pomiary. Recenzent potwierdził szew, do poprawy prześwit słupa przystanku, skrajnia przejazdu, wyspa i oznakowanie. Nie ma odbioru.

Kontrola NumPy obejmuje 3605 próbek, min. zapas na osi 2,317 m, maks. spadek 14,72% w istniejącej części. Zachowano oryginalną bazę terenu i osobne poprawki. Szacowane nachylenie pochodzi z otoczenia budynków, wymagany NMT. D6AD jest istniejącą bryłą, dane GML w shells.json służą tylko lokalnej próbie. DC72 należy do panoramy. 109 nowych brył LoD2 to etap pomiaru ścian i dachów, nie odbiór elewacji.

349 testów QA. Integracja Windows headless mos002, 75 startów i 23 455 węzłów przed zmianami podglądu. Po TW_START END błąd material_get_instance_shader_parameters w sterowniku dummy. Próba niezaliczona jako całość.

## MOS-003 • początek ulicy

Prywatne próby w v660-dev/qa/spot. Recenzent audyt. Pierwsze zdjęcie i długość procesu w sekundach. Osiem ujęć w mos-9b, po siedem w pozostałych. Podejście na osi mierzone w odległościach 0,45, 0,85 i 1,3 m, z kontrolą trafienia w collider drzwi. Kolejność kategorii zgodna z rubryką MOS.

|Próba|Obiekt|Pierwsze / proces|Ocena|Wynik|
|---|---|---|---|---|
|mos-9a|D6AD|8,566 / 9,725|75 (19/15/12/8/7/6/3/2/3)|REWORK. Cokół przecinał drzwi. Poprawić płyciny, rury i fryz.|
|mos-9b|D6AD|5,765 / 6,745|80 (19/16/13/8/8/7/3/2/4)|LOCAL_ACCEPTED. Usunięta kolizja wizualna, podejście 6,45 mm. Do integracji herb, skrzynki i sąsiedztwo.|
|mos-7a|D7D7|8,266 / 10,054|73 (17/15/12/8/7/6/3/2/3)|REWORK. Fałszywe czwarte piętro i boczne drzwi, zanik cokołu. Podejście 11,84 mm.|
|mos-10a|E0D3|5,494 / 6,462|70 (17/14/11/7/7/7/3/2/2)|REWORK. Boczne okna, przeszklony szczyt, styk dachu, oznakowanie i kolizja szyb. Podejście 7,32 mm.|

## MOS-004 i MOS-005 • ponowna kontrola lokalna

Włączono 8357750 z main, zachowując obie grupy próbników. 351 testów Python OK. Na tych samych kadrach z dodatkowymi detalami i osobną grupą sąsiadów sprawdzono 31 obrazów. PCK d9189554. Audytor audyt.

|Próba|Obiekt|Pierwsze / proces|Ocena|Wynik|
|---|---|---|---|---|
|mos-9c|D6AD|6,384 / 7,189|82 (19/16/13/8/8/7/4/3/4)|LOCAL_ACCEPTED. Tarcza i skrzynki poprawione. Sprawdzić ogród, lunetę, treść tablicy i migotanie.|
|mos-7b|D7D7|6,001 / 6,778|82 (19/16/13/9/8/7/3/3/4)|LOCAL_ACCEPTED. Skasowano dodatkową kondygnację, drzwi i okna szczytowe. Do kontroli skrajna krata, antena, rury i schodki na cokole.|
|mos-10b|E0D3|8,719 / 9,709|78 (19/16/11/8/8/7/3/3/3)|REWORK. Przesunięty szczyt i wejście, podział 4+7, fizyczne osłony szyb, boczne ściany, tablice. Dolny napis wychodzi poza ramkę.|
|mos-block1|D7D6, D7D7, D6AD, E0D3|5,411 / 6,217|bez oceny|Siedem kadrów. Sprawdzić sąsiadujące rury na styku pałacu i nr 7, pięć próbek jezdni nie obejmuje progów.|

## MOS-006 • NMT, Hodowlana i nr 10

Wprowadzono wysokości NMT, dwie różne szerokości jezdni Hodowlanej i oddzielny przejazd rowerowy. Próbnik sprawdza także liczby próbek fizyki w obu logach i odrzuca utratę potwierdzenia progu. 351 testów Python OK. Mos-west5 ma 71 próbek i pięć kadrów w 6,692 s, mos-join3 ma 17 i trzy w 6,697 s. Mos-10c ma dziewięć kadrów w 7,885 s. Dolna tablica mieści tekst, poprawiono godła, wymiary, wykończenie ścian i ostatni segment poręczy. Oczekuje na audyt.
