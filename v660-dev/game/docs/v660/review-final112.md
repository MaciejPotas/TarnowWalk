# Odbiór W660C112. Wałowa od Rybnej w kierunku Lwowskiej

**Wałowa 41 przechodzi odbiór klasy A z wynikiem 86/100.** Pozostałe siedem frontów nie osiąga progu 85 punktów. Przy nr 39 odtworzono drzwi do lokalu gastronomicznego. W pierwszej osi, po prawej stronie witryny kosmetycznej, na fotografii widać jeszcze osobne wejście. Model i rejestr dojść go nie uwzględniają.

## Oceny po korektach

| Wałowa | ID | Bryła /20 | Elewacja /20 | Otwory /15 | Dach /10 | Parter /10 | Materiały /10 | Detal /5 | Otoczenie /5 | Technika /5 | Razem | Wynik |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|
| 30 | DABB | 17 | 16 | 13 | 8 | 8 | 8 | 4 | 4 | 3 | 81 | FAIL |
| 31 | DAC3 | 17 | 14 | 12 | 6 | 8 | 7 | 3 | 4 | 4 | 75 | FAIL |
| 32 | DABA | 17 | 14 | 12 | 8 | 6 | 7 | 3 | 4 | 3 | 74 | FAIL |
| 33 | DAC4 | 16 | 14 | 11 | 4 | 8 | 7 | 4 | 4 | 4 | 72 | FAIL |
| 35 | DC5F | 17 | 16 | 12 | 7 | 8 | 8 | 4 | 4 | 4 | 80 | FAIL |
| 37 | DB72 | 18 | 16 | 13 | 8 | 8 | 8 | 3 | 4 | 4 | 82 | FAIL |
| 39 | D7A6 | 18 | 17 | 12 | 9 | 7 | 8 | 4 | 4 | 4 | 83 | FAIL |
| 41 | DB73 | 18 | 18 | 13 | 8 | 9 | 8 | 4 | 4 | 4 | 86 | PASS |

## Materiał i granice oceny

Porównałem parametry 190 par kadrów w plikach view-0000.jsonl z before112/captures i final112. Położenie kamer, obroty, pole widzenia i rozdzielczość zgadzają się dla wszystkich identyfikatorów. Oględziny tego odcinka objęły 80 par. Na każdy z ośmiu adresów przypada siedem widoków z katalogu views, łącznie 56 par. Dodatkowo obejrzałem 18 zbliżeń sześciu numerów nieparzystych, trzy zbliżenia nr 30 oraz ujęcia historic-east, historic-toward37 i historic-lwowska. Dla 21 zbliżeń sprawdziłem również wersję pośrednią east112.

W pliku historic.log wpis TW_WALOWA_WALK potwierdza 990 pomiarów, pustą listę przeszkód i największą różnicę wysokości pomiędzy próbkami 0,01594 m. Wpisy TW660 access path potwierdzają dojścia do 12 wymodelowanych wejść od strony Wałowej, w tym narożnika przy Rybnej. Przy numerach 31, 33, 35, 37, 39 i 41 są to odpowiednio 2, 2, 1, 2, 2 i 3 wejścia. Dla nr 30 i 32 wpisów dla pozostałych stron budynków nie zaliczam na poczet dojść od Wałowej. Badanie potwierdza dostęp do progów, bez oceny wnętrz. Statyczne kadry nie wystarczają do oceny migotania w ruchu.

W isolation.json widnieją 3234 próbki, cztery zmiany okna na pierwszym planie, game_focused=false i exit=0. Gra nie przejęła fokusu w próbkach. Nie uruchamiałem silnika ani nie modyfikowałem projektu.

## Rozstrzygnięcia i dalsze poprawki

