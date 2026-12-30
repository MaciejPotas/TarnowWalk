# Dom handlowy Oskar, Urszulańska 5

[Procedura nadrzędna QA](../README.md). Testuj najmniejszy potrzebny fragment. Najpierw testy bez okna, potem lokalny podgląd detalu. Pełne miasto tylko do uzasadnionej integracji i odbioru. GPU wyłącznie przez qa/engine660.py --mode preview na dodatkowym prawym ekranie. Nigdy interactive. Jeden przebieg naraz. Poniższe polecenia stosuj tylko w zgodnym trybie.

Uruchom w katalogu TW660 po zwolnieniu `qa/frontage/bin`. Pierwszy argument to zatwierdzona suma SHA-256 badanego pliku `run/TarnowWalk.pck`. Skrypt porównuje sumę przed skopiowaniem pliku i po skopiowaniu. Nie buduje gry. Zastępuje wpis `v660/probe.gd` tylko w roboczej kopii, której używa ten sam silnik co w eksporcie. Usuwa roboczy PCK po zakończeniu. Zachowuje pomiary w `qa/oskar/<czas>`.

```powershell
python -B game/qa/oskar/run.py $sha256 --rise .088
python -B game/qa/oskar/assess.py $katalog $sha256
python -B game/qa/oskar/test_assess.py $katalog $sha256
```

Dla kontroli AA użyj `--rise .109` i sumy `2c7346a60ed9442a4201d458b29ca62f007513d1bc755011d1fb21c7af835106`. Wysokość stopnia jest zadanym parametrem projektowym. Oceniający nie wyznacza jej z trafień. Wynik 0 oznacza pozytywny wynik prób technicznych, 1 oznacza rozbieżność lub błąd. Sprawdź również log silnika.

## Zakres pomiarów

- Układ odniesienia ma początek na osi wejścia przy X = −172,45234 i Z = 178,41422 m. Z lokalne rośnie w stronę parkingu. Dziewięć poziomów obejmuje górny podest, numerowany od zera. Pierwsza krawędź ma głębokość 2,182 m, kolejne są oddalone o 337 mm.
- Każdy poziom ma 15 pionowych pomiarów trójkątów modelu i wszystkich osiągalnych brył oraz 5 pomiarów czoła płyty. Sprawdzenie odróżnia własną kolizję stopnia od pierwszej powierzchni dostępnej nad ziemią. Dolny wznios określa różnica między wierzchem płyty i rzeczywistą nawierzchnią 14 mm przed krawędzią.
- Drzwi mają cztery panele oraz wspólną fizyczną blokadę. Badane są dolne i górne krawędzie, sześć przekrojów i położenie blokady. Środkowa próba trafia w słupek, boczne w przeszklenie. Celem jest dojście do zamkniętych drzwi.
- W zadaszeniu sprawdzane są środki 18 paneli i 17 połączeń w trzech przekrojach. Dodatkowe 30 punktów kontroluje przestrzeń nad drogą gracza. Cztery słupy muszą mieć niezależne kolizje i dochodzić do wnętrza blachy na całej szerokości. Kryteria `oskar.v2` wymagają 105/105 trafień od góry w kolizję krycia i 30/30 od dołu. Każde górne trafienie musi zgadzać się z siatką i obliczoną pozycją poszycia z dokładnością 2 mm. Promienie od dołu sprawdzają spód nachylonych płyt, osobno mierzony prześwit uwzględnia kratownicę. Test nie potwierdza kolizji poręczy.
- Trzy tory zaczynają się na nawierzchni Public przy lokalnym Z = 7,44 m. Po ustawieniu na początku toru silnik stabilizuje gracza przez 30 taktów. Próbnik zapisuje stan początkowy, 300 taktów z wciśniętym `forward` i 24 po zwolnieniu. W każdym takcie sprawdza położenie, kontakt z podłożem, wejście i rzeczywiste kontakty gracza. Pierwsze kontakty i pierwsze podparcia muszą tworzyć dwie uporządkowane sekwencje po dziewięć poziomów. Po wejściu wymagany jest kontakt z drzwiami i stabilna pozycja na podeście.
- `manifest.json` zawiera sumy obu paczek, silnika, zasobów z eksportu i próbnika. `scene.json` zawiera surowe pomiary. `assessment.json` zawiera ocenę, sumę pomiaru i dokładne wskazania według warunku. Próbnik nie ocenia wyglądu elewacji, zgodności fotograficznej ani ruchu poza badanymi torami.

## Próby kontrolne

Skrypt `run.py` automatycznie zapisuje pierwszy raport. Ponowna ocena bez `--save` wyświetla wynik bez zmian na dysku. Zapis z `--save` odrzuca próbę nadpisania odmiennego raportu. Oznaczenie surowych danych `oskar.v1` pozostaje zgodne z nowymi kryteriami `oskar.v2`.

Próba AB0 `1798538745104950900` dla SHA-256 `42c931de783c1e449f0051cdb0c61b8e6ec2ffec6a1a7d56c23a6de55be43624` zarejestrowała prawidłowe wejścia na wszystkich trzech torach. Pomiary 135 punktów na dziewięciu poziomach i 45 czół płyt były zgodne. Po raz pierwszy gracz dotknął najniższego stopnia w takcie 60, dotarł na podest w takcie 133 i zetknął się z drzwiami w takcie 152. We wszystkich 975 próbkach odnotowano podparcie. Minimalny zmierzony prześwit wynosił 3,711 m. Mimo poprawnej geometrii wizualnej dachu w AB0 nie było kontaktów fizycznych z jego pokryciem. Historyczny raport nie wymagał tych kolizji. Bieżące kryteria odrzucają AB0 z powodu zerowej liczby trafień od góry i od dołu.

`test_assess.py` sprawdza sumę paczki i oryginalnego pomiaru, a następnie wprowadza pojedyncze usterki wyłącznie w kopiach w pamięci. Dla AB0 wymaga odrzucenia samego dachu i sprawdza wykrycie 18 dodatkowych usterek. Dla prawidłowej próby nowej wersji dochodzą cztery kontrole utraty lub przesunięcia trafienia zadaszenia. Po zakończeniu skrypt ponownie porównuje oryginalne dane.
