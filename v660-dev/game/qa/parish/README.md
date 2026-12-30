# Święta Rodzina w Tarnowie

[Procedura nadrzędna QA](../README.md). Testuj najmniejszy potrzebny fragment. Najpierw testy bez okna, potem lokalny podgląd detalu. Pełne miasto tylko do uzasadnionej integracji i odbioru. GPU wyłącznie przez qa/engine660.py --mode preview na dodatkowym prawym ekranie. Nigdy interactive. Jeden przebieg naraz. Poniższe polecenia stosuj tylko w zgodnym trybie.

Model scalony na `main` w a64297f1. Wybierz Kościół Misjonarzy w menu, podejdź pieszo do głównego portalu i naciśnij F. W środku poruszaj się klawiszami WASD i rozglądaj myszą. Wróć do drzwi i naciśnij F albo użyj Esc w dowolnym miejscu.

Z kaplicy różańcowej można przejść do prezbiterium. Stojąc twarzą do ołtarza kaplicy, skręć za ostatnią ławką w prawo. Po trzech stopniach wejdziesz obok końca stalli. Skręć w prawo i dalej w lewo przed ołtarzem głównym. Przejście jest dwukierunkowe.

## Powtarzalny przegląd na Windows

Użyj Pythona 3.11 lub nowszego, rozpakowanej bazy wymaganej przez `build660.py` i drugiego monitora. Z katalogu `v660-dev/game` wskaż bazę i nowy katalog wyników. Poczekaj na zakończenie innych sesji GPU.

```powershell
python -B qa/parish/render.py C:/workspace/TW660/base ../review-parish-04
```

Skrypt składa oddzielny eksport i korzysta wyłącznie z [trybu preview](../ISOLATION.md). Klient 384 x 216 na dodatkowym monitorze ma ustawione no_focus przed uruchomieniem. Docelowy obraz ma 1920 x 1080. Okno może być przez chwilę widoczne. Launcher sprawdza flagę WS_EX_NOACTIVATE, pozycję i aktywację procesu. W kopii testowej początek ładowania czeka 30 klatek na obsłużenie ukrycia okna, a kod pogody pomija ponowną zmianę rozmiaru i trybu okna. Normalny start gry pozostaje bez zmian. Po błędzie sprawdź `isolation.json` i `review.log`. Nie uruchamiaj eksportu testowego bez launchera.

Kryteria techniczne obejmują zakończenie procesu z kodem 0, brak błędów silnika, 52 unikalne kadry i 52 miniatury, poprawny rozmiar, wynik `focus_test` oraz wpis `PARISH route PASS`. Sprawdzenie trasy wysyła F do obsługi portalu, kontroluje pauzę świata, sprawdza 2568 punktów w obu kierunkach między wejściem i kaplicą oraz kolizje z wyposażeniem. Drugi odcinek (`PARISH chapel link PASS 3852`) obejmuje 3852 próbki przejścia z kaplicy na podwyższenie prezbiterium i z powrotem, razem z zakrętami, kontrolą kierunku zmiany wysokości i jej ciągłości. Test weryfikuje pozycje 41 kamer na wysokości poniżej 2,2 m i 18 punktów niedostępnych dla gracza, w tym obudowę organów. Sprawdza też poziom oczu przy prezbiterium i wyjście klawiszem F. Nie symuluje fizycznej klawiatury użytkownika. Próby z niepełnym zapisem, przekroczeniem czasu lub aktywnym oknem nie zaliczają testu.

## Jak odczytywać kadry

