# Tarnów Walk 3D 6.6.0
# City Expansion, Graphics, Vehicles & Skateboarding

## 1. GŁÓWNY CEL

Kontynuuj rozwój istniejącego projektu Tarnów Walk 3D.

Jedyną gałęzią roboczą i docelową projektu jest `main` w `MaciejPotas/TarnowWalk`.
Zaczynaj od aktualnego zdalnego `main` i zapisuj zweryfikowane zmiany bezpośrednio na `main`.
Przed publikacją sprawdź, czy zdalny `main` nie zmienił się w trakcie pracy. Uwzględnij równoległe zmiany i zachowaj lokalne pliki robocze. Nie używaj force push.

Docelowa wersja to 6.6.0.

Główne cele aktualizacji:

1. Znacząca poprawa grafiki całej dostępnej części miasta.
2. Zastąpienie uproszczonych i przypadkowych modeli budynków
   ich rzeczywistymi odpowiednikami.
3. Uzupełnienie brakującej zabudowy.
4. Rozbudowa miasta o cały obszar zaznaczony na załączonej mapie.
5. Przygotowanie znacznie bardziej realistycznych samochodów.
6. Implementacja możliwości prowadzenia samochodu.
7. Implementacja możliwości jazdy na deskorolce.
8. Automatyczna weryfikacja wszystkich wykonanych zmian.
9. Niezależna walidacja jakości wizualnej, architektonicznej,
   technicznej i funkcjonalnej.

Zachowaj dotychczasowe funkcjonalności gry, istniejące lokalizacje,
zimową scenerię, możliwość spacerowania oraz dostępne ustawienia
graficzne.

Nie rozpoczynaj projektu od początku.

Możesz przebudować istniejące rozwiązania, jeżeli ograniczają
możliwość osiągnięcia wymaganej jakości.


## 2. TRYB PRACY AUTONOMICZNEJ

Traktuj zadanie jako długoterminowy cel realizowany autonomicznie.

Jeżeli środowisko udostępnia mechanizm Goals, wykorzystaj go.

Pracuj do momentu spełnienia wszystkich warunków Definition of Done.

Nie oczekuj zatwierdzenia kolejnych etapów przez użytkownika.

Nie pytaj, czy kontynuować.

Nie zatrzymuj się po:

- analizie projektu,
- przygotowaniu planu,
- implementacji pojedynczej funkcjonalności,
- ukończeniu jednego budynku,
- ukończeniu jednej ulicy,
- wykonaniu review,
- wygenerowaniu renderów,
- przygotowaniu checkpointu,
- wykonaniu commita,
- przygotowaniu kolejnej wersji WIP,
- przygotowaniu częściowego buildu.

Każdy negatywny rezultat walidacji automatycznie uruchamia
kolejną iterację implementacji.

Nie ustalaj maksymalnej liczby iteracji.

Samodzielnie wybieraj kolejne zadania z kolejki.

Regularnie raportuj postępy, ale po przekazaniu informacji
automatycznie kontynuuj pracę.


## 3. ORGANIZACJA PRACY AGENTÓW

Wykorzystaj rzeczywistych, niezależnych subagentów.

Organizuj pracę równolegle tam, gdzie jest to możliwe.

Jeżeli liczba dostępnych subagentów jest ograniczona,
realizuj role etapami.


### AGENT A - PROJECT ORCHESTRATOR

Agent nadrzędny odpowiedzialny za:

- zarządzanie całym projektem,
- utrzymywanie głównego celu,
- organizację pracy subagentów,
- zarządzanie kolejką budynków i funkcjonalności,
- kontrolowanie postępów,
- integrację zmian,
- kontrolowanie regresji,
- automatyczne uruchamianie kolejnych iteracji,
- pilnowanie warunków zakończenia.

Agent nadrzędny nie może samodzielnie anulować negatywnej
decyzji niezależnego walidatora.


### AGENT B - CITY RECONSTRUCTION SPECIALIST

Odpowiada za:

- analizę rzeczywistej topografii Tarnowa,
- analizę zdjęć satelitarnych,
- analizę dostępnych fotografii ulic,
- identyfikację budynków,
- rekonstrukcję architektury,
- odwzorowanie ulic, placów i skrzyżowań,
- uzupełnianie brakujących fragmentów miasta.


### AGENT C - GRAPHICS & ENVIRONMENT ARTIST

Odpowiada za:

- jakość modeli 3D,
- materiały PBR,
- oświetlenie,
- atmosferę,
- śnieg,
- nawierzchnie,
- roślinność,
- detale miejskie,
- realizm wizualny,
- optymalizację grafiki.


### AGENT D - VEHICLES & GAMEPLAY DEVELOPER

Odpowiada za:

- modele samochodów,
- fizykę pojazdów,
- prowadzenie samochodu,
- jazdę na deskorolce,
- sterowanie,
- kamery,
- interakcje,
- kolizje,
- integrację mechanik z istniejącą grą.


### AGENT E - INDEPENDENT ARCHITECTURE VALIDATOR

