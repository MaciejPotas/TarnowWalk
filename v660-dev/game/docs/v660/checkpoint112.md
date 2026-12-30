# W660C112 - Wałowa od Rybnej do Lwowskiej

[Źródła wersji Windows](https://github.com/MaciejPotas/TarnowWalk/commit/50ad18262edf06f70632982cd5ef9dab73654324). Zmieniono obie strony ulicy przy Rybnej oraz elewacje numerów 30, 31, 32, 33, 35, 37, 39 i 41. Oryginalne ściany, bryły kolizyjne i dachy z pomiaru terenu zachowano pod nowym detalem. Wnętrza i część wystaw są interpretacją. Numery lokali i wystrój pochodzą z różnych okresów. Wcześniejsze prace przy Bimie i katedrze weszły do wydania. Płyta Rynku i Ratusz pozostały jak w W660C111. Eksperymentalny zachód Ratusza opisany w review-early112.md nie wszedł do tej wersji.

## Próby

- 300 testów jednostkowych, kontrola zakresów i zgodności 249 plików.
- Windows x64, eksport z rozpakowanego archiwum. Zestaw 190 par obrazów 1920 × 1080 z tymi samymi kamerami i profilem renderowania. Dla źródła porównawczego C111 użyto identycznego skryptu kamer jak w C112.
- 990 pionowych sond w trzech liniach od Rybnej do skrzyżowania przy Lwowskiej. Maksymalny przyrost 0,016 m, bez przerw ani przeszkód. Badanie punktowe nie obejmuje dynamiki pojazdów ani ciągłego ruchu kapsuły gracza.
- Próby dostępu od ulicy do 12 progów pod numerami nieparzystymi od 31 do 41. Brakuje osobnego wejścia po prawej stronie witryny kosmetycznej pod 39. Stopnie są detalem wizualnym. Brak dowodu dla wejść frontowych 30 i 32.
- 72 kombinacje miejsca i trybu uruchomienia bez błędów. W osobnej próbie GPU animacja menu obejmowała 13 pieszych i dwa samochody.
- Wariant testowy okna opisano w [instrukcji](../../qa/ISOLATION.md). Gracz zachowuje normalny start. Przed zmianą na SW_HIDE jedno przejęcie fokusu zatrzymało próbę. Dwa zimne starty przekroczyły czas ukrycia okna i zostały przerwane. Kolejne pełne testy paczki oraz menu nie przejęły fokusu. Krótkie pojawienie się okna na dodatkowym monitorze pozostaje możliwe.
- Odrzucony eksport zawierał konflikt zakresu parametru wewnątrz skryptu z osadzonym shaderem. Sprawdzenie przed budową obejmuje teraz także takie pliki. Szczegóły w check112.json i review-final112.md.

## Powtórzenie z katalogu game

```powershell
python -B restore660.py
python -B qa/check_scopes.py
python -B -m unittest discover -s qa
python -B build660.py ../base ../run
python -B qa/engine660.py --mode preview ../run --log-file historic.log --quit-after 4500 -- --qa660 --views=0 --count=20 --revisit --only=DAC3,DAC4,DC5F,DB72,D7A6,DB73,D7D1,D64A,D64B,DBAB,D648,DABB,DABA,E7C8,E424,E2B5,E3B3,E3B4,D719,DDC3 --historic --inspect
python -B qa/test_walowa_route.py ../run/historic.log
python -B qa/test_walowa39.py ../run/historic.log
```

Dalsze prace prowadzić od strony Rybnej w kierunku Lwowskiej. Zacząć od witryny 39 i braków nadbudowy 33. Wymagania dla grupy A to minimum 85/100 oraz brak błędów blokujących w ocenie niezależnej.
