# IN PROGRESS

Aktualna wersja źródeł WIP63x w commicie `407883cdff76cb55e5a882631c4de6b9134421a1`. Ostatnia pełna ocena W ma średnią 61,07, minimum 48 i podobieństwo 67. Lokalna kontrola W3 pozytywna tylko w sprawie obrysu nad stopniami. Wobec spadku podobieństwa w W zachowujemy jako porównanie WIP63v na gałęzi tarnow-walk/winter. Commit `152530b4987a62aaeb6d0c48411a231e4b488d50`. SHA-256 pakietu PCK `a3a05327f9dc70c36456996e6450e5e6456dc9b07469844fdaa52471b362063c`. Wynik niezależnej kontroli [FAIL](AUDIT-63v.md), średnia 60,33, minimum 41, zgodność 70. Drugi odbiór dopiero po uzyskaniu akceptacji C.

## Kontrola wersji V

- Linux, Godot 4.8, Compatibility, Xorg, llvmpipe. 701 sprawdzeń w dwunastu skryptach. Zweryfikowano integralność archiwum Windows oraz zgodność PCK i EXE po rozpakowaniu. SHA-256 ZIP `1313aa6c260e5b9f9dded9b280b1767983a1ba314f6b48d6e2ad64f7ecc673ce`. Brak próby uruchomienia EXE, sprzętowego Forward+, Intel Arc i RTX 500 Ada. Ostrzeżenia dotyczą braku sterowania VSync i niedostępnego wygładzania ekranowego. Podczas zrzutów MSAA 2x, bez TAA.
- [Surowy pomiar](BENCH-63v.json). Próba diagnostyczna 960 x 540 na programowym OpenGL, cztery klatki rozgrzewki i dwanaście mierzonych odstępów bez pobierania PNG. Mediana 4923,888 ms, P95 9537,783 ms, maksymalna pamięć raportowana przez renderer 868 802 708 B, statyczna 129 401 104 B. Współbieżne obciążenie i wymuszony zegar symulacji. Te wartości nie reprezentują możliwości docelowych kart. Jeden z równoległych procesów renderowania został przerwany. Przetestowano wznowienie od ujęcia 06.
- [Ujęcia](VIEWS-63v.jsonl) i [ruch](MOTION-63v.jsonl) zawierają oryginalne odczyty. Szczegóły wariantów i historia dostępne w [ITERATIONS.md](ITERATIONS.md).
