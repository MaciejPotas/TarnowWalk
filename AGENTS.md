# Tarnów Walk

Jedyną gałęzią roboczą i docelową projektu jest `main` w `MaciejPotas/TarnowWalk`.
Zaczynaj od aktualnego zdalnego `main` i zapisuj zweryfikowane zmiany bezpośrednio na `main`.
Przed publikacją sprawdź, czy zdalny `main` nie zmienił się w trakcie pracy. Uwzględnij równoległe zmiany i zachowaj lokalne pliki robocze. Nie używaj force push.

Nie twórz dodatkowych gałęzi do pracy nad grą. Wzmianki o `tarnow-walk/winter` w historii i raportach dotyczą wcześniejszych wersji.

## Obowiązkowa procedura QA 6.6.0

Testuj najmniejszy potrzebny fragment. Najpierw testy bez okna, potem lokalny podgląd detalu. Pełne miasto tylko do uzasadnionej integracji i odbioru. GPU wyłącznie przez qa/engine660.py --mode preview na dodatkowym prawym ekranie. Nigdy interactive. Jeden przebieg naraz.

- Przed pracą przeczytaj [procedurę](v660-dev/game/qa/README.md), [izolację](v660-dev/game/qa/ISOLATION.md), najnowszy checkpoint, historic_state.json i uwagi recenzenta w v660-dev/game/docs/v660. Zachowaj scalony kościół Świętej Rodziny. Nie powtarzaj pozytywnie zamkniętych prac.
- Nie buduj całego miasta dla pojedynczej fasady. Wybierz minimalną scenę spot660. Gdy brakuje zakresu, dodaj go lub użyj odpowiedniego próbnika. Zapisz listę utworzonych obiektów, wymagane kadry, czasy i wynik. Nie myl ograniczenia listy kamer z ograniczeniem budowy świata.
- Badacz referencji i niezależny recenzent to odrębne role. Tylko koordynator uruchamia grę i publikuje. Ujęcia lokalne nie wystarczają do odbioru. Bez monitora wykonuj pozostałe prace. Nie zaliczaj nieudokumentowanych prób.
- Bieżący kierunek to Wałowa prosto od Rybnej do Lwowskiej, bez odgałęzienia do Bastei. Potem wszystkie uliczki przy Rynku i okolice dawnej synagogi z Bimą. Bez zmian płyty Rynku i Ratusza.
- Bez równoległych publikacji. Publicznie tylko zweryfikowane źródła i wyniki, bez danych prywatnych, surowych referencji, EXE, bazowego PCK i cudzej muzyki. Weryfikuj Windows i odtworzenie z Sources. Paczki i atlas prywatnie, zachowaj trzy lokalne wydania.