Niezależnie porównuje każdy budynek z rzeczywistym Tarnowem.

Weryfikuje:

- lokalizację,
- proporcje,
- kształt,
- wysokość,
- liczbę kondygnacji,
- układ okien,
- elewację,
- dach,
- charakterystyczne detale,
- zgodność z sąsiednimi budynkami,
- kompletność zabudowy.


### AGENT F - INDEPENDENT VISUAL VALIDATOR

Ocenia rzeczywiste rendery pochodzące z uruchomionej gry.

Porównuje rezultaty z fotografiami rzeczywistych lokalizacji
oraz zaakceptowanym wcześniej wzorcem graficznym.

Nie przyznaje punktów za sam fakt wykonania implementacji.

Ocenia wyłącznie widoczny rezultat.


### AGENT G - INDEPENDENT GAMEPLAY & QA VALIDATOR

Odpowiada za automatyczne testowanie rzeczywistej gry.

Weryfikuje:

- możliwość spacerowania,
- możliwość prowadzenia samochodu,
- możliwość jazdy na deskorolce,
- fizykę,
- kolizje,
- sterowanie,
- działanie kamer,
- dostępność tras,
- stabilność,
- regresje,
- działanie wyeksportowanej gry.

Walidatorzy nie mogą samodzielnie implementować zmian,
które następnie akceptują.

Każdy walidator ma prawo odrzucić rezultat.

Jeżeli środowisko uniemożliwia uruchomienie niezależnych
subagentów, ujawnij ograniczenie i kontynuuj wszystkie
pozostałe dostępne prace. Nie przedstawiaj własnej oceny
jako niezależnej walidacji.


## 4. ROZBUDOWA OBSZARU MIASTA

Do zadania załączona została mapa satelitarna przedstawiająca
kolejną część Tarnowa.

Mapa określa wymagany obszar implementacji.

Przeanalizuj cały widoczny obszar mapy, również jej krawędzie.

Zidentyfikuj i odwzoruj między innymi:

- Rynek w Tarnowie,
- Ratusz,
- wszystkie pierzeje Rynku,
- Bazylikę Katedralną,
- Plac Katedralny,
- ulicę Kapitulną,
- ulicę Żydowską,
- ulicę Szeroką,
- ulicę Zakątną,
- ulicę Bernardyńską,
- ulicę Targową,
- Targowisko Miejskie Burek,
- widoczne fragmenty ulicy Wałowej,
- widoczne fragmenty ulicy Franciszkańskiej,
- widoczne fragmenty ulicy Przesmyk,
- wszystkie pozostałe widoczne ulice,
- przejścia pomiędzy kamienicami,
- dostępne zaułki,
- skrzyżowania,
- place,
- istniejące połączenia z dotychczasowym obszarem gry.

Powyższa lista jest pomocnicza.

Ostateczny zakres wynika z całego załączonego obrazu.

Nie ograniczaj implementacji do wymienionych nazw ulic.

Nie wykonuj wyłącznie głównych atrakcji turystycznych.

Odwzoruj pełną tkankę miejską wewnątrz zdefiniowanego obszaru.

Uwzględnij również niewielki margines zabudowy poza jego
granicami, aby podczas spaceru nie było widać nagłego
zakończenia świata.


## 5. SYSTEMATYCZNA INWENTARYZACJA MIASTA

Przed rozpoczęciem właściwej rozbudowy przygotuj trwałą
inwentaryzację całego obszaru.

Wykorzystaj dostępne legalne źródła:

- OpenStreetMap,
- dostępne dane GIS,
- fotografie satelitarne,
- publicznie dostępne fotografie ulic,
- dostępne widoki uliczne,
- fotografie archiwalne i współczesne,
- dokumentację zabytków,
- fotografie lokalnych obiektów.

Przestrzegaj licencji wykorzystywanych materiałów.

Dla każdego budynku przygotuj indywidualny rekord zawierający:

- unikalny identyfikator,
- adres, jeżeli jest dostępny,
- współrzędne,
- obrys,
- orientację,
- liczbę kondygnacji,
- przybliżoną wysokość,
- typ dachu,
- charakterystykę elewacji,
- źródła referencyjne,
- status implementacji,
- status walidacji,
- aktualną ocenę,
- listę nierozwiązanych problemów.

Utwórz rejestr:

docs/v660/building_inventory.csv

Przygotuj również wizualną mapę pokrycia obszaru.

Każdy budynek powinien mieć oznaczony status:

- NOT STARTED
- RESEARCH
- IN PROGRESS
- READY FOR REVIEW
- REJECTED
- PASS
- APPROXIMATE PASS (tylko zatwierdzona rekonstrukcja drugoplanowa)
- NOT VERIFIED

Automatycznie wykrywaj brakujące budynki, luki w pierzejach
i niezaimplementowane fragmenty ulic.

Nie usuwaj trudnych obiektów z inwentaryzacji w celu
poprawienia statystyk ukończenia.


## 6. REKONSTRUKCJA ISTNIEJĄCYCH BUDYNKÓW

