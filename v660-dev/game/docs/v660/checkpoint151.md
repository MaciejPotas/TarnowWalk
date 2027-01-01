# W660C151 - Wekslarska, Kręta i Brama Pilzneńska

[Kod gry](https://github.com/MaciejPotas/TarnowWalk/commit/00c38ca56248b49afbe267154a1e4bb57d4150ff), [pomiary](check151.json), [stan](historic_state.json), [procedura QA](../../qa/README.md), [pierwsza iteracja frontu](checkpoint150.md), [Kręta](checkpoint149.md), [Bibi Sary](checkpoint148.md), [podwórze](checkpoint147.md).

## Wekslarska 9 / Zakątna 10

- Zbliżenie lokalu pokazywało tylko środek elewacji. Dopiero [widok od nr 11](https://fotopolska.eu/1772/1772384/Tarnow_Wekslarska_11.jpg) oraz [zdjęcie nr 7](https://fotopolska.eu/2251/2251164/Tarnow_Wekslarska_7.webp) potwierdziły dwa skrajne wejścia. Dodano oba komplety drzwi z łukami, tabliczki 11 i 9, lampę, nadświetla, szare opaski okien i metalowe barierki. Skorygowano lukarny.
- [Widok od Małych Schodów](https://fotopolska.eu/1631/1631857/Tarnow_ul_Zakatna.jpg) i [zimowy widok Zakątnej](https://images.hive.blog/DQmYbEAoXpUPsu6T1BmF9sL4ShJTgPffPwQzUAxGkVThLg8/IMG_9286-crop.jpg) potwierdziły ciągły cokół. Usunięto tylne drzwi. Powstały trzy osie z żółtymi okiennicami, kraty, balkon ze wspornikami i bocznymi kratownicami, donice, tylny szczyt lukarny i pokrycie dachu. Stan otwarcia skrzydeł, wzór balustrady, roślinność i stolarka są przybliżone.
- weks9return objął tylko D9A4, teren i 22 trójkąty pomiarowe. 14 par, 3 nowe kadry, następnie 17 par po korektach. Po uwagach recenzenta zmieniono wsporniki, rozstaw otwartych skrzydeł, podparcie donic i łuki. Pomiar brył potwierdził 97,5 mm zapasu nad deskami, 20 mm pomiędzy skrzydłami i kontakt donic z płytą. 16 otworów, trzy wejścia, 9 prób dojścia, 15 próbek progów do 4,47 mm. 813 pozycji kapsuły na 15 torach bez kolizji. Maksymalny skok 5,445 mm. Próby statyczne.

## Odbiór Windows

- 377 testów QA i 6 floty, 84 starty bez błędów. Na odcinku Wałowej od Rybnej do Lwowskiej 1431 próbek bez przeszkód. W całej scenie 2064 wpisy dojść, 54 pozycje przejść i 84 próbki wokół Bimy. Ruch 12 osób na Burku potwierdza menu.log z tej samej paczki.
- Jeden podgląd pełnej sceny na prawym monitorze, 150,05 s, 4519 próbek kontroli okna, zero przejęć fokusu. 525 par z C146 o identycznych parametrach oraz 64 dodatkowe widoki. Uwzględniono MOS-056. Zachowano scalony kościół. Bez zmian płyty Rynku i Ratusza.
- Niezależny audyt obejmował 89 par i 64 nowe ujęcia. Wekslarska 9 otrzymała 89/100, Kręta 10 ponownie oceniona po zmianie dwóch ścian 88, Wekslarska 6 otrzymała 87, Wekslarska 4 oraz Brama Pilzneńska 3 po 85. Łącznie 33 PASS i 277 otwartych. W przypadku nr 4 nie udało się ponownie otworzyć dwóch zdjęć OLX i archiwalnego zdjęcia. Pozostają wątpliwości co do położenia drzwi gospodarczych i stolarki od Starej. Zaplecze kasy i ogłoszenia uproszczone.
- Atlas pokazuje Krętą 10 z zachowaniem etykiety importu do wyszukiwania. [Wykaz miejski, pozycje 787-790](https://tarnow.pl/content/download/403412/file/POG_Tarn%C3%B3w_uzasadnienie.pdf#page=60) potwierdza pary adresowe Wekslarska 9, 11, 13, 15 i Zakątna 10, 12, 14, 16. Nie liczyć dwukrotnie tej samej posesji.

## Do wznowienia

Najpierw DC39 [Wekslarska 11](https://fotopolska.eu/2251/2251175/Tarnow_Wekslarska_11.webp) i Zakątna 12, następnie [DC38](https://fotopolska.eu/2251/2251179/Tarnow_Wekslarska_13.webp) i [DC37](https://fotopolska.eu/2249/2249753/Tarnow_Wekslarska_15.webp). Zachować wejście z numerami 11 i 9 po stronie D9A4. Stare zdjęcia Zakątnej 12 pokazują drzwi, nowsze wskazują okno. Sprawdzić tylny styk z nr 10 i krzew przy Małych Schodach. Następna integracja wymaga 589 zgodnych par. Nie ponawiać opcji --c151-bibi.
