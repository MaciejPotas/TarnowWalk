# Święta Rodzina w Tarnowie

Model na gałęzi `feature/misjonarzy-interior`. Wybierz Kościół Misjonarzy w menu, podejdź pieszo do głównego portalu i naciśnij F. W środku poruszaj się klawiszami WASD i rozglądaj myszą. Wróć do drzwi i naciśnij F albo użyj Esc w dowolnym miejscu.

## Powtarzalny przegląd na Windows

Użyj Pythona 3.11 lub nowszego, rozpakowanej bazy wymaganej przez `build660.py` i drugiego monitora. Z katalogu `v660-dev/game` wskaż bazę i nowy katalog wyników. Poczekaj na zakończenie innych sesji GPU.

```powershell
python -B qa/parish/render.py C:/workspace/TW660/base ../review-parish-02
```

Skrypt składa oddzielny eksport i korzysta wyłącznie z [trybu preview](../ISOLATION.md). Klient 384 x 216 na dodatkowym monitorze ma ustawione no_focus przed uruchomieniem. Docelowy obraz ma 1920 x 1080. Okno może być przez chwilę widoczne. Launcher sprawdza flagę WS_EX_NOACTIVATE, pozycję i aktywację procesu. W kopii testowej początek ładowania czeka 30 klatek na obsłużenie ukrycia okna, a kod pogody pomija ponowną zmianę rozmiaru i trybu okna. Normalny start gry pozostaje bez zmian. Po błędzie sprawdź `isolation.json` i `review.log`. Nie uruchamiaj eksportu testowego bez launchera.

Kryteria techniczne obejmują zakończenie procesu z kodem 0, brak błędów silnika, 22 unikalne kadry i 22 miniatury, poprawny rozmiar, wynik `focus_test` oraz wpis `PARISH route PASS`. Sprawdzenie trasy wysyła F do obsługi portalu, kontroluje pauzę świata, sprawdza 2568 punktów w obu kierunkach między wejściem i kaplicą oraz kolizje z wyposażeniem. Sprawdza też poziom oczu przy prezbiterium i wyjście klawiszem F. Nie symuluje fizycznej klawiatury użytkownika. Próby z niepełnym zapisem, przekroczeniem czasu lub aktywnym oknem nie zaliczają testu.

## Jak odczytywać kadry

- `street`, `gable`, `side`, `front`, `entry`, `air`, `rear`, `apse` pokazują kolejno perspektywę z ulicy, szczyt transeptu, boczną ścianę wieży, fasadę, drzwi, dachy i ich styki przy zakrystii.
- `door`, `nave`, `mid`, `altar` prowadzą wzdłuż osi kościoła. Widać posadzkę, tabliczki ofiarne, łuki, belkę tęczową, żyrandol i nastawę ołtarza.
- `choir`, `organ`, `aisle`, `confession` pokazują emporę, prospekt, nawę boczną i konfesjonał.
- `vault`, `west`, `glass`, `shrine`, `passage`, `chapel` służą do kontroli ośmioboku, witraży, ołtarza Męki Pańskiej i dostępu do kaplicy różańcowej.

## Materiały porównawcze i zakres

- [Marek Sztorc, Tarnowskie Kościoły](https://www.tarnowskiekoscioly.net/koscioly/tarnow-kosciol-sw-rodziny-misjonarzy.html) - opis architektury, inwentarz i fotografie.
- [Architekt, 1905, zeszyt 1](https://bcpw.bg.pw.edu.pl/Content/1064/PDF/01arch1905_nr_1.pdf#page=13) i [zeszyt 2](https://bcpw.bg.pw.edu.pl/Content/1065/PDF/02arch1905_nr_2.pdf#page=7) - układ rzutu i proporcje przekroju. Historyczny projekt może odbiegać od dzisiejszego stanu.
- [Film o kościele](https://www.youtube.com/watch?v=jKF6UoInK6g) - wybrane kadry od 0:30 do 0:57 dla obu stron i fasady, 1:24 i 1:52 dla portali oraz wież, 2:19 dla dachów, 2:47 dla mozaiki, 3:14 dla polichromii, 3:41 dla witraża.
- Zdjęcia dostarczone do zadania - m.in. skarbonki, posadzka z rombami, chór, łuki galerii i dwie różne kompozycje trzyskrzydłowych witraży.

Wnętrze działa jako osobny świat 3D podczas pauzy miasta. Model zewnętrzny uzupełnia istniejącą siatkę. Przy dachu zakrystii dodano obmurowanie, obróbki i parapet nad połacią. Zachowano bazowe siatki miasta. Wysokości i odległości są przybliżone. Witraże i anioły to autorskie motywy wektorowe, rzeźby i mozaika pozostają uproszczone. Dostępne są nawy, transept, prezbiterium i kaplica. Nie ma wejścia na chór, do wież ani do zakrystii.
