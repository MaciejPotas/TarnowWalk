# W660C122 - Wałowa 29 i Goldhammera 1

[Kod gry](https://github.com/MaciejPotas/TarnowWalk/commit/ec3f8b1e570a4af959f704072ddc9bdd772d91b5), [pomiary](check122.json), [rejestr](historic_state.json), [materiały i dalsze kroki](references121.md), [odrzucony kandydat](checkpoint121.md), [poprzednie wydanie](checkpoint120.md). Stan po odbiorze to 13 PASS i 296 otwartych pozycji. Nie zmieniano Ratusza, płyty Rynku ani kościoła.

## Wynik niezależnej kontroli

- DBAB, Wałowa 29. PASS 86/100 po 71 w C120 i 83 w C121. Koralowy wykusz z podporą i bocznymi oknami, ciągłość pasów narożnika, witryny, detale figury, dwa wysokie przeszklenia i brama Rybnej. Kontrola 10 ujęć wspólnych z C120 oraz 11 z C121. W pełnym kadrze widoczne sześć liter GRANDA, druga strona potwierdzona tylko lokalnie. Prawy lokal, głębokość wykusza i dach częściowo szacunkowe.
- DAC2, Goldhammera 1 od strony Wałowej. PASS 88/100 po 76 w C120 i 81 w C121. Przywrócono rytm 2+2+3+2, szeroką witrynę pod wykuszem, półokrągłą lukarnę, portal cofnięty o 94 cm, dwa stopnie, poręcze i latarnię. Widoczne drzwi, bez ubytków węgarów i sąsiednich elewacji. 7 par względem C120, 11 względem C121. Balustrada, boniowanie, rozety i cokół uproszczone, szkło ciemne.

## Weryfikacja

- [QA](../../qa/README.md) obejmuje minimalne próby dbabsign i dac2gate. Ich czasy od startu procesu to odpowiednio 12,90 s i 16,57 s. Zasoby pakowano osobno. Portal weryfikuje teraz również trzy zasłaniające trójkąty z bazowego modelu. Żaden inny obiekt miasta nie jest tworzony w tym teście. Warunkiem odbioru jest potwierdzenie w pełnej scenie.
- Windows x64, 280 zasobów, 356 testów QA i 6 floty, 75 prób startu bez błędów. 1431 próbek od Rybnej do kierunku Lwowskiej, brak przeszkód, maksymalny skok 1,59 cm. 54 próby przejść, 84 próby wokół Bimy. Pięć wejść i 15 próbek DBAB. Dwa wejścia DAC2, dziewięć próbek lokalnych i sześć pełnych. Podest, niższy stopień i chodnik rozróżniane lokalnie.
- Jeden podgląd pełnej paczki po poprawkach, pierwsze ujęcie po 99,94 s, proces 122,87 s. Prawy monitor, zero przejęć fokusu. 127 par z C120 i 8 nowych kadrów. 135 zgodnych par z C121, bez braków. Z powodu braku próbki ruchu sprzedawców w rejestracji GPU wykorzystano kontrolę 12 z 12 animacji z menu.log tej samej paczki. Nie potwierdzano płynności ani migotania w ruchu.
- Przy retencji starszego formatu wpis o wersjonowanej paczce Windows wymaga zgodności z manifestem. Archiwum pozostaje ostatnim elementem planu.

## Następny odcinek

1. E093, Wałowa 47. Dokończyć szczyty i górną elewację przy zachowaniu odebranego parteru od Wałowej. Porównać ujęcia południowe BP4 z materiałami fotograficznymi. Nie kopiować ilustracji ze zdjęcia.
2. Przy wylocie w Lwowską brakuje Bramy Pilzneńskiej 4 z zegarem słonecznym, ogrodzeń i ciągłej nawierzchni. Trzy przekroje obszaru nachodzą na ten sam narożnik E092. Nie stawiać prostokątnego modelu na sąsiedniej parceli. BP4 jest roboczą nazwą miejsca poza obecną kolejką.
3. Dalsze priorytety obejmują uliczki wokół Rynku, Bimę i sąsiedztwo. D7D1 wstrzymane na życzenie użytkownika. Nie skręcać ku Bastei i nie powtarzać odebranych prac.