1. **41, DB73.** Na [zdjęciu z 2015 r.](https://commons.wikimedia.org/wiki/File:Tarnow_kamienica_Walowa_41.jpg) i w DB73-front widać trzy kondygnacje, pięć osi, różowe boniowanie, żółte licowanie i układ balkonów 1 + 2. W historic-DB73-roof są naczółki, pięć otworów i metalowa girlanda. W historic-DB73-door środkowe wejście ma stopnie, obie wystawy różnią się wyposażeniem. Boczne ujęcia potwierdzają styk cokołu z nawierzchnią. Uproszczone kucie balustrad i mała głębokość wnęki pozostają drobnymi odstępstwami. Odbiór dotyczy fasady, nie aktualności szyldów.
2. **39, D7A6.** W historic-D7A6-roof okap już nie przecina kartusza pod ptakiem. W historic-D7A6-door widać bramę w drugiej osi, osobne drzwi gastronomii w trzeciej oraz czytelne napisy. Na [fotografii Andrzeja Otrębskiego](https://commons.wikimedia.org/wiki/File:Tarnow_kamienica_Walowa_39.jpg) pod napisem o kosmetykach są dwie części. Lewa to witryna, prawa zajmuje około 44% szerokości otworu i ma skrzydło drzwiowe, próg i dwa stopnie. W grze półki biegną przez całą szerokość. Trzeba skrócić wystawę, odtworzyć wejście i dodać test dojścia. Pomocniczo [widok ukośny](https://commons.wikimedia.org/wiki/File:Uk%C5%82ad_urbanistyczny_miasta_Tarnowa_-_ul._Wa%C5%82owa_-_17.JPG).
3. **37, DB72.** W historic-DB72-roof lukarna ma ciągłe skosy, w DB72-front zgadzają się trzy jasne i dwie ciemne ramy. Na [fotografii nr 16](https://commons.wikimedia.org/wiki/File:Uk%C5%82ad_urbanistyczny_miasta_Tarnowa_-_ul._Wa%C5%82owa_-_16.JPG) balustrada wygina się na zewnątrz, a wejście w czwartej osi jest cofnięte. W grze brakuje też płycin pod gzymsem. Przy styku z nr 35 poprawić ostre ciemne kliny na ośnieżonej połaci. Na trzech witrynach powtarza się ta sama para plakatów.
4. **30, DABB.** Poprawiono kolorystykę parteru, bramę, wykusz, konsolki, drzwi pod lewym łukiem, dwie małe lukarny oraz falisty szczyt. W historic-DABB-arches w kolejnych dwóch witrynach nadal stoją identyczne piramidy pudeł. Uzupełnić profil skrajnych boni i dekoracji nad oknami, zróżnicować wystawy i sprawdzić dojście do drzwi pod łukiem. [Zdjęcie z 2015 r.](https://commons.wikimedia.org/wiki/File:Tarnow_kamienica_Walowa_30.jpg) służy do porównania podziałów, a [ujęcie z 2021 r.](https://commons.wikimedia.org/wiki/File:Ulica_Wa%C5%82owa_w_Tarnowie_2.jpg) do oceny miętowej kolorystyki, drzwi i donicy.
5. **35, DC5F.** W DC5F-detail widać witrynę z ceramiką i oddzielne wejście. Historic-DC5F-roof potwierdza wygładzenie szczytu, jednak na jego bokach wystają ciemne, ostro ucięte fragmenty połaci. Na [ujęciu z 2021 r.](https://commons.wikimedia.org/wiki/File:Ulica_Wa%C5%82owa_w_Tarnowie_2.jpg) widać okulus i kulę, w modelu jasny pełny środek i krótki walec. Połączyć rozdzielone odcinki jasnych ościeży na piętrze.
6. **31, DAC3.** W DAC3-right widać wejście i kutą balustradę na ścięciu. We front pięć osi oraz trzy kondygnacje, w detail stoliki i lampy. W porównaniu ze [zdjęciem nr 11](https://commons.wikimedia.org/wiki/File:Uk%C5%82ad_urbanistyczny_miasta_Tarnowa_-_ul._Wa%C5%82owa_-_11..JPG) brakuje wyraźnych płycin i profilowanych wsporników. Dopracować zwieńczenie narożnika i skontrolować naczółek z osi ścięcia.
7. **32, DABA.** W DABA-front są już dwie małe lukarny i duża narożna. W DABA-pedestrian i DABA-street widać wciąż zbyt niski cokół i uproszczone obramowanie narożnika. [Zdjęcie nr 32](https://commons.wikimedia.org/wiki/File:Tarnow_kamienica_Walowa_32.jpg) uzasadnia ciemną środkową bramę, ostrołukowy fryz, wyraźniejsze bonie i wspornik latarni. Sprawdzić dostęp do frontowych wejść.
8. **33, DAC4.** Cztery osie, regały w obu witrynach i dwa szyldy widać w DAC4-street oraz historic-toward37. W DAC4-detail boczna tabliczka przesłania koniec większego napisu. Największą różnicą jest podwójny szary szczyt bez podziałów zajmujący górę historic-DAC4-roof. Zestawić nadbudowę ze [zdjęciem nr 11](https://commons.wikimedia.org/wiki/File:Uk%C5%82ad_urbanistyczny_miasta_Tarnowa_-_ul._Wa%C5%82owa_-_11..JPG) i pozyskać dokładniejsze ujęcie przed ustaleniem otworów. Nad witrynami uzupełnić płyciny.

W widoku historic-east kolejne numery można teraz rozpoznać po wysokości, lukarnie i balkonach. W porównaniu ze [zdjęciem ulicznym nr 15](https://commons.wikimedia.org/wiki/File:Uk%C5%82ad_urbanistyczny_miasta_Tarnowa_-_ul._Wa%C5%82owa_-_15.JPG) nadal brakuje części latarni i donic. W historic-lwowska zabudowa za nr 41 oraz dalsze lokale po przeciwnej stronie pozostają uproszczone. Ocena tych ośmiu numerów nie obejmuje następnych budynków w kierunku Lwowskiej.