Przeprowadź ponowny audyt wszystkich budynków
zaimplementowanych w dotychczasowej wersji gry.

Nie zakładaj, że istniejący model jest poprawny,
ponieważ został wcześniej oznaczony jako ukończony.

Szczególną uwagę zwróć na:

- przypadkowe budynki,
- generyczne kamienice,
- placeholdery,
- uproszczone bryły,
- powtarzalne fasady,
- błędne wysokości,
- nieprawidłowe dachy,
- brakujące detale,
- brakujące budynki,
- niewłaściwą skalę obiektów,
- błędne położenie ulic.


### 6.1. Dom Handlowy Świt

Obecny model Domu Handlowego Świt nie odpowiada
rzeczywistemu budynkowi.

Potraktuj ten obiekt jako obowiązkową rekonstrukcję od podstaw.

Odnajdź aktualne fotografie rzeczywistego Domu Handlowego Świt
w Tarnowie z kilku perspektyw.

Przeanalizuj:

- rzeczywistą bryłę,
- proporcje,
- wysokość,
- charakterystyczną architekturę,
- podziały elewacji,
- przeszklenia,
- wejścia,
- oznaczenia,
- materiały,
- kolorystykę,
- relację z otaczającą zabudową.

Przygotuj indywidualny model tego budynku.

Wykonaj porównanie fotografii referencyjnych z renderami gry
z możliwie zbliżonych pozycji kamery.

Dom Handlowy Świt nie może uzyskać PASS,
jeżeli pozostaje generycznym budynkiem przypominającym
rzeczywisty obiekt wyłącznie lokalizacją.


## 7. OBOWIĄZKOWA METODA PRACY NAD BUDYNKAMI

Pracuj systematycznie.

Ulica po ulicy.
Pierzeja po pierzei.
Kamienica po kamienicy.
Budynek po budynku.

Dla każdego obiektu wykonuj następującą pętlę:

1. Zidentyfikuj rzeczywisty budynek.
2. Znajdź fotografie referencyjne.
3. Przeanalizuj charakterystyczne cechy.
4. Porównaj je z aktualnym modelem.
5. Przebuduj lub popraw model.
6. Zaimplementuj materiały i detale.
7. Uruchom grę.
8. Wykonaj rendery z kilku perspektyw.
9. Przekaż rezultat niezależnemu walidatorowi.
10. Odczytaj ocenę i listę problemów.
11. Popraw wykryte problemy.
12. Ponownie wykonaj rendery i walidację.

Jeżeli budynek uzyska PASS, automatycznie przejdź
do kolejnego obiektu.

Jeżeli budynek nie uzyska PASS, kontynuuj poprawki.

Jeżeli chwilowo brakuje materiałów referencyjnych,
sprawdź, czy obiekt kwalifikuje się do rekonstrukcji przybliżonej
według sekcji 18. Dla pozostałych obiektów
zapisz problem i przejdź do kolejnego dostępnego zadania,
a następnie wróć do nierozwiązanego obiektu.

Nie zatrzymuj całego projektu na jednym budynku.

Nie przyznawaj PASS obiektom, których nie udało się
rzeczywiście zweryfikować.


## 8. POPRAWA GRAFIKI

Kontynuuj wcześniejsze prace nad fotorealizmem.

Wykorzystaj zaakceptowany wcześniej obraz:

Blue Hour Café Tram in Tarnów.png

Wariant 2 pozostaje wzorcem jakości artystycznej,
oświetlenia i atmosfery zimowego zmierzchu.

Rozszerz wypracowany standard graficzny na cały obszar gry.

Popraw między innymi:

- przestrzenną geometrię fasad,
- materiały PBR,
- gzymsy, parapety i obramowania,
- witryny sklepowe,
- szyby i odbicia,
- wnętrza,
- dachy i kominy,
- instalacje zewnętrzne,
- oświetlenie uliczne,
- cienie kontaktowe,
- global illumination,
- naturalne światło odbite,
- śnieg,
- mokry bruk,
- asfalt,
- chodniki,
- krawężniki,
- przejścia dla pieszych,
- studzienki kanalizacyjne,
- oznakowanie,
- drzewa,
- ławki,
- kosze,
- elementy małej architektury,
- naturalne zabrudzenia i ślady użytkowania.

Eliminuj wygląd proceduralnie generowanego miasta.

Unikaj powtarzalności tekstur i modeli.

Każda lokalizacja powinna mieć własny charakter.

Sprawdzaj wygląd obiektów z poziomu przechodnia,
kierowcy samochodu oraz osoby jadącej na deskorolce.


## 9. NOWE MODELE SAMOCHODÓW

Przeprowadź audyt wszystkich obecnych modeli samochodów.

Zastąp uproszczone modele znacznie bardziej realistycznymi
pojazdami 3D.

Przygotuj minimum 8 wyraźnie różnych modeli samochodów.

Uwzględnij między innymi:

- mały samochód miejski,
- hatchback,
- sedan,
- kombi,
- SUV,
- samochód dostawczy,
- starszy samochód osobowy,
- nowoczesny samochód osobowy.

