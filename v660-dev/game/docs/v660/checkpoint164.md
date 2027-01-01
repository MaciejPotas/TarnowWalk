# W660C164 - Pierzeja Wekslarskiej od 7 do 1

[Kod gry](https://github.com/MaciejPotas/TarnowWalk/commit/2fc8a77b47371e880d286a391ab84a5a4d099ee8), [pomiary](check164.json), [stan](historic_state.json), [QA](../../qa/README.md).

## Windows

- 84 starty bez błędów, 381 testów QA i 6 floty. W pełnym logu 2074 dojścia. Wałowa bez przeszkód w 1431 próbach, przejścia 54/54, obwód Bimy 84/84. Na czterech posesjach 42 trasy i 2229 pozycji, maksymalna zmiana wysokości 9,30 mm.
- 163,96 s w małym podglądzie po prawej. Zero zmian fokusu w 4986 próbkach. Wszystkie 679 kamer C157 zachowały parametry. Przybyło 97 ujęć, w tym [trzy dodatkowe widoki](checkpoint158.md) przy żywopłocie i szyldzie STYL, 66 detali pierzei i 28 standardowych widoków czterech adresów. Razem 776.
- [Wekslarska 7](checkpoint159.md) i [nr 5](checkpoint160.md) po 87/100 za front. [Nr 3](checkpoint161.md) i [nr 1](checkpoint162.md) po 88/100. Napis przy nr 3 pozostaje niepotwierdzony. Przy nr 7 krata w wariancie otwartym. Są to oceny cząstkowe. Wszystkie cztery posesje mają pierwszą bazę Windows, status IN_PROGRESS. 36 PASS, 274 otwarte pozycje.
- Niezależna kontrola objęła wszystkie 97 nowych ujęć oraz 46 par C163/C164. Wśród 776 obrazów 177 jest identycznych bajtowo. W pozostałych audyt wykazał drobne przesunięcia śniegu, bez widocznej regresji budynków ani styków. Przed przyznaniem PASS potrzebne jest ponowne porównanie po opracowaniu tyłów.

## Odrzucony kandydat C163

Pierwszy podgląd zakończył się podczas ładowania po 64,26 s z kodem 3221226505 bez obrazów. Przyczyna nieustalona. Ponowienie na tej samej paczce dało 776 obrazów. Niezależny audyt obejrzał 97 nowych i 96 par. Kontrola wejść urwała się przy DCF2 mimo kodu wyjścia 0. Nie wydano tej paczki.

W C164 pełna scena zachowuje wspólną bryłę Rynek/Market walls w zapytaniu. Promienie na zewnątrz rozpoczynają się 5 mm przed fasadą. Wycinek weks1 nadal używa odrębnej bryły. Sześć trafień powrotnych w ścianę z odchyleniem do 0,008 mm, dwa profile po 15 wolnych promieni i dwa progi po pięć punktów podparcia. Kontrola niezależna potwierdziła pomiar. Bez zmian geometrii płyty Rynku, Ratusza, kościoła i Mościckiego.

## Do wznowienia

Najpierw [przypora od Zakątnej 8 i balkon nr 6](https://fotopolska.eu/1631/1631876/Tarnow_ul_Zakatna.jpg), później nr 4 i [nr 2](https://fotopolska.eu/431/431149/Tarnow_ul_Zakatna.jpg). Nie przenosić balkonu z nr 6 na nr 4. Zachować wszystkie 776 ujęć do następnego porównania, w iteracji budować tylko potrzebne parcele. Dalej uliczki wokół Rynku i synagogi, w tym Żydowska 9 i 11.
