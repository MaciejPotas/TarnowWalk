# W660C182 - Żydowska 3-15 i Stara

[Kod gry](https://github.com/MaciejPotas/TarnowWalk/commit/e69160f823f444b6a500759dc4c1e26308eec42c), [pomiary](check182.json), [stan](historic_state.json), [QA](../../qa/README.md).

## Odbiór

- Żydowska 9, 11, 13 i 15 otrzymały kolejno 86, 88, 89 i 89/100 w niezależnej ocenie. Sprawdzono oświetlenie i bramkę nr 9, obniżony mur nr 11, rombowe kraty przy Krętej 4 i wnękę ze stopniami przy Krętej 6. Wysokość muru i część detali od Starej są przybliżone.
- C181 odrzucono przed publikacją. Kamera nr 7 pokazywała tył, pieszy przy nr 5 nie widział poprawnie elewacji, a ściana bazowa zasłaniała szkło i rolety nr 7. W C182 przesunięto ramy o 66 mm i włączono oryginalną ścianę do prób lokalnych. Skorygowano nowe kamery. Dotychczasowe 944 kamery zachowano.
- Żydowska [7](checkpoint178.md), [5](checkpoint179.md) i [3](checkpoint180.md) mają pierwsze zestawy porównawcze w Windows. Lokalne oceny 85, 87 i 88 pozostają wstępne. Rejestr zawiera 44 PASS i 266 otwartych pozycji.

## Weryfikacja

- 385 testów QA i 6 floty, 84 starty bez błędów. Windows w podglądzie na prawym monitorze przez 187,56 s, bez przejęcia fokusu w 5680 próbkach.
- 1019 ujęć, w tym 944 pary z C174 (169 identycznych plików) i 75 nowych kadrów. Audytor obejrzał 152 pary i wszystkie nowe kadry.
- 2067 wejść. Na Żydowskiej 65 tras, 4488 pozycji, do 6,27 mm różnicy kolejnych wysokości. 1431 próbek na trasie Wałowej, 84 przy Bimie i 54 w przejściach bez blokad. Pomiar geometrii bez okna potwierdził wnęki 192-231 mm w 42 próbach siedmiu otworów.
- Do oceny pojedynczego adresu uruchamiać jedynie wycinek według QA. Ostatni test szkła obejmował dwie działki i 29 kadrów.

## Wznowienie

1. Rozpoznać ciemny klin widoczny na dolnej połaci w DD17-split7. Porównać materiał dachu w grze z wycinkiem z drugiej strony uskoku.
2. Przy kolejnym wydaniu porównać siedem kamer każdego z nr 7, 5 i 3 z C182. Zachować widoki detali.
3. Kolejne fronty od Żydowskiej i placu Rybnego to E08B, D76E, E08C oraz E08E. Sprawdzić również oficynę DDB4 od Starej. Płyta Rynku i Ratusz bez zmian.
