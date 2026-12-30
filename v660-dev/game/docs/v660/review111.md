# Ratusz D7D1, niezależna weryfikacja W660C111

## Pierwszy przebieg east111

Porównałem 12 par kadrów GPU z katalogów work/after i work/east111. Siedem pochodzi z views/D7D1, pozostałe to historic-D7D1-main, portal, side, north oraz historic-rynek. Dodatkowe zbliżenia historic-D7D1-attic i historic-D7D1-entry dotyczą tylko nowego przebiegu.

**FAIL, 72/100, próg A+ wynosi 90.** W poprzedniej ocenie 76/100 błędnie przypisałem fotografię zachodniej attyki do strony wschodniej. Nowe zdjęcie z dokładnie opisanym kierunkiem ujawnia brak całej osi okiennej. Zmiana oceny wynika z korekty odniesienia. W porównaniu z W660C110 widać poprawę ciągłości cokołu i rozmieszczenia okulusów pomiędzy blendami.

| Bryła /20 | Fasada /20 | Otwory /15 | Dach i attyka /10 | Parter /10 | Materiały /10 | Detale /5 | Otoczenie /5 | Technika /5 | Suma |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 17 | 14 | 10 | 7 | 8 | 7 | 3 | 3 | 3 | 72 |

### Korekta stron świata i porównanie

- [Wschód, Kacper Szymański, 14.09.2022](https://commons.wikimedia.org/wiki/File:Ratusz_w_Tarnowie_-_3.jpg). Fotograf stał na wschód od Ratusza i patrzył pod azymutem 260°. Widać sześć blend, trzy okulusy, trzy maszkarony i cztery sterczyny. W pierwszej próbie są cztery blendy, dwa okulusy, dwa maszkarony i trzy sterczyny. Na zdjęciu piętro ma trzy okna, w grze dwa. Między drugim i trzecim brakuje pionu rynny z ozdobnym koszem pod gzymsem. Blendom brakuje głębokiego, podwójnego uskoku pod łukiem i cienia. Woluty z cegły i twarze są uproszczone.
- [Zachód i południe](https://commons.wikimedia.org/wiki/File:Town_Hall_in_Tarn%C3%B3w_(002).jpg). Zachodni krótki bok ma cztery blendy, dwa okulusy i dwie osie okienne po dwa okna z centralną rynną. [Zbliżenie RMF Classic](https://www.rmfclassic.pl/scratch/classic2013/static-images/c0/dd2fb77e08987f95.jpg) służy do porównania zachodu, formy gzymsów oraz ganku wieży.
- [Południe, pełny front](https://commons.wikimedia.org/wiki/File:Ratusz_w_Tarnowie_-_2.jpg). Boczne prostokątne wejście pod napisem MUZEUM ma ukośnie deskowane skrzydło, nad nim zakratowane okienko. W grze widoczne pionowe pasy. Dalej na prawo znajduje się osobne okno z ażurową kratą. [Portal główny](https://commons.wikimedia.org/wiki/File:Town_Hall_in_Tarn%C3%B3w_-_gate.jpg) ma wachlarzowy podział nad drzwiami i cztery ozdobne zawiasy. [Latarnia](https://www.it.tarnow.pl/wp-content/uploads/2019/02/TARNOW-Ratusz-03.jpg) wisi na dłuższym, ażurowym wsporniku.

### Wejście wschodnie i proporcje do następnej iteracji

Wartości oszacowałem ze zdjęcia wschodniego. Współrzędne poziome biegną od lewej krawędzi w kierunku prawej z perspektywy obserwatora, wysokości od poziomu bruku do gzymsu pod cegłą. Są to proporcje widoku, bez pomiaru geodezyjnego.

- Osie blend zajmują około 11%, 27%, 43%, 58%, 74% i 90% szerokości. Okulusy około 19%, 50%, 82%. Nad nimi stoją maszkarony.
- Osie górnych okien około 23%, 44% i 79%, rynna około 61%. Szkło każdego zajmuje około 7% szerokości ściany, od 56% do 77% wysokości tynku. Widoczny jest krzyż stolarki, po cztery szyby w poziomie i sześć w pionie, kamienne opaski, wysunięte nadproża i parapety.
- Wejście pod drugim oknem, na osi 43-44%. Półkolisty prześwit ma około 9% szerokości i 23% wysokości tynku. Po obu stronach jasna kamienna opaska szerokości po 2,5%, ciągła nad łukiem. Próg przy bruku. W east111 jest tu wysoki jasny stopień, bardzo ciemne czteropłycinowe skrzydło i mało widoczne obramienie. Zdjęcie częściowo zasłania plansza wystawy. Nie potwierdzam układu płycin.
- Nad łukiem brakuje małego okna z kratą, szerokość około 4,5%, od 29% do 37% wysokości tynku. Dolne prawe okno pod trzecią osią ma kratę w romby z ozdobnym zwieńczeniem. Na screenie są wąskie pręty.
- Cokół z pionowych cegieł powinien dochodzić do narożnika i zajmować około 2,5% wysokości tynku. W historic-D7D1-entry ciemny pas urywa się przed prawą krawędzią. Po lewej stronie, w miejscu styku ścian, widoczna jasna pionowa linia. Potrzebne sprawdzenie z obu skosów podczas ruchu.

### Próby techniczne

W east111/isolation.json proces 9936 zakończył się kodem 0 po 38,89 s. Spośród 1237 próbek żadna nie pokazała gry na pierwszym planie. Rejestr wskazuje cztery zmiany aktywnego okna, bez wskazania przyczyny. Rodzic był ukryty, zarejestrowano właściciela okna. Brak podstaw do stwierdzenia, że aktywne okno pozostawało niezmienne. Ocena kadrów nie potwierdza kolizji, ciągłości ruchu, braku migotania ani dokładności iglicy. Do kontroli potrzebny jest jeszcze osobny zachód, zbliżenie ganku z iglicą i obejście przy elewacjach.
