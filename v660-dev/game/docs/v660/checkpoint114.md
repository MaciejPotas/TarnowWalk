# W660C114 - Wałowa od Rybnej w kierunku Lwowskiej

30.12.2026. **Checkpoint źródłowy, sześć fasad PENDING_VISUAL.** Ostatnią sprawdzoną paczką Windows i atlasem pozostają te z [W660C113](checkpoint113.md). Pola published i last_build w rejestrze oraz files w manifeście dotyczą tej paczki. Pole source obejmuje również [równoległe zmiany](https://github.com/MaciejPotas/TarnowWalk/commit/b47c5f6d6923016e091fda399c9d3d56d9a862ce). Zachowano obie oceny PASS dla 39 i 41. Bez zmian geometrii Rynku i Ratusza.

## Co sprawdzić w nowych ujęciach

- **33, DAC4.** [Zdjęcie 10](https://commons.wikimedia.org/wiki/File:Uk%C5%82ad_urbanistyczny_miasta_Tarnowa_-_ul._Wa%C5%82owa_-_10..JPG) i [11](https://commons.wikimedia.org/wiki/File:Uk%C5%82ad_urbanistyczny_miasta_Tarnowa_-_ul._Wa%C5%82owa_-_11..JPG) pokazują niskie otwory nad gzymsem. Czwarty jest częściowo zasłonięty. Dodano cztery osie, dwa płaskie zwieńczenia ze skosami i czerwoną obróbką. Zachowano bryłę dachu pod osłoną od ulicy. Głębokość i skosy są przybliżone. Sprawdzić przebicia starego szczytu w roof i ujęciach skośnych. Na [zdjęciu z 2021](https://commons.wikimedia.org/wiki/File:Ulica_Wa%C5%82owa_w_Tarnowie_2.jpg) mały złoty szyld wystaje na prawo od K. Przeniesiono go na filar przy wejściu. Ocenić czytelność obu stron i literę K w detail.
- **31, DAC3.** Trójkątny naczółek i profilowane opaski przy drzwiach balkonowych, prosty gzyms wyżej, latarnia na wsporniku przy narożniku. Dodatkowy kadr historic-DAC3-corner biegnie prostopadle do ścięcia. Sprawdzić widoczność od Rybnej.
- **35 i 37.** Zgodnie z [uwagami](review-final112.md) zmieniono okulus, kulę i opaski nr 35, dodano płyciny fryzu, cofnięcie czwartego wejścia o 15 cm i inne układy wystaw nr 37. Sprawdzić ciemne kliny na styku dachów w obu kadrach roof. Bez korekty połaci na podstawie samych opisów.
- **[30](https://commons.wikimedia.org/wiki/File:Tarnow_kamienica_Walowa_30.jpg) i [32](https://commons.wikimedia.org/wiki/File:Tarnow_kamienica_Walowa_32.jpg).** Pod arkadą zmieniono piramidę pudeł na ekspozycję talerzy. Pogłębiono skrajne bonie i rozbudowano cztery kartusze. Na narożniku 32 zmieniono pasy, obramienia płycin i podział cokołu. Wyposażenie wystaw jest interpretacją.

Niezależna kontrola kodu wykryła odstępy uchwytu, ekspozycji i cokołu oraz różne zasięgi widoczności attyki i obróbki. Po poprawkach geometria detali jest ponownie sprawdzona bez obrazu. Nie przyznano punktów na podstawie kodu.

## Powtórzenie z katalogu game

Po odtworzeniu terenu z repozytorium polecenia Godota wymagają lokalnego programu godot. Użyto 4.8 stable na Linuksie bez okna.

```sh
python -B restore660.py
python -B qa/check_scopes.py
python -B -c "import build660; build660.check_inheritance(build660.root)"
python -B -m unittest discover -s qa
python -B -m unittest test_fleet_evidence660
godot --headless --path . --check-only --script res://v660/views.gd
godot --headless --path . --script res://qa/probe_walowa.gd
```

Zweryfikowano 252 pliki nakładki, zakresy, dziedziczenie, 302 testy QA i 6 testów danych pojazdów. Próba wykonuje walowa_east.build na danych terrain.bin. Rejestrator zastępuje świat, oświetlenie, fizykę i grupowanie geometrii. Zarejestrowano 14 445 prostopadłościanów w całym wywołaniu, 11 progów na sześciu badanych frontach i osie nadbudowy w odległościach 1,197 / 3,592 / 5,986 / 8,380 m od lewego krańca. Sprawdzono rozdzielenie poziome tabliczki i dwumetrowej strefy napisu dla trzech pozycji kamery. To nie jest kontrola pikseli ani dojścia do drzwi.

## Wznowienie

1. Odtworzyć z prywatnego Sources W660C113 katalog base i użyć aktualnego game z main. W tym przebiegu brak pobrania paczki i środowiska Windows z dodatkowym monitorem. Brak nowego eksportu, testu 72 startów, próby 990 punktów, testu 17 dojść i atlasu.
2. Przed renderowaniem sprawdzić brak równoległej próby. Tylko [preview](../../qa/ISOLATION.md) według [procedury W660C112](checkpoint112.md). Do porównania zachować 190 wspólnych kamer. Nowy kadr narożnika wymaga tej samej wersji views.gd w próbie bazowej. Zlecić niezależną ocenę od DAC4, bez przenoszenia poprzednich punktów.
3. Jeżeli próba wizualna jest niedostępna, szukać pełnych zdjęć DB74 i DD15 wzdłuż tej samej osi. Nie powtarzać wdrożonych poprawek bez nowych dowodów.
