# Wałowa 27 i 29, iteracja 112

Podstawą są obrysy, adresy i źródła z [opisu zabudowy](walowa27.md). Zmiany dotyczą sześciu dotychczasowych odcinków D648 i DBAB. Zachowano dachy, obrys kolizji, położenie progów oraz osie otworów.

## DBAB, narożnik przy Rybnej

[Zdjęcie od ulicy Rybnej](https://dynamic-media-cdn.tripadvisor.com/media/photo-o/28/b3/bd/c7/caption.jpg?h=1200&s=1&w=1200) pokazuje pionowe żłobienia na parterze i dwa zaślepione pola w obramieniach na piętrach. W modelu tę oś wypełnia ryflowana okładzina. Przy narożniku widać dwie małe tabliczki bez przypisanej treści. Kartusz ma profilowaną obręcz, boczne woluty, wstęgi i zwieńczenie. Brak danych do potwierdzenia wzoru wewnątrz medalionu.

[Zdjęcie Radia Kraków](https://www.radiokrakow.pl/data/article/3710972/3bb4a74ede7aae1110fb7b2236943d02bez-nazwy-5.jpg) posłużyło do oceny skali i położenia brązu. Uproszczona, nieruchoma figura ma asymetryczny układ nóg, mniejszą głowę i złożony arkusz. Usunięto cokół pod stopami. Model nie odwzorowuje rysów twarzy ani inskrypcji.

## D648, skrzydło przy Bastei

Na podstawie [fragmentu elewacji na zdjęciu BWA](https://bwa.tarnow.pl/uploads/site/filemanager/zwiedzanie/mca/Wa%C5%82owa%2025%20fot.%20Przemys%C5%82aw%20Sroka.webp) wprowadzono ciemniejszy cokół. Jego odcinki dostosowano do rzędnych terenu co około 46 cm. Parapety siedmiu okien podniesiono nad cokół, zachowując poziom nadproży. Pełny widok fasady od Wałowej pozostaje do potwierdzenia.

## Witryny i kontrola

Dziewięć okien wystawowych otrzymało autorskie aranżacje za szkłem. W Grandzie widać stolik z filiżankami, lampy i ladę. W Gry i Karty ustawiono szachownicę, karty i kostki. Sesil ma manekiny z odmiennymi strojami, a Żabka półki z butelkami, puszkami i opakowaniami. Asortyment, podziały szkła i oświetlenie są przybliżeniem. Detale zanikają po 48 m. Zielona markiza widoczna w dawnym DBAB-left znajduje się przed kamerą po drugiej stronie ulicy. Zalecono zmianę punktu obserwacji w raporcie [historic_review](historic_review.md).

Testy `qa/test_walowa27.py` i `qa/test_walowa112.py` obejmują obrys, rytm osi, rozstaw wejść i witryn oraz prześwit między cokołem i parapetami na pochyłym chodniku. Do sprawdzenia wizualnego służą kadry D648-right, historic-D648-store, historic-DBAB-walowa, historic-DBAB-rybna i DBAB-left.
