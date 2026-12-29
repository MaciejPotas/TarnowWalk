# Niezależny odbiór

## Ocena wizualna

Niezależny walidator ocenia każdą kategorię w skali 0-100.

Kategorie:

- zgodność architektoniczna,
- szczegółowość geometrii,
- realizm materiałów,
- realizm oświetlenia,
- jakość cieni,
- realizm śniegu,
- realizm bruku i nawierzchni,
- realizm szyb i odbić,
- jakość wnętrz,
- jakość tramwaju,
- jakość roślinności,
- atmosfera sceny,
- naturalność otoczenia,
- eliminacja proceduralnego wyglądu,
- ogólne podobieństwo wizualne do wzorca.

Interpretacja ocen:

0-39   - bardzo niska jakość
40-59  - uproszczona grafika 3D
60-74  - poprawna wizualizacja
75-84  - dobra grafika gry
85-89  - bardzo dobra grafika, widoczne istotne różnice
90-94  - wysoki realizm, niewielkie różnice
95-99  - jakość bardzo zbliżona do wzorca
100    - brak zauważalnych różnic jakościowych

Warunki uzyskania PASS:

- średnia ocen minimum 95/100,
- żadna kategoria poniżej 90/100,
- ogólne podobieństwo do wzorca minimum 95/100,
- brak otwartych problemów krytycznych i istotnych,
- brak widocznych regresji,
- rzeczywista weryfikacja wizualna wszystkich kategorii.

Punktacja ma charakter pomocniczy.

Każda ocena musi zostać uzasadniona konkretnymi obserwacjami
na rzeczywistych renderach.

Nie wolno sztucznie podnosić ocen w celu zakończenia zadania.

Walidator ma prawo odrzucić rezultat również wtedy,
gdy formalne progi punktowe zostały osiągnięte,
ale nadal występują istotne problemy wizualne.


## Powtarzalne kadry

Przygotuj zestaw minimum 12 powtarzalnych pozycji kamery.

Uwzględnij:

- główny kadr odpowiadający referencji,
- widok całego placu,
- tramwaj z przodu,
- tramwaj z boku,
- tramwaj z bliska,
- elewacje kamienic,
- okna i wnętrza,
- nawierzchnię z poziomu przechodnia,
- śnieg i krawężniki,
- oświetlenie uliczne,
- widok w kierunku Krakowskiej,
- widok w kierunku Wałowej.

Zapisz pozycje, rotacje, FOV i ustawienia renderowania kamer.

Umożliwiaj bezpośrednie porównywanie kolejnych wersji.

Dodatkowo wykonuj kontrolne ujęcia spoza stałego zestawu kamer.

Walidator może samodzielnie zażądać kolejnych ujęć.

Zweryfikuj również wygląd sceny podczas ruchu gracza.

Jakość musi być zachowana podczas rzeczywistego spaceru.

## Warunki końcowe

Zadanie może zostać uznane za ukończone wyłącznie wtedy,
gdy spełniono wszystkie warunki:

- osiągnięto wymagany poziom jakości wizualnej,
- główny niezależny walidator przyznał PASS,
- końcowy niezależny walidator przyznał PASS,
- wszystkie obowiązkowe kategorie zostały zweryfikowane,
- nie istnieją otwarte istotne problemy wizualne,
- gra pozostaje interaktywna,
- wykonano testy regresji,
- przygotowano działający build Windows x64,
- zweryfikowano wyeksportowaną wersję gry,
- zapisano aktualne źródła,
- przygotowano porównanie rezultatów z referencją.

Dostarcz:

- aktualne źródła,
- gotową wersję Windows x64,
- rzeczywiste screenshoty,
- porównanie przed i po,
- porównanie z obrazem referencyjnym,
- raport niezależnego walidatora,
- wyniki testów wydajności.

## Dowody

Każdy wynik musi podawać wersję, rozdzielczość, metodę renderowania i adapter. Zachowujemy oryginalne kadry z silnika bez retuszu. Oceny nie mogą opierać się na obrazach generowanych, makietach, zmianie wzorca, rozmyciu lub zasłanianiu wad. Brak danych oznacza NOT VERIFIED. Osobno bada się wydajność, pamięć, stabilność, kolizje i ciągłość ruchu na Intel Arc oraz RTX 500 Ada. Akceptacja sprzętowa wymaga testu wyeksportowanej gry, nigdy ekstrapolacji z programowego renderera.