Wykorzystaj wysokiej jakości dostępne legalnie modele 3D
lub przygotuj własne.

Nie ograniczaj różnorodności do zmiany koloru tego samego modelu.

Każdy samochód powinien posiadać:

- prawidłowe proporcje,
- przestrzenną karoserię,
- zaokrąglone powierzchnie,
- realistyczne szyby,
- lusterka,
- reflektory,
- tylne lampy,
- felgi,
- opony,
- nadkola,
- klamki,
- zderzaki,
- tablice rejestracyjne z fikcyjnymi numerami,
- podstawowe wyposażenie wnętrza,
- realistyczny lakier,
- materiały metaliczne,
- zróżnicowaną chropowatość,
- subtelne zabrudzenia,
- naturalną obecność śniegu na zaparkowanych pojazdach.

Przygotuj odpowiednie poziomy szczegółowości LOD.

Rozmieść samochody w naturalnych miejscach parkingowych.

Unikaj:

- przenikania pojazdów przez budynki,
- unoszenia się nad nawierzchnią,
- zapadania się w nawierzchnię,
- identycznego ustawienia wszystkich pojazdów,
- blokowania przejść,
- przypadkowego parkowania na środku ulicy.

Wszystkie modele samochodów muszą przejść
niezależną walidację wizualną.


## 10. MOŻLIWOŚĆ JAZDY SAMOCHODEM

Zaimplementuj pełną, interaktywną możliwość
prowadzenia samochodu.

Gracz powinien móc:

- podejść do dostępnego samochodu,
- otrzymać informację o możliwości wejścia,
- wsiąść do samochodu,
- uruchomić jazdę,
- przyspieszać,
- hamować,
- skręcać,
- cofać,
- używać hamulca ręcznego,
- włączać i wyłączać światła,
- zmieniać kamerę,
- zatrzymać pojazd,
- wysiąść,
- kontynuować spacer.

Zaimplementuj minimum trzy różne modele dostępne
do prowadzenia.

Docelowo umożliwiaj prowadzenie wszystkich przygotowanych
typów samochodów, jeżeli jest to technicznie możliwe.


### 10.1. Fizyka samochodu

Zaimplementuj:

- realistyczne przyspieszenie,
- bezwładność,
- stopniowe hamowanie,
- zależność skrętu od prędkości,
- obrót kół,
- skręt przednich kół,
- pracę zawieszenia,
- kontakt kół z nawierzchnią,
- wpływ nierówności,
- reakcję na krawężniki,
- różnice przyczepności na śniegu, asfalcie i bruku,
- kolizje z otoczeniem.

Samochód nie może zachowywać się jak przesuwana
po mapie sztywna bryła.

Priorytetem jest naturalne i przyjemne prowadzenie pojazdu
podczas eksploracji miasta.


### 10.2. Kamery samochodowe

Zaimplementuj:

- kamerę trzecioosobową za samochodem,
- kamerę z wnętrza samochodu,
- możliwość rozglądania się,
- płynne podążanie kamery,
- ochronę przed przenikaniem kamery przez budynki.

Kamera wewnętrzna powinna prezentować przestrzenne wnętrze,
kierownicę, deskę rozdzielczą i szyby.


### 10.3. Sterowanie

Proponowane domyślne sterowanie:

E - wejście i wyjście z samochodu
W - przyspieszenie
S - hamowanie i cofanie
A/D - skręcanie
SPACE - hamulec ręczny
L - światła
C - zmiana kamery
R - bezpieczne przywrócenie pozycji pojazdu

Sprawdź konflikty z istniejącym sterowaniem.

W razie potrzeby dostosuj przypisania i zaktualizuj
ekran pomocy w grze.

Dodaj niewielki, czytelny prędkościomierz.


## 11. MOŻLIWOŚĆ JAZDY NA DESKOROLCE

Dodaj trzeci sposób poruszania się po mieście.

Dostępne tryby:

- spacer,
- samochód,
- deskorolka.

Gracz powinien móc wyciągnąć deskorolkę podczas spaceru
i w dowolnym bezpiecznym miejscu powrócić do chodzenia.


### 11.1. Model deskorolki

Przygotuj realistyczny model posiadający:

- wyprofilowany deck,
- grip,
- trucki,
- kółka,
- osie,
- śruby,
- realistyczne materiały,
- obracające się kółka.

Jeżeli wykorzystywana jest widoczna postać gracza,
przygotuj odpowiednią pozycję ciała i animacje.


### 11.2. Mechanika jazdy

Zaimplementuj:

- odpychanie się,
- stopniowe nabieranie prędkości,
- toczenie się bez ciągłego przyspieszania,
- bezwładność,
- naturalne zwalnianie,
- hamowanie,
- skręcanie,
- wpływ nachylenia terenu,
- wpływ rodzaju nawierzchni,
- niewielkie podskoki typu ollie,
- pokonywanie niskich przeszkód,
- reakcję na krawężniki,
- reakcję na kolizje.

