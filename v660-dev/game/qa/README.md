# QA Tarnów Walk 3D 6.6.0

## Rynek 20 od C210

Użyj square20, obejmującego tylko numery 19, 20, 21 i lokalny fragment posadzki. Od C211 w obu logach sprawdź TW_R20_PIERS (45 pomiarów trzech filarów) oraz TW_R20_PROFILE, w tym 33 pomiary i 204 pozycje kapsuły wzdłuż arkad i przez oba łuki. To próbki statyczne. Obejrzyj 21 widoków, ze szczególnym uwzględnieniem gate20, fan20, vent20, grid20, vault20 i przejścia w obie strony. Przy pierwszym porównaniu Windows z C207 dodaj --market20 do dotychczasowych 1357 kamer. Zachowaj wszystkie widoki Kapitulnej 9. Ponownie sprawdź profil w pełnym logu.

## Styk Rybnej 2 i Kapitulnej 14 od C209

W kap14 zachowaj trzy parcele i oba fragmenty dachu. W obu logach wymagaj kap14.check, w tym jednego okna szczytu E0B1 i kraty sięgającej stopnia E0B2. Sprawdź dolny narożnik okna w roof2, kształt kraty w iron2, jej stopień w square2 i kap-grille14 oraz nazwę ulicy w name2. W teście bez okna wymagaj dziewięciu dojść, po trzy przy obu drzwiach i kracie. Te same pomiary obowiązują w pełnym --inspect. Bazą pozostaje C207.

## Kontrola nakładania dekoracji od C208

Dla nr 10 załaduj kap10. Próba zawiera wspólną część museum.square przy DC66. Sprawdź w obu logach i w pełnym --inspect przez kap10.check wpis TW_DC66_STREET [0,960]. Pierwsza liczba mierzy wierzchołki dekoracji muzeum w pasie fasady powyżej 11 m, druga potwierdza obecność kosza. Sam rejestr otworów pomija dekoracje. Obejrzyj upper10, attic10, roof10, light10 i bars10. W kapstreet sprawdź dojścia przy koszu. Następna seria Windows porównuje 1357 kamer C207 bez ponownego --baseline-only dla DC66, E0B3 i E0B2.

## Chodniki Kapitulnej od C206

Dla zmian wspólnych obu stron ulicy użyj kapstreet. Ten wycinek łączy siedem adresów, nawierzchnię i fragmenty dachów. Dla pojedynczego budynku pozostań przy mniejszej scenie. W kapstreet sprawdź 35 ujęć zimowych i 6 z wyłączonym śniegiem nawierzchni. W obu logach wymagaj 47 trafień w słupki i znak bez kolizji z dojściami do drzwi, 2589 próbek chodników i wyjścia spod bramy. Bez okna wymagaj też 4 marszów od końca do końca chodnika i przejść przy nr 8 i 9. Sprawdź zmianę kierunku bez trafienia promieniem we własną kapsułę. Limit 136 s dotyczy czasu symulacji w kapstreet przy stałych 60 klatkach na sekundę.

Dla Windows zachowaj parametry C205. Korekta DC66-east10 poprzedza pierwszą pełną serię dla DC66. Sprawdź znaki i przejazdy w pełnej scenie oraz tło przy wlocie placu Rybnego.

## Balkony Kapitulnej 8 od C205

Wybierz kap8. Tylko E0B4 i DC66, lokalny teren i dach. Sprawdź 30 kadrów oraz TW_K8_BARS [30,30] pobierane z wierzchołków gotowego modelu. W kap8.check wymagaj progów na obu płytach, luksferów i sześciu przejść kontrolerem bez okna. Sprawdź też kap10 po wymianie okien na luksfery. Dla Windows po C201 użyj --kap-gallery wraz z --baseline-only DC66,E0B3,E0B2. Do 1278 ujęć dochodzi 79. Zachowaj pierwotne kadry przejazdu.

## Kapitulna 14 i plac Rybny 2 od C204

Wybierz kap14. Wczytaj tylko E0B1, E0B2, E0B3, lokalny teren i wybrane trójkąty z dwóch kafli dachów. W obu logach wymagaj kap14.check, a bez okna także sześciu dojść kontrolerem. Po zmianie E0B2 sprawdź sąsiednią bramę w kap12. Dla Windows po C201 użyj --baseline-only DC66,E0B3,E0B2. Do 1278 ujęć dochodzi 24 + 22 + 30. Porównaj szczególnie dach z widokiem pełnej sceny.

## Kapitulna 12 od C203

Wybierz kap12. Generuj tylko DC66, E0B3 i E0B2 z lokalnym terenem i fragmentem dachu. W obu logach wymagaj kap12.check. Sprawdź kontakt na stopniu i trzy dojścia kontrolerem bez okna. Środkowa brama zastąpiła skrajne prawe drzwi. Zmiana liczby okien E0B3 dotyczy również wycinka kap10. Dla Windows po C201 użyj --baseline-only DC66,E0B3 i zachowaj 1278 pierwotnych ujęć. Dochodzi 24 + 22.

## Kapitulna 10 od C202

Wybierz kap10. Wycinek obejmuje tylko E0B4, DC66 i E0B3, lokalne podłoże i fragment dachu pomiarowego. Użyj kap10.check w obu logach. W headless wymagaj trzech prób dojścia kontrolerem do prawej części kraty. Zachowaj światło na styku z nr 8 i sprawdź regresję przejścia przez osobny kap8 bez okna. Liczba otworów i wejść w tej próbie uwzględnia zmianę DC66. Porównanie Windows z C201 wymaga 1278 dotychczasowych kadrów i --baseline-only DC66 (7 + 17). Nie powtarzaj --market-fronts z poprzedniego przejścia.

## Rynek 19 od C200

Wybierz square19 dla narożnika D7CC. Generuj tylko fronty 18 i 19, lokalne podłoże i kolizje podcieni. Sprawdź 21 ujęć, 18 punktów przypory, 9 na tylnej ścianie i 4 wolne linie przejścia w obu logach. Obejrzyj styk cegły z numerem 18 z góry i z boku. Do porównania Windows z C194 użyj --market-fronts dla obu frontów i zachowaj ujęcia oficyn. Razem z Kapitulną 11, 9 i 8 oczekuj 1167 + 111 kadrów.

## Rynek 15 od C199

Użyj square15 dla frontu DDB4 i wing15 dla oficyny. W square15 wybieraj tylko Rynek 15 z market.glb, lokalny styk z podłożem i MarketContact_15. Wymagaj 12 kadrów i 45 trafień w 5 przekrojach. To pomiar brył kolizji. Oświetlenie losowanych szyb, drzewo, faktyczną nawierzchnię i styk z sąsiadem sprawdź w Windows. Przejście z C194 wymaga --market-fronts oraz zachowania wcześniejszych ujęć obu oficyn.

## Kapitulna 8 od C198

Wybierz kap8. Generuj tylko E0B4, DC66 przy wspólnym styku z lampą, wycinek terenu i lokalne trójkąty kafla 2 2 potrzebne do wycięcia otworów. Wymagaj kap8.check dla obu logów i pełnego pomiaru Windows. Kontroler w headless potrzebuje 6 przejść po 440 klatek przy 60 Hz. Obejrzyj oba łuki w całości, widok w obu kierunkach, 4 wnęki, latarnię i bruk. Do --baseline-only dodaj E0B4 po D7CD, zachowując starsze kadry. Sprawdź też obie fasady, kotwy, wejścia i położenie oprawy między rurą a oknem sąsiada. Wymagaj 27 ujęć, czterech przekrojów ścian, 24 otworów E0B4, dwóch podejść po pięć stanowisk i trzech pomiarów każdego wejścia. Pełny Windows ma zachować 1167 kadrów C194 oraz dodać 22 + 22 + 34 ujęcia D72C, D7CD i E0B4.

## Kapitulna 9 od C196

Wybierz kap9. Wycinek obejmuje tylko oficynę D7CD, mur z furtką, oba brzegi bramy muzeum i teren. Sprawdź 15 ujęć, 543 próbki na 9 trasach i 5 promieni. W headless kontroler ma przejść przez bramę w obie strony trzema torami. Mała furtka pozostaje zamknięta. Wymagaj kap9.check w obu logach i w pełnym Windows. Dodaj D7CD razem z D72C do --baseline-only (44 nowe kadry łącznie). Sprawdź zbliżenie narożnika, wyjście na dziedziniec i obie strony furtki.

## Kapitulna 11 od C195

Wybierz kap11. Ładuj D72C, teren i trójkąty z Survey backdrop 3 2 wyłącznie w obrębie pomiaru K11_SURVEY. Bez instancjonowania całego GLB. Wymagaj 36/36 trójkątów dachu, 15 ujęć, 348 próbek, 9 promieni i w trybie bez okna trzech dojść na próg. Użyj kap11.check dla obu logów i pełnej sceny. Zachowaj 1167 ujęć C194 i dołącz D72C przez --baseline-only (22 kadry). Dla DDB4 i D7CC to kolejna para, sprawdź oba styki Kapitulnej 11 po integracji. C194 sprzed integracji MOS-083 pozostaje punktem porównania, w szczególności sprawdź nawierzchnie i okna.

