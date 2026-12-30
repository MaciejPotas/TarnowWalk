# W660C116 - Wałowa za nr 41 i plac Węgierski

[Źródła](https://github.com/MaciejPotas/TarnowWalk/commit/07d42e9bef1cc2bd542dc9c3cc183ffba4c55555) na bazie [C115](checkpoint115.md). [Wyniki kontroli](check116.json). **DB74 PENDING_VISUAL**. Bez nowych odbiorów. Płyta Rynku i Ratusz bez zmian.

## Zmiany i niezależna kontrola

- DB74. Na [ujęciu skośnym](https://commons.wikimedia.org/wiki/File:Uk%C5%82ad_urbanistyczny_miasta_Tarnowa_-_ul._Wa%C5%82owa_-_15.JPG) widać dwa balkony jeden nad drugim. Dodano je po stronie wschodniej, domknięto balustrady i po uwadze walidatora skrócono szyld USŁUGI. Widok [od placu](https://tarnow.ikc.pl/tarnow-runela-wierzba-przy-pomniku-gen-jozefa-bema-zdjecia/) wskazuje na pełne pole ceglane zamiast siatki okien na ścianie bocznej. Zachowano położenie bocznego wejścia i obu progów od Wałowej. Podziały parteru, sześć osi i zakończenie dachu nadal wymagają zdjęcia całej pierzei od wschodu. Numer 43 pozostaje hipotezą.
- [Plac Węgierski](https://www.trasadlabobasa.pl/tab/miejsce/plac_wegierski/367). Fragment muru według OSM 909984879 z przejściami 8449237937 i 8449237939, dwie ławki i okrągła rabata. Przybliżone wysokości i rozmieszczenie wyposażenia. Brakuje pomnika i zieleni. Po pierwszej kontroli dodano kolizje rabaty i oparć, sondy kapsuły oraz odrzucanie niekompletnego logu. Niezależny walidator potwierdził korekty techniczne na podstawie źródeł i logu.
- W atlasie prywatnym TarnowWalk-W660C116-Atlas.html są tylko 252 kadry bazowe geometrii C115, w tym 7 nowych kamer. 3486 próbek stanu okna w serii bazowej, bez aktywacji gry. Próby po zmianach bez kompletu dowodów, w tym przekroczenie czasu ukrywania. Brak porównania po zmianach i oceny punktowej C116.

## Weryfikacja

- Kontrola zakresu, 310 testów QA, 6 testów floty, 256 zasobów. SHA256 Windows `c13df9edcb2ebf93089fc0451ae65c0fc66802cb6566b47b31c5956dd879b987`. SHA256 PCK `08c5f924c14dc6501c35aced29be416527aec800dd399f6a613317c9dd74ee17`.
- Log fizyki z identycznego EXE i PCK zawiera znacznik końcowy 0, 990 próbek do skrzyżowania z Lwowską, maksymalny skok poziomu 1,59 cm, 24 dojścia do progów, 54 pozycje kapsuły 0,31 × 1,79 m (promień × wysokość) i 9 potwierdzonych brył. Bez testu ciągłego ruchu i wchodzenia do lokali. Nie potwierdzono kodu wyjścia procesu. Automatyczna kontrola odrzuciła wykonanie z powodu ryzyka zewnętrznej telemetrii. 75 startów potwierdzono na wcześniejszej wersji próbnej, na końcowej pozostają do powtórzenia.
- Po wznowieniu testów wykorzystać izolację z [C115](checkpoint115.md). Tryb kontroli fizyki działa bez obrazów. Polecenia z katalogu game dla osobnego rozpakowanego eksportu:

```powershell
$dir = '../qa/W660C116/unpacked'
python -B qa/engine660.py --mode headless $dir --log-file physics.log --fixed-fps 60 --quit-after 1300 -- --qa660 --views=0 --count=0 --historic-physics --inspect
python -B qa/test_walowa_route.py "$dir/physics.log"
python -B qa/test_walowa39.py "$dir/physics.log"
python -B qa/test_walowa115.py "$dir/physics.log"
python -B qa/test_walowa116.py "$dir/physics.log" --headless
```

Dla kontroli wizualnej wyłącznie sprawdzony preview na dodatkowym monitorze, po zakończeniu innych przebiegów. Ustawienia C115 z `--count=27` i `--only=DAC3,DAC4,DC5F,DB72,D7A6,DB73,D7D1,D64A,D64B,DBAB,D648,DABB,DABA,E7C8,E424,E2B5,E3B3,E3B4,D719,DDC3,DB74,DD15,E090,E091,E093,twL02w,twL02`. Porównać w szczególności historic-DB74-east, historic-DB74-forteczna, historic-square-wall, historic-square-overview i historic-walowa-turn. Nowe ujęcia wymagają niezależnej kontroli.

## Dalej prosto do Lwowskiej

E093 to Wałowa 47. [Położenie](https://commons.wikimedia.org/wiki/File:Tarnow_Walowa_mural.jpg) i [widok od placu](https://visittarnow.com/images/zdjecia/Mural_bem.jpg) wskazują ślepy szczyt na odcinku 0 do 1. W historic-walowa-turn po prawej są fikcyjne okna i drzwi. E093-front pokazuje inną stronę. Dodać kamerę od placu. Sprawdzić obróbki dachu i rząd żywotników. [Opis malowidła](https://kultura.tarnow.pl/anna-kropiowska-fragment-panoramy-siedmiogrodzkiej/) nie daje zezwolenia na kopiowanie grafiki. Zweryfikować E090, E091, twL02w i twL02 z perspektywy pieszego. Nie skręcać ku Bastei. Potem najsłabiej odwzorowane ulice wokół Rynku.
