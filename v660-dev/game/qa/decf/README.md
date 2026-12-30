# Kontrola DECF

[Procedura nadrzędna QA](../README.md). Testuj najmniejszy potrzebny fragment. Najpierw testy bez okna, potem lokalny podgląd detalu. Pełne miasto tylko do uzasadnionej integracji i odbioru. GPU wyłącznie przez qa/engine660.py --mode preview na dodatkowym prawym ekranie. Nigdy interactive. Jeden przebieg naraz. Poniższe polecenia stosuj tylko w zgodnym trybie.

Uruchamiaj z katalogu zawierającego `game`, `base` i `qa`. Test wymaga pierwszego pomiaru `qa/probeE/parcels.jsonl` i oryginalnego zbioru `kr650.json`. Nie uruchamiaj w tym samym czasie testu pierzei, obie sondy używają tego samego katalogu roboczego `qa/frontage/bin` i zastępują znajdujący się tam testowy PCK.

```powershell
python game/qa/decf/run.py C:\workspace\TW660\ref\TarnowWalk\geodata\kr650.json
```

Skrypt składa oddzielną kopię z sondą, uruchamia silnik bez grafiki i zapisuje wyniki w `qa/decf/<numer próby>`. Przed i po włączeniu dystryktu pobiera trójkąty z obu partii ścian i partii dachu. Zmienione wierzchołki muszą należeć do poligonu GUGiK i odpowiadać czterem wysokościom względem poziomu 199,59 m. Osiem zmienionych trójkątów ścian ma pokrywać dokładnie cztery boki poligonu. Osobno badane są kolizje ścian na wysokości 5,25 m i trafienia w powierzchnię dachu.

Sonda wywołuje również oryginalny pomiar 985 działek bez modyfikowania tolerancji. Wyniki sąsiadów DECE i DDF4 muszą zgadzać się z próbą E. `result.json` zawiera wyniki dla DECF i listę osobnych zgłoszeń dla pozostałych działek, które nie rozstrzygają o zaliczeniu DECF. Próba dotyczy geometrii i fizyki. Nie weryfikuje fotograficznej zgodności okładziny.