## Kapitulna od C192

Dla nr 13 wybierz kap13. Buduj wyłącznie oficynę D7CC, odcinek fasady DC6E przy narożniku i teren. Bez sąsiedniej fasady test nie wykrywa kolizji z C193. Sprawdź 12 ujęć, 2 połacie, 9 paneli i 10 otworów, w tym 4 strychowe. Wymagaj kap13.check w obu logach i w pełnym Windows. Pomiary obejmują 4 odcinki wzdłuż arkad, 3 dojścia do wrót i 7 promieni. Potwierdź wysunięcie narożnika o 445 mm i sprawdź wszystkie 306 pozycji. W C194 zapisano 47 nowych kamer DDB4 i D7CC. Sprawdź styki z DC6E i D72C w mieście. Próbki kapsuły nie dokumentują ruchu kontrolera.

## Stara od C190

Oficynę Rynku 15 weryfikuj przez wing15. Ładuj wyłącznie oficynę DDB4, niski mur osm-213811661 i teren. Sprawdź 21 kadrów, 5 połaci, 11 paneli ścian i 26 otworów, 978 próbek na 13 trasach, 14 promieni i trzy wejścia kontrolerem w headless. Użyj stara15.check w obu logach i w pełnym Windows. Nadal wymagaj osobnego potwierdzenia podwórza i pozostałych okien. W pełnym teście zachowaj wszystkie kamery C194, w tym 7 bazowych i 21 detali DDB4. Kontroluj narożnik od Zakątka Bibi Sary i przejście wzdłuż Starej oraz skręt na podwórze za końcem kraty.

## Dachy i kamery od C189

W zyd6, zyd4 i zyd2 wymagana jest rzeczywista maska śniegu 1024 x 768. Porównaj E08C-roof6 i D76E-cap4 z pełną sceną. W E08B-north3 wymagaj odstępu od wysuniętej ściany D8DC. Wysokości porównawcze DDE6-right i DDE6-control z C182 są stałe, gdyż po przebudowie apteki zmieniły się kolizje za kamerą. Zawsze sprawdź też chodnik niezależnie od punktów widokowych.

Przed pełnym testem sprawdź wolne miejsce z zapasem na plik stronicowania i inne aktywne procesy. C188 przy ok. 7 GB wolnego zabrakło miejsca. W razie błędu zapisu zachowaj niekompletny przebieg osobno. Po sprawdzeniu sum paczki powtórz tylko nieudaną fazę. Nie łącz obrazów z różnych przebiegów.

## Plac Rybny 8 od C187

Dla E08E wybierz school8. Buduj tylko szkołę, jej 7 trójkątów dachu, 3 trójkąty ściany wschodniej i podłoże z zachodnim krańcem tarasu. Wymagaj TW_E08E_TAPER 720 i 6 przejść po spadku w obu kierunkach bez utraty kontaktu. Porównuj 492 próbki także z pełną sceną. Na początku trzech tras taras opada do 20,5 mm na próbkę co około 10 cm, poza nim limit pozostaje 7 mm. Uruchom najpierw headless z kontrolerem, potem preview przez kolejkę na prawym monitorze. Porównaj 18 kadrów, 5 osi, 10 oznaczeń, 9 balustrad, kratę, daszek i reflektory na boku. Wymagaj school8.check w obu logach i trzech podejść do progu w headless. Kontroluj domknięcie narożnika i obecność trzech TW_E08E_BACKING przy reflektorach. Pozostałe ściany sąsiadów sprawdź w pełnej scenie. Sprawdź mocowania także w Windows.

Przy integracji z C182 zachowaj 1019 ujęć oraz 47 adresów do porównań. Dodaj --baseline-only E08C,D76E,E08B,E08E, 28 ujęć adresowych i 73 detale, łącznie 1120. Nie powtarzaj --c182-stara. Wymagaj również school8.check(log) i testu pięciu witryn z nowym położeniem wejścia E08E. Oddziel ocenę lokalną od odbioru po powtórnym porównaniu wydań.

## Integracja Starej i Żydowskiej od C182

Zachowaj 40 adresów C174 i wszystkie 944 ujęcia. Przy pierwszym porównaniu dodaj --baseline-only DD17,DDE6,DDB2 --c182-stara. Wymagaj 21 nowych kamer adresowych i 54 szczegółów, razem 1019 ujęć. Sprawdź zydowska3, zydowska5, zydowska7, a także wcześniejsze 9-15 z Krętą. Wymagaj niezależnej kontroli porównań z C174 i oddzielnej oceny nowych kadrów. Nowy adres pozostaje w toku do porównania kolejnych paczek. Dla detali korzystaj wyłącznie z wycinków. C181 odrzucono po kontroli przeszklenia i kamer. W zyd5 i zyd7 wymagaj dwóch trójkątów TW_DD17_BACKING z oryginalnej ściany. Pominięcie ich ukrywa przenikanie szkła. Sprawdź oba ujęcia piesze, pełny front oraz widoczność żaluzji także w pełnym mieście.

## Żydowska 3 od C180

Użyj zyd3 z DDB2 i DDE6. Wymagaj 25 ujęć oraz 13 trójkątów dachów. DDB2-whole3 musi pokazywać wszystkie stopnie i nadproże, DDB2-both3 oba wejścia. W DDB2-lip3, DDB2-seam3, DDB2-fixing3 i DDE6-roof5 sprawdź styk dachu, lampę i rurę. Bez okna stosuj stałe 60 klatek symulacji na sekundę. TW_DDB2_WALK musi potwierdzić kontakt ze wszystkimi stopniami na każdym z trzech torów. Oba logi wymagają zydowska3.check i zydowska5.check, przy czym dla nr 5 użyj kontroli bez lokalnej pary dachów. W paczce sprawdź także głębokości wnęk i stopnie w test_burek.shopfronts.

## Żydowska 5 od C179

Użyj zyd5 z numerem 7 dla styku obu ścian. Elewacje nr 5 i 3 wymagają uruchomienia odpowiednio number_five i number_three z zydowska.gd. Samo wczytanie działek nie odtwarza frontu. Nie buduj pozostałych ulic z funkcji streets. Dla zyd5 wymagaj 29 kadrów i 14 trójkątów dachów, kontroli zydowska5 i zydowska7. Bez okna stosuj stałe 60 klatek symulacji na sekundę i sprawdź sześć wejść na stopnie w TW_DDE6_WALK. W obu trybach sprawdź także TW_DDE6_STEPS, TW_DDE6_FOOT, TW_DDE6_RECESS, tylny próg i brak otworów na wspólnych ścianach. Sprawdź wspornik w DDE6-bracket5 i zamknięcie tylnej ściany w DDE6-roof5 oraz DDE6-rake5. Wymagaj zydowska5.check także w pełnej paczce.

## Żydowska 7 i Stara od C178

Dla E08B użyj zyd2. Wyłącznie pomiarowa bryła narożnika z market.glb, sąsiad D76E do sprawdzenia wspólnego spustu i 28 trójkątów podłoża z Market floor przy styku Piekarskiej. Szary fragment podłoża w podglądzie pokazuje geometrię kolizji. Nie służy do oceny materiału. Od C189 sprawdź 31 widoków (27 detali, 3 główne widoki od Żydowskiej i dach nr 4), zydowska2.check w obu logach, dodatkowo 21 prób dojścia do stopni i 6 przejść przez styk bez skoku w headless. Na styku trzy lokalne różnice wysokości 24,9-45,2 mm mają osobny pomiar. Dla Windows dodaj E08B do --baseline-only, zachowaj 7 kamer adresowych i 27 dodatkowych oraz powtórz zydowska2.check(log).

Dla D76E uruchom zyd4. Jedna działka, 16 ujęć, 9 trójkątów dachu i 13 ścian z tła pomiarowego. Bezokienkowy probe wymaga sześciu dojść kontrolerem bez skoku i bada geometrię 10 okien oraz obu skrzydeł przez zydowska4.survey. W obu logach sprawdź zydowska4.check. Dla Windows zachowaj dotychczasowe sondy, dodaj D76E do --baseline-only i zweryfikuj 7 kamer adresowych oraz 16 dodatkowych kadrów. Po próbie --tw-probe --expanded --inspect sprawdź zydowska4.survey na zapisanej geometrii. Dla archiwalnych wersji do C184 obowiązują pierwotne osie z test_zydowska_four.

Dla E08C użyj zyd6. Wycinek obejmuje tylko aptekę, dwa trójkąty połaci i 12 ujęć. W obu logach wymagaj zydowska6.check(log, True). Sprawdź 534 pozycje, 9 promieni, 4 kraty i wnękę 251 mm. Wspólne ściany E08E, E08D i D76E mają pozostać bez automatycznych otworów E08C. Przy pierwszej integracji dodaj E08C do --baseline-only i zachowaj C182 z DD17, DDE6 i DDB2. Wymagaj 7 kamer adresowych oraz wszystkich 12 detali E08C. Zweryfikuj też test_storefronts.check i zydowska6.check(log) na grze Windows.

