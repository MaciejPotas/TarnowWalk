# Sprzątanie po buildzie

W katalogu `qa` obok `game` zostają trzy najwyższe numery kompletnych paczek Windows `W660C<liczba>`. Liczy się numer wersji, niezależnie od daty kopiowania. Wymagany jest Python 3.11 lub nowszy.

- `package660.py` uruchamia sprzątanie po udanym `prepare`, `snapshot`, `sources` lub całym `all`. W trybie `all` czeka do końca wszystkich etapów.
- Wywołanie `python game/build660.py base run` również sprawdza istniejące paczki po udanym buildzie. Katalog `run` nie jest numerowaną wersją. Samodzielna kopia skryptu bez narzędzi QA działa bez rotacji.
- Inne narzędzia pakujące mogą po pomyślnej weryfikacji wywołać `python -I -B game/qa/retention660.py --apply` w tym samym projekcie. Sprzątanie nie przeszukuje dysku ani Pobranych.

## Ręcznie

Uruchom `game/Czysc-TarnowWalk.cmd` i przeczytaj plan. Wpisz `USUN`, aby potwierdzić trwałe usunięcie pokazanych plików. Enter anuluje. Przeciągnięcie folderu na ten plik przełącza go na osobny tryb dla numerowanych ZIP-ów Windows w tym folderze. Do samego podglądu w projekcie użyj `python -I -B game/qa/retention660.py`. Stary tryb sprzątania zdjęć audytowych jest dostępny przez `python -I -B game/qa/cleanup660.py --ask`.

## Zabezpieczenia

Aby zachować dodatkową wersję, utwórz pusty plik `.keep` bez rozszerzenia w jej katalogu, np. `qa/W660C105/.keep`. Znacznik działa w trybie projektu. Etapy pakowania oznaczają zajęty katalog plikiem `.building`. Po przerwaniu procesu sprawdź stan prac i paczki przed usunięciem tego znacznika.

Skrypt weryfikuje manifest, SHA-256 archiwum Windows i jego zawartość. Brak trzech poprawnych następców, niejednoznaczna numeracja lub aktywny build wśród trzech najnowszych zatrzymują usuwanie. W starszych wersjach usuwa tylko zweryfikowane ZIP-y Windows i odpowiadające im pliki z `stage` oraz `unpacked`. Dodatkowe kopie z `snapshot`, `rebuild`, `rebuild-kit` i paczki źródłowe lub przeglądowe usuwa wyłącznie na podstawie spisu `generated660.json` zapisanego przy ich tworzeniu. Nieznane pliki zostają. Zmiana zawartości zapisanej w spisie powoduje pominięcie danej wersji.

W projekcie zostają manifesty, raporty i zapisy użytkownika. Katalogi robocze `devC*`, materiały referencyjne, baza, repozytorium i inne obszary pracy są poza zakresem. Po ręcznej modyfikacji, przerwaniu pracy lub oznaczeniu wersji do zachowania na dysku mogą zostać dodatkowe paczki.
