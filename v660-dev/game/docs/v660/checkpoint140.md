# W660C140 - Żydowska 8 i 17, plac Rybny i zakręt Krętej

[Kod gry](https://github.com/MaciejPotas/TarnowWalk/commit/e3515e420a429e16d2c537648da151dcca500da0), [pomiary](check140.json), [stan odbioru](historic_state.json), [QA](../../qa/README.md), [opis nr 8](checkpoint138.md).

## Zmiany i materiały

- Plac Rybny 5, Żydowska 8. [Zdjęcia MZB](https://mzb.tarnow.pl/strona/39-zydowska), [adres](https://kirkut-tarnow.pl/en/contact/), [widok od Bimy](https://commons.wikimedia.org/wiki/File:Bima_Starej_Synagogi_w_Tarnowie_(marzec_2021).jpg). Trzy wejścia, trzy łukowe okna, szczyt, oficyna, taras, siedem wnęk wystawowych i spoczniki schodów. W rejestrze wyświetlany nr 5 zastępuje importowany nr 7.
- Żydowska 17. [Widok od nr 19](https://commons.wikimedia.org/wiki/File:Ulica_%C5%BBydowska_w_Tarnowie_-_widok_z_Domu_Florenckiego.jpg), [od skweru](https://commons.wikimedia.org/wiki/File:202207_Sign_of_Skwer_Starej_Synagogi.jpg), [przy nr 15](https://www.mzb.tarnow.pl/uploads/z15_po_polnoc.jpg), [brama od tyłu](https://www.mzb.tarnow.pl/uploads/z15_po_poludnie.jpg), [okno nad bramą](https://www.mzb.tarnow.pl/uploads/z15_przed_poludnie.JPG). Siedem osi na dwóch piętrach, trzy wejścia od Żydowskiej, cokół z płytek, ciemna blacha na 20 trójkątach, dwa wole oczy. Od Krętej brama z kratą, po jednej osi. Tabliczka z nr 8 według zdjęcia, bez dopisania adresu do rejestru. W miejscu domowego regału w witrynie są ubrania, litery szyldu wystają z elewacji. Układ podwórza, wymiary, łącznik w nazwie butiku i kominy szacowane.
- C139 odrzucono. Na końcu prostej próby przy Krętej kapsuła trafiła w prostopadłą ścianę DCF3. C140 zachowuje tę próbę i wymaga trafienia w ścianę. Dwa tory idą wzdłuż chodnika i skręcają ku wylotowi Krętej. Do miejscowego testu dodano tylko konieczną ścianę DCF3. Każdy tor ma 25 próbek przy bramie i 31 za zakrętem. W siedmiu parach C139 zmieniły się parametry kamer. Przywrócono wysokości obserwacji Bimy z C137 i cel przy środkowym wejściu E08D. Nowe ujęcia umieszczono po widokach E08F.

## Windows

- 365 testów QA i 6 floty, sprawdzenie 295 źródeł i plików wydania względem manifestu. 75 startów bez błędu. 12 animowanych klientów. Rejestr pomiarów obejmuje 2073 wejścia. 1431 próbek trasy i 54 punkty przejść Wałowej, 1369 pozycji przy Bimie, 84 punkty obwodu i 447 na dojściu do Żydowskiej.
- Zakresy heritage i gate17 zajęły odpowiednio 13,05 i 13,40 s w ostatnich podglądach. Jeden pełny przebieg C140 po odrzuconym C139, 119,32 s bez przejęcia fokusu. Ładowanie do 100% trwało 72,31 s. 360 par zgodnych z C137 i 31 ujęć dodatkowych, w tym 17 E08D i 14 DCF7. Kontrole dróg są statyczne, nie potwierdzają sterowania postacią.
- Po 12 pomiarów dojścia i 20 próbek progów dla każdej kamienicy. E08D 575 pozycji, w tym 87 na schodach tarasu i spocznikach, różnica do 8,55 cm na 17,7 cm trasy. DCF7 348 pozycji z maksymalną różnicą 9,8 mm. Otwory 23 i 39. Dostęp sprawdzano niezależnie od kadrów zachowanych do porównania.

## Niezależny odbiór

- Żydowska 8, E08D PASS 90/100. Siedem par, 17 dodatkowych widoków i dziesięć par z otoczenia Bimy. Trzy łuki, układ parteru, uskok, szyld i dwie pary okien szczytu odpowiadają zdjęciom. Balustrady dochodzą do schodów. 575 pozycji bez blokad, także przy siedmiu wnękach. Grafika okiennic i plansz, posadzka, kominy i tylne drzwi przybliżone.
- Żydowska 17, DCF7 PASS 86/100. Siedem zgodnych par i 14 ujęć szczegółowych. Sklep z ekspozycją odzieży i osobnymi literami. Potwierdzono narożnik przy DCF3, 348 pozycji na obu torach, 12 dojść i 20 próbek progów. Ciemna witryna, uproszczone tynki od Krętej i podwórze, brak drobnych anten.
- Razem 27 PASS i 283 otwarte, w tym 280 do zbadania, 2 FAIL i jeden do recenzji.

## Do wznowienia

- Zachować wszystkie 391 kadrów, 25 identyfikatorów, bez ponownego --c139-heritage. Dla kolejnych obiektów dokładać tylko nowe widoki i nie zmieniać kolejności poprzednich. Osobno kontrolować zasłonięcia i styki z sąsiadem.
- E6DF, [Aparthotel Zakątna](https://www.it.tarnow.pl/object/aparthotel-zakatna/). Porównać obie elewacje z fotografiami 6, 7, 8. Wymaga jednego wejścia pośrodku zachodniej ściany, czterech lukarn, szczytu z dwiema osiami, przeszklonego łącznika i donic. Nie powtarzać DC35. Następnie E094 od Bramy Pilzneńskiej i Szerokiej, dalej pozostałe uliczki. D7D1 wstrzymany. Bez zmian płyty Rynku, Ratusza i kościoła.
