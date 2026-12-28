# Niezależna kontrola wizualna C, WIP64i

**FAIL. Średnia 75,00/100 (1125/1500), minimum 65 i podobieństwo 82.** Brak podstaw do odbioru przy wymaganych 95, 90 i 95. Pozostają problemy istotne związane z detalem narożnika, odbiciami na szkle, cieniem w kontakcie z podłożem i powtarzalnością dalszego planu. Nie stwierdziłem jednoznacznego P0.

### Zakres i niezależność

Ocenę oparłem na obrazach z Godot, wariancie 2 i fotografiach, bez czytania kodu gry, listy wykonanych zmian ani poprzednich raportów przed werdyktem. Przed otrzymaniem obrazów inny uczestnik zespołu w pytaniu organizacyjnym wspomniał o planie prac przy zewnętrzu werandy. Znałem zatem ten obszar zainteresowania. Nie brałem zapewnień o postępie pod uwagę. Przed porównaniem wersji przekazałem wstępny werdykt.

Obejrzałem 42/42 obrazy, w tym 11 z `frames/ai-check` oraz `frames/ai-finish` i pozostałe 31 z `frames/ai`. W scalonym `views.jsonl` jest 42 rekordów wersji 6.5.3-WIP64i-Photo01, wymiary 960 × 540, skala 1, profil jakości 2, Godot OpenGL Compatibility na llvmpipe, zimowy zmierzch, włączone wnętrza, stałe kamery bez ruchu ulicznego i pieszych, kontrola śnieżycy w 22. SSAO, SSIL, SSR i TAA wyłączone. W obu spacerach obejrzałem łącznie 38/38 próbek. Są to ujęcia z gry, bez dowodu płynności wszystkich klatek, wydajności dla gracza oraz działania Windows i Forward+.

### Szczegółowa inspekcja werandy

