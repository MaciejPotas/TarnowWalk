# W660C137 - dojście ze skweru Starej Synagogi

[Kod gry](https://github.com/MaciejPotas/TarnowWalk/commit/b9f4811c70cb39410384fae17786e8cbeaf2ea17), [wyniki pomiarów](check137.json), [stan odbioru](historic_state.json), [próby miejscowe](../../qa/README.md), [front nr 16](checkpoint135.md), [Żydowska 12](checkpoint136.md).

## Widok od Bimy

- [Zdjęcie z 2009](https://commons.wikimedia.org/wiki/File:Tarnow_bima_2.jpg), [widok z 2015](https://commons.wikimedia.org/wiki/File:Tarnow_bima_3.jpg), [skwer w 2021](https://commons.wikimedia.org/wiki/File:Synagogue_Square_in_Tarn%C3%B3w.jpg) i [alejka w 2022](https://commons.wikimedia.org/wiki/File:202207_Sign_of_Skwer_Starej_Synagogi.jpg). Na zachodniej ścianie nr 16 usunięto powtarzalne wejścia i rzędy okien. W osi pod kalenicą pozostają dwa okna i mały otwór strychowy. Dodano ślady wsporników i własne uproszczone sylwetki ptaków. Obok alejki latarnia, tabliczka, kamień i żywotniki. Zachowano otwarte dojście do ulicy. Po uwagach uzupełniono roślinność, podpory i zamknięto styk dachu przy uskoku.
- Przed połączeniem sprawdzono nr 16 osobno w inn, nr 12 w gable12. Później obie ściany w lanepair, a domknięcie połaci w innroof. Podglądy odpowiednio 12,04 s, 13,70 s, 15,60 s i 14,18 s. Mierzone od uruchomienia gry, bez przygotowania źródeł i bez czasu w kolejce. Do numeru 12 przyjęto wejście w drugiej osi. Przy nr 16 wariant szyldu według zdjęcia TCI.

- Wizualna kontrola ściany wschodniej nr 12 obejmuje tylko fragment widoczny po lewej na [zdjęciu z oferty BEST-DS-15491](https://www.bestate.com.pl/photos/ofs_71/offer_7126334/110044017_550_440_0_1_1.jpg). Adres zdjęcia bywa niedostępny. W wyszukiwarce obrazów użyto frazy Tarnów "Żydowska 16" dom pod murami BEST-DS-15491 Kamienica Tarnów. Na pierwszym planie jest nr 16 w późniejszym wariancie.

## Windows

- 364 testy QA i 6 floty, 292 zasoby źródłowe. 75 startów i 12 animowanych klientów. 2074 pomiary wejść. Wałowa bez przeszkód w 1431 próbkach i 54 pozycjach przejść. Przy Bimie sprawdzono ponownie 1369 pozycji i 84 punkty obwodu. Na drodze 909984881 trzy tory po 149 pozycji. Testy statyczne.
- 115,95 s podglądu po 30,03 s oczekiwania na dostęp do GPU. Bez zmiany fokusu. 328 zgodnych par z C134. Osobno 25 nowych kamer przy nr 12 i 16 oraz siedem pierwszych ujęć DCF7. Widoki standardowe E08F i E090 pokazują głównie boczne elewacje po obu stronach alejki. Na froncie E090 dodatkowo porównano pary views/E091-right i historic-E091-front. Nie ma pełnej pary frontu nr 12 od ulicy w Windows. Zachowano osiem par miejscowych w jednorodnej scenerii.

## Niezależny odbiór

- Żydowska 16, E090 PASS 86/100. Dwa portale od ulicy z sześcioma trafieniami dojść i dziesięcioma pomiarami progów. Na zachodzie zasłonięty przyziemny fragment oszacowany. W porównaniu z fotografią skweru z 2021 brakuje drzewa i koszy przy ulicy. Tynki, tabliczki i proporcje lukarn uproszczone.
- Żydowska 12, E08F PASS 89/100. 47 otworów, 218 pozycji kapsuły, trzy trafienia ścieżek i pięć próbek progu. Brakuje cienkiej ciemnej linii przy gzymsie wschodnim. Kraty od ulicy, wymiary galerii i stolarka są częściowo przybliżone. Standardowy detail pokazuje tynk, a right częściowo roślinność. Uzupełniają je entry, side i gallery.
- Łącznie 25 PASS, 285 otwartych, w tym 282 do zbadania, 2 FAIL i jeden do recenzji. Odbiór całości pozostaje otwarty.

## Do wznowienia

- Przed następną zmianą zachować wszystkie 360 kamer C137. Włączyć DCF7 do zwykłej listy. Nie dodawać już --baseline-only DCF7 ani --c137-skwer. Kontrolować położenie kamer również względem obrysów sąsiadów poza lokalnym zakresem.
- Żydowska 8 E08D. [MZB po remoncie](https://mzb.tarnow.pl/strona/39-zydowska), [taras](https://commons.wikimedia.org/wiki/File:Bima_Starej_Synagogi_w_Tarnowie_(marzec_2021).jpg). Liczyć trzy łukowe okna i trzy wejścia od Żydowskiej, dwa okna pod szczytem, dwa w szczycie i jedno małe przy ziemi od Bimy. Dalej oficyna, taras z siedmioma tablicami, murki i poręcz. Sprawdzić grunt i przejście 909984882.
- DCF7. [Od skweru](https://commons.wikimedia.org/wiki/File:202207_Sign_of_Skwer_Starej_Synagogi.jpg), [od strony nr 19](https://commons.wikimedia.org/wiki/File:Ulica_%C5%BBydowska_w_Tarnowie_-_widok_z_Domu_Florenckiego.jpg), [styk z nr 15](https://www.mzb.tarnow.pl/uploads/z15_po_polnoc.jpg), [od Krętej](https://www.mzb.tarnow.pl/uploads/z15_po_poludnie.jpg). Siedem osi na dwóch piętrach, łuk z kratą od Krętej 8. Porównać istniejące nr 11, 13 i 15 przed zmianami. Dalsza kolejka obejmuje Zakątną i Szeroką. D7D1 wstrzymany. Ratusz, płytę Rynku i kościół pozostawić bez zmian.
