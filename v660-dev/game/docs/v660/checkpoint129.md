# W660C129 - Wąska od Bimy, Kręta i Żydowska

[Kod gry](https://github.com/MaciejPotas/TarnowWalk/commit/e9f174ccd608e4ec107ab36f01c5e8f37fa75eac), [pomiary](check129.json), [kolejka](historic_state.json), [lokalne QA](../../qa/README.md), [opis zmian C126](checkpoint126.md), [zdjęcia galerii](references126.md), [uliczki](references125.md).

## Przebieg

- C127 odrzucono. Prosta poprowadzona 0,827 m od ściany Wąskiej 8 weszła w wystający narożnik DC5F. Bryła sąsiada pozostaje bez zmian. W próbie lokalnej dodatkowe dwie płaszczyzny muszą zatrzymać kapsułę na poprzedniej linii. Obie badane trasy mijają narożnik od strony ulicy.
- C128 tylko bez okna. Po recenzji przesunięto konsole przy klatce Wąskiej 10, przyciemniono przeszklenia i dodano dwa kominy. Wąska 12 ma dwie wnęki i jasny pas tynku. Na [zdjęciu Wąskiej 14 od Bimy](https://odtur.pl/data/thumbs/places/5/71/57166/1200x800/2018_tarnow__bima_starej_synagogi_01.jpg) widać wylot pod pierwszą anteną i ciemny otwór między pierwszą i drugą osią. Próg jest zasłonięty. Przesunięto istniejące tylne wejście, nie dodano kolejnego. Kamera DB74-gallery po korekcie omija E090. Zachowane przednie elewacje Wałowej, Ratusz, posadzka Rynku i kościół.
- C129 po recenzji. Zakres waska10, dwa ujęcia w 14,18 s. Zakres waska, cztery kamienice, 39 trójkątów dachów i narożnik sąsiada, dziewięć ujęć w 14,29 s. Materiał dachu zastępczy tylko w podglądzie lokalnym. Pełne Windows x64 w 106,54 s na dodatkowym ekranie, bez przejęcia fokusu. 230 zgodnych par z C125, 66 pierwszych ujęć, żadnych braków. Nowy materiał obejmuje też DC35, DCF6, DD16, E08D, E08F i E7C8. Nie daje im odbioru.

## Wyniki

- 285 zasobów, 360 testów QA i 6 floty, 75 prób startu bez błędu, ruch 12 osób na Burku. Na Wałowej 1431 próbek od Rybnej do Lwowskiej, bez przeszkód, do 1,59 cm różnicy, 54 pozycje w przejściach, 84 przy Bimie. Brak pomiaru migotania podczas jazdy.
- Na Wąskiej 546 pozycji kapsuły w dwóch torach, największy skok 0,97 cm. 78 wsporników pod siedmioma galeriami. 21 kontroli powierzchni płyt. Sześć wejść, przy nich 18 dodatkowych prób. Na Krętej sprawdzono 33 pozycje przy siedmiu stopniach, w ogrodzie 130 pozycji i 6 promieni. Kontrole statyczne.

## Niezależny odbiór

- Wąska 8, 10, 12, 14 od Bimy, odpowiednio 88, 87, 90 i 88 na 100. To te same cztery posesje co Wałowa 37, 39, 41 i 43. Nie liczyć ponownie. Recenzenci potwierdzili brak regresji po stronie Wałowej. Uproszczone tynki, stolarka i górne otwory od strony Fortecznej. Mur placu i zieleń od strony synagogi pozostają otwarte.
- Żydowska 22 PASS 87/100. Szesnaście par i trzy nowe kadry. Potwierdzono poprawki portalu, gzymsów i krat. Funkcja portalu nieustalona. Kręta 10 PASS 86/100. W imporcie Wekslarska 10. Uproszczone instalacje i dach. Kadr pedestrian zasłonięty w obu wersjach. Poziom pieszego oceniono z par historic-DCF3-east, door i corner.
- Wekslarska 19 FAIL 72/100. Zachować ścianę 2, przebudować ścianę 3. [Widok z ogrodu](https://www.not-tarnow.pl/index.php/2025/07/ogrod-jednego-drzewa-nowy-projekt-w-tarnowie/) potwierdza cztery osie, białe półkola, boniowanie, narożną latarnię i daszek. Oś wejścia pod nim jest hipotezą. Granica DC35 po 11,77 m. Nie przenosić balkonu z sąsiedniej posesji.
- Razem 17 PASS i 293 otwarte. D7D1 wstrzymany. Następne DC36, styk DC35, Bima z [murem i schodami](https://www.trasadlabobasa.pl/image/10497.jpg) i [zachodnim przejściem](https://commons.wikimedia.org/wiki/File:2018_Tarnów,_Bima_starej_synagogi_06.jpg). Dalej Żydowska, Zakątna, Szeroka i pozostałe uliczki Rynku. Porównywać 296 ujęć na bazie C129, bez flag migracji C125. Nie powtarzać zaakceptowanych prac.