Uwzględnij odpowiednie zachowanie na zimowych nawierzchniach.

Priorytetem jest przyjemna eksploracja miasta.

Jazda na deskorolce musi wyraźnie różnić się od spacerowania
ze zwiększoną prędkością.


### 11.3. Sterowanie

Proponowane sterowanie:

B - wyciągnięcie lub schowanie deskorolki
W - odpychanie się
S - hamowanie
A/D - skręcanie
SPACE - ollie
C - zmiana kamery

Dodaj płynną kamerę odpowiednią do jazdy na deskorolce.

Zadbaj o naturalne przełączanie pomiędzy trybami.


## 12. INTEGRACJA Z MENU GRY

Wszystkie nowe funkcjonalności muszą być dostępne
z głównego pliku wykonywalnego gry.

Nie wymagaj uruchamiania dodatkowych plików BAT
w celu korzystania z podstawowych funkcjonalności.

Zaktualizuj menu główne.

Umożliwiaj wybór miejsca rozpoczęcia rozgrywki, uwzględniając:

- Plac Sobieskiego,
- tramwaj,
- ulicę Krakowską,
- kościół dostępny w poprzedniej wersji,
- Rynek,
- Ratusz,
- Bazylikę Katedralną,
- Dom Handlowy Świt,
- Targowisko Burek,
- pozostałe istniejące lokalizacje.

Dodaj możliwość wyboru początkowego sposobu poruszania się:

- pieszo,
- samochodem,
- na deskorolce.

Dla samochodu wybierz najbliższe odpowiednie miejsce
na dostępnej jezdni lub parkingu.

Zachowaj możliwość zmiany sposobu poruszania się
bez restartowania gry.

Zaktualizuj ekran pomocy oraz informacje o sterowaniu.

Zachowaj istniejące profile graficzne i możliwość ich zmiany.


## 13. AUTOMATYCZNY SYSTEM TESTOWANIA

Zaimplementuj trwały system automatycznej weryfikacji projektu.

System powinien umożliwiać wielokrotne uruchamianie testów
po kolejnych zmianach bez ręcznej ingerencji użytkownika.

Przygotuj mechanizm umożliwiający:

- automatyczne uruchomienie gry,
- wybór lokalizacji,
- ustawienie pozycji kamery,
- wykonywanie screenshotów,
- symulowanie rzeczywistych wejść gracza,
- przemieszczanie się po mieście,
- prowadzenie samochodu,
- jazdę na deskorolce,
- rejestrowanie pozycji,
- rejestrowanie prędkości,
- rejestrowanie kolizji,
- wykrywanie zakleszczenia,
- wykrywanie wypadnięcia poza mapę,
- wykrywanie błędów silnika,
- rejestrowanie wydajności,
- automatyczne generowanie raportów.

Testy muszą wykonywać rzeczywisty kod wykorzystywany
przez gracza podczas normalnej rozgrywki.

Nie zastępuj rzeczywistej jazdy teleportowaniem pojazdu
pomiędzy punktami testowymi.

Nie ograniczaj walidacji do analizy kodu źródłowego.


## 14. AUTOMATYCZNE TESTY MIASTA

Dla każdego budynku automatycznie wykonaj:

- sprawdzenie obecności modelu,
- sprawdzenie lokalizacji,
- sprawdzenie wymiarów względem dostępnych danych,
- sprawdzenie materiałów,
- sprawdzenie kolizji,
- wykrywanie brakujących tekstur,
- wykrywanie przenikających się obiektów,
- sprawdzenie kontaktu z podłożem,
- wykonanie screenshotów,
- niezależną ocenę wizualną.

Dla każdej ulicy wykonaj:

- automatyczne przejście pieszo,
- test dostępności chodników,
- test skrzyżowań,
- test ciągłości nawierzchni,
- test dostępnych przejść,
- przejazd samochodem po odpowiednich jezdniach,
- przejazd deskorolką po dostępnych trasach,
- kontrolę braków zabudowy.

Przygotuj automatyczną mapę pokrycia testami.

Każdy dostępny odcinek ulicy powinien posiadać
udokumentowany wynik weryfikacji.


## 15. AUTOMATYCZNE TESTY SAMOCHODÓW

Przygotuj testy obejmujące minimum:

- wejście do samochodu,
- wyjście z samochodu,
- przyspieszenie,
- zatrzymanie,
- cofanie,
- skręcanie w obu kierunkach,
- zawracanie,
- hamulec ręczny,
- działanie świateł,
- zmianę kamery,
- kontakt z krawężnikiem,
- kolizję ze ścianą,
- kolizję z innym pojazdem,
- przejazd przez skrzyżowanie,
- przejazd po bruku,
- przejazd po asfalcie,
- przejazd po śniegu,
- zatrzymanie na pochyłości,
- odzyskanie pojazdu po zakleszczeniu,
- wielokrotne wejście i wyjście.

Wykonaj automatyczne przejazdy przez różne części miasta.

Sprawdź wszystkie dostępne do prowadzenia modele.