Dla DD17 użyj zyd7. Wymagaj 15 ujęć i 7 trójkątów dachu. Od C183 w zyd7 i zyd5 sprawdzaj TW_DD17_SNOW (1024.0, 768.0) z produkcyjną maską osłon. W zyd7 porównaj dodatkowo DD17-lower7 i DD17-across7. Na dolnej połaci nie może być ciemnego klina, na ścianie uskoku ani gzymsie nie może przybyć śniegu. Uskok sprawdź z góry w DD17-split7, ościeża w DD17-reveal7 i DD17-door7. W obu logach uruchom zydowska7.check z local=True. Wymagaj jednego wejścia, siedmiu okien, pięciu pomiarów progu, trzech dojść i 996 próbek TW_DD17_FOOT. Przy zmianach nr 5 sprawdź też wspólną ścianę oraz rurę między budynkami. Zachowaj pełny test zydowska7.check bez local w paczce Windows.

## Latarnia i bramka Żydowskiej 9 od C177

Użyj zyd9detail. Tylko D828 i cztery ujęcia. Zachowaj D828-lamp9 i D828-sidegate9 dla porównań z C174. Sprawdzaj całą latarnię, wspornik i mocowanie w D828-lantern9 oraz otwarte skrzydło, oba zawiasy i próg w D828-leaf9. Dołącz obie nowe kamery do następnego porównania Windows jako szczegóły ponad zestaw 944 kamer. Dla kontroli całej posesji użyj zyd9.

## Kraty Krętej 4 od C176

Dla detalu od podwórza użyj kreta4. Powstaje sam DCF9 z 13 trójkątami dachu. Sprawdź pięć ujęć, cztery kraty z rombami i ozdobnymi zwieńczeniami, profil sklepu i 864 próbki przejścia. Po zmianie styku z DCFA użyj zyd13 z pomiarem TW_DCF9_JOIN. Pełna paczka również wymaga tego pomiaru.

## Brama Krętej 6 od C175

Użyj kreta6 do kontroli wnęki. Powstają tylko DCF8 i DCF7. Wymagaj 9 ujęć, w tym DCF7-rear, DCF8-stairs15, DCF8-gate15 oraz 35 trójkątów dachu. Trzy przekroje TW_DCF8_STEP muszą sprawdzać oba stopnie, chodnik i odległość do skrzydła. Wycinek zyd15 służy do sprawdzania obu sąsiadów po zmianach całej bryły. Zachowaj sześć pomiarów wycieraczki i 288 pozycji marszu w obu scenach. W kreta6 bez okna wymagaj TW_DCF8_WALK dla trzech torów (-0,223 m, środek, +0,223 m). Na każdym torze kontroler ruchu musi wejść bez skoku na oba stopnie i zatrzymać się przed zamkniętym skrzydłem. W podglądzie sprawdź geometrię po usunięciu postaci testowej.

## Pierwsza pełna baza Żydowskiej 9-15 w C174

Dla C169 do C174 zachowaj 36 starszych identyfikatorów i użyj --baseline-only D828,DCFA,DCF9,DCF8 --c174-bima-row. Kontrola wymaga 830 par, 28 nowych widoków adresowych oraz 86 nowych szczegółów. W kolejnej paczce zachowaj wszystkie 944 kamery, w tym słabsze ujęcia D828-lamp9 i D828-sidegate9. Dodatkowe kadry umieszczaj pod nowymi nazwami. Wymagaj logów zydowska11, zydowska13 i zydowska15 oraz kontroli sklepowych drzwi DCFA, DCF9, DCF8. Ujęcie DCF7-rear pokazuje wysunięcie obudowy bramy Krętej 6. Przy lokalnej korekcie buduj tylko DCF8 i DCF7 z tym ujęciem i próbkami dojścia.

## Żydowska 15 i Kręta 6 od C173

Użyj zyd15 przy poprawkach szczytów i wejść. Potrzebne są trzy obrysy (DCF7, DCF8, DCF9) i 23 kamery. Sprawdź kratę, wycieraczkę, dwa stopnie oraz obydwa styki dachów. Najbliższa trasa jest oddalona od obrysu o 1,289 m. Nie przesuwaj jej po kolizji ze schodami. Wymagaj 288 próbek, 48 trójkątów dachów i obu oznaczeń TW_DCF8_FRONT oraz TW_DCF8_JOIN. Przy weryfikacji pełnej gry użyj zydowska15.check(log), zachowaj testy nr 17 i starsze kontrole witryn. Do porównania z C169 dochodzi łącznie 86 szczegółów i 28 widoków bazowych.

## Żydowska 13 i Kręta 4 od C172

Wycinek zyd13 obejmuje DCF9 z sąsiadem DCFA. Wykonaj 21 porównań DCF9 i dodatkowe DCFA-corner11, w tym kontrolę styku na DCF9-ridge13 i czytelności liter na DCF9-sign13. Osiem tras ma łącznie 864 pozycje. W pełnym logu sprawdź zydowska13.check(log) oraz dotychczasowe testy witryn i Krętej. Z DCF9 dochodzi siedem bazowych i 21 nowych szczegółów. Dla całej trójki D828, DCFA, DCF9 potrzebne jest 914 kadrów łącznie z 830 z C169. Nie licz ponownie DCFA-corner11 jako nowej kamery.

## Żydowska 11 i Kręta 2 od C171

Wycinek zyd11 buduje DCFA, D828 oraz przyległą niską przybudówkę. Stosuj procedurę zyd9 z podmianą nazwy obszaru. Zachowaj 21 kamer i oba zestawy tras. Kontroluj wyjście na Krętą, wysokość przybudówki, balkon, kierunek ściany i podwórze. Trzy trasy za D828 kończą się 0,542 m przed narożnikiem. Ich przedłużenia muszą trafić w Lot_DCFA. W logu Windows zydowska11.check(log) obejmuje również zydowska9.check(log). Sprawdź pełną tabelę zamkniętych wejść po usunięciu dwóch zapisów przy przybudówce. Dla pary D828 i DCFA do 830 kadrów C169 dochodzi 14 bazowych i 42 szczegóły. Oba adresy wymagają porównania po pierwszym zapisie bazy.

## Żydowska 9 od C170

Do korekt D828 używaj tylko wycinka zyd9. Uruchom python -B qa/spot660.py NAZWA --probe zyd9, po sukcesie jeden podgląd przez kolejkę engine660.py --mode preview --right-window według procedury poniżej, następnie python -B qa/spot660.py NAZWA --verify zyd9. Weryfikuj 21 widoków, siedem trójkątów dachu, oba progi, sześć dojść i 834 pozycje TW_D828_FOOT. Przy zmianach walidatora w Pythonie ponownie sprawdź zachowany log i obrazy. Dla kontroli styku dodaj wyłącznie potrzebnego sąsiada. W pełnym logu wywołaj zydowska9.check(log), zachowaj 830 dotychczasowych kadrów i dodaj siedem bazowych D828 oraz 21 szczegółów. Pierwsze ujęcia D828 są bazą do porównania.

## Integracja Zakątnej od C169

Przy porównaniu C164 z C169 włącz wszystkie 36 adresów i --c169-rear. Wymagane są 776 par i 54 nowe ujęcia. Następna pełna paczka ma zachować 830 kamer. Weryfikuj cztery moduły zakatna2, zakatna4, zakatna6 i zakatna8 oraz wcześniejsze kontrole. W C169 dwa pomiary TW_Z8_FOOT mają tę samą etykietę. routes8 rozróżnia pełne zestawy długości tras, odrzuca duplikaty i niepełne grupy. Wymagaj zaliczenia zarówno Żydowskiej 8, jak i Zakątnej 8 w tym samym logu. W próbie pojedynczego adresu wymagaj wyłącznie właściwego zestawu. Dla nowych punktów stosuj identyfikator parceli w nazwie pomiaru.

## Zakątna 2 od C168

Wycinek zak2 ładuje tylko Survey DCF2. Sprawdź 12 ujęć, zwłaszcza mocowania latarni, klimatyzatora i kratek oraz ciągłość cokołu. TW_Z2_GRADES to 6 pomiarów przy kratkach. Pozostaw co najmniej 30 mm do bruku. Do integracji wywołaj zakatna2.check(log) i wekslarska1.check(log).

## Zakątna 4 od C167

Do poprawek przy progu i dwóch odcinkach elewacji używaj zak4. Wśród 14 kadrów DCF1-toe4 i DCF1-toe4e pokazują styk skrzydeł z pochyłym brukiem. Dla pełnego Windows uruchom zakatna4.check(log) i wekslarska3.check(log). Zachowaj kontrolę 3 dojść od Zakątnej i 9 od Wekslarskiej.

## Zakątna 6 od C166

Do zmian przy balkonie i okapie używaj zak6 z samym DCF0. Sprawdź 16 kamer, w tym DCF0-eave6 z góry, DCF0-cabinet6 na zachodnią skrzynkę i DCF0-box6 pod balkonem. Test zakatna6.check(log) kontroluje dziewięć otworów, brak fikcyjnego dojścia pod balkon i 416 pozycji przejścia. W pełnym logu sprawdź też wekslarska5.check(log).

## Zakątna 8 od C165

