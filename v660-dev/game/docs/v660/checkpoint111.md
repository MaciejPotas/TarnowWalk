# W660C111 - Ratusz i izolacja testów

Stan rozwojowy na [main](https://github.com/MaciejPotas/TarnowWalk/commit/605db58beb63bdfb33eae716f2a4a5a814487720). Do porównań z GPU zachować atlas W660C110. Aktualny atlas rozdziela 116 par z W660C110 od trzech kadrów odrzuconej pierwszej próby W660C111.1. Po skorygowaniu identyfikacji strony świata model ma sześć blend, trzy okulusy, trzy okna piętra i pion rynny. Pokrycie starej ściany, wystawanie starej stolarki, połączenie z cokołem i wygląd narożników wymagają nowych zdjęć. Wysokości i materiały oszacowano ze zdjęcia. Nie potwierdzono przebiegu desek wschodnich drzwi.

Wykonano 260 testów jednostkowych, kontrolę zakresów i zgodności 243 plików. Próba z wyeksportowanego ZIP-a zakończyła się 72/72. Test osi wykrywa zamianę wschodu z zachodem, niewłaściwe położenie otworów, ubytek okna oraz błąd narożnika. Nie bada obrazu. Skróty ZIP i PCK wraz z pomiarami zawiera check111.json.

## Powtórzenie z paczki źródłowej

```powershell
python -B game/restore660.py
python -B game/build660.py base run
python -B game/qa/check_scopes.py
python -B -m unittest discover -s game/qa
python -B game/qa/engine660.py run --log-file matrix111.log --fixed-fps 60 --quit-after 6000 -- --qa-startup --historic
python -B game/qa/test_hall_east.py run/matrix111.log
python -B game/qa/historic.py --export inventory.json
```

Dwie próby graficzne po pierwszej ocenie przerwano z powodu wykrycia aktywacji procesu gry. Obowiązuje nowsza procedura w qa/ISOLATION.md. Na tym stanowisku Windows odmawia CreateDesktopW z kodem 5. Sprawdzono odmowę przed uruchomieniem procesu, pozytywną ścieżkę Win32 jedynie w testach z atrapami API. Przekazać serię kamer z check111.json na wydzielone stanowisko Windows GPU z obsługą prywatnego pulpitu. Wymaga weryfikacji położenia, świeżości, parametrów i obrazu. Przed zdjęciem blokady D7D1 w historic_state.json uzyskać niezależny odbiór. Ocenę 72/100 wystawiono pierwszej próbie, aktualny model oczekuje na render. Szczegóły w review111.md.

## Dalsza kolejka

Kolejny obiekt bez blokady to katedra D719. Sprawdzić południową nawę i profil okien. Wymagane dodatkowe kadry z drugiej strony. W rejestrze 307 modeli, pięć z negatywną oceną, 301 oczekujących na uzupełnienie odniesień i jeden na obraz. Poza nimi pozostają dwa obrysy OSM oraz jeden archiwalny. Brak odbioru końcowego. Bima i pozostałe uwagi z checkpoint110.md pozostają otwarte.