Zapisz trajektorie przejazdów oraz wykryte problemy.

Zweryfikuj zachowanie pojazdu również przy różnych
częstotliwościach renderowania.


## 16. AUTOMATYCZNE TESTY DESKOROLKI

Przygotuj testy obejmujące:

- aktywację deskorolki,
- powrót do spaceru,
- przyspieszanie,
- naturalne wytracanie prędkości,
- hamowanie,
- skręcanie,
- podskok,
- lądowanie,
- jazdę po nierównej powierzchni,
- jazdę po pochyłości,
- kontakt z krawężnikiem,
- kontakt z przeszkodą,
- jazdę po różnych nawierzchniach,
- zmianę kamery,
- wielokrotne przełączanie trybów.

Sprawdź również sekwencje:

spacer -> deskorolka -> spacer

spacer -> samochód -> spacer

deskorolka -> spacer -> samochód -> spacer -> deskorolka

Nie dopuszczaj do pozostawienia nieaktywnych,
zdublowanych lub błędnie sterowanych obiektów.


## 17. AUTOMATYCZNA WALIDACJA WIZUALNA

Przygotuj powtarzalny system wykonywania renderów.

Dla każdego budynku wykonaj minimum:

- widok frontalny,
- widok z lewej strony,
- widok z prawej strony,
- zbliżenie charakterystycznych detali.

Dla ważnych obiektów wykonaj dodatkowe ujęcia.

Przygotuj stały zestaw kamer dla całego miasta.

Wykonuj również losowe ujęcia kontrolne spoza
przygotowanego zestawu.

Zapisuj:

- pozycję kamery,
- orientację,
- FOV,
- rozdzielczość,
- profil graficzny,
- używany renderer,
- identyfikator wersji,
- identyfikator ocenianego obiektu.

Każdy zestaw renderów automatycznie przekaż
niezależnemu walidatorowi wizualnemu.

Walidator musi rzeczywiście obejrzeć obrazy.

Analiza liczby obiektów, liczby trójkątów,
histogramów i poprawności plików nie zastępuje
oceny wizualnej.


## 18. SYSTEM OCENY I KRYTERIA AKCEPTACJI

Dla budynków stosuj oddzielnie ten sam próg dla architektury i wyglądu.

- 85/100 - charakterystyczne zabytki, kościoły, ratusz i dominanty.
- 80/100 - główne ulice i place, w tym Krakowska, Rynek i Wałowa.
- 75/100 - pozostała zabudowa uliczna.
- 70/100 - drugoplanowe oficyny, zaplecza i zabudowa podwórek.

Wszystkie wpisy jednego obiektu mają tę samą klasę. Brak zdjęcia lub
adresu nie kwalifikuje do klasy 70. Tylko dla tej klasy, po udokumentowaniu
braku zdjęć, dopuszcza się ocenę na podstawie obrysu, wysokości, dachu
i charakteru sąsiedniej zabudowy. Wymaga to dwóch ocen i osobnego odbioru
APPROXIMATE PASS. Oznaczenie pozostaje widoczne w rejestrze. Ocena
przybliżona opisuje zgodność z dostępnymi danymi i nie potwierdza wyglądu
rzeczywistej elewacji. Nadal wymagane są pełne kontrole techniczne i kadry.

Każdy budynek oceniaj indywidualnie.

Kategorie oceny:

- zgodność z rzeczywistym odpowiednikiem,
- proporcje,
- geometria,
- układ elewacji,
- dach,
- kolorystyka,
- materiały,
- detale,
- realizm,
- integracja z otoczeniem.

Warunki PASS dla każdego budynku:

- ocena architektoniczna co najmniej na poziomie progu klasy,
- ocena wizualna co najmniej na poziomie progu klasy,
- brak istotnych błędów geometrycznych,
- brak brakujących charakterystycznych elementów,
- brak generycznej fasady zastępującej znany budynek,
- pozytywna weryfikacja na rzeczywistych renderach.

Każdy model samochodu musi uzyskać minimum 80/100.

Deskorolka musi uzyskać minimum 80/100.

Każda ulica i każdy plac muszą uzyskać minimum 80/100.

Każdy główny obszar graficzny musi uzyskać minimum 80/100.

Wysoka średnia całego projektu nie może kompensować
niskiej oceny pojedynczego obiektu.

Poza budynkami próg jakości wizualnej pozostaje na poziomie 80/100.

Dla obowiązkowych testów funkcjonalnych wymagane jest
100% pozytywnych wyników.

Nie wolno usuwać, pomijać lub osłabiać testów wyłącznie
w celu uzyskania pozytywnego wyniku.

Każda ocena musi posiadać uzasadnienie oraz wskazanie
rzeczywistych materiałów dowodowych.


## 19. AUTOMATYCZNA PĘTLA NAPRAWCZA

Wprowadź następujący mechanizm zarządzania zadaniami:

WHILE istnieją nieukończone zadania:

    Wybierz następny problem.

    Przeanalizuj rzeczywiste wymagania i referencje.

    Zaimplementuj poprawkę.

    Uruchom grę.

    Wykonaj odpowiednie testy automatyczne.

    Wykonaj rzeczywiste rendery.

    Przekaż wyniki niezależnemu walidatorowi.

    IF wynik == PASS:

        Zapisz rezultat.
        Zapisz dowody.
        Przejdź do kolejnego zadania.

    ELSE:

        Zapisz wykryte problemy.
        Przygotuj poprawki.
        Ponownie wykonaj implementację.
        Ponownie uruchom walidację.

    Sprawdź regresje.
    Zapisz checkpoint.
    Kontynuuj pracę.

END WHILE

Nie traktuj powyższego pseudokodu jako dokumentacji.

Wykorzystaj ten mechanizm do rzeczywistego sterowania
kolejnymi etapami pracy.

Jeżeli trzy kolejne próby nie przynoszą poprawy,
przeanalizuj przyczynę i zmień metodę implementacji.

Nie powtarzaj bez końca nieskutecznych zmian parametrów.

## 20. WYDAJNOŚĆ I OPTYMALIZACJA

Rozbudowa miasta nie może doprowadzić do niekontrolowanego
wzrostu zapotrzebowania na pamięć i moc obliczeniową.

Przeanalizuj i wykorzystaj:

- LOD,
- HLOD,
- occlusion culling,
- frustum culling,
- MultiMesh,
- instancing,
- texture atlases,
- mipmaps,
- kompresję tekstur,
- asynchroniczne ładowanie zasobów,
- przestrzenny podział miasta,
- dynamiczne ładowanie sektorów,
- optymalizację liczby draw calls,
- optymalizację fizyki,
- uproszczone modele kolizji.

Zadbaj o płynne przemieszczanie się pomiędzy sektorami
również podczas jazdy samochodem.

Zachowaj profile graficzne dostosowane do różnych komputerów.

Uwzględnij docelowe środowisko:

- Windows x64,
- Intel Arc,
- NVIDIA RTX 500 Ada,
- Godot Forward+.

Wykonuj pomiary FPS, czasu klatki, zużycia pamięci,
liczby obiektów i czasu ładowania.

Nie przedstawiaj wyników uzyskanych na rendererze
zastępczym jako potwierdzenia działania docelowego GPU.

Jeżeli docelowy sprzęt jest niedostępny, kontynuuj
pozostałą implementację i dostępne testy.


## 21. TRWAŁY SYSTEM ŚLEDZENIA POSTĘPÓW

Utwórz i regularnie aktualizuj:

docs/v660/GOAL.md
docs/v660/STATUS.md
docs/v660/ROADMAP.md
docs/v660/building_inventory.csv
docs/v660/street_inventory.csv
docs/v660/vehicle_inventory.csv
docs/v660/visual_scores.csv
docs/v660/validation_results.json
docs/v660/OPEN_ISSUES.md
docs/v660/ITERATIONS.md
docs/v660/NEXT_ACTION.md
docs/v660/ACCEPTANCE.md

Przygotuj automatycznie generowany raport HTML zawierający:

- mapę obszaru,
- procent pokrycia miasta,
- liczbę zidentyfikowanych budynków,
- liczbę ukończonych budynków,
- liczbę budynków z PASS,
- listę budynków poniżej progu swojej klasy i osobną listę przybliżeń,
- status każdej ulicy,
- status samochodów,
- status deskorolki,
- wyniki testów funkcjonalnych,
- porównania renderów z rzeczywistymi fotografiami,
- porównania kolejnych wersji,
- listę otwartych problemów.

Raport musi wynikać z rzeczywistych wyników walidacji.

Regularnie zapisuj zmiany w repozytorium.

Każdy checkpoint musi umożliwiać wznowienie pracy
przez kolejnego agenta bez ponownego planowania projektu.


## 22. NIEZALEŻNE REVIEW KOŃCOWE

Po zakończeniu wszystkich elementów uruchom nowego,
niezależnego walidatora końcowego.

Nie przekazuj mu wcześniejszych ocen punktowych
ani informacji o czasie poświęconym na implementację.

Przekaż mu:

- oryginalne wymagania,
- załączoną mapę,
- materiały referencyjne,
- aktualne źródła,
- aktualny build,
- rzeczywiste screenshoty,
- możliwość uruchomienia gry.

Poproś go o samodzielne wyszukanie:

- brakujących budynków,
- przypadkowych modeli,
- niezgodności z rzeczywistością,
- błędów graficznych,
- błędów fizyki,
- niedziałających funkcjonalności,
- regresji,
- nieprawidłowych wyników wcześniejszej walidacji.

Każdy wykryty istotny problem automatycznie przywraca
projekt do fazy implementacji.

Po poprawkach ponownie wykonaj review.

Nie wybieraj kolejnych walidatorów wyłącznie po to,
aby uzyskać pozytywną ocenę.


## 23. DEFINITION OF DONE

Wersja Tarnów Walk 3D 6.6.0 może zostać uznana za ukończoną
wyłącznie po spełnieniu wszystkich poniższych warunków.

