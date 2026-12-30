# Pomiar pierzei Rynku

[Procedura nadrzędna QA](../README.md). Testuj najmniejszy potrzebny fragment. Najpierw testy bez okna, potem lokalny podgląd detalu. Pełne miasto tylko do uzasadnionej integracji i odbioru. GPU wyłącznie przez qa/engine660.py --mode preview na dodatkowym prawym ekranie. Nigdy interactive. Jeden przebieg naraz. Poniższe polecenia stosuj tylko w zgodnym trybie.

Z katalogu zawierającego `base`, `game` i `qa` uruchom w Pythonie 3.11 lub nowszym

```powershell
python game/qa/frontage/run.py
```

Skrypt składa oddzielny PCK z sondą, uruchamia w Godot zwykły węzeł Explore w trybie headless i kończy kodem 1 w razie błędu silnika lub testu. Kolejne wywołania zastępują tylko własny pakiet roboczy w `qa/frontage/bin`. Uruchamiaj je pojedynczo. Każda próba ma oddzielny katalog wynikowy w `qa/frontage`. Do odczytu służą `frontage.csv`, `result.json`, `scan.jsonl`, `routes.jsonl`, `control.jsonl`, `engine.log`, `manifest.json` i `sha256.json`.

## Interpretacja

- Odcinki 2-24 pochodzą z `geodata/rynek/market.json`. Plik `rynek.json` zawiera końce odcinków po zmianie znaku osi północnej i skrót źródła. Nr 24 obejmuje część wspólnej elewacji przy placu Katedralnym. Odcinki 181-185 to dodatkowe usytuowane lokalnie pomiary przy 18, kolejno połączenie z 19, wysunięty narożnik, krótki bok, dłuższa ściana boczna i odcinek z tablicą od strony placu Rybnego. Próba 1841 obejmuje przedłużenie ściany przez granicę D8DC i DC6E.
- Odstęp próbek wynosi do 10 cm. Osie poziome mają początek w płaszczyźnie frontu, dodatnie wartości są skierowane na zewnątrz. Test przecina trójkąty widocznych węzłów budynku na wysokości 1,25 m, 1,65 m i 5,85 m nad poziomem odniesienia danego odcinka. Zakres badania siatki sięga od 1,1 m przed frontem do 6 m w głąb budynku. Na dwóch dolnych wysokościach osobne promienie sprawdzają kolizję od strony ulicy oraz za filarami.
- `test_move` używa kapsuły gracza o promieniu 31 cm i kroku 10 cm. Stopy są uniesione o 16 cm, aby odróżnić kolizje boczne od posadzki. Gdy punkt początkowy jest zajęty, test rozpoczyna ruch dalej od budynku. Wskaźnik `min_axis_clearance_m` mierzy zapas osi kapsuły względem powierzchni budynku, z pominięciem otworu Pasażu Tertila. Dodatnia wartość nie wyklucza częściowego zachodzenia krawędzi kapsuły na ornament.
- Pasaż przy 4 wymaga co najmniej 1,9 m otwartego pasa dla osi gracza. Przy 3 kontrolowane są zamknięte kraty. Przy 13, 14 i 19-21 oba prześwity muszą zapewniać po minimum 1,2 m na osi gracza, a ruch poprzeczny ma być możliwy w obie strony. Różnica pomiędzy kolizją i tylną powierzchnią podcienia nie może przekraczać 30 cm.
- Na zakończenie sonda wyłącza warstwy i maski nowych brył w swojej instancji. W siedmiu wybranych punktach po wyłączeniu naprawy gracz musi docierać co najmniej 25 cm głębiej.
- Wynik dotyczy geometrii wskazanych fasad i kontaktu w izolowanych próbach. Nie obejmuje wyglądu materiałów na GPU, modelu wyposażenia, pełnej trasy sterowanej klawiaturą ani wszystkich wnętrz i oficyn. Suma pakietu testowego różni się od sumy zwykłego eksportu ze względu na sondę i plik z punktami odniesienia.
