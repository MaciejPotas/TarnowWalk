# W660C189 - Żydowska 2-7, Piekarska i plac Rybny

[Kod gry](https://github.com/MaciejPotas/TarnowWalk/commit/74c0b72da84b769bae5a6f6c255cb77a345ebebd), [pomiary](check189.json), [stan](historic_state.json), [QA](../../qa/README.md).

## Odbiór

- Żydowska [7](checkpoint178.md), [5](checkpoint179.md) i [3](checkpoint180.md) otrzymały 85, 87 i 88/100. Niezależny audyt objął 109 par z C182, w tym 73 widoki tych posesji i 36 kontrolnych, oraz 101 nowych ujęć. Sprawdzono 72 największe różnice. Usunięto klin śniegu na nr 7, sprawdzono wejścia nr 5 oraz oba uskoki dachu i cztery stopnie nr 3. Otwory z tyłu nr 7 niepotwierdzone. Podwórza nr 3 i 5 są przybliżone.
- [Apteka](checkpoint184.md), [Żydowska 4 i plac Rybny 9](checkpoint185.md), [optyk i Piekarska](checkpoint186.md) oraz [szkoła](checkpoint187.md) mają pierwsze kadry w Windows. Wstępnie 87, 88, 88 i 88. Rejestr zawiera 47 PASS i 263 otwarte pozycje.
- C188 odrzucono. Po błędzie zapisu powtórzono podgląd tej samej paczki. Pełny przebieg ujawnił zasłoniętą kamerę Piekarskiej 3, niewłaściwy kierunek głównych widoków Żydowskiej 2, zmiany wysokości dwóch kamer nr 5, śnieg wycięty przez maskę i brak fragmentu tarasu w wycinku szkoły. W C189 usunięto te przyczyny. Poprawiono też styk tynku i mocowanie trzech reflektorów na bocznej ścianie szkoły.

## Weryfikacja

- 389 testów QA i 6 floty, 84 starty bez błędów. Windows w podglądzie na prawym monitorze przez 204,87 s, pierwszy kadr po 83,55 s. Brak przejęcia fokusu w 6253 próbkach.
- 1120 ujęć, 1019 zgodnych kamer z C182 (143 identyczne pliki) i 101 nowych. 2067 wejść. Na czterech nowych posesjach 60 tras i 3819 próbek. Przy szkole wszystkie 492 wysokości zgodne z wycinkiem, na pochyłości do 20,086 mm różnicy na ok. 10 cm. W lokalnym teście kontroler przeszedł 6/6 prób na pochyłości bez utraty podparcia i wszedł na próg 3/3 razy. Przy Piekarskiej pozostał uskok do 45,11 mm.
- 1431 próbek na trasie Wałowej, 84 przy Bimie i 54 w przejściach bez blokad. Pomiar bez okna objął 985 parcel. Potwierdzono wnęki 192-231 mm w 42 próbach, a także 45 trafień w drzwi pięciu witryn.

## Wznowienie

Zachować wszystkie 1120 kamer. W kolejnym wydaniu porównać E08C, D76E, E08B i E08E z C189. Dalej oficyny DDB4 i E154 od Starej oraz Kapitulna 13. Ponownie wykorzystać pomiarowe bryły z market_wings. Płyta Rynku i Ratusz bez zmian.
