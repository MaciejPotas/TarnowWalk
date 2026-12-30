# W660C117 - Wałowa przy nr 41 i 47, dojście do Lwowskiej

[Kod W660C117](https://github.com/MaciejPotas/TarnowWalk/commit/19cbeae270d07622dba56ef3f446d8608b946713) na bazie [C116](checkpoint116.md). [Pomiary](check117.json) i [historia](historic_state.json). DB74 i E093 pozostają PENDING_VISUAL. Bez ingerencji w płytę Rynku, Ratusz i odebrane fasady. Równoległy C116 zachowano w całości. Wstępny lokalny wariant na C115 nie trafił do dystrybucji.

## Prace w grze

- DB74. Na [zdjęciu przy nr 41](https://commons.wikimedia.org/wiki/File:Tarnow_kamienica_Walowa_41.jpg) skrajna oś ma na I piętrze niską barierkę, brązową stolarkę i po trzy płyciny pod i nad oknem. Usunięto płycinę pod oknem II piętra tej osi, poprawiono dwa medaliony, nadświetla, jednoskrzydłowe wejście i dwuwierszowy szyld. Tekst i wyposażenie przybliżone. Po uwagach niezależnego recenzenta wydłużono mocowania, poprawiono alarm i podział okna, poszerzono kadr dolny. Zachowano oba wschodnie balkony, boczne wejście i przejścia C116. Nadal brak pełnego zdjęcia od wschodu rozstrzygającego sześć osi, dach i cały parter.
- E093. W [widoku od placu](https://www.trasadlabobasa.pl/tab/miejsce/plac_wegierski/367) i [na zdjęciu szczytu](https://commons.wikimedia.org/wiki/File:Tarnow_Walowa_mural.jpg) od strony placu Węgierskiego nie ma okien. W bazowym historic-walowa-turn widniało 14 okien i drzwi. Usunięto je wyłącznie na krawędzi 1, zachowując ścianę konstrukcyjną, kolizję i dach. Dodano rabatę z 19 żywotnikami i kolizją. Wymiary zieleni orientacyjne. Malowidło pominięto. Niezależny audyt potwierdził kierunek normalnej i zgodność wszystkich 33 pozostałych otworów przed zmianą i po niej. Brakuje oceny wizualnej, docelowej dekoracji ściany, kontroli obróbek szczytu i pomnika na placu.
- Wspólna oś dla podpisu ulicy i testu fizyki biegnie od Rybnej po drodze 173042486 z ways.json aż do początku P6 (419,390 / -124,501). Wcześniejszy koniec (401,909 / -182,242) wypadał przed skrzyżowaniem. Przy starcie 17 i na zakręcie ku Lwowskiej usunięto błędny podpis Żydowskiej.
- Godot 4.8 odrzucał metodę instancyjną build w sikorskiego_return.gd kolidującą z odziedziczoną metodą statyczną. Zmieniono tylko nazwę i wywołanie. Wstępną próbę odrzucono pomimo 75 startów, ponieważ świat był niepełny. Odtąd walidator trasy odrzuca błędy skryptów, a test startów z flagami kontroli sprawdza dwa wejścia DB74 od Wałowej.

## Wynik techniczny

- Godot 4.8 Linux bez okna, kody wyjścia 0. 75 startów, 1431 próbek w trzech liniach, maks. skok 1,59 cm, zero przeszkód. 24 dojścia do progów, 54 pozycje kapsuły w przejściach, 9 brył placu oraz 6 trafień w rabatę i ścianę E093. Próby punktowe bez otwierania drzwi. 314 testów QA, 6 testów floty, 256 zasobów. Rejestrator geometrii potwierdził 14 progów na badanych fasadach, mocowania i podziały skrajnej osi.
- SHA256 Windows `2756e9352b4f1a02b17274be68e20536e24900cf0860ab89a9362b24d26a7fd6`, PCK `8e2a8336c3836e089a48ed9da5fe25f6021ed4458e9a7d5944d1b2747355a2f9`. Rozpakowany PCK identyczny z testowanym i odbudowanym ze źródeł. Natywnego EXE Windows nie uruchamiano.
- Bez dodatkowego monitora. W prywatnym TarnowWalk-W660C117-Atlas.html są 53 zweryfikowane sumami kadry bazowe geometrii C115 z atlasu C116. Zero renderów po zmianach, zero nowych PASS. Ocena niezależna dotyczyła referencji, kodu i logów.

## Powtórzenie

W nowym katalogu z game i base z prywatnego Sources, z poziomu game. Na Linuksie do prób PCK wstaw lokalny plik wykonywalny Godota do oddzielnego zapisywalnego katalogu prób. Nie nadpisuj istniejących logów ani wydań.

```sh
python3 -B restore660.py
python3 -B qa/check_scopes.py
python3 -B -m unittest discover -s qa
python3 -B -m unittest test_fleet_evidence660
godot --headless --path . --script res://qa/probe_walowa.gd
python3 -B build660.py ../base ../test117
../test117/godot --headless --main-pack ../test117/TarnowWalk.pck --audio-driver Dummy --fixed-fps 60 --quit-after 6000 -- --qa660 --views=0 --count=1 --historic-physics --historic --inspect > ../test117/route.log 2>&1
python3 -B qa/test_walowa_route.py ../test117/route.log
python3 -B qa/test_walowa39.py ../test117/route.log
python3 -B qa/test_walowa115.py ../test117/route.log
python3 -B qa/test_walowa116.py ../test117/route.log --headless
python3 -B qa/test_walowa117.py ../test117/route.log
../test117/godot --headless --main-pack ../test117/TarnowWalk.pck --audio-driver Dummy --fixed-fps 60 --quit-after 6000 -- --qa-startup --historic --inspect > ../test117/start.log 2>&1
```

Wymagaj TW_START END 75 failures [] oraz TW_HISTORIC_PHYSICS_END 0, obu kodów 0 i braku błędów w obu logach. Paczki przygotowują etapy prepare i snapshot w package660.py. Na Windows stosuj qa/engine660.py w trybie headless do fizyki. Render tylko w trybie preview po sprawdzeniu drugiego ekranu, izolacji i zakończenia innych prób.

## Wznowienie

1. DB74 i E093 czekają na render i niezależny odbiór. Dla par użyj ustawień C116 i jednakowych kamer obu wersji. Do porównania bazowego przenieś wyłącznie cztery wiersze kamer z views.gd do kopii bazowej. Nie zastępuj całego pliku, bo odwołuje się do nowej trasy i sond. Nowe ujęcia to historic-DB74-west-lower, historic-DB74-west-upper, historic-E093-square i historic-walowa-exit. Sprawdź również historic-walowa-turn. Nie nadawaj punktacji bez pełnych dowodów.
2. Dalej sprawdź przede wszystkim długi bok twL02 przy przejściu w Lwowską i prawą stronę E093. W rzucie na obrysy z osi ulicy te dwa budynki zasłaniają znaczną część zaplecza. E090, E091 i twL02w ocenić z chodnika, bez wnioskowania o otworach na podstawie samego obrysu. Następnie najgorsze ulice przy Rynku, nadal bez płyty i Ratusza.