MIASTO

[ ] Zaimplementowano cały obszar załączonej mapy.
[ ] Przygotowano kompletną inwentaryzację.
[ ] Uzupełniono brakujące budynki.
[ ] Poprawiono istniejące przypadkowe modele.
[ ] Zrekonstruowano Dom Handlowy Świt.
[ ] Wszystkie budynki uzyskały PASS.
[ ] Wszystkie ulice uzyskały PASS.
[ ] Wszystkie place uzyskały PASS.
[ ] Nie pozostały niewyjaśnione luki w zabudowie.

GRAFIKA

[ ] Każdy budynek spełnia oba progi swojej klasy i przeszedł odbiór.
[ ] Każdy wymagany obszar graficzny uzyskał minimum 80/100.
[ ] Wykonano rzeczywiste rendery.
[ ] Przeprowadzono niezależną walidację wizualną.
[ ] Nie występują istotne regresje graficzne.

SAMOCHODY

[ ] Przygotowano minimum 8 różnych modeli.
[ ] Każdy model uzyskał minimum 80/100.
[ ] Minimum 3 modele umożliwiają prowadzenie.
[ ] Działa wsiadanie i wysiadanie.
[ ] Działa fizyka pojazdów.
[ ] Działają kamery.
[ ] Działają światła.
[ ] Automatyczne testy jazdy zakończyły się powodzeniem.

DESKOROLKA

[ ] Przygotowano realistyczny model.
[ ] Model uzyskał minimum 80/100.
[ ] Działa odpychanie się.
[ ] Działa hamowanie.
[ ] Działa skręcanie.
[ ] Działa bezwładność.
[ ] Działa ollie.
[ ] Działają kolizje.
[ ] Automatyczne testy zakończyły się powodzeniem.

INTEGRACJA

[ ] Wszystkie tryby dostępne są z głównego EXE.
[ ] Działa wybór lokalizacji.
[ ] Działa przełączanie sposobu poruszania się.
[ ] Zachowano wcześniejsze funkcjonalności.
[ ] Zaktualizowano pomoc i sterowanie.

WALIDACJA

[ ] Wszystkie obowiązkowe testy uzyskały PASS.
[ ] Nie występują otwarte problemy krytyczne i istotne.
[ ] Wykonano niezależny audyt końcowy.
[ ] Zweryfikowano wyeksportowaną grę.
[ ] Przygotowano raport z dowodami walidacji.

DOSTARCZENIE

[ ] Zapisano aktualne źródła.
[ ] Przygotowano działający build Windows x64.
[ ] Zweryfikowano build po rozpakowaniu do nowego katalogu.
[ ] Udostępniono archiwum ZIP z grą.
[ ] Udostępniono aktualne źródła.
[ ] Udostępniono raport HTML.
[ ] Udostępniono rzeczywiste screenshoty.


## 24. BEZWZGLĘDNA ZASADA KONTYNUACJI

Jeżeli dowolny obowiązkowy element posiada status:

- NOT STARTED
- IN PROGRESS
- PARTIAL
- FAIL
- REJECTED
- NOT VERIFIED

zadanie pozostaje otwarte.

Jeżeli dowolny budynek uzyskał ocenę poniżej progu swojej klasy,
kontynuuj jego poprawianie.

Jeżeli dowolna obowiązkowa funkcjonalność nie przeszła testów,
kontynuuj jej poprawianie.

Jeżeli walidator wykrył problem, napraw go i ponownie
przeprowadź walidację.

Nie kończ pracy stwierdzeniem:

"Pozostało jeszcze..."
"Kolejnym krokiem będzie..."
"Nie osiągnięto jeszcze pełnej jakości..."
"Przygotowałem podstawy..."
"W następnej iteracji można..."
"Czy mam kontynuować?"

Jeżeli potrafisz wskazać następny możliwy krok,
wykonaj go samodzielnie.

Jeżeli istnieje rzeczywista blokada techniczna,
najpierw wykorzystaj dostępne alternatywy.

Kontynuuj wszystkie niezależne zadania.

Dopiero jeżeli żadna dalsza praca nie jest możliwa,
zapisz checkpoint i dokładnie udokumentuj blokadę.

Nie deklaruj ukończenia projektu bez spełnienia
warunków Definition of Done.


## 25. ROZPOCZĘCIE

Rozpocznij pracę natychmiast.

Przeanalizuj najnowsze źródła projektu.
Przeanalizuj załączoną mapę.
Utwórz niezależnych agentów.
Przygotuj kolejkę zadań.
Wykonaj audyt początkowy.
Rozpocznij implementację.

Nie kończ odpowiedzi na przygotowaniu planu.

Pracuj autonomicznie, implementuj, uruchamiaj grę,
renderuj, porównuj, testuj, poprawiaj i ponownie waliduj.

Kontynuuj aż do spełnienia wszystkich kryteriów ukończenia.

Dodatkowo każdy start w pełnym ekranie i na najwyższej jakości grafiki.
