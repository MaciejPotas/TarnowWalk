# W660C183 - uskok dachu przy Żydowskiej 7

W [C182](checkpoint182.md) mapa osłon o rozdzielczości 0,5 m na piksel przenosiła wysokość górnej krawędzi na niższą połać. Niezależny audyt odtworzył kształt klina z dokładnością do jednego piksela w ośmiu przekrojach. Geometria dachu pozostała bez zmian.

- Dodano do wycinka zyd7 i zyd5 materiał śniegu z oryginalną mapą osłon. Do zyd7 doszły dwa ujęcia. Pierwsza próba odtworzyła ubytek, druga pozostawiła trójkąt przy okapie. W trzeciej sprawdzana jest odległość do płaszczyzny połaci w otoczeniu uskoku. Tolerancja 40 mm obejmuje obie powierzchnie po wysunięciu śniegu o 11 mm.
- Każda próba dotyczyła wyłącznie DD17. Ostatni podgląd trwał 14,835 s, pierwszy kadr po 13,267 s. Audyt potwierdził poprawę w split7, lower7 i across7. Pozostałe 12 z 15 kadrów identyczne bajtowo z drugą próbą. 996 próbek przejścia, największa różnica wysokości 6,27 mm. 385 testów QA i 6 floty przeszło.
- Lokalna weryfikacja. W kolejnym wydaniu Windows potwierdzić DD17-split7 względem C182 oraz 7 ujęć adresowych. Następna działka to Żydowska 6 (E08C). Zachować obrys szkoły E08E od placu Rybnego.