Najbardziej przydatne do dalszej pracy są ujęcia 40-42. W 40 pod szyldem można zidentyfikować dwuskrzydłowe ciemne drzwi i parę uchwytów. Przez nie widać kolejne stoły, kieliszki i kwiaty. W zdjęciu [placu od strony wagonu](https://www.trasadlabobasa.pl/image/10525.jpg) widać podobne położenie wejścia, czerwone zadaszenie i jasne podziały okien. W 24 i 28 obraz się zgadza w dużej skali. Dokładne proporcje wejścia bocznego i koloru daszku w 42 wymagają osobnego zdjęcia tej strony. [Fotografia wnętrza](https://gdziejubileusz.pl/uploads/restauracja-tatrzanska/restauracja-tatrzanska-6213340.jpeg) potwierdza kształt krzeseł. W 29 i 42 nie widać wiarygodnego cienia nóg na płytkach.

W 42 nad markizą biegną dwa jasne poziome elementy, których końce mijają się. W kolumnie x = 635 od lewego brzegu widać przednie płaszczyzny na wysokości y = 78-87 i 124-133 pikseli od góry. Środki są oddalone o 46 pikseli. Oba końce leżą na tle podobnego tynku bez widocznego uskokowego połączenia. Nie mam pewności, czy ściana powinna w tym miejscu mieć uskok z powodu różnicy poziomów. Samo odcięcie jest jednak widoczne na obrazie.

W 29 przy roślinie w kolumnie x = 246 widać odrębną zielonkawą linię od y = 249 do 261, szeroką na około piksel. Przy tej rozdzielczości nie można rozstrzygnąć, czy jest to krawędź liścia o subpikselowej szerokości, czy fizyczna szczelina w roślinie. W 41 znacznie większe znaczenie ma szeroki jasny pion w oknie po lewej i płaski obraz znaku drogowego w głębi po prawej. W 40, 41 i 42 nowe pozycje kamery pomagają odróżnić jakość tego narożnika od jakości kolejnych elewacji w głębi.

## Punktacja ustalona przed porównaniem wersji

| Kategoria | Punkty | Podstawa w obrazie |
|---|---:|---|
| Zgodność architektoniczna | 81 | 01, 06 i 27 dobrze oddają pałac. 11, 24 i 40 mają rozpoznawalne zadaszenie i wejście, ale w 42 niełączące się listwy. 36-37 upraszczają wnęki i przyziemie. |
| Szczegółowość geometrii | 78 | W 05, 14 i 38 widać okucia, koła i stopnie, w 28 dachówkę i nakrycia, w 31 płaskie medaliony bez głębi. |
| Realizm materiałów | 68 | Lśniące wykończenie i drewno wagonu w 05 odróżniają się od śniegu i bruku. 07 i 27 pokazują rozmyty relief na styku ostrych brył, 26 i 33 jednolite tynki. |
| Realizm oświetlenia | 79 | Ładna gradacja wokół latarni 10, ciepłe witryny w 15. Zbyt równa emisja dysków 28 i duża biała plama 17, 21. |
| Jakość cieni | 65 | Wyraźny cień pod balkonem i wagonem, słaby u stopy latarni w 21. 19 i 30 szerokie ciemne obrzeże rabaty. 29 brak cieni nóg mebli. |
| Realizm śniegu | 75 | 02, 08 i 16 mają ślady i nierówną krawędź, 39 resztki śniegu na płatkach. W 15 regularne koleiny, przy werandzie widać równą kratę pod śniegiem. |
| Realizm bruku i nawierzchni | 78 | W 08 i 09 połysk ma wyraźne podziały na fugach, w 05 i 12 ostre końce ścieżki pod ławką. |
| Realizm szyb i odbić | 69 | 14 pokazuje słabe odbicie, jednak w 04 i w ruchu 160 przez wagon widać ostre obrysy ścian. 29 i 42 wyglądają jak otwarte okna. |
| Jakość wnętrz | 72 | Nakrycia, serwetki, owalne krzesła i rośliny w 28-29, 40-42. W 13, 36 powtarzalne wazony, w 35 ekrany urządzeń jednobarwne. |
| Jakość tramwaju | 85 | 03-05, 09, 14 i 38 dobrze ukazują dach, detale podwozia, herb i siódemkę, schody z ofertą. Narożnik kabiny ma kanciaste bryły i gładki lakier bez drobnych śladów. |
| Jakość roślinności | 72 | 18 i 23 asymetryczne drzewo, 20, 25, 39 nierówne pokrycie kwiatów, 28 żywe rośliny w donicach. W 29 i 30 widać odłączone fragmenty, z bliska liście są ostre. |
| Atmosfera sceny | 85 | W 22 zróżnicowana głębokość opadu, w 01 chłodny błękit i ciepłe światła. Brakuje różowej poświaty na horyzoncie i miękkości dalszych fasad. |
| Naturalność otoczenia | 70 | 02, 11, 12 i ruch przy wagonie pokazują wiarygodne rozmieszczenie sprzętów. W tle 41 widoczny płaski znak w bramie, w 36 powtarzalna biała pierzeja. |
| Eliminacja proceduralnego wyglądu | 66 | Indywidualne wejścia i sprzęty pomagają w 40 i 42. Rzędy identycznych opraw, wyposażenia i witryn w 13, 28, 33 pozostają schematyczne. |
| Podobieństwo wizualne do wzorca | 82 | W 01 i 22 zgadza się położenie brył i znaczna część palety. Wnętrze wagonu jest wyraźnie jaśniejsze, cienie i materiały mniej naturalne. |

## Co widać na obrazach

Porównałem bezpośrednio ujęcie 01 z wariantem 2 pod kątem tonów. Poniższe wyniki to orientacyjne mediany jasności Y′ w skali 0-255, obliczone jako suma wartości R, G i B pomnożonych przez 0,2126, 0,7152 i 0,0722. Okna oraz ślady na bruku znajdują się w nieco innych miejscach, dlatego są to wycinki homologiczne, bez rozciągania obrazów. Współrzędne w pikselach w kolejności lewa, góra, prawa, dół od lewego górnego rogu, dwa ostatnie końce wyłączone.

| Fragment | Wariant 2 (1672 × 941) | I (960 × 540) | Mediana wzorca | Mediana I |
|---|---|---|---:|---:|
| Okno wagonu, lewe | 214,550,316,611 | 131,312,177,351 | 56 | 93 |
| Okno wagonu, środkowe | 339,550,445,614 | 187,315,226,349 | 60 | 116 |
| Okno wagonu, prawe | 477,553,574,611 | 250,314,294,349 | 64 | 102 |
| Bruk z odbiciami na prawo od schodów | 863,750,1291,770 | 493,450,746,460 | 85 | 74 |

Na bruku 95. percentyl wynosi 156 we wzorcu i 155 w grze. Mediana RGB lakieru na boku wagonu to odpowiednio (93,18,24) i (92,18,26), a śniegu na dole kadru (111,130,165) i (118,135,173). Wskazuje to, że najwięcej warto poprawić wewnątrz wagonu. W 04 i 05 za ciepłymi kloszami widać wyraźne okna sąsiednich budynków. Wzorzec zachowuje ciemne tło i wyodrębnia lampy i przedmioty na stolikach. Zmiana ekspozycji całej sceny osłabiłaby już trafiony odcień lakieru i siłę refleksów na bruku. Wycinki służą wyłącznie do lokalizacji problemu, nie do wystawiania punktów za zgodność pikseli.

W 21 tuż przy stopie słupa mediana Y′ w polu (649,395,666,399) wynosi 220, po bokach w polach (612,395,629,399) i (686,395,703,399) odpowiednio 227 i 225. Różnica jest słabo widoczna na tle bardzo jasnego śniegu.

## Dwie trasy

* `frames/walk-ai`, 7,13 m. W 000-070 widoczny jest pieszy na tle pałacu i początkowo samochód po lewej. W 080-110 obrót zmienia odbicia bruku i odsłania konstrukcję schodów. W 120-140 można rozpoznać tablicę, choć w niskiej rozdzielczości cienkie litery tracą ciągłość. W 150-180 maleje czytelność menu pod panelem sterowania, natomiast przez dwie szyby widać elewację przy lampach. W głębi zwraca uwagę poszarpana krawędź przy Katedralnej. Bez obrazów pośrednich nie stwierdzam migotania.
* `frames/walk-hotel-i`, 6,73 m. W 000-060 widać szyld i dwie różne witryny. Próbki 070-130 potwierdzają ruch między poręczami i odkrywanie kolejnych stopnic. W 140-180 kamera zatrzymuje się przed klamkami. Zostają widoczne proste, pozbawione detalu bryły i słaby rozmyty refleks po lewej stronie.
* Rejestry `motion.jsonl` potwierdzają po 19 próbek, od 000 do 180 co 10 kroków symulacji, obraz 768 × 432, FOV 73°, opad oraz kontakt z gruntem w każdym badanym momencie. W próbkach nie widzę przejścia przez obiekt. Trasy nie dochodzą do wejścia restauracji, dlatego ujęcia 40-42 nie zastępują próby ruchomej w tej lokalizacji.

## Odniesienie do rzeczywistego miasta

* [Hotel Gal, widok od strony schodków](https://www.hotelgaltarnow.pl/images/cafe-tramwaj.jpg) i [druga strona wagonu](https://www.trasadlabobasa.pl/image/10525.jpg) potwierdzają herb, siódemkę, schodki i tablicę. Różne dekoracje czoła zależą od fotografii. Nie wymagam konkretnego malowidła ani zastąpienia herbu napisem z wizji artystycznej. Zdjęcie Hotelu Gal potwierdza również układ krótkich okien po stronie placu przy Katedralnej. [Galeria Efes](https://efestarnow.pl/?strona=galeria) pokazuje stoły, rolety i fragmenty cegły w lokalu.
* [Wnętrze kawiarni w wagonie](https://www.busemprzezswiat.pl/wp-content/uploads/2017/12/tramwaj-cafe.jpg) służy do oceny przekroju przestrzeni, boksów i listew pod sufitem. Wzorzec rozstrzyga o zimowej palecie i nastroju.
* [Pałac Sanguszków](https://upload.wikimedia.org/wikipedia/commons/0/0e/Pa%C5%82ac_Sanguszk%C3%B3w_w_Tarnowie_-_1.jpg) wyjaśnia okno pod balkonem i bankomat. [Fotografia dawnego Hotelu Krakowskiego](https://tarnow.ikc.pl/wp-content/uploads/2024/07/Monika-Batko-Hotel-Krakowski_w-1024x683.jpg), [starsza fotografia](https://tarnow-miasto.prv.pl/mwjpg.jpg) oraz [ujęcie schodków i cokołu](https://www.mojamalopolska.pl/wp-content/uploads/2014/08/cafe-tramwaj-tarnow-2.jpg) ilustrują podziały elewacji i różne daty ekspozycji szyldów. Bez ustalenia roku rekonstrukcji nie traktuję zmiany najemcy jako błędu bryły. Na zdjęciu z przeciwnej strony tramwaju widać również zadaszenie i jasne podziały werandy.

## Usterki, priorytet i warunki retestu

P1 oznacza wpływ na wiarygodność architektury lub materiałów, P2 oznacza miejscową niedokładność albo niepewność wymagającą dodatkowego obrazu. Przyczyny są hipotezami wizualnymi.

| Priorytet, miejsce | Widoczna różnica względem celu | Możliwa przyczyna | Oczekiwany efekt i ponowna kontrola |
|---|---|---|---|
| P1, 41-42 | Dwa niepołączone poziomy białej listwy nad bocznym wejściem. Z boku okna wyróżnia się jasny słupek przed poprzeczką o innej barwie. Wzorcowy detal ma spójną oś, grubość, osadzenie i wykończone końce. | Sąsiadujące elementy wyznaczane niezależnie od poziomu otworów, nałożenie kilku profili. | Sprawdzić fotografię prostopadłą do tej ściany, odtworzyć ciągłość profilu albo udokumentowane zakończenie uskoku. Powtórzyć 41-42 oraz obrót pomiędzy nimi. Pokazać odcinek od progu do szyldu, aby zweryfikować uchwyt i dostęp. |
| P1, 40-41, tło | Ściany naprzeciwko wejścia mają płaskie cienie, grube obrysy. W ciemnym przejeździe po prawej znajduje się rozmyty znak, który wygląda jak naniesiony na ścianę. | Możliwe pozostałości źródłowej fotografii bez usunięcia obiektów na pierwszym planie. | Podejść do bramy od strony werandy z przesunięciem bocznym. Oczekiwane odrębne położenie znaku przed murem i widok w głąb bramy. Sprawdzić w zmiennym świetle. |
| P1, 24, 28, 29, 40-42 | Tafle wydają się otwarte, kieliszki i krzesła bez wyraźnego odbicia na szkle i bez przylegania do podłogi. Prawie jednakowe jasne dyski zawieszone nad każdym powtarzalnym stołem. Wzorzec rozdziela szyby, cienie obiektów i ich odbicia. | Brak lokalnej okluzji i odbić pod kątem, powielony układ opraw. | Zbudować różne strefy światła w obrębie jednej sali. Sprawdzić, czy nogi krzeseł stykają się z posadzką w 29 i 42, a na szybie przy ruchu 40-41 widać odbicie ulicy obok obrazu wnętrza. |
| P2, 20, 25, 29, 39 | Na tle ściany mały odłączony fragment nad liściem. Przy tramwaju liście mają płaskie, zaostrzone brzegi i gładkie powierzchnie. Zdjęcie i wzorzec pokazują więcej zachodzących na siebie miękkich powierzchni. | Krawędzie liści cieńsze od piksela, niewielka krzywizna. | Porównać 29 w 1080p i przy przesunięciu kamery o około pół metra. Skontrolować naturalny układ śniegu na płatkach w 39 w świetle bocznym. |
| P1, 01, 03-05, 14 | Przez wagon czytelna druga pierzeja i ściany, a wnętrze jest znacznie jaśniejsze od wzorca. Sprzęt w przednim oknie jest złożony z wyraźnie prostych brył. | Przewaga transmisji nad odbiciem, zbyt równy rozkład światła i mało przegród. | Ustawić zacienione strefy między siedziskami i warstwę szkła reagującą na kąt widzenia. W tych samych trzech oknach pomierzyć jasność i porównać obie strony 04, 14 i obejście ruchome. Zachować kolor lakieru oraz światełka. |
| P1, 06, 07, 10 | Rozmyte detale rzeźbiarskie, ostre styki kamienia, brak różnic zużycia na gładkich prostokątach. Na wzorcu widać wypukłe rzeźby i nierówną powierzchnię. | Płaski zapis reliefu obok ostrych bloków. | Wymodelować przekrój rzeźby i zużyte krawędzie na jednym przęśle. Kontrolować z bliska w 07 oraz przejściem równoległym do fasady. Światło latarni powinno zmieniać cień detalu. |
| P1, 03, 05, 11-12, 15 | Przy ławce brzeg chodnika ma cięcie prostą, przebieg kolein jest monotonny i wyraźnie równoległy w odróżnieniu od niejednolitego śniegu we wzorcu. | Brak wspólnej strefy topnienia i odkładania u granicy odgarniętej nawierzchni. | Wprowadzić lokalną reagującą na nacisk zmianę grubości i wilgotności. Obejrzeć wzdłuż drogi z obu stron z niskiej kamery, sprawdzić, czy ubywa prostych odcięć i zostaje czytelna nierówna granica jak w 09. |
| P1, 17, 19, 21, 23 | U stopy latarni jest niemal tak jasno jak obok, a cień pod rabatą ma szerokie ciemne obrzeże, przez co trudno określić styk ze śniegiem. Referencyjne donice i słup są osadzone w śniegu mimo różnych źródeł światła. | Zbyt szeroki rozkład cienia i jednolite oświetlenie. | Sprawdzić ścisłe przesłonięcie światła przez stopy przedmiotów. Powtórzyć 21, porównać wąski pas pośrodku i po bokach z niską kamerą w 30. Oczekiwany jest styk na krótkiej odległości bez aureoli. |
| P1, 12, 13, 17 i spacer hotelowy | W kolejnych oknach widać podobne wazony, poziomy regałów, źródła światła. W 150-180 na końcu trasy staje się widoczne bardzo proste wnętrze przedsionka ze słupkiem i prostokątem bez napisów i detali. | Jeden sposób wyposażania pomieszczeń i wspólne natężenie światła. | Nadać poszczególnym lokalom rozpoznawalną funkcję. W 13 sprawdzić, czy da się odróżnić wnętrza bez szyldów, w 150-180 rozpoznać urządzenia i przesłonięcia przy klamkach. |
| P2, 02, 11, 22, 23 | Cienkie końcówki gałęzi rozpadają się na punkty, odległe ściany są za jasne, róż na horyzoncie znika. We wzorcu widać czytelny gradient nieba. | Drobna geometria i zbyt jednolita mgła. | Porównać 01 i 22, zajrzeć za drzewo w 23 pod nieco innym kątem w wyższej rozdzielczości. Zachować chłodną górę nieba i przywrócić ciepły pas zachodu. |
| P1, 21, 26, 31-34 | Gładkie ściany, mało plastyczne kartusze, prawe skrajne przęsło ma bardziej spłaszczony łuk niż pozostałe na fotografii. | Ujednolicona powierzchnia i głównie płaski obraz reliefu. | Wymodelować profile gzymsów i zweryfikować linie wezgłowi trzech łuków na wprost w 34. Sprawdzić przy świetle bocznym na 31. |
| P1, 12, 36, 37 | Efes ma wąskie obramienia, małą głębokość wnęk i regały w oknach. Na zdjęciach wyraźne białe opaski, litery bez tła, ściana na wysokości parteru od strony placu bardziej otwarta, wnętrze ma stoliki. | Powielony moduł wystawy bez osobnego wnętrza restauracji. | Sprawdzić zgodność osi ze zdjęciem oraz wymodelować głębokie ościeża i stoliki za przesłonami. Obejrzeć 36, 37 i przejście do ujęcia bocznego z poziomu ławek. |
| P2, trasa tramwajowa, pieszy przy pałacu | W próbkach 070-110 sylwetka ma kanciastą głowę i ciężkie kończyny. Przy tym poziomie architektury postać za bardzo przypomina manekin. | Uproszczone proporcje i niewiele widocznych fałd ubrań. | Sprawdzić w ruchu z odległości 2-3 m na tle witryny. Potrzebny ciągły zapis do oceny faz kontaktu stóp z chodnikiem. |

## Porównanie z WIP64h po werdykcie

Wspólne 39/39 kamer zachowało identyfikatory, rozmiary, pozycje, obroty, pola widzenia, ustawienia sceny i opad. Obie trasy w 38/38 parach mają te same kroki, pozycje, orientacje, rozmiary, odległości i stan opadu. Liczby poniżej określają obszar różnicy, nie punkty za jakość. Uwzględniłem piksel, gdy przynajmniej jeden kanał zmienił się o ponad 12/255.

* W 24, 28 i 29 zmieniło się odpowiednio 93 198, 166 754 i 83 187 pikseli. W H przy lewym końcu była seria podobnych słupków, w I są wyodrębnione drzwi, szyld i dach z dachówką. Po skosie widać delikatniejszy podział okien. W 29 przy pustej wcześniej ścianie stoi nakryty stolik z rośliną. Zamiast kulistych roślin stoją okazy o różnych sylwetkach. Pozostają brak cienia i nadmierna przejrzystość.
* W 39 na kwiatach w H leżały podobne białe kopczyki, w I fragmenty śniegu przylegają do różnych wysokości i krawędzi. W 01 tylko 445 pikseli powyżej progu, w obrębie donic. W 22 odpowiednio 444. Efekt da się zauważyć głównie z bliska oraz na końcu spaceru przy tramwaju.
* Pliki 07, 10, 12, 15, 17, 19, 21, 26-27 i 30-37 są identyczne bajtowo. Trzy końcowe próbki 160-180 przy hotelu również. Nie ma podstaw do zmiany werdyktu o cieniach przy lampie, sztukaterii, śladach kół czy szybach banku. Nie widzę wyraźnego pogorszenia tych wspólnych widoków. W 29 nowa roślina wprowadza drobne oderwane piksele. Nie rozstrzygam, kiedy powstały problemy w 41 i 42, ponieważ dla tych prób nie ma wcześniejszych odpowiedników.
* Po ponad trzech iteracjach problem jasności wagonu i cieni nie ustąpił. Warto wykorzystać jedną rzeczywistą zatokę okienną i jeden słup jako miejsca próby. Należy niezależnie porównać zmianę transmisji szkła przy stałym świetle i zmianę głębokości wnętrza przy stałym szkle, a pod lampą sprawdzić, czy podstawa realnie blokuje światło. Pomiar powtórzyć na tych samych wycinkach i skontrolować pod kątem w ruchu w 1080p bez płatków. Wymagam potwierdzenia, że wnętrze pozostaje czytelne z obu stron.