Wycinek zak8 buduje DCEF. Zacznij od qa/spot660.py z --probe zak8, po sukcesie ustaw --spot660 --area=zak8 w małym prawym podglądzie przez engine660.py i wykonaj --verify zak8. Porównuj 12 ujęć, w tym szczyt, przyporę, podparcie balustrady i prześwit przy rurze. W logu integracyjnym wywołaj zakatna8.check(log) obok wekslarska7.check(log). Jedno dawne wejście od Zakątnej zastąpiło okno. Dopilnuj zachowania trzech wejść od Wekslarskiej.

## Wekslarska 1 i wspólne ściany od C164

Do zmian przy Wekslarskiej 1 używaj najpierw weks1. Wycinek ładuje tylko Survey DCF2 i tworzy własną kolizję. Pełny Windows korzysta z Rynek/Market walls. Nie wykluczaj całej tej bryły z pomiaru, bo obsługuje też inne ściany. Dla obu wejść DCF2 sprawdź po 15 wolnych promieni od 5 mm przed fasadą, 5 podpartych pozycji przy progu i 3 trafienia powrotne w ścianę z błędem poniżej 2 mm. Numery 0 i 4 oznaczają końcowy wierzchołek krawędzi. Przed podglądem integracyjnym połącz pełną macierz startów bez okna z --qa-startup --historic --inspect --mos-check --mos-access. Sprawdź TW660 access totals, obecność dojść i błędy silnika nawet przy kodzie wyjścia 0. Nie buduj całego miasta dla iteracji nad detalem.

Pierwsze 97 ujęć wobec C157 sprawdzaj z --c158-sightlines --c163-corner --baseline-only DCEF,DCF0,DCF1,DCF2. C163 oznacza tu zestaw kamer. Pierwszą bazą z kompletem pomiarów jest C164. Przy powtarzaniu tych samych kadrów w kolejnej wersji włącz cztery adresy do zwykłych par.

## Rejestr wejść od C132

Przy zmianie otworów do entrance_points i survey_doors przekazuj środek drzwi w 3D. Rzędna środka to wysokość progu plus połowa wysokości otworu. Dla weks17, weks19 i weksjoin próba lokalna korzysta z check_thresholds z gry. Dla kolejnych adresów korzystaj z tej samej funkcji. Sprawdzaj trzy odległości od fasady i pięć punktów na szerokości progu. Brak kontaktu z nawierzchnią we wszystkich trzech próbach pojedynczego wejścia zatrzymuje odbiór całej paczki w historic_check.py. Dotyczy też obiektów poza listą kamer. Log C131 zachowaj jako bazę obrazów oraz negatywny przypadek pomiarowy.

## Wybór testu

Generuj wyłącznie to, co jest potrzebne do rozstrzygnięcia konkretnej zmiany. Przed startem zapisz cel, identyfikatory obiektów, wymagane ujęcia i kryterium powodzenia. Ustal aktualne SHA main, sprawdź najnowszy checkpoint, [stan odbioru](../docs/v660/historic_state.json) i uwagi niezależnego recenzenta. Zachowuj poprzednie dowody. Każdy agent zgłasza własne rendery do wspólnej kolejki. Publikacje koordynuje jedna osoba.

1. Dane, geometria, zakres, skrypty i logika. Najpierw test Pythona lub próbnik bez okna. Nie uruchamiaj GPU do sprawdzania liczb.
2. Jeden detal lub budynek. Użyj najmniejszej sceny z generatorem gry, fragmentem terenu i właściwymi kamerami. Nie buduj miasta dla testu szyldu, bramy, okna lub lokalnej połaci. Jeżeli obiektu brakuje, dodaj wąski zakres w spot660.gd lub dedykowany próbnik. Sprawdź liczbę brył i pokrycie kamer. Sam parametr --only w pełnej grze ogranicza zdjęcia, ale wciąż wczytuje całe miasto.
3. Relacja z sąsiadem, prześwit, ciągłość zabudowy. Dodaj tylko potrzebne sąsiedztwo. Łącz ujęcia w jednym procesie i wykorzystuj wcześniejszą bazę przy identycznych ustawieniach oraz znanej rewizji. Nie powtarzaj identycznych prób.
4. Pełne miasto jest potrzebne do odbioru w otoczeniu, zintegrowanej fizyki i ruchu, oświetlenia świata, regresji wspólnych systemów lub kontroli paczki wydania. Grupuj takie testy po dopracowaniu lokalnym. Zapisz przyczynę, identyfikatory i wynik. Lokalny brak geometrii albo zdjęcia nie daje PASS.

Agenci mogą otwierać widoczne okno 384 × 216 z fokusem na dodatkowym prawym monitorze przez `--mode preview --right-window`. Nie wymuszaj aktywacji. Nie używaj pełnego ekranu ani głównego monitora. Gdy nie ma prawego ekranu, kontynuuj testy bez okna i oznacz obraz jako `PENDING_VISUAL`.

Do testu wnętrza użyj [próbnika kościoła](parish/README.md). Nie uruchamiaj pełnej gry z flagami `--spot660` ani `--parish-local`.

## Kolejka GPU

Każdy agent na tym samym komputerze korzysta z aktualnego `qa/engine660.py` z main. Wywołanie `engine660.run` lub `engine660.process` oraz polecenie podglądu poniżej automatycznie rezerwują jedno miejsce na render. Kolejność wyznacza rejestracja biletu (FIFO). Czekający nie uruchamia Godota ani nie tworzy ustawień okna. Po zakończeniu poprzednika rusza automatycznie. Osobne procesy używają własnych wersji gry.

- Wybierz unikalny katalog dla każdej próby. Nie współdziel zapisywalnego PCK, profilu, logów ani captures. W trakcie oczekiwania nie przebudowuj zgłoszonej kopii. Grupuj powiązane ujęcia. Nie rezerwuj kilku miejsc na tę samą próbę.
- Testy Pythona i headless omijają kolejkę. Można je wykonywać równolegle w osobnych katalogach. Nie sprawdzaj dostępności GPU przez Get-Process. Użyj aktualnego launchera, również w nowym skrypcie QA. W aktualnym eksporcie Windows start graficzny QA lub z procesu Codex wymaga pierwszego aktywnego biletu i zgodnego PID. Odmowa `TW_QUEUE denied` kończy próbę kodem 73 przed wczytaniem świata. Użyj bieżącego kompletu gry i launchera. Starsze paczki nie mają tej ochrony. Osobne komputery mają osobne kolejki.
- Log na stderr podaje PID, numer biletu, pozycję i czas oczekiwania. Pierwsze miejsce może jeszcze czekać na zwolnienie blokady starszego launchera. Stan odczytasz z katalogu gry poleceniem `python -B qa/engine660.py --queue-status`. Zwrócona lista zawiera bilety w kolejności obsługi z numerem, PID launchera, trybem i identyfikatorem. Pusta lista oznacza brak zgłoszeń nowego launchera.
- Domyślnie kolejka czeka bez limitu. Opcjonalne `--queue-timeout 900` przed ścieżką do gry ogranicza oczekiwanie do 900 sekund. W Pythonie użyj `queue_timeout=900`. Osobne `--timeout` dotyczy uruchomionej gry. Dostosuj też limit zewnętrznego zadania, aby narzędzie nie zabiło czekającego launchera. Ctrl+C przerywa własną próbę. Brak renderu po anulowaniu lub przekroczeniu limitu nie daje PASS.
- Po błędzie stosuj [zasady izolacji](ISOLATION.md). Nie usuwaj ręcznie biletów ani blokad. Podczas oczekiwania możesz prowadzić analizę lub przygotowywać inną scenę.

Test współbieżności bez okien i budowania miasta uruchom z katalogu gry poleceniem `python -B -m unittest discover -s qa -p test_render_queue660.py`. Sprawdź również `python -B qa/probe_render_guard660.py` na Windows z bazą. Próba w tymczasowej kopii używa silnika headless do sprawdzenia warunków startu GPU, w tym odrzucenia cudzego PID.

## Minimalne sceny