- `street`, `gable`, `side`, `front`, `entry`, `air`, `rear`, `apse` pokazują kolejno perspektywę z ulicy, szczyt transeptu, boczną ścianę wieży, fasadę, drzwi, dachy i ich styki przy zakrystii.
- `door`, `nave`, `mid`, `altar` prowadzą wzdłuż osi kościoła. Widać posadzkę, tabliczki ofiarne, łuki, belkę tęczową, żyrandol i nastawę ołtarza.
- `choir`, `organ`, `aisle`, `confession` pokazują emporę, prospekt, nawę boczną i konfesjonał.
- `vault`, `west`, `glass`, `shrine`, `passage`, `chapel` służą do kontroli ośmioboku, witraży, ołtarza Męki Pańskiej i dostępu do kaplicy różańcowej.
- `triforium`, `apsefan`, `gallery`, `reredos`, `rose` i `passion` przybliżają łuki, sklepienie, nastawy i krucyfiks.
- `joseph`, `anthony`, `vincent`, `east`, `left` i `bay` pokazują poszczególne ołtarze boczne oraz zamknięcie wnęki.
- `stations`, `stall`, `porch`, `pulpit`, `chapelorgan` i `choirdetail` pozwalają sprawdzić stacje Drogi Krzyżowej, stalle, przedsionek, ambonę i oba prospekty organowe.
- `threshold`, `chapelgate`, `link`, `reversegate` i `sanctuary` pokazują drogę między kaplicą i ołtarzem głównym, widok od strony stalli i bok nastawy.
- `lamp`, `carpet` i `pier` pokazują lampkę, kamienną posadzkę i dywan przy nastawie oraz profilowany filar od strony nawy bocznej.
- `westwall`, `eastwall`, `sidewest` i `sideeast` pokazują obie strony transeptu i widok wzdłuż obu naw bocznych.

## Materiały porównawcze i zakres

- [Marek Sztorc, Tarnowskie Kościoły](https://www.tarnowskiekoscioly.net/koscioly/tarnow-kosciol-sw-rodziny-misjonarzy.html) - opis architektury, inwentarz i fotografie.
- [Architekt, 1905, zeszyt 1](https://bcpw.bg.pw.edu.pl/Content/1064/PDF/01arch1905_nr_1.pdf#page=13) i [zeszyt 2](https://bcpw.bg.pw.edu.pl/Content/1065/PDF/02arch1905_nr_2.pdf#page=7) - układ rzutu i proporcje przekroju. Historyczny projekt może odbiegać od dzisiejszego stanu.
- [Film o kościele](https://www.youtube.com/watch?v=jKF6UoInK6g) - wybrane kadry od 0:30 do 0:57 dla obu stron i fasady, 1:24 i 1:52 dla portali oraz wież, 2:19 dla dachów, 2:47 dla mozaiki, 3:14 dla polichromii, 3:41 dla witraża.
- Zdjęcia dostarczone do zadania - m.in. skarbonki, posadzka z rombami, chór, łuki galerii i dwie różne kompozycje trzyskrzydłowych witraży.

Położenie przejścia po stronie ołtarza wynika z rzutu i wskazówki użytkownika. Szerokość 1,42 m, forma ostrołuku i trzy stopnie po 12 cm to rozwiązanie modelowe dla różnicy poziomów w grze. Cztery dodatkowe fotografie posłużyły do porównania ambony, przyściennych dekoracji, podstaw filarów, okien i wyposażenia prezbiterium. Motywy malarskie i heraldyczne są uproszczone. Obraz w zaplecku ambony wykorzystuje fragment fotografii ołtarza św. Antoniego.

Wnętrze działa jako osobny świat 3D podczas pauzy miasta. Model zewnętrzny uzupełnia istniejącą siatkę. Przy dachu zakrystii dodano obmurowanie, obróbki i parapet nad połacią. Zachowano bazowe siatki miasta. Wysokości i odległości są przybliżone. Lancety transeptu, wybrane pola polichromii oraz profilowane reliefy czterech nastaw wykorzystują [fotografie z Wikimedia Commons](../../v660/misjonarzy/ATTRIBUTION.md). Przy eksporcie ich wykaz trafia do `licenses/Misjonarzy.md`. Okna naw i kaplicy interpretują sześć tematów z opisu kościoła. Ich rozmieszczenie, rozmieszczenie wyposażenia w kaplicy, część postaci, sceny Drogi Krzyżowej i detale mozaiki są przybliżone. Dostępne są nawy, transept, prezbiterium i kaplica. Nie ma wejścia na chór, do wież ani do zakrystii.
