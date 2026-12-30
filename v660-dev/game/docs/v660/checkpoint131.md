# W660C131 - Bima i przejście na Wąską

[Kod gry](https://github.com/MaciejPotas/TarnowWalk/commit/36f791e419b0fcf338c357070a489a130570dc80), [pomiary](check131.json), [kolejka](historic_state.json), [QA](../../qa/README.md), [Wekslarska](checkpoint130.md), [ostatnia udostępniona paczka](checkpoint129.md). C131 to próba integracyjna. Zatrzymano dystrybucję z powodu trzech pustych pomiarów wejść.

## Dziedziniec synagogi

- [Mur i schody](https://www.trasadlabobasa.pl/image/10497.jpg), [portal i ławki](https://photos.wikimapia.org/p/00/06/60/28/56_full.jpg), [podium](https://visittarnow.com/images/zdjecia/Bima2.jpg), [północne dojście](https://s.inyourpocket.com/gallery/153558.jpg). Na miejscu dawnego fragmentu muru i zakrytych stopni są mur z ceglaną koroną, kamiennym cokołem i zachodnim portalem, schody z poręczami i obustronne dojścia. Z różnicy poziomów oszacowano dziesięć stopni po 15,8 cm. Wzdłuż alejki cztery ławki, latarnia i kosz. Przesunięto niskie krzewy poza wejścia. Zachowano podium, arkady i dach.
- Po uwagach recenzentów usunięto uskoki przy spoczniku, domknięto cokół, rozszerzono bruk pod ławkami i połączono z pasem płyt. Lokalnie court, 10 ujęć w 10,63 s. Kontrola 1369 pozycji kapsuły w 12 przejściach, 30 punktów na stopniach, 6 kontaktów z wyposażeniem i 84 prób wokół Bimy. Maksymalna różnica między próbkami przy krawędzi 8,3 mm, na styku podejść 4,49 cm. Próby statyczne, bez marszu postacią.
- E7C8 PASS A+ 91/100. Niezależna ocena 18 par i pięciu nowych kadrów. Dwie starsze kamery od Wąskiej częściowo zasłania wyższy mur. Waska-upper i DB73-lane pokazują galerie oraz parter. Bez regresji wejść. Do dopracowania faktura kamienia i bruku, taras od zachodu i niskie obrzeża.

## Odbiór i wznowienie

- Windows, 361 testów QA i 6 floty, 287 zasobów, 75 startów bez błędów. Animację 12 klientów potwierdza log startów z tego samego PCK. 1431 próbek trasy Wałowej, 54 pozycje przejść. Przy wspólnym odbiorze całej paczki 310 zdjęć w 108,63 s. 296 par z C129 i 14 nowych. Prawy ekran, zero przejęć fokusu.
- Wekslarska 19 i 17, po 82/100 FAIL. Usunięto widoczne usterki narożnika i progu. Próby miejscowe z kapsułą poprawne, ale wszystkie trzy wejścia w rejestrze mają wysokość środka 0 m. Wśród 2082 wpisów dostępu to jedyne trzy z całkowicie pustym pomiarem gruntu. Przed odbiorem naprawić obie rejestracje, sprawdzić trzy punkty dostępu i pięć na szerokości każdego wejścia. Uwzględnić w QA globalnym. Bez osobnej przebudowy miasta dla tych poprawek. Kolejną zbiorczą próbę porównać z C131 bez flagi migracji C131.
- Łącznie 18 PASS, 292 otwarte, D7D1 wstrzymany. Następne Żydowska 19, 20 i 18, dojście do Bimy, Zakątna, Szeroka oraz pozostałe uliczki przy Rynku. Zachować płytę Rynku, Ratusz i kościół.