- Po wykryciu różnicy między sceną lokalną i wydaniem odtwórz przyczynę w najmniejszym możliwym zakresie. Do cofniętego wejścia wczytuj z poprzednich modeli tylko trójkąty przecinające otwór. Testuj usunięcie zasłony i widoczność drzwi niezależnie od kolizji. Przykład dac2gate wykorzystuje dwie kamery, sprawdza trzy trójkąty i działa bez tworzenia węzłów reszty miasta. Dla małych szyldów używaj dwóch ujęć w przeciwnych kierunkach, jak w dbabsign. Po zmianie warstw wspólnych nadal wymagana jest weryfikacja w kontekście wydania.
- dac2front sprawdza widok od Wałowej, portal i skos narożnika. dac2roof obejmuje dwie perspektywy ulicy i zbliżenie lukarny. dac2 łączy te widoki z balkonem od Goldhammera. Wszystkie trzy próby mają jedną parcelę, pomierzoną powłokę i dziewięć pomiarów przy dwóch wejściach. Sprawdź `python -B qa/gold_gate.py LOG_INSPECT` przy odbiorze. Dla pierwszego porównania C120 z C121 dodaj --c121-details do historic_check.py. Osiem nowych ujęć uzupełnia materiał, bez zastępowania obowiązkowych par.
- dbab generuje wyłącznie Wałową 29, pięć ujęć od Wałowej i Rybnej, 15 próbek dojścia do pięciu wejść. Kontroluj styk zakrzywionego narożnika i gzymsów, profil wykusza, jego boczne okna i oprawy obu witryn. Przy odbiorze wydania dodaj `python -B qa/rybna29.py LOG_INSPECT` i `python -B qa/test_walowa27.py LOG_INSPECT`. Bez pełnej sceny nie oceniaj sąsiedztwa ani dachu.
- shop47 buduje E093, sprawdza trzy kadry od Wałowej oraz sześć pomiarów stopni, drzwi i chodnika. Samego malowidła dotyczy e093.
- roof47 służy do sprawdzania szczytów, okapów i połączeń z dachem. Buduj tylko E093. Z istniejącego modelu pobierz osiem trójkątów dachu przez odczyt stanu zasobu. Nie twórz instancji dzielnicy. Sprawdź równy wysięg rynien przy czterech narożnikach, zarys południowego szczytu i zachowanie wejść. Porównaj E093-square, E093-right, E093-eaves i E093-front. Lokalny materiał połaci jest zastępczy. Śnieg i docelowe oświetlenie oceń przy integracji. W pełnym logu od C123 użyj qa/test_walowa117.py z kontrolą obu wejść, pustych pięter południowej ściany i zieleni.
- lwshop obejmuje tylko front i skos od prawej przy sklepie Lwowska 2. Używa tych samych dziewięciu pomiarów co lwfront. Stosuj po zmianie prawej witryny, gdy nie zmienia się brama ani narożnik.
- lwfront generuje tylko twL02 i trzy ujęcia parteru od Lwowskiej z pozycjami kamer C119. Kontroluje dziewięć pomiarów dojścia, położenie trzech wejść i odstęp listwy od rury. Dla pełnego wydania uruchom dodatkowo `python -B qa/lw_front.py LOG_INSPECT`. Do odczytu próby lokalnej dopisz --local. Test walowa119 porównuje wszystkie 38 zachowanych okien z poprzednim logiem od C118 włącznie.
- db74 buduje DB74, dd15 buduje DD15, e093 buduje E093, twL02 buduje narożnik przy Lwowskiej.
- walowa łączy DB74 i DD15. corner łączy E093 i twL02. square i street dodają obramowanie placu. street łączy kamery kilku grup, gdy zmiany wymagają sprawdzenia całego tego odcinka.
- Generator przygotowuje prywatną kopię zasobów w PCK. Dopiero przy uruchomieniu tworzy bryły objęte próbą. Nigdy nie publikuj ani nie dystrybuuj tej kopii. Własne światło dzienne i 1280 × 720 ułatwiają kontrolę detalu. Nie ma m.in. części importowanych dachów E093 i DB74, dalszych pierzei, ruchu i pełnej pogody. Wskaż jawnie, których elementów nie można ocenić.
- Dla nowego zakresu dodaj do SCOPES unikalne identyfikatory, środek terenu i wyłącznie potrzebne kamery z views.gd. Podłącz rzeczywisty generator. Sprawdź fizyczną obecność docelowych węzłów i cech obiektu. Dodaj test odrzucający niekompletne wykonanie i porównaj pierwszy wynik z istniejącym kadrem pełnej sceny.

