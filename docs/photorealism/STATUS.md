# IN PROGRESS

Źródła Y `5fe0c041c89efd1970a4b9d87f524889feaf7294` na gałęzi tarnow-walk/winter. Pełny odbiór Y w toku. Ostatni kompletny przegląd dotyczy X `407883cdff76cb55e5a882631c4de6b9134421a1`. Niezależna ocena [FAIL](AUDIT-63x.md), średnia 64,73, minimum 52, podobieństwo 70. Drugi odbiór dopiero po uzyskaniu akceptacji C.

## Kontrola wersji X

- Linux, Godot 4.8, Compatibility, Xorg, llvmpipe. 803 sprawdzenia w 13 skryptach. PCK i EXE są identyczne po rozpakowaniu archiwum. Podczas kontroli uruchomiono PCK. Nie potwierdzono działania EXE, sprzętowego Forward+, Intel Arc i RTX 500 Ada. Ostrzeżenia dotyczą VSync i wygładzania ekranowego. Zrzuty z MSAA 2x, bez TAA.
- [29 ujęć](VIEWS-63x.jsonl) i [19 próbek](MOTION-63x.jsonl). Odległość od startu 7,129 m. Profile trasy X i W dają zgodne pozycje, podczas gdy V miało inną kolizję przy starym położeniu donicy. Obrazy 960 x 540 oraz spacer 768 x 432 pochodzą z silnika. Test nie rozstrzyga o stabilności tekstur między próbkami.
- [Pomiar kontrolny](BENCH-63x.json). Programowy OpenGL, okno 960 x 540, wymuszony zegar symulacji, 4 klatki rozgrzewki i 12 mierzonych odstępów bez pobierania PNG. Współbieżne obciążenie. Mediana 4349,38 ms, P95 6468,52 ms. Pamięć zgłoszona przez renderer 871 497 255 B, statyczna 130 399 698 B. Nie używać do szacowania FPS na laptopie.

## Kontrola wersji V

- Linux, Godot 4.8, Compatibility, Xorg, llvmpipe. 701 sprawdzeń w dwunastu skryptach. Zweryfikowano integralność archiwum Windows oraz zgodność PCK i EXE po rozpakowaniu. SHA-256 ZIP `1313aa6c260e5b9f9dded9b280b1767983a1ba314f6b48d6e2ad64f7ecc673ce`. Brak próby uruchomienia EXE, sprzętowego Forward+, Intel Arc i RTX 500 Ada. Ostrzeżenia dotyczą braku sterowania VSync i niedostępnego wygładzania ekranowego. Podczas zrzutów MSAA 2x, bez TAA.
- [Surowy pomiar](BENCH-63v.json). Próba diagnostyczna 960 x 540 na programowym OpenGL, cztery klatki rozgrzewki i dwanaście mierzonych odstępów bez pobierania PNG. Mediana 4923,888 ms, P95 9537,783 ms, maksymalna pamięć raportowana przez renderer 868 802 708 B, statyczna 129 401 104 B. Współbieżne obciążenie i wymuszony zegar symulacji. Te wartości nie reprezentują możliwości docelowych kart. Jeden z równoległych procesów renderowania został przerwany. Przetestowano wznowienie od ujęcia 06.
- [Ujęcia](VIEWS-63v.jsonl) i [ruch](MOTION-63v.jsonl) zawierają oryginalne odczyty. Szczegóły wariantów i historia dostępne w [ITERATIONS.md](ITERATIONS.md).
