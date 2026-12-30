# W660C125 - ogród i zachodni dach Bramy Pilzneńskiej 4

[Kod gry](https://github.com/MaciejPotas/TarnowWalk/commit/24886b3f3edfadb9296438382930e8ed434644ee), [pomiary](check125.json), [kolejka](historic_state.json), [zdjęcia i rozpoznanie](references125.md), [instrukcja QA](../../qa/README.md), [poprzedni stan](checkpoint124.md).

## Odbiór

- BP4, Brama Pilzneńska 4, PASS 87/100. Niezależny przegląd 10 par i 5 ujęć dodatkowych. Zachodni naczółek i obróbki, oprawy, oświetlenie, skrzynki i połączenie z murem ogrodu po poprawkach. Zegar dekoracyjny, tył i otwarcie północnego płotu przybliżone. Uproszczone materiały i faktura cegły.
- E092, Żydowska 22. Zachowano oryginalną kalenicę i skośny szczyt potwierdzony na zdjęciu. Nowa siedmioosiowa fasada, wejście od Żydowskiej, kraty oraz zamknięta ściana od Ogrodu Jednego Drzewa. Ogród z furtką, klonem, girlandami, ławką i płytami na tym samym terenie. Latem widoczne liście. Pełny przebieg dotyczy zimy. Wstępnie 83/100, PENDING_REVIEW po sześciu parach i zmianie kamery. Razem 15 PASS i 295 otwartych.

## Sprawdzenia

- Windows x64, 282 zasoby, 358 testów QA i 6 floty, wszystkie 75 prób startu poprawne. Na Burku 12 osób z potwierdzonym ruchem. Bez oceny migotania w ruchu.
- Wałowa prosto od Rybnej do Lwowskiej, 1431 próbek bez przeszkód, największa różnica wysokości 1,59 cm. Przejścia 54 pozycje, 6 trafień E093, 209 gałązek, Bima 84 próbki.
- BP4, 345 promieni kontrolnych, 3 próby progu, 5 przez ogrodzenie i 219 pozycji kapsuły. Ogród, 130 pozycji od wejścia kamienicy do wnętrza ogrodu, skok do 1,5 cm. Trzy kraty, trzy wolne promienie przy furtce, kontakt ze skrzydłem, pniem i ławką. Szerokość otworu i szczyt w logu C125 są wymiarami projektowymi. W następnej wersji pobierać bezpośrednio z geometrii.
- Próby lokalne bp4west i garden zajęły 8,38 i 16,23 s. Przed pełnym przebiegiem poprawiono podparcie ławki i łuki tylnych wnęk, powtórzono kontrolę bez okna. Jedna integracja GPU do oceny wydania, kolizji z sąsiadami i oświetlenia. Prawy ekran, 162,57 s, 4537 próbek bez przejęcia fokusu.
- 230 kadrów, 176 zgodnych par z C124 i 54 nowe. Stara kamera detail wypadła wewnątrz muru. Zamiast pary w atlasie jest oznaczenie zmiany kamery. Nowe zestawy DCF3, DC36, DDB3 i E6DF oraz dodatkowe ujęcia Wąskiej, Bramy i ogrodu. Dla porównania z C125 używać pełnych 18 ID bez flagi przejścia.

## Wznowienie

1. E092. Sprawdzić piątą oś, wysokość portalu i układ 2+3+2 gzymsów obu pięter. Uzupełnić mocowania krat, rury i skrzydła, rozpoznać znaki oraz resztki tynku. Dodać widok całego frontu. Sprawdzić pełną parę detail bez zmiany kamery.
2. DCF3 i DC36 według zdjęć narożnika, następnie E094 od Szerokiej. Od strony Bimy poprawić galerie i ściany Wąskiej, zwłaszcza D7A6 i DB73, bez zmian odebranych frontów Wałowej. Wykorzystać kadry Waska-west, east i bima. DDB3 i E6DF mają ujęcia z obu ulic. D7D1 wstrzymane na życzenie użytkownika. Nie zmieniano kościoła, płyty Rynku ani Ratusza.