- bp4west obejmuje samą BP4. Pięć ujęć sprawdza załamanie zachodniej połaci, obróbki, próg i oprawy. Moc lamp i cienie oceń w działającej dzielnicy.
- waska8, waska10, waska12 i waska14 sprawdzają po jednej posesji z dwoma ujęciami. Używaj ich przy poprawianiu detalu. Do styków i widoczności wszystkich galerii służy waska z czterema tylnymi elewacjami i dziewięcioma ujęciami. Próbnik pobiera z zasobu oryginalne połacie nad wybranymi budynkami, łącznie 39 trójkątów. Nie buduje elewacji handlowych ani Bimy. Materiał dachu w próbie lokalnej jest zastępczy. W qa/waska.py zweryfikuj siedem płyt na trzech osiach każdej, podparcie i prześwit przy sześciu progach oraz dwie trasy na chodniku (546 pozycji). Przy DB72 dołączaj dwie płaszczyzny kolizji narożnika DC5F bez budowy tej kamienicy. Próba kontrolna na przedłużeniu fasady musi trafić w DC5F, a obydwie ścieżki łagodnie omijające narożnik muszą być drożne. Przy innych stykach dołączaj analogicznie tylko geometrię sąsiada, która może przecinać tor kapsuły. Na pełnej scenie powtórz walidację, sprawdź w szczególności wymagane wcześniej dojścia i sylwetki od Wałowej.
- kreta10 obejmuje tylko DCF3. Sprawdzaj geometrię, cztery wejścia od ulicy i siedem stopni na trzech torach przed otwarciem podglądu. W pliku qa/kreta10.py porównaj osie, podparcie, 11 otworów strychowych i 33 próbki wolnej przestrzeni nad stopniami. Próbki kapsuły mają zapas jednego stopnia przed progiem. To test prześwitu, nie symulacja chodu. Użyj siedmiu kadrów w tym pełnego widoku bordowych drzwi. Oryginalny dach ocenia się dopiero w pełnej scenie.
- weks19 tworzy jedynie DC36, cztery widoki narożnika, ściany od ulicy, markizy i latarni. Sprawdź obie elewacje w qa/wekslarska19.py. Od C130 wymagane są TW_19_SIDE i TW_19_APPROACH. Do oceny wcześniejszych wersji zachowaj ich walidatory.
- weks17 tworzy DC35, trzy ujęcia i sześć trójkątów oryginalnego dachu. Użyj qa/wekslarska17.py do sprawdzenia czterech osi, poziomu progów i 94 pozycji wzdłuż chodnika. Sprawdź przybliżony szyld i czy połać nie przenika przez lukarny.
- zak16 obejmuje DC37 od podwórza i DC38 przy wspólnym ogrodzeniu. Sprawdź 18 par, podpory balkonu i zadaszenie, klamki, ogrodzenie i obudowę w narożniku. Użyj qa/zakatna16.py także na pełnym logu. Wymagaj 852 pozycji kapsuły, 16 odcinków dwóch progów i pomiarów względem elementów poza fizyką.
- pass15 obejmuje DC37 i hotel E6DF. Wymagaj 12 par i zbliżenia DC37-bevel. Uruchom qa/passage15.py także na pełnym logu. Kontrola 600 pozycji kapsuły obejmuje wejście hotelowe. Osobno sprawdzaj obrys ozdobnych parapetów poza fizyką. Przy zmianie ich wymiarów w zakatna19.gd zaktualizuj obliczenia w passage_probes.
- weks15 obejmuje front DC37 ze stykiem DC38. Sprawdź 18 par, oba piętra, trzy okna poddasza, napisy, klimatyzator i bramę. Użyj qa/wekslarska15.py również na pełnym logu. Dla czterech wejść wymagaj 32 odcinków dopasowanych do gruntu i 20 pomiarów prześwitu względem pochyłej powierzchni. Różnica wysokości chodnika względem środka drzwi nie jest wysokością stopnia. Kontroluj 783 pozycje kapsuły.
- zak14 obejmuje DC38 od Zakątnej i styki z DC39 oraz DC37. Porównaj 12 par. Sprawdź próg na spadku gruntu, 324 pozycje kapsuły, osadzenie płyty balkonu i odstęp od rury. Stosuj qa/zakatna14.py także na pełnym logu. Parter za żywopłotem jest przybliżony.
- weks1 pobiera tylko węzeł Survey DCF2 i jego oryginalną siatkę z market.glb przez get_state. Bez instancjonowania sceny Rynku. Sprawdź 21 ujęć, 15 otworów, oba wejścia i 915 pozycji od Wekslarskiej oraz Zakątnej. W pełnym logu sprawdź wekslarska1.check, w tym przynależność kolizji do Survey DCF2. Próbę lokalną wykonuj przez spot660 z tym samym check_thresholds co gra.
- weks3 obejmuje tylko DCF1 i 6 trójkątów dachu. 13 kadrów, 3 wejścia, 15 próbek progów, 9 dojść, 468 pozycji ruchu. Przy zmianach na styku z nr 5 lub 7 użyj weks357. Ta próba ładuje tylko 3 kamienice i ich dachy, mierzy dojścia dla każdej z nich oraz zapisuje 12 ujęć. Sprawdź lampę nad żółtą częścią nr 3, kolano nr 5 i ciągłość wspólnej rury od niższej rynny nr 7 do wyższej nr 5. Przy integracji sprawdź także wekslarska3.check na pełnym logu.
- weks7 generuje wyłącznie DCEF, 19 trójkątów dachu i rzeczywisty front z south.gd. Porównaj 12 ujęć, 3 wejścia, 15 próbek progów, 9 dojść i 447 pozycji ruchu. Sprawdź mocowania obu skrzydeł lewej kraty oraz zamknięcie prawej. Zdjęcia dokumentują różne stany krat.
- weks5 generuje wyłącznie DCF0, 14 trójkątów dachu i front z south.gd. Sprawdź 16 kadrów w tym oba boki wystawki oraz kalenicę, 12 otworów, 5 próbek progu, 3 dojścia i 399 pozycji ruchu. Ostatnia oś na odcinku 7, pozostałe na 0. Na pełnym logu uruchom również wekslarska5.check i wekslarska7.check. Do kontroli styku dołącz tylko potrzebnego sąsiada. Pojedynczy front nie potwierdza styku ani tyłu od Zakątnej.
- weks13 obejmuje front DC38 i 4 trójkąty dachu. 12 par. Sprawdź dwa skrajne wejścia, 10 pomiarów progu, 396 próbek ruchu, numer, oba wiersze szyldu i oparcie czterech stojaków za szybą. Użyj qa/wekslarska13.py również na pełnym logu. Zaplecze wymaga osobnego sprawdzenia z narożnikiem DC39.
- weks11 obejmuje DC39 (Wekslarska 11 / Zakątna 12), 9 trójkątów dachu i DC38 konieczny dla kolizji przy Małych Schodach. Porównaj 16 par i nowe zbliżenie DC39-ridge. Sprawdź lukarnę, 10 ościeży, szyldy, 5 punktów progu i 657 pozycji kapsuły. Na ścianach wspólnych nie powinno być żadnych otworów. W pełnym teście sprawdź rynnę i drzwi D9A4 obok. Użyj qa/wekslarska11.py także na logu pełnego przejścia.
- weks9 obejmuje front D9A4 i 22 trójkąty dachu. Użyj 12 par. Sprawdź wejście, dwa kosze, obramowania witryn, szyld i oparcie klimatyzatora, pięć okien piętra, trzy lukarny oraz styki pionów z parapetami. Wymagaj qa/wekslarska9.py w obu logach i w wydaniu Windows. Po C151 wymagaj dziesięciu otworów od ulicy, bez otworów na ścianach wspólnych, dziewięciu dojść, piętnastu punktów progów i 813 pozycji kapsuły. Najbliższa trasa wzdłuż witryn jest odsunięta o 1,029 m ze względu na kosze. Od Zakątnej użyj weks9return. Sprawdź 17 ujęć, sześć otworów, ciągły cokół bez drzwi, wsporniki, żółte okiennice i donice. TW_W9_CLEAR liczy odstępy na podstawie brył. Od Wekslarskiej obejrzyj też oba skrajne wejścia i tabliczki 11 i 9. W pełnym otoczeniu sprawdź dach i styki z DCEF i DC39.
- weks4 obejmuje wyłącznie nr 4 (DCF5), 10 par i 5 detali. Wymagaj qa/wekslarska4.py w obu logach i w wydaniu Windows. Zweryfikuj trzy łuki, 32 otwory, 4 wejścia, 12 dojść, 20 próbek progów i 737 pozycji kapsuły. Obejrzyj cofnięcie portali, szczyt od Starej, bramę, parapety i stopę ściany na spadku. Do sprawdzenia styku po zmianach otworów, rynien lub dachu użyj weks46 (tylko DCF4 i DCF5, 12 kadrów). Wymagaj 31 i 30 trójkątów dachu i braku otworów na krawędziach 2 DCF4 i 1 DCF5. Weryfikuj przez qa/wekslarska6.py, funkcja joint również na logu Windows.
- weks6 buduje Wekslarską 6 (DCF4), 31 trójkątów dachu i grunt. Porównaj 12 par i sześć dodatkowych kadrów. Sprawdź szerokość okiennic, wsporniki, numer 6, kraty, łączenie cokołu przy ścięciu, dach i schody. W obu logach i w wydaniu Windows wymagaj qa/wekslarska6.py. Kontroluj 42 otwory, 6 wejść z ulicy lub podwórza, 4 stopnie, dwa spoczniki, 18 próbek dojścia, 30 progowych i 1264 pozycje kapsuły. Drzwi na piętrze prowadzą na galerię. Dodatkowo sprawdź wspólną ścianę z DCF5.
- bibi obejmuje wyłącznie DCF5, DCF4 i DCF3. Weryfikuj 11 par od Zakątka Bibi Sary i osiem par dla zachodnich ścian Krętej 10. Uzupełnij je widokiem DCF3-courtwest obejmującym całą dłuższą ścianę. Dla każdej próby z DCF3 wymagaj TW_K10_WEST i TW_K10_PIPE. Na ścianach 7 i 8 sprawdź 23 detale, w tym 5 okien, 8 wywietrzników, 9 blend i jedyne drzwi na ścianie 7. Sprawdź również trzy dojścia i pięć punktów progu. Porównaj skrajny tor kapsuły o promieniu 348 mm z rurą i obejmami, bo kolizja samego budynku nie obejmuje dekoracji. Użyj walidatorów wekslarska4, wekslarska6, joint i kreta10 dla próby bez okna, podglądu i pełnego wydania. Sprawdź dwie czerwone okiennice za kratami, jedną białą oś obok rury, kotwę, wejście i spadek cokołu. Wąskie ujęcia DCF5-grille i DCF5-red ujawniają przenikanie prętów przez okiennice. W pełnej scenie skontroluj jeszcze widok wzdłuż uliczki i zasłonięcia.
- weksyard obejmuje oficynę DCF4 i sąsiednią ścianę Krętej 10 (DCF3). Użyj do porównania dziewięciu par i sześciu dodatkowych kadrów od północy, w tym DCF4-court z widokiem ze strony Krętej i DCF4-vault pod galerią. Sprawdź spód sklepienia, kraty, balustradę i dojście, 33 punkty łuku, 5 trafień w pojemniki i drożność dojścia do szóstego wejścia. Wymagaj walidatorów wekslarska6 i kreta10. Przy murku kontroluj pięć trafień i 525 pozycji w ramach powyższych 1264. Obejmują oś Krętej, odsunięcia o 42 cm na obu odcinkach i przejście od podwórza. Obejrzyj także okap i kalenicę w DCF4-courtroof i DCF4-flashing. Po zmianie oficyny nie powtarzaj prób sklepu, gdy jego kod i geometrię potwierdza poprzedni test i nie ma wspólnego ryzyka.
- tickets buduje Bramę Pilzneńską 3 (DC94), pięć trójkątów dachu i grunt przy budynku. Obejrzyj 11 par i trzy dodatkowe kadry, w tym threshold od tyłu. Sprawdź spoczniki, żółte krawędzie, uchwyty i położenie ogłoszeń na szybach. W obu logach i w wydaniu Windows wymagaj qa/pilznenska3.py. Piętnaście otworów, trzy wejścia, oba spoczniki, dziewięć punktów dojścia, piętnaście punktów progów, dwie poręcze i 218 pozycji kapsuły. Zweryfikuj styki z E094 i DC36 w wydaniu.
- bp5 buduje jedynie E094 z 41 trójkątami dachu i terenem przy kamienicy. W 20 kadrach porównaj 13 par z bazą. Obejrzyj oba tylne progi w yard i return. Ujęcia plate, gate, local, relief i dish sprawdzają oba północne wejścia, drzwi od Szerokiej, dekorację i antenę. Sprawdź również narożnik gzymsu i kolano przy rynnie. Wymagaj qa/pilznenska5.py dla obu logów i wydania Windows. Kontroluj 69 otworów, 6 wejść z 18 próbkami dojścia i 30 punktami progów oraz 582 pozycje kapsuły, w tym 66 przy dwóch tylnych wejściach. Sprawdź przesłonięcia przez E148 i hotel w wydaniu.
- hotel buduje wyłącznie Zakątną 19 (E6DF), sześć trójkątów dachu i teren przy budynku. Po próbie bez okna sprawdź ten sam PCK w 20 ujęciach. Obejrzyj pionowy napis w upright. Porównaj 13 par z bazą. Ujęcie east pokazuje łącznik, return odsłania dalsze okna. Sprawdź czytnik, szyldy, profile okien, schody za szkłem i cztery lukarny. Walidator qa/zakatna19.py kontroluje 23 otwory, 5 donic, 3 punkty dojścia, 5 punktów progu, trafienia w drzwi i łącznik oraz 274 pozycje kapsuły. Powtórz walidację na logu wspólnego wydania Windows. Wtedy sprawdź również styki z sąsiadami i prześwit od Wekslarskiej.
- gate17 buduje Żydowską 17 (DCF7), w tym 20 trójkątów dachu, oraz jedną płaszczyznę kolizji DCF3 potrzebną przy skręcie. Porównaj 12 ujęć przed i po zmianie oraz dwa dodatkowe od podwórza. Sprawdź kratę, numer 17, szyld, wolne przejście przy Krętej, połączenia połaci i rynien. Walidator qa/zydowska17.py kontroluje 39 otworów, 4 wejścia, 12 próbek dojścia, 20 progowych i 348 pozycji kapsuły. Wymagaj też trafienia w DCF3 w dawnej prostej próbie za zakrętem. W testach narożnika dołączaj potrzebne ściany sąsiadów i sprawdzaj ich obecność. Powtórz go dla Windows.
- heritage buduje tylko Żydowską 8 (E08D), 16 trójkątów dachu, taras przy placu Rybnym 5 oraz przyległy teren z korektą wysokości placu Bimy. Użyj probe, a po nim podglądu tego samego PCK. W 17 kadrach porównaj 11 par ze stanem sprzed zmian. Sześć dodatkowych obejmuje parking, schody i wnęki. Uruchom qa/zydowska8.py również na logu Windows. Kontroluj 23 otwory, 7 paneli, 12 dojść, 20 punktów progów oraz 575 pozycji kapsuły, z tego 87 na schodach i spocznikach. Wymagaj przejścia łącznika do ścieżki zachodniej. To pomiary statyczne. W pełnym wydaniu sprawdź też sąsiednie ściany, ścieżki Bimy i widoki od Żydowskiej.
- gable12 wczytuje wyłącznie nr 12 (E08F), w tym 27 trójkątów dachu. Kadr eaves obejmuje uskok połaci nad daszkiem i rynną, gallery pokazuje położenie galerii względem rury. Sprawdź 47 otworów, 218 pozycji kapsuły, 3 dojścia i 5 pomiarów progu w qa/zydowska12.py. Stosuj ten sam walidator do logu pełnego przebiegu. Osiem ujęć ma bazę lokalną sprzed zmian. Dla par Windows zachowaj 7 kamer od wschodu. Ujęcia dodatkowe z innych stron oceniaj osobno.
- innroof sprawdza sam styk połaci nr 16 w trzech ujęciach. lanepair dodaje nr 12 do kontroli wzajemnego przesłaniania ścian i drogi 909984881. Kamera E090-join musi pokazać domknięty uskok dachu. Skontroluj 447 pozycji między skwerem a ulicą w qa/skwer.py. Przy pełnym przebiegu wykonaj też qa/zydowska12.py i qa/zydowska16.py. Tylko przy pierwszym przejściu od C134 dodaj --c137-skwer oraz --baseline-only DCF7 w historic_check.py. Zachowaj wszystkie 328 par C134, osobno 25 nowych kamer i siedem dla DCF7.
- inn buduje tylko Żydowską 16 (E090), w tym 36 trójkątów przedniej połaci. Sześć ujęć sprawdza lukarny, oznaczenie, obie bramy i dojścia. Wymagaj 104 pozycji kapsuły, 6 trafień w ścianę, 6 pomiarów podejścia i 10 próbek progu. W pełnym logu uruchom `python -B qa/zydowska16.py LOG_INSPECT` i porównaj dodatkowo E090-link na styku z nr 18. Kontroluj kadry w qa/test_street_framing.py przed uruchomieniem silnika.
- florence wczytuje Dom Florencki i Żydowską 18, kontroluje dachy, 3 tory pod łukiem, 7 arkad i otwory. florencejoin włącza dodatkowo fasadę nr 22 i widok styku, bez budowy ogrodu. florenceroof ogranicza kontrolę do pięciu kadrów połaci i styku. Pomiary dostępu i brak otworów na wspólnej ścianie muszą przejść również w pełnym logu przez qa/florence.py. Dla całej trójki sprawdź też qa/zydowska19.py i qa/test_street_framing.py.
- stylframe ogranicza próbę do dwóch szerokich kadrów DCF6. W test_street_framing.py kontroluj położenie kamer względem wszystkich obrysów, w tym niewczytanych budynków.
- styl obejmuje tylko Żydowską 19. Sprawdź dwa czerwone stopnie, rozstaw okien, parter, cokół od północy oraz wysokości drzwi. styljoin dodaje Krętą 10, dwa ujęcia i kontrolę progu po drugiej stronie rury. Stosuj do styku budynków i widoku w osi ulicy. Lokalne sceny nie zawierają oryginalnego dachu. Ujęcie DCF6-walk uzupełnia zasłoniętą starszą kamerę pedestrian.
- weksjoin tylko dla styku obu ścian i dachów. Dwie kamienice, dziesięć trójkątów i osiem widoków łącznie. Kontroluj ciągłość gzymsów przy narożniku, przerwy w cokole przy drzwiach, brak szyb i lamp na wspólnych ścianach oraz odstęp witryny od ościeżnicy. W pełnym przebiegu porównaj wcześniejsze kamery z C129 i sprawdź oba walidatory.
- court wczytuje E7C8 z podium, murem, zachodnim przejściem, schodami i małą architekturą na jednym wycinku terenu o boku 48 m. Sprawdza brak kolizji z innymi korektami progów. Nie uruchamia pełnego przygotowania sąsiednich dzielnic. Najpierw --probe i qa/bima_court.py, potem tylko podgląd prawego monitora, --verify i dziesięć ujęć. Sprawdź 1369 pozycji kapsuły, 30 kontaktów pochylni i sześć kolizji wyposażenia. Nie zaliczaj tego jako spaceru gracza w ruchu.

