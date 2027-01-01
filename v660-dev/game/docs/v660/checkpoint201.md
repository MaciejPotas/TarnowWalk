# W660C201 - Rynek 15 i 19 oraz Kapitulna

[Poprzedni krok](checkpoint200.md) | [Wyniki](check201.json) | [QA](../../qa/README.md) | [Kod](https://github.com/MaciejPotas/TarnowWalk/commit/b29fb5e3be5816930b304f0c0d29271a21e95734)

Rynek 15 i Rynek 19 uzyskały po 86/100 w niezależnej ocenie 47 par ujęć oraz 33 nowych detali. Pozostają historyczne szyldy, brak muralu obok oficyny, uproszczone złocenia i jasny kant pod datą. Na ground15 pieszy zasłania bramę częściowo, panel15 i oba zbliżenia sklepów pozwalają ocenić otwory. Płyta Rynku i Ratusz bez zmian.

Kapitulna 11, skrzydło Rynku 20 przy Kapitulnej 9 i Kapitulna 8 z Basztową mają pierwsze 78 ujęć w Windows. Porównanie z kolejnym wydaniem nadal potrzebne. Rejestr ma 53 odbiory i 257 otwartych pozycji.

## Kontrola wydania

Po przerwaniu pierwszej próby startu zachowano osobny niepełny log. Pełny przebieg od początku dał 84 starty bez błędów. W podglądzie na prawym monitorze 1278 kadrów w 211,86 s, pierwszy po 76,143 s, bez zmiany fokusu. Zgodne parametry 1167 kamer z C194. Porównano ręcznie 96 par (47 obu adresów, 33 z okolic Bimy i placu Rybnego, 16 z wcześniejszej trasy) i obejrzano 111 nowych kadrów. E091-pedestrian nadal pokazuje głównie ścianę. Brak zbiorczego porównania pikseli. 395 testów QA i 6 floty.

W pomiarze 985 działek, 2037 wejść, 54 pozycje przejść, 1431 próbek trasy bez przeszkód. W porównaniu z C194 doszły dwa wejścia E0B4. Pozostałe różnice liczby wejść dotyczą zachodniej części miasta po integracji MOS. Na 35 trasach zgodne 2175 próbek wysokości względem wycinków. Profile Rynku 15 i 19 zgodne z obiema próbami lokalnymi. Do kap8.check przekazać pełny log --tw-probe --expanded --inspect, który zawiera pomiar Basztowej. Wszystkie 114 promieni wolne, 45 próbek sklepienia, minimum 3,17 m. Sześć przejść kontrolerem sprawdzono w wycinku.

## Wznowienie

Kapitulna 10 (DC66), potem 12 i narożnik 14 przy placu Rybnym. Zachować latarnię nr 10 wykonaną przy nr 8. Dodać całościowy widok galerii od Basztowej, zweryfikować słupki i znak. Zachować 1278 kamer. Uzupełnić rozpoznanie Kapitulnej 4 i Małych Schodów. Atlas 1 i 2 rozpakowywać osobno, otwierać HTML z sąsiednim katalogiem img.
