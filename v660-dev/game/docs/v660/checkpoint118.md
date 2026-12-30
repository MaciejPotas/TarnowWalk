# W660C118 - dach przy Lwowskiej i podgląd odcinków Wałowej

[Kod](https://github.com/MaciejPotas/TarnowWalk/commit/18042bbc646786214f239e29abd128709e32c6f0), [pomiary](check118.json), [oceny](historic_state.json), [poprzedni etap](checkpoint117.md). Stan roboczy. Nadal 9 PASS, 300 otwartych pozycji. Bez zmian płyty Rynku i Ratusza.

Paczki i atlas C118 dokumentują kod 18042bbc sprzed scalenia kościoła w a64297f1. Wydanie z kościołem wymaga nowej kompilacji i testów po scaleniu. Procedura bieżąca jest w [QA](../../qa/README.md).

## Pełna scena

- Gra wczytuje dach twL02 z połacią od placu, załamaniem obu skrzydeł, ogniomurem, czterema lukarnami i trzema kominami. Rzut 521,76 m² i poprzednie wysokości. Model oparty na [widoku od Wałowej](https://commons.wikimedia.org/wiki/File:Uk%C5%82ad_urbanistyczny_miasta_Tarnowa_-_ul._Wa%C5%82owa_-_15..JPG) i [zdjęciu od placu](https://commons.wikimedia.org/wiki/File:Uk%C5%82ad_urbanistyczny_miasta_Tarnowa_-_ul._Wa%C5%82owa-pl._Bema_-_18..JPG). Wymiary detali szacunkowe.
- Baza C116 z ośmioma dodatkowymi wierszami kamer w views.gd. Cztery wymienione w C117 i twL02-hip, twL02-pitch, twL02-junction, twL02-walowa. Po zmianie rozpakowane wydanie Windows C118. DB74 i E093 zachowały geometrię C117. W prywatnym atlasie C118 jest 113 par z pełnego miasta, w tym po sześć wymaganych widoków DB74, E093, E090, E091, twL02 i twL02w. Wszystkie porównywane ustawienia zgodne, zero braków. Wymagać `matched == frames == baseline == 113`, `mismatches == {}` i `missing == []` dla tej pary przebiegów. Ta sama seria po zmianie może posłużyć jako baza kolejnej iteracji przy zgodności kamer i ustawień.
- Godot 4.7.2, Windows x64, GPU przez małe okno na prawym monitorze. Pierwsze ujęcia po 79,54 i 78,07 s, oba procesy zakończone poprawnie bez przejęcia fokusu przez grę. Osobno bez okna 75 startów i zero błędów. Trasa do P6 ma 1431 próbek, zero przeszkód i maksymalny skok 1,59 cm. Sprawdzono 54 pozycje w przejściach i sześć trafień przy E093. 327 testów QA, 6 testów floty, 257 zasobów. SHA256 paczki i PCK w check118.json.
- Odtwarzanie pełnej kontroli według [instrukcji QA](../../qa/ISOLATION.md) i C117. Do podglądu na prawym ekranie po sprawdzeniu dostępności użyto opcji `--mode preview --right-window`, z flagami gry `--qa660 --views=0 --count=6 --revisit --only=DB74,E093,E090,E091,twL02,twL02w --historic --inspect`. Dodatkowy test `python -B qa/test_lwowska118.py ŚCIEŻKA_DO_LOGU`. Przed historic_check.py skopiować historic.log i isolation.json do captures, zachować źródłowe logi.

## Szybki podgląd do iteracji

W prywatnym katalogu prób powstaje osobny pakiet z lokalną sceną. Zwykła kompilacja gry pozostaje bez zmian. Polecenia z katalogu game dla nowej nazwy próby, po zakończeniu innych renderów. GPU wyłącznie na sprawdzonym prawym monitorze. Po każdej zmianie źródeł przygotować nową próbę. Nie używać paczki spot do dystrybucji.

```powershell
python -B qa/spot660.py test01
if ($LASTEXITCODE -ne 0) { throw 'Błąd QA, przerwij próbę' }
python -B qa/engine660.py --mode headless ../qa/spot/test01 --log-file headless-corner.log --quit-after 600 -- --spot660 --area=corner
if ($LASTEXITCODE -ne 0) { throw 'Błąd QA, przerwij próbę' }
python -B qa/engine660.py --mode preview --right-window ../qa/spot/test01 --log-file preview-corner.log --quit-after 600 -- --spot660 --area=corner
if ($LASTEXITCODE -ne 0) { throw 'Błąd QA, przerwij próbę' }
python -B qa/spot660.py test01 --verify corner
if ($LASTEXITCODE -ne 0) { throw 'Błąd QA, przerwij próbę' }
```

Dostępne grupy corner, walowa, square oraz street (square i walowa razem). Dopasować nazwę pliku logu do grupy. Pierwsza próba corner dała 6 kadrów w 10,52 s od startu gry. Po korekcie światła street dała 14 kadrów w 11,25 s. Cały proces trwał odpowiednio 11,97 i 13,23 s. Czas nie obejmuje budowy pakietu. Odrzucono wcześniejszą próbę z zewnętrznym skryptem, która mimo kodu wyjścia 0 załadowała miasto.

W podglądzie działają miejscowe generatory brył i fasad, fragment terenu i osobne światło dzienne. Brakuje m.in. importowanych dachów z głównej sceny (E093, DB74), dalszej zabudowy, pełnych poprawek terenu, ruchu i efektów pogody. Obrazy 1280 × 720 służą tylko do dopracowania geometrii. Do oceny, sprawdzania kolizji, wyglądu w otoczeniu i wydania używać pełnej sceny.

## Wznowienie po trzech niezależnych ocenach

1. DB74 84/100. Zwiększyć dwuwierszowy napis przy nr 41 i rozciągnąć go w lewo, dodać zielone pola na drzwiach, ocieplić parter od placu. Brakuje potwierdzenia pełnego podziału, sześciu osi i wschodniej połaci. Zachować barierkę, płyciny i balkony.
2. E093 59/100. Wyrównać barwę ściany i szczytu, dodać obróbki, opisać dekorację, uzupełnić zieleń i zweryfikować otwory od ulicy. [Szczyt](https://www.trasadlabobasa.pl/image/10499.jpg), [przejście](https://www.trasadlabobasa.pl/image/10500.jpg). Nie przenosić cudzej grafiki. Zachować przejścia.
3. twL02 67/100. Zachować dach i pięcioosiowy front Lwowskiej. Od placu sprawdzić jedno okno piętra. Od Wałowej podzielić tynk w miejscu ogniomuru, poprawić jasną stolarkę z dwiema poprzeczkami, wejścia i witryny.