Porównanie pełne C131 z C129 wymaga 24 dotychczasowych obiektów i --c131-court. Zostaw 296 kadrów parowanych i dodaj dokładnie 14 ujęć uzupełniających. Stare Waska-bima i DB73-gallery są nisko po podniesieniu terenu, porównuj je wraz z nowymi Waska-upper i DB73-lane. Sprawdź również qa/wekslarska17.py, qa/wekslarska19.py i qa/bima_court.py na pełnym logu. Flagi poprzednich migracji nie dotyczą tego przejścia.
- z22 tworzy samą E092 do kontroli ściany, wejścia i szczytu. Od C126 pięć ujęć obejmuje obydwa piętra, wysoki portal, tynk muru, drzwi i bramkę. Dla wysokiego szczytu i styku z murem BP4 użyj garden. Próbnik pobiera 22 trójkąty dachu i 42 ścian z oryginalnego modelu. Wymaga 40 kluczy wierzchołków. Nie wycinaj skosu, nie twórz instancji dzielnicy. W tym zakresie nie oceniaj zamknięcia ogrodu od wschodu.
- garden dodaje do E092 tylko BP4. W jednym procesie sprawdza obie strony furtki, dwa mury, styk z sąsiadem oraz letnią koronę klonu w ostatnim z 11 ujęć. Lokalny kadr letni służy wyłącznie ocenie ogrodu. W pozostałych ujęciach obowiązuje zima. Zakresy z E092 wymagają kompletu pomiarów qa/ogrod22.py. Trzy kraty muszą zatrzymać promienie, trzy punkty prześwitu muszą być wolne. Sprawdź kontakt z pniem, ławką i otwartym skrzydłem oraz 130 pozycji kapsuły od wejścia kamienicy przez furtkę. Powtórz walidację na historic.log razem z qa/pilznenska4.py.
- bp4 tworzy jedną kamienicę z bramą, murem i ogrodzeniem. Pokazuje sześć kadrów, w tym zbliżenie progu. bp4join jest potrzebne wyłącznie do kontroli połączeń z E092 i E093. Obejmuje te trzy posesje, osiem trójkątów dachu E093 i pięć kadrów. Sprawdź lukarny, ciągłość ceglanego muru, łuk, cokoły i ościeża. Bez okna i w podglądzie qa/pilznenska4.py sprawdza próg względem płaszczyzny drzwi cofniętej o 20,5 cm, 5 promieni przez ogrodzenie i 219 pozycji kapsuły na czterech trasach. Sam bp4 nie dowodzi drożności przy ścianach sąsiadów. W wydaniu powtórz kontrolę na historic.log.

## Przykład kontroli fasady

Windows, Python 3.11+, Pillow, katalog v660-dev/game i prywatna baza w ../base. Po każdej zmianie źródeł używaj nowej nazwy. Nie kontynuuj po błędzie. Nie otwieraj próbnego EXE bezpośrednio.

```powershell
$area = 'db74'
$name = "test-$area-$([guid]::NewGuid().ToString('N').Substring(0,8))"
$dir = "../qa/spot/$name"
python -B -m unittest discover -s qa -p test_spot660.py
if ($LASTEXITCODE -ne 0) { throw 'Błąd testów narzędzia' }
python -B qa/spot660.py $name --probe $area
if ($LASTEXITCODE -ne 0) { throw 'Nieudana kontrola geometrii' }
```

Zakończ na tym etapie, gdy wynik bez okna rozstrzyga pytanie. Jeśli potrzebny jest obraz, po sprawdzeniu dostępności prawego monitora kontynuuj w tej samej sesji PowerShell. Dla tej pracy dozwolony jest wyłącznie [mały podgląd](ISOLATION.md) na dodatkowym prawym ekranie. Nigdy interactive, pełny ekran ani background. Nie żądaj aktywacji okna. Brak monitora oznacza oczekiwanie na obraz i kontynuację pozostałych prac.

```powershell
if (!(Test-Path "$dir/probe.json") -or (Test-Path "$dir/isolation.json") -or (Test-Path "$dir/override.cfg")) { throw 'Sprawdź katalog próby' }
python -B qa/engine660.py --mode preview --right-window --timeout 65 $dir --log-file "preview-$area.log" --quit-after 600 -- --spot660 "--area=$area"
if ($LASTEXITCODE -ne 0) { throw 'Błąd podglądu' }
python -B qa/spot660.py $name --verify $area
if ($LASTEXITCODE -ne 0) { throw 'Niepełne dowody' }
```

Sprawdź oba logi, zapis izolacji i obrazy spot-NAZWA. Zapisz czas pierwszej klatki i całego procesu osobno od budowy pakietu. Brak błędów w logu i poprawne pliki to warunki techniczne. Obejrzyj kadr i porównaj go z referencją. Osobny badacz dokumentuje pochodzenie, datę, kierunek zdjęcia i niepewność. Niezależny od autora recenzent wskazuje różnice. Popraw uwagi i ponów tylko dotknięte próby.

## Odbiór i przekazanie

Lokalne próby mają local_only. Bez wpisów render, review lub PASS na ich podstawie. Dla odbioru [pełnej sceny](../docs/v660/historic.md) wymagane są sprawdzone logi i izolacja, sześć publicznych widoków obiektu, zgodność kamer i niezależna ocena. W historic_check.py wymagaj braku missing i mismatches oraz matched == frames == baseline dla całej pary. Dodatkowe kamery wymagają dopasowanej bazy. Próg A+ wynosi 90, A 85, B 80, C 70. Bloker wyklucza PASS.

Wykonaj odpowiednie testy funkcjonalne, przy wydaniu zweryfikuj Windows i odtworzenie EXE oraz PCK z Sources. Utrzymuj [retencję trzech wydań](RETENTION.md). Zapisz checkpoint, pomiary, uwagi i kolejny krok. Sprawdź ponownie SHA zdalnego main i zachowaj równoległe zmiany. Tylko zweryfikowane źródła i publiczne wyniki trafiają na main. Prywatne paczki i atlas zapisuj raz w bibliotece projektu. Nie publikuj surowych referencji, danych prywatnych, EXE, bazowego PCK ani cudzej muzyki.

## Oddzielny pomiar animacji na Burku

Przy odbiorze wydania zachowaj oryginalne logi obu prób w jednym katalogu unpacked. Szybka seria kamer może opuścić Burek przed drugą próbką ruchu. Jeżeli w historic.log brakuje wyłącznie wpisu TW660 Burek animated, użyj historic_check.py z opcją `--startup-market` po udokumentowanym teście startów tej samej paczki. Skrypt wymaga zgodności SHA256 EXE i PCK z manifestem, kopii historic.log w captures, identycznych pomiarów sceny, 84 startów (75 w wydaniach przed MOS-056) i potwierdzonego ruchu wszystkich 12 osób w menu.log. Zapisz osobno źródło pomiaru. Nie przypisuj ruchu testowi GPU. Opcja odrzuca istniejący wynik ruchu w historic.log, nawet jeśli jest nieudany. Nie uzupełniaj logów ręcznie. Bez dowodu pozostaw wynik otwarty.

## Wspólny przebieg odbioru i zbieranie bazy

Jeśli trwa odbiór wydania i następne obiekty nie mają zestawu porównawczego, dopisz ich identyfikatory na końcu --only i zwiększ --count o tę samą liczbę. W historic_check.py podaj je wyłącznie po `--baseline-only`, rozdzielone przecinkami. Narzędzie wymaga każdej dotychczasowej pary i dokładnie siedmiu nowych widoków na każdy wskazany obiekt. Weryfikuje ustawienia, kompletność i obrazy. Dodatkowe kadry służą wyłącznie jako baza do następnej iteracji. Nigdy nie licz ich jako par ani jako odbioru. Bez tej opcji zestawy muszą być identyczne. Dla C120 oczekuj 113 par C119, 14 nowych kadrów DBAB i DAC2, razem 127. Nie generuj bazy ponownie po uzyskaniu prawidłowych zdjęć.

Dla C140 względem C137 zachowaj 25 obiektów i 360 wcześniejszych kadrów. Użyj --c139-heritage (zestaw kamer z odrzuconego C139), bez --baseline-only. Oddziel 31 nowych szczegółów od par. Sprawdź też widoki sąsiednich obiektów przy Bimie, Żydowskiej i Krętej.

C129 po C125 (C127 odrzucono przy kontroli narożnika, C128 tylko bez okna przed rewizją konsol) wymaga --c126-returns --c127-waska --baseline-only E7C8,DC35,DCF6,DD16,E08D,E08F i dotychczasowych 18 identyfikatorów. Cztery elewacje od Wąskiej, podejście i dachy oraz cztery widoki placu uzupełniają poprzednią bazę. Nowe ujęcia wymagają późniejszego porównania. Zachowaj wszystkie trzy pary Waska-west, east i bima z C125. Sprawdź TW_WASKA_STAIR i oba rzędy wsporników przy szybach D7A6. Po zmianie kamer sprawdzaj też ujęcie DB74-gallery pod kątem zasłonięcia przez E090.

W pierwszym przejściu z C151 zachowaj 32 identyfikatory i --count=32. W historic_check.py dodaj wyłącznie --c157-zakatna. Wymagaj 589 par i 90 nowych ujęć (17 DC39, 24 DC38, 49 DC37), razem 679. Po utworzeniu bazy nie ponawiaj flagi. Sprawdź 84 starty. Na pełnym logu uruchom również wekslarska11.py, wekslarska13.py, zakatna14.py, wekslarska15.py, passage15.py i zakatna16.py. Sprawdź wizualnie wspólne ściany, rynny, balkon, przejście hotelowe, zieleń i wejścia. Pełne przejście służy integracji paczki. Do drobnych poprawek używaj tylko odpowiednich scen lokalnych.

W pierwszym przejściu po C146 zachowaj 32 identyfikatory, --count=32 i dodaj w historic_check.py wyłącznie --c151-bibi dla nowych kamer. Wymagaj 525 par i 64 nowych ujęć (weksyard, bibi, weks9 i weks9return), razem 589. Sprawdź oba styki Krętej 10, dach Wekslarskiej 9 i zasłonięcia na Zakątnej. Po integracji Mościckiego wymagaj 84 startów. Nie powtarzaj dodawania baz po uzyskaniu poprawnego zestawu.

Dla pierwszego przejścia z C143 użyj w grze dotychczasowych 25 obiektów i dopisz na końcu --only siedem kolejnych w porządku DC94,DCF4,DCF5,D9A4,DC39,DC38,DC37, razem --count=32. W historic_check.py pozostaw 25 poprzednich identyfikatorów i dodaj --c146-weks --baseline-only DC94,DCF4,DCF5,D9A4,DC39,DC38,DC37. Oczekuj 429 par, 47 szczegółów i 49 nowych kamer, łącznie 525. Nie powtarzaj --c143-hotel. Sprawdź obrazy, styk nr 4 i 6, widok przy kasie z BP4 i E094, okna od Starej i przesłonięcia przy przeciwległej pierzei. Nowe ujęcia są bazą do kolejnego wydania. Wtedy wymagaj już wszystkich 525 par. Nie generuj pełnej sceny do sprawdzenia drobnej poprawki.

Tylko przy pierwszym dodaniu 18 kamer Zakątnej 19 i 20 kamer Bramy Pilzneńskiej 5 do C140 użyj --c143-hotel. Wymagaj 391 niezmienionych par, bez wycofania kadrów i bez --baseline-only. W następnych wydaniach wymagaj par również dla tych 38 kamer. Test obrysów musi też obejmować BP4 spoza parcels.json. Odrzuć zasłonięte ujęcia. Dla tej serii wymagamy odchylenia standardowego jasności powyżej 12 oraz przeglądu wizualnego. Sprawdź wspólny narożnik, zasłonięcia szczytu przez Szeroką 3 i kadry za hotelem. Zachowaj starsze pary nawet przy przesłonięciu. Dodatkowe zbliżenie ma osobny identyfikator.

Przy pierwszym dodaniu dziesięciu szczegółów C126 względem C125 użyj --c126-returns. Wymagane są poprzednie widoki wszystkich trzech posesji, łącznie z nową pozycją E092-detail z C125. Późniejsze porównania muszą uwzględniać również te dziesięć kadrów jako pary. Zbadaj log wydania za pomocą tych samych trzech walidatorów co lokalnie.

Tylko w porównaniu C124 z C125 użyj --c125-garden i --baseline-only DCF3,DC36,E6DF,DDB3. Stary widok views/E092-detail wypadł w murze. Nowy pokazuje istniejące wejście od Żydowskiej. Sprawdzaj obie pozycje, pole widzenia i profil. Zachowaj stary obraz w atlasie, wyłącz E092 z odbioru w tym przejściu. Przy kolejnych porównaniach uwzględnij siedem kamer E092 i wszystkie widoki dodatkowe. Każda niezadeklarowana zmiana kamery zatrzymuje walidację.

Przy przejściu z C122 do C124 kamera historic-twL02-junction znalazła się w obrysie nowej kamienicy. Tylko przy dodawaniu BP4 do bazy użyj jednorazowo --bp4-junction łącznie z --baseline-only. Wymaga to usunięcia dokładnie tej kamery z nowego zestawu i dodania historic-twL02-junction-east. Zachowaj oryginalny kadr w archiwum. Bez pary pozostają oba widoki skrzyżowania. Wszystkie pozostałe kamery muszą się zgadzać. Od porównania z C124 obowiązuje nowy kadr.
