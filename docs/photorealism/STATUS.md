# IN PROGRESS

## WIP64x - ocena częściowa

[Kod gry ed81b29c](https://github.com/MaciejPotas/TarnowWalk/commit/ed81b29c3c466610d8ccd317a09f7368e6202f67). [Wyniki i 15 not](ITERATIONS.md). Linux Compatibility, 147 kamer, 57 próbek ruchu, 1221 kontroli w 25 skryptach. Recenzent obejrzał całą statykę i 9 z 57 próbek. Wstępnie 85,60/100, minimum 78 i podobieństwo 91. Ocena ujemna. Brak końcowej oceny regresji i pomiarów sprzętowych na Windows. Ostatnią przygotowaną paczką jest X. [Kod do dwóch kolejnych prób](pending/README.md) czeka na sprawdzenie po przywróceniu dostępu do renderera.

## WIP64w

[Kod e2fcfb79](https://github.com/MaciejPotas/TarnowWalk/commit/e2fcfb7999e70d3760b2b3ec9fc76a56d0c0d696). SHA-256 PCK `f6865c210a3f78e1ef19f03bb5bf0f96a71fd6114dc3aec499d08b0c4a63309b`. [Kontrole w 25 skryptach (1204)](TEST-64w.json). [Widoki (139)](VIEWS-64w.jsonl), [pomiary obrazu](METRICS-64w.json), [tramwaj](MOTION-64w.jsonl), [schody](HOTEL-64w.jsonl) i [Batorego](SIDE-64w.jsonl). Na każdej trasie 19 próbek, we wszystkich gracz na podłożu. [Ocena C](AUDIT-64w.md) FAIL, średnia 84,80/100, minimum 78, podobieństwo 88. Linux, Godot 4.8, Compatibility, llvmpipe. Brak testu Windows, Intel Arc, RTX 500 Ada i sprzętowego Forward+.

[Osiem dodatkowych kamer](EXTRA-64w.jsonl) obejmuje dach pałacu, strukturę śniegu na placu i witrynę z telefonami, na tym samym PCK. Wersja skryptu użyta w porównaniach bez TAA pobiera jedną klatkę statyczną, trzy przy opadzie. Skrypt w archiwum pobiera trzy klatki niezależnie od opadu. [Bez F8](BENCH-64w.json) i [z F8](BENCH-64w-F8.json) w 960 × 540 po 4 klatkach rozgrzewki, 12 odstępów. Mediany wyniosły 2545,24 i 2115,04 ms, p95 3764,69 i 3132,09 ms. Maksymalny odczyt zajętości pamięci renderera 896237882 B. Korekta mipmap 0,00 i 0,45, TAA wyłączone w obu próbach. Zmienna liczba równoległych procesów i renderer programowy wykluczają ocenę wydajności kart laptopa na podstawie tych czasów.

TarnowWalk-6.5.3-WIP64w-Photo01-Windows-x64.zip, 288299699 B, SHA-256 `613de5939f0f25536abd604e6d7b002c78b8e5f100adb5834782b04804edce29`. Sprawdzono CRC i zgodność rozpakowanego EXE oraz PCK z wejściem. Dziewięć skrótów BAT wskazuje ten sam program. Skrypty pomiarowe w archiwum są zgodne z rewizją źródeł. Do uruchomienia gry na Windows służy TarnowWalk.exe z sąsiednim plikiem PCK. Spacer-Sobieski.bat wywołuje go z parametrem --sobieski-walk. Godot 4.7.2 na Windows wciąż wymaga oddzielnej próby.

## WIP64v

[Kod 33836bf3](https://github.com/MaciejPotas/TarnowWalk/commit/33836bf311db1079ba193a4cdb5c35b13b75e38f). SHA-256 PCK `4829795741bdb7235f87eaf8d4027a943928c195c55fe8c5d9c7b64a69b4ddf6`. [Kontrole w 25 skryptach (1201)](TEST-64v.json). [Widoki (134)](VIEWS-64v.jsonl), [pomiary obrazu](METRICS-64v.json), [tramwaj](MOTION-64v.jsonl), [schody](HOTEL-64v.jsonl) i [Batorego](SIDE-64v.jsonl). Na każdej trasie 19 próbek, we wszystkich gracz na podłożu. [Ocena C](AUDIT-64v.md) FAIL, średnia 84,33/100, minimum 76, podobieństwo 88. Linux, Godot 4.8, Compatibility, llvmpipe. Brak testu Windows, Intel Arc, RTX 500 Ada i sprzętowego Forward+.

[Pięć dodatkowych kamer](EXTRA-64v.jsonl) obejmuje przedsionek banku po obu stronach słupka i boczne powierzchnie schodów, na tym samym PCK. Wersja skryptu użyta w porównaniach bez TAA pobiera jedną klatkę statyczną, trzy przy opadzie. Skrypt w archiwum pobiera trzy klatki niezależnie od opadu. [Bez F8](BENCH-64v.json) i [z F8](BENCH-64v-F8.json) w 960 × 540 po 4 klatkach rozgrzewki, 12 odstępów. Mediany wyniosły 1974,74 i 1915,80 ms, p95 2323,11 i 2221,51 ms. Maksymalny odczyt zajętości pamięci renderera 896058170 B. Korekta mipmap 0,00 i 0,45, TAA wyłączone w obu próbach. Zmienna liczba równoległych procesów i renderer programowy wykluczają ocenę wydajności kart laptopa na podstawie tych czasów.

TarnowWalk-6.5.3-WIP64v-Photo01-Windows-x64.zip, 288296158 B, SHA-256 `0cc66d42709055d5dfb1e5d04ac0a4c28ae663bb8baefeeda73bdaeb0914ad19`. Sprawdzono CRC i zgodność rozpakowanego EXE oraz PCK z wejściem. Dziewięć skrótów BAT wskazuje ten sam program. Skrypty pomiarowe w archiwum są zgodne z rewizją źródeł. Do uruchomienia gry na Windows służy TarnowWalk.exe z sąsiednim plikiem PCK. Spacer-Sobieski.bat wywołuje go z parametrem --sobieski-walk. Godot 4.7.2 na Windows wciąż wymaga oddzielnej próby.

## WIP64u

[Kod d6c8ee02](https://github.com/MaciejPotas/TarnowWalk/commit/d6c8ee028ba3a4f8afb284510bae411a40f2c6f1). SHA-256 PCK `69a554315af0a26b39defbcdaa2dc70564f57a2e4c07e4fe2c281b7c06955f50`. [Kontrole w 25 skryptach (1180)](TEST-64u.json). [Widoki (125)](VIEWS-64u.jsonl), [pomiary obrazu](METRICS-64u.json), [tramwaj](MOTION-64u.jsonl), [schody](HOTEL-64u.jsonl) i [Batorego](SIDE-64u.jsonl). Na każdej trasie 19 próbek, we wszystkich gracz na podłożu. [Ocena C](AUDIT-64u.md) FAIL, średnia 83,73/100, minimum 76, podobieństwo 85. Linux, Godot 4.8, Compatibility, llvmpipe. Brak testu Windows, Intel Arc, RTX 500 Ada i sprzętowego Forward+.

[Dziewięć dodatkowych kamer](EXTRA-64u.jsonl) obejmuje opaski i dach pałacu, kamienicę Targowa 1 oraz trzy widoki nieba, na tym samym PCK. Wersja skryptu użyta w porównaniach bez TAA pobiera jedną klatkę statyczną, trzy przy opadzie. Skrypt w archiwum pobiera trzy klatki niezależnie od opadu. [Bez F8](BENCH-64u.json) i [z F8](BENCH-64u-F8.json) w 960 × 540 po 4 klatkach rozgrzewki, 12 odstępów. Mediany wyniosły 2627,19 i 2296,85 ms, p95 3099,04 i 3517,00 ms. Maksymalny odczyt zajętości pamięci renderera 895688978 B. Korekta mipmap 0,00 i 0,45, TAA wyłączone w obu próbach. Zmienna liczba równoległych procesów i renderer programowy wykluczają ocenę wydajności kart laptopa na podstawie tych czasów.

TarnowWalk-6.5.3-WIP64u-Photo01-Windows-x64.zip, 288368491 B, SHA-256 `2a543fce0dfdd04e4e57450889643bfc22b5c7716b5a234e1d1afb37305f1921`. Sprawdzono CRC i zgodność rozpakowanego EXE oraz PCK z wejściem. Do uruchomienia gry na Windows służy TarnowWalk.exe z sąsiednim plikiem PCK. Spacer-Sobieski.bat wywołuje go z parametrem --sobieski-walk. Godot 4.7.2 na Windows wciąż wymaga oddzielnej próby.

## WIP64t

[Kod e584b3c3](https://github.com/MaciejPotas/TarnowWalk/commit/e584b3c3f91c709758ddef06556ca9067a57401f). SHA-256 PCK `937c1e58555ab70d833ed253aa1f94816c76368864bc397c56f4efb500a4deef`. [Kontrole w 25 skryptach (1162)](TEST-64t.json). [Widoki (116)](VIEWS-64t.jsonl), [pomiary obrazu](METRICS-64t.json), [tramwaj](MOTION-64t.jsonl), [schody](HOTEL-64t.jsonl) i [Batorego](SIDE-64t.jsonl). Na każdej trasie 19 próbek, we wszystkich gracz na podłożu. [Ocena C](AUDIT-64t.md) FAIL, średnia 83,53, minimum 76, podobieństwo 85. Linux, Godot 4.8, Compatibility, llvmpipe. Brak testu Windows, Intel Arc, RTX 500 Ada i sprzętowego Forward+.

[Dziewięć dodatkowych kamer](EXTRA-64t.jsonl) przy przedsionku banku, schodach, progu i tabliczce placu Sobieskiego, na tym samym PCK. Wersja skryptu użyta w porównaniach bez TAA pobiera jedną klatkę statyczną, trzy przy opadzie. Skrypt w archiwum pobiera trzy klatki niezależnie od opadu. Proces Godota przy pierwszej serii zakończył się kodem 137 po 87. ujęciu. Wznowiono rejestrację na identycznym PCK, zachowując pozycję, obrót, ustawienia i profil. Oba obrazy nr 87 okazały się identyczne piksel po pikselu. Każdy z 116 widoków występuje w raporcie raz. [Bez F8](BENCH-64t.json) i [z F8](BENCH-64t-F8.json) w 960 × 540 po 4 klatkach rozgrzewki, 12 odstępów. Mediany wyniosły 1805,59 i 2014,06 ms, p95 1972,61 i 2541,79 ms. Maksymalny odczyt zajętości pamięci renderera 894738146 B. Korekta mipmap 0,00 i 0,45, TAA wyłączone w obu próbach. Zmienna liczba równoległych procesów i renderer programowy wykluczają ocenę wydajności kart laptopa na podstawie tych czasów.

TarnowWalk-6.5.3-WIP64t-Photo01-Windows-x64.zip, 288362506 B, SHA-256 `5ee5b2f0baccc945fd1d5a9bebed100b8e28ba2ee5229526f5e0760d035ce7f2`. Sprawdzono CRC i zgodność rozpakowanego EXE oraz PCK z wejściem. Do uruchomienia gry na Windows służy TarnowWalk.exe z sąsiednim plikiem PCK. Spacer-Sobieski.bat wywołuje go z parametrem --sobieski-walk. Godot 4.7.2 na Windows wciąż wymaga oddzielnej próby.

## WIP64s

[Kod 8bb315dc](https://github.com/MaciejPotas/TarnowWalk/commit/8bb315dc1528ea6b4e9660d213bf5325d13f353d). SHA-256 PCK `51aacd6baf2f2ec8e0a46fac470eba0084d8918cb3fdfa723c21e81c0e283c4b`. [Kontrole w 25 skryptach (1137)](TEST-64s.json). [Widoki (105)](VIEWS-64s.jsonl), [pomiary obrazu](METRICS-64s.json), [tramwaj](MOTION-64s.jsonl), [schody](HOTEL-64s.jsonl) i [Batorego](SIDE-64s.jsonl). Na każdej trasie 19 próbek, we wszystkich gracz na podłożu. [Ocena C](AUDIT-64s.md) FAIL, średnia 78,53, minimum 69, podobieństwo 82. Linux, Godot 4.8, Compatibility, llvmpipe. Brak testu Windows, Intel Arc, RTX 500 Ada i sprzętowego Forward+.

[Jedenaście dodatkowych kamer](EXTRA-64s.jsonl) przy środkowych arkadach, lipie, donicach i Efesie, na tym samym PCK. Wersja skryptu użyta w porównaniach bez TAA pobiera jedną klatkę statyczną, trzy przy opadzie. Skrypt w archiwum pobiera trzy klatki niezależnie od opadu. [Bez F8](BENCH-64s.json) i [z F8](BENCH-64s-F8.json) w 960 × 540 po 4 klatkach rozgrzewki, 12 odstępów. Mediany wyniosły 2095,44 i 2129,80 ms, p95 2619,34 i 2391,14 ms. Maksymalny odczyt zajętości pamięci renderera 894736946 B. Korekta mipmap 0,00 i 0,45, TAA wyłączone w obu próbach. Zmienna liczba równoległych procesów i renderer programowy wykluczają ocenę wydajności kart laptopa na podstawie tych czasów.

TarnowWalk-6.5.3-WIP64s-Photo01-Windows-x64.zip, 288360034 B, SHA-256 `31624db63d3d6178769e443925cd83709e5d092df62ef0466176a41f359f2fe1`. Sprawdzono CRC i zgodność rozpakowanego EXE oraz PCK z wejściem. Do uruchomienia gry na Windows służy TarnowWalk.exe z sąsiednim plikiem PCK. Spacer-Sobieski.bat wywołuje go z parametrem --sobieski-walk. Godot 4.7.2 na Windows wciąż wymaga oddzielnej próby.

## WIP64r

[Kod 35109815](https://github.com/MaciejPotas/TarnowWalk/commit/35109815bed36eb9934258bff2976b061a4ea838). SHA-256 PCK `146600eb454e82dc659a66c5579b557196b9722b23a799841bfe477f7fe45b0d`. [Kontrole w 25 skryptach (1124)](TEST-64r.json). [Widoki (93)](VIEWS-64r.jsonl), [pomiary obrazu](METRICS-64r.json), [tramwaj](MOTION-64r.jsonl), [schody](HOTEL-64r.jsonl) i [Batorego](SIDE-64r.jsonl). Na każdej trasie 19 próbek, we wszystkich gracz na podłożu. [Ocena C](AUDIT-64r.md) FAIL, średnia 79,53, minimum 71, podobieństwo 83. Linux, Godot 4.8, Compatibility, llvmpipe. Brak testu Windows, Intel Arc, RTX 500 Ada i sprzętowego Forward+.

[Dwanaście dodatkowych kamer](EXTRA-64r.jsonl) przy obu bramach, szybach pałacu i lokalu pod numerem 2, na tym samym PCK. Wersja skryptu użyta w porównaniach bez TAA pobiera jedną klatkę statyczną, trzy przy opadzie. Skrypt w archiwum pobiera trzy klatki niezależnie od opadu. [Bez F8](BENCH-64r.json) i [z F8](BENCH-64r-F8.json) w 960 × 540 po 4 klatkach rozgrzewki, 12 odstępów. Mediany wyniosły 2123,17 i 2423,92 ms, p95 4026,57 i 2893,99 ms. Maksymalny odczyt zajętości pamięci renderera 894244274 B. Korekta mipmap 0,00 i 0,45, TAA wyłączone w obu próbach. Zmienna liczba równoległych procesów i renderer programowy wykluczają ocenę wydajności kart laptopa na podstawie tych czasów.

TarnowWalk-6.5.3-WIP64r-Photo01-Windows-x64.zip, 288351628 B, SHA-256 `81009f14a9a99326f4686bedc5931c6585bfcdf8c4f9a92a8e51bd2a0d0a70d5`. Sprawdzono CRC i zgodność rozpakowanego EXE oraz PCK z wejściem. Do uruchomienia gry na Windows służy TarnowWalk.exe z sąsiednim plikiem PCK. Spacer-Sobieski.bat wywołuje go z parametrem --sobieski-walk. Godot 4.7.2 na Windows wciąż wymaga oddzielnej próby.

## WIP64q

[Kod 88c4b3c6](https://github.com/MaciejPotas/TarnowWalk/commit/88c4b3c6e39038f83f92cf32c30c10e3c66cd70b). SHA-256 PCK `a06ad5a42187c77389f9e38a163489616a8c58bdc74b7eed670edf6e6677e9e1`. [Kontrole w 24 skryptach (1081)](TEST-64q.json). [Widoki (87)](VIEWS-64q.jsonl), [pomiary obrazu](METRICS-64q.json), [tramwaj](MOTION-64q.jsonl), [schody](HOTEL-64q.jsonl) i [Batorego](SIDE-64q.jsonl). Na każdej trasie 19 próbek, we wszystkich gracz na podłożu. [Ocena C](AUDIT-64q.md) FAIL, średnia 80,67, minimum 74, podobieństwo 83. Linux, Godot 4.8, Compatibility, llvmpipe. Brak testu Windows, Intel Arc, RTX 500 Ada i sprzętowego Forward+.

[Sześć dodatkowych kamer](EXTRA-64q.jsonl) przy Efesie i donicach, na tym samym PCK. Wersja skryptu użyta w porównaniach bez TAA pobiera jedną klatkę statyczną, trzy przy opadzie. Skrypt w archiwum pobiera trzy klatki niezależnie od opadu. [Bez F8](BENCH-64q.json) i [z F8](BENCH-64q-F8.json) w 960 × 540 po 4 klatkach rozgrzewki, 12 odstępów. Mediany wyniosły 2503,42 i 1977,69 ms, p95 2862,13 i 2437,52 ms. Maksymalny odczyt zajętości pamięci renderera 893672554 B. Korekta mipmap 0,00 i 0,45, TAA wyłączone w obu próbach. Zmienna liczba równoległych procesów i renderer programowy wykluczają ocenę wydajności kart laptopa na podstawie tych czasów.

TarnowWalk-6.5.3-WIP64q-Photo01-Windows-x64.zip, 288342829 B, SHA-256 `66de8341ebb06f89356648861f4ef34f1cd99e340c30656f5e50cb4d50a4db78`. Sprawdzono CRC i zgodność rozpakowanego EXE oraz PCK z wejściem. Do uruchomienia gry na Windows służy TarnowWalk.exe z sąsiednim plikiem PCK. Spacer-Sobieski.bat wywołuje go z parametrem --sobieski-walk. Godot 4.7.2 na Windows wciąż wymaga oddzielnej próby.

## WIP64p

[Kod cb489dfc](https://github.com/MaciejPotas/TarnowWalk/commit/cb489dfcd46fb83b99144793c5d0c0b852743934). SHA-256 PCK `dc3a6753a9325e3607888244193a49201e07a5d7897791850297aa7ba878ac11`. [Kontrole w 24 skryptach (1066)](TEST-64p.json). [Widoki (73)](VIEWS-64p.jsonl), [pomiary obrazu](METRICS-64p.json), [tramwaj](MOTION-64p.jsonl), [schody](HOTEL-64p.jsonl) i [Batorego](SIDE-64p.jsonl). Na każdej trasie 19 próbek, we wszystkich gracz na podłożu. [Ocena C](AUDIT-64p.md) FAIL, średnia 78,53, minimum 68, podobieństwo 82. Linux, Godot 4.8, Compatibility, llvmpipe. Brak testu Windows, Intel Arc, RTX 500 Ada i sprzętowego Forward+.

[14 dodatkowych kamer](EXTRA-64p.jsonl) do kontroli szczelin w kamieniu i przejść między materiałami, skrypt zewnętrzny na tym samym PCK. [Bez F8](BENCH-64p.json) i [z F8](BENCH-64p-F8.json) po 4 klatkach rozgrzewki, 12 odstępów w 960 × 540. Mediany wyniosły 2255,70 i 2280,82 ms, p95 2575,03 i 2716,63 ms. Maksymalny odczyt zajętości pamięci renderera 892620074 B. Korekta mipmap 0 i +0,45, TAA wyłączone w obu próbach. Obciążenie zmienne, renderer programowy, próba techniczna bez wniosków o FPS na docelowych kartach.

TarnowWalk-6.5.3-WIP64p-Photo01-Windows-x64.zip, 288293267 B, SHA-256 `6c684bf0285195eeffc0971c9fb4a15b26d130d7f815f3e4435cba2c4f01e1b3`. Sprawdzono CRC i zgodność rozpakowanych EXE oraz PCK z wejściem. Silnik Windows Godot 4.7.2 nie został uruchomiony na laptopie.

## WIP64o

[Kod 6f7d8274](https://github.com/MaciejPotas/TarnowWalk/commit/6f7d8274b2492acf7641353244f4e27df0a7a447). SHA-256 PCK `a8eaea24320c200d1f1ff3ac952d86a8b1c264329278a44dc6952d64af33891d`. [Kontrole w 24 skryptach (1064)](TEST-64o.json). [Widoki (70)](VIEWS-64o.jsonl), [pomiary obrazu](METRICS-64o.json), [tramwaj](MOTION-64o.jsonl), [schody](HOTEL-64o.jsonl) i [Batorego](SIDE-64o.jsonl). Na każdej trasie 19 próbek, we wszystkich gracz na podłożu. [Ocena C](AUDIT-64o.md) FAIL, średnia 78,87, minimum 68, podobieństwo 82. Linux, Godot 4.8, Compatibility, llvmpipe. Brak testu Windows, Intel Arc, RTX 500 Ada i sprzętowego Forward+.

[Trzy dodatkowe kamery witryny przy Batorego](EXTRA-64o.jsonl) zostały dołączone skryptem zewnętrznym przy tym samym PCK po pierwszej ocenie 70 ujęć. [Bez F8](BENCH-64o.json) i [z F8](BENCH-64o-F8.json) w 960 × 540 po 4 klatkach rozgrzewki, 12 odstępów, bez zapisu PNG. Mediana 2543,99 i 1899,28 ms, p95 2733,86 i 2245,99 ms. Szczyt pamięci renderera 892388714 B. Zmiana bias mipmap z 0 do +0,45, TAA wyłączone w obu próbach. Renderowanie programowe, krótkie przebiegi i zmienne obciążenie nie pozwalają ocenić wydajności kart ani wpływu F8 na czas klatki na laptopie. Sterownik nie obsługuje przełączania synchronizacji pionowej, a Compatibility nie obsługuje wygładzania krawędzi w przestrzeni ekranu.

TarnowWalk-6.5.3-WIP64o-Photo01-Windows-x64.zip, 288289421 B, SHA-256 `5075f910ad5f5bdb8cb1e37be2b9d5632eaeb286c5df2ed1b40f3738aedf6bc0`. Sprawdzono CRC i zgodność rozpakowanych EXE oraz PCK z wejściem. Plik wykonywalny Windows Godot 4.7.2 nie został uruchomiony na laptopie.

## WIP64n

[Kod 4ef1df99](https://github.com/MaciejPotas/TarnowWalk/commit/4ef1df993a7135400012698e13b4143e4d69408b). SHA-256 PCK `b2054f252313fd7a7c65e86041d68361b7b01340c6293603959f95bc2c5abfd0`. [Kontrole w 23 skryptach (1043)](TEST-64n.json). [Widoki (60)](VIEWS-64n.jsonl), [pomiary obrazu](METRICS-64n.json), [tramwaj](MOTION-64n.jsonl), [schody](HOTEL-64n.jsonl) i [Batorego](SIDE-64n.jsonl). Na każdej trasie 19 próbek, we wszystkich gracz na podłożu. [Ocena C](AUDIT-64n.md) FAIL, średnia 78,13, minimum 69, podobieństwo 83. Linux, Godot 4.8, Compatibility, llvmpipe. Brak testu Windows, Intel Arc, RTX 500 Ada i sprzętowego Forward+.

[Dodatkowe kamery 61-70](EXTRA-64n.jsonl) zostały dołączone skryptem zewnętrznym przy tym samym PCK. [Bez F8](BENCH-64n.json) i [z F8](BENCH-64n-F8.json) w 960 × 540 po 4 klatkach rozgrzewki, 12 odstępów, bez zapisu PNG. Mediana 2067,47 i 1920,59 ms, p95 2410,86 i 2262,49 ms. Zmiana bias mipmap z 0 do +0,45, TAA wyłączone w obu próbach. Renderowanie programowe, krótkie przebiegi i zmienne obciążenie nie pozwalają ocenić wydajności kart ani wpływu F8 na czas klatki na laptopie.

TarnowWalk-6.5.3-WIP64n-Photo01-Windows-x64.zip, 288277795 B, SHA-256 `fd433e6ad14d0bff05e7ef843eb589f8bb956a2b6f0a4f007b6b299443a4fa8e`. CRC archiwum poprawne. Rozpakowane EXE i PCK identyczne bajtowo z odpowiednimi plikami przed kompresją. EXE Godot 4.7.2 bez próby uruchomienia na Windows.

## WIP64m

[Kod a83d6e1f](https://github.com/MaciejPotas/TarnowWalk/commit/a83d6e1f088f406d7628a92c46eb4df89c9edc18). SHA-256 PCK `114fafd362b5848000f08a5572369b9e03623b2634126578e860a8878efd8c4a`. [Kontrole w 23 skryptach (1025)](TEST-64m.json). [Widoki (53)](VIEWS-64m.jsonl) i [siedem dodatkowych](EXTRA-64m.jsonl), [pomiary obrazu](METRICS-64m.json), [tramwaj](MOTION-64m.jsonl), [schody](HOTEL-64m.jsonl) i [Batorego](SIDE-64m.jsonl). Na każdej trasie 19 próbek, we wszystkich gracz na podłożu. [Ocena C](AUDIT-64m.md) FAIL, średnia 77,80, minimum 68, podobieństwo 81. Linux, Godot 4.8, Compatibility, llvmpipe. Brak testu Windows, Intel Arc, RTX 500 Ada i sprzętowego Forward+.

## WIP64l

[Kod 0c3bcf89](https://github.com/MaciejPotas/TarnowWalk/commit/0c3bcf8976aecafcb59a4b7cb37964960dfd59c9). SHA-256 PCK `abad8c62e8bf043b5e4380d690ed390103695e7611cf52856eab38ce87a85de2`. [Liczba kontroli w 23 skryptach wyniosła 1025](TEST-64l.json). [Widoki (53)](VIEWS-64l.jsonl), [pomiary obrazu](METRICS-64l.json), [tramwaj](MOTION-64l.jsonl), [schody](HOTEL-64l.jsonl) i [Batorego](SIDE-64l.jsonl). Na każdej trasie 19 próbek, we wszystkich gracz na podłożu. [Ocena C](AUDIT-64l.md) FAIL, średnia 77,60, minimum 69, podobieństwo 81. Linux, Godot 4.8, Compatibility, llvmpipe.

`TarnowWalk-6.5.3-WIP64l-Photo01-Windows-x64.zip`, 287302726 bajtów. SHA-256 ZIP `bf3c02fd4fb941f91c877f6430fdbf6837c06353389cc17e55393bd5c90511e0`. Sprawdzono CRC i zgodność rozpakowanego EXE oraz PCK z wejściem. Start programu na Windows i wydajność Forward+ na Intel Arc oraz RTX 500 Ada pozostają niezweryfikowane.

## WIP64k

[Kod 8394ce56](https://github.com/MaciejPotas/TarnowWalk/commit/8394ce560aabad09a2cc6cf7b6f68499cba7bdb4). SHA-256 PCK `3abf3422ff44ea1219dc162f65cc8e3d127d1835df1687aceb40cdfe1b7e33f6`. [Liczba kontroli w 23 skryptach wyniosła 1020](TEST-64k.json). [Widoki (48)](VIEWS-64k.jsonl), [pomiary obrazu](METRICS-64k.json), [tramwaj](MOTION-64k.jsonl), [schody](HOTEL-64k.jsonl) i [Batorego](SIDE-64k.jsonl). Na każdej trasie 19 próbek, we wszystkich gracz na podłożu. [Ocena C](AUDIT-64k.md) FAIL, średnia 77,40, minimum 68, podobieństwo 81. Linux, Godot 4.8, Compatibility, llvmpipe.

`TarnowWalk-6.5.3-WIP64k-Photo01-Windows-x64.zip`, 287235035 bajtów. SHA-256 ZIP `d42fd5348f9d004499ff0e4f41326bcd404e434f66dc71c0e72ab69d88d4d405`. Sprawdzono CRC i zgodność rozpakowanego EXE oraz PCK z wejściem. Start programu na Windows i wydajność Forward+ na Intel Arc oraz RTX 500 Ada pozostają niezweryfikowane.

## WIP64j

[Kod gry 6b9209f6](https://github.com/MaciejPotas/TarnowWalk/commit/6b9209f6f1a85d48b11d4485ee4e2175b61bf515). SHA-256 pakietu 8f5de34ad2851978deccfb69f579f908353c17b55f18130aa86646906baffc3b. 1004 kontrole w 22 skryptach. [Werdykt C](AUDIT-64j.md) FAIL, średnia 76,87, minimum 68, podobieństwo 80. 45 widoków i dwie trasy po 19 próbek, Linux, Compatibility, llvmpipe. [Pomiar szkła i bruku](GLASS-64j.json) w 01 z tego samego ustawienia kamery co w 64i. Brak testów Windows, kart sprzętowych i pomiarów Forward+. Ostatnie udostępnione archiwum Windows to 64i.

## WIP64i

[Kod gry 177f497c](https://github.com/MaciejPotas/TarnowWalk/commit/177f497cc2065d7ab077e115d55a55003c438a21). SHA-256 pakietu 2c44830a8a8427d10332b261f8f16e1e4e28bb29efc1160d141fcd05403a7136. [991 kontroli w 21 skryptach](TEST-64i.json), Godot 4.8, Linux. [11 ujęć kontrolnych](FIRST-64i.jsonl) zestawiono z 64h, w tym [trzy nowe kamery](EXTRA-64h.jsonl) powtórzone na starszym pakiecie. [Ocena C](AUDIT-64i.md) FAIL, średnia 75,00, minimum 65, podobieństwo 82. Pełne [42 widoki](VIEWS-64i.jsonl), [trasa do wagonu](MOTION-64i.jsonl) i [wejście do banku](HOTEL-64i.jsonl), po 19 próbek, z zachowaniem pozycji kamery i kontaktu z podłożem. Brak testu na Windows i kartach docelowych.

Archiwum TarnowWalk-6.5.3-WIP64i-Photo01-Windows-x64.zip ma 292956935 bajtów, SHA-256 350ee07250977841b80f5d15ab8e016359d8d0b127194e07352fe1619c2a4edd. CRC oraz zgodność rozpakowanego EXE i PCK z wejściem sprawdzone. Windows EXE z wersji bazowej. Test gry z tego pakietu PCK na Linuksie w Godot 4.8, Xorg, Compatibility, llvmpipe. Bez wniosków o FPS na laptopie.

## WIP64h

[Kod gry 71be9212](https://github.com/MaciejPotas/TarnowWalk/commit/71be92121a6dad2a678ddc6055fdfacac30f87de). SHA-256 pakietu 0f120f3f74299c6f159e1c2db53ff0cb24387eb1707eab732d80ebcee4fd00dd. [971 kontroli w 20 skryptach](TEST-64h.json), Godot 4.8, Linux. [10 ujęć kontrolnych](FIRST-64h.jsonl). Na [trasie tramwajowej](MOTION-64h.jsonl) i [przy banku](HOTEL-64h.jsonl) kamera zgodna z 64g, 2 x 19 próbek, kontakt z podłożem zachowany. [Ocena C](AUDIT-64h.md) FAIL, średnia 74,40, minimum 65, podobieństwo 82. [39 widoków](VIEWS-64h.jsonl). Brak testu na Windows i docelowych GPU. Dla 64h udostępniono wyłącznie porównanie obrazów.

## WIP64g

Kandydat [1af5ec7b](https://github.com/MaciejPotas/TarnowWalk/commit/1af5ec7b6a84ebb2ac74ef85d0035d831d9ecff8), SHA-256 pakietu 07ccb57cf501887cfc3f6934e947b2aab75a8a05589314069079650c8052c960. [Ocena C](AUDIT-64g.md) FAIL, średnia 73,93, minimum 63, podobieństwo 80. [37 widoków](VIEWS-64g.jsonl) i [6 próbek HD bez opadu](MOTION-64g-HD.jsonl) z identycznym położeniem i obrotem jak w spacerze 960 x 540. Przeszło [945 kontroli w 19 skryptach](TEST-64g.json). Na [trasie po schodach do banku](HOTEL-64g.jsonl) odnotowano kontakt z podłożem we wszystkich 19 próbkach. W 07 na PCK 64g mediana koloru kamienia ponownie wynosi RGB 127/112/119. sobieski_walk obejmuje 87 kontroli, katedralna_entry 31, plac_roads 11. Testy na Linuksie. Brak wyniku na Windows, Intel Arc i RTX 500 Ada. Zapisano [spacer w stronę wagonu](MOTION-64g.jsonl) i [10 widoków](FIRST-64g.jsonl). W 19 próbkach podejścia do wagonu pozycja i obrót kamery są zgodne z 64f.

Archiwum TarnowWalk-6.5.3-WIP64g-Photo01-Windows-x64.zip ma 293014352 bajtów, SHA-256 02273976d501d938156d85f05e2a4390e2fd59c65da665585a3fd10e8c4194ab. Zweryfikowano CRC, sumy plików i zgodność rozpakowanego EXE oraz PCK z wejściem. Test działania na Linux Xorg, Compatibility, llvmpipe. Oryginalny Windows EXE z wersji bazowej, bez testu uruchomienia na Windows.

W [eksperymencie na PCK 64f bez płatków](MOTION-64f-CLEAR.jsonl) porównano 19 par z identycznym położeniem, obrotem, kątem widzenia i dystansem. C potwierdził obecność drobnych punktów na krawędzi fasady niezależnie od opadu. Skrypt testowy z 64g uruchomiono zewnętrznie na 64f.

## WIP64f

WIP64f e3d1e65cf4702250f8e49f6c048309e37764a0c5. PCK afe9a14c53a93baf9a34b2bb79c68afd78fe468e3c02a9dd5530c82cdc536718. [894 kontrole w 17 skryptach](TEST-64f.json), z uwzględnieniem powtórki poniżej. Pierwszy test sobieski_walk zakładał trzy powierzchnie hotelu mimo dodanej osobnej tablicy. Powtórzono na tym samym pakiecie z kontrolą czterech powierzchni, rodzaju materiału, mipmap, liczby trójkątów szyldu i pozostałych napisów. 78 sprawdzeń sobieski_walk przeszło. W [pierwszych 11 ujęciach](FIRST-64f.jsonl) porównano wersję 64e i 64f z tych samych kamer, w tym [dwie dodatkowe pozycje](EXTRA-64e.jsonl) uruchomione z zewnętrznego skryptu na PCK 64e. Zarejestrowano [komplet 37 widoków](VIEWS-64f.jsonl). [Ocena C](AUDIT-64f.md) po [przejściu do tramwaju](MOTION-64f.jsonl) i [wejściu po schodach](HOTEL-64f.jsonl). FAIL 72,53, minimum 63, podobieństwo 79. Obie trasy po 19 próbek, bez pomiaru płynności.

Archiwum TarnowWalk-6.5.3-WIP64f-Photo01-Windows-x64.zip ma 293004376 bajtów, SHA-256 90df63926d10df34f9fa2518b1d6e33b1f0c72724f4faaf59b5725f09e078ee7. Sprawdzono CRC i tożsamość rozpakowanego PCK i EXE z plikami wejściowymi. Test sceny na Linux Xorg w Godot 4.8, OpenGL llvmpipe. Działanie EXE na Windows, Forward+, Intel Arc i RTX 500 Ada pozostaje niezweryfikowane.

## WIP64e

Źródła 0aef3c61ce4becdafc519d005d42866d518c39f9. PCK e0a5dc9caa8c4936afdab9e506bee03024f8d18bd8dc95a654b9052cac63a7eb. Godot 4.8, 885 kontroli w 17 skryptach bez błędów. [Pierwsze 11 ujęć](FIRST-64e.jsonl) na Linux Xorg, programowy OpenGL, MSAA 2x, bez TAA. Compatibility ostrzega o niedostępnym ekranowym AA. Czasy renderowania przy równoległych testach obejmują obciążenie CPU i nie pozwalają oszacować wydajności kart gracza. [Ocena C](AUDIT-64e.md) po [35 ujęciach](VIEWS-64e.jsonl) i dwóch trasach. FAIL 72,33, minimum 63, podobieństwo 78. Osobno zarejestrowano [podejście do tramwaju](MOTION-64e.jsonl) i [wejście po schodach](HOTEL-64e.jsonl).

Archiwum TarnowWalk-6.5.3-WIP64e-Photo01-Windows-x64.zip ma 293049218 bajtów, SHA-256 50b7d36763cfbc7d12737ead5397d96b89defe3de45e091dd69bb189949f6373. Kontrola CRC oraz porównanie bajtowe po rozpakowaniu PCK i oryginalnego EXE bez błędów. Uruchomiono PCK na Linuksie. Windows x64, Forward+, Intel Arc i RTX 500 Ada niezweryfikowane.

WIP64e, [profil podstawowy](BENCH-64e.json) i [F8](BENCH-64e-F8.json). Mediana i P95 odpowiednio 4486,665 oraz 6279,902 ms i 5538,505 oraz 7702,323 ms. Oba przejścia po 0,360191 m z takim samym początkiem i końcem, odczyt bufora 960 x 540 po pomiarze. Po 4 klatkach rozgrzewki zebrano po 12 odstępów, szczyt pamięci renderera 879307916 B w obu próbach. Zmieniło się przesunięcie mipmap z 0 do 0,45, TAA pozostało wyłączone. Pomiar programowy na obciążonym CPU, bez możliwości określenia wpływu F8 na płynność lub migotanie na docelowych kartach. Pole version identyfikuje nakładkę, project_version bazowy PCK.

## WIP64d

WIP64d c677da82407a8151ce72d9ca52f7f1a316269afc. PCK 254d81e5d149becdf8b7139df14e400f46e5957876cf8744df7fae2a72d3438f. 885 kontroli w 17 skryptach bez błędów. [Ocena C](AUDIT-64d.md) po [35 kadrach](VIEWS-64d.jsonl), [przejściu do tramwaju](MOTION-64d.jsonl) i [wejściu po schodach](HOTEL-64d.jsonl). FAIL 70,00, minimum 59, podobieństwo 74. Zrzuty OpenGL, programowo, bez sprzętowego testu na Windows.

## WIP64c

WIP64c a197994331a32001fa42bc5ab9faf119012140e6. PCK a672339a95c44aab99019fbaeafd2c8d047ce950dad0eafe5e42dc1293942c24. 860 sprawdzeń w 17 skryptach bez błędów. W [nowym spacerze](HOTEL-64c.jsonl) 19 próbek, 6,73 m do drzwi banku, kontakt z podłożem w każdej próbce. [Ocena C](AUDIT-64c.md) po [34 kadrach](VIEWS-64c.jsonl), [przejściu do tramwaju](MOTION-64c.jsonl) i schodach. FAIL 69,33, minimum 56, podobieństwo 74. [Dodatkową pozycję 35](EXTRA-64c.jsonl) odtworzono później skryptem z WIP64d i pakietem 64c. Nie wlicza się do wyniku.

## WIP64b

[Ocena C](AUDIT-64b.md) po [34 kadrach](VIEWS-64b.jsonl) i [19 próbkach spaceru](MOTION-64b.jsonl). FAIL 67,87, minimum 53, podobieństwo 73.

[Pomiar standardowy](BENCH-64b.json) i [F8](BENCH-64b-F8.json) obejmują po 4 klatki rozgrzewki i 12 odstępów w trakcie tego samego ruchu 0,360 m. Godot 4.8, Linux Xorg, llvmpipe, Compatibility, okno 960 x 540, MSAA 2x, bez TAA. Zmiana bias mipmap z 0 do 0,45. Mediana 5111,696 i 4585,682 ms, P95 7653,209 i 8188,659 ms. Inne równoczesne testy obciążały CPU. Pomiary służą kontroli procedury. Nie pozwalają ocenić wydajności GPU ani migotania. W obu plikach pole version odnosi się do bazowego projektu WIP62w. Pomiary wykonano z PCK 64b wskazanym poniżej.

Źródła 64b `3116b9f4183432d43c16aff9bbfb4e81636686c7` na gałęzi tarnow-walk/winter. Testy techniczne zaliczone w 15 skryptach, 845 sprawdzeń. Przywrócono wynik F5, zachowując pierwotny warunek barwy zenitu. Sprawdzone PCK `6f1e501b78fcc691a52778e7fdd426c856d214d3133d5907ba959c71c13d5eae`. ZIP Windows x64 `ecb40ac568dad7a934b57a8877aa01b52547db8f69b907dcee3d71709d0c3cbf` przeszedł kontrolę CRC, PCK i EXE porównano bajtowo po rozpakowaniu. Uruchomiono PCK na Linuksie. Windows i oba docelowe GPU niezweryfikowane.

## Kontrola wersji 64a i 63z

- WIP64a `f2f1fb1675e17b0c590cc985b4b57fb2f10496fe`. [Ocena C](AUDIT-64a.md) po [34 kadrach](VIEWS-64a.jsonl) oraz [19 próbkach spaceru](MOTION-64a.jsonl). FAIL 66,93, minimum 53, podobieństwo 72. Usunięcie podwójnego obrazu fasady widoczne w 21 i 31. Regresja w 07 i 27. Testy techniczne 844 zaliczone, jeden błąd koloru nieba.
- WIP63z `553cb348407e74c8dcfff3481767af5ca0c3e003`. [Ocena C](AUDIT-63z.md) po [31 kadrach](VIEWS-63z.jsonl) oraz [19 próbkach](MOTION-63z.jsonl). FAIL 65,47, minimum 53, podobieństwo 71. Zaliczone 820 sprawdzeń w 14 skryptach.
- Godot 4.8, Linux Xorg, programowy OpenGL, MSAA 2x, bez TAA. Żadna z tych wersji nie kwalifikuje się do odbioru końcowego.

## Kontrola wersji Y

Źródła `5fe0c041c89efd1970a4b9d87f524889feaf7294`. Niezależna ocena [FAIL](AUDIT-63y.md), średnia 65,20, minimum 53, podobieństwo 71. 816 sprawdzeń w 14 skryptach przeszło. [31 ujęć](VIEWS-63y.jsonl) i [19 próbek](MOTION-63y.jsonl) ze spaceru 7,129 m. Godot 4.8, Linux Xorg, programowy OpenGL, MSAA 2x, bez TAA. Ani 6 próbek na sekundę symulacji, ani pomiar na CPU nie rozstrzygają o migotaniu na karcie laptopa.

## Kontrola wersji X

- Linux, Godot 4.8, Compatibility, Xorg, llvmpipe. 803 sprawdzenia w 13 skryptach. PCK i EXE są identyczne po rozpakowaniu archiwum. Podczas kontroli uruchomiono PCK. Nie potwierdzono działania EXE, sprzętowego Forward+, Intel Arc i RTX 500 Ada. Ostrzeżenia dotyczą VSync i wygładzania ekranowego. Zrzuty z MSAA 2x, bez TAA.
- [29 ujęć](VIEWS-63x.jsonl) i [19 próbek](MOTION-63x.jsonl). Odległość od startu 7,129 m. Profile trasy X i W dają zgodne pozycje, podczas gdy V miało inną kolizję przy starym położeniu donicy. Obrazy 960 x 540 oraz spacer 768 x 432 pochodzą z silnika. Test nie rozstrzyga o stabilności tekstur między próbkami.
- [Pomiar kontrolny](BENCH-63x.json). Programowy OpenGL, okno 960 x 540, wymuszony zegar symulacji, 4 klatki rozgrzewki i 12 mierzonych odstępów bez pobierania PNG. Współbieżne obciążenie. Mediana 4349,38 ms, P95 6468,52 ms. Pamięć zgłoszona przez renderer 871 497 255 B, statyczna 130 399 698 B. Nie używać do szacowania FPS na laptopie.

## Kontrola wersji V

- Linux, Godot 4.8, Compatibility, Xorg, llvmpipe. 701 sprawdzeń w dwunastu skryptach. Zweryfikowano integralność archiwum Windows oraz zgodność PCK i EXE po rozpakowaniu. SHA-256 ZIP `1313aa6c260e5b9f9dded9b280b1767983a1ba314f6b48d6e2ad64f7ecc673ce`. Brak próby uruchomienia EXE, sprzętowego Forward+, Intel Arc i RTX 500 Ada. Ostrzeżenia dotyczą braku sterowania VSync i niedostępnego wygładzania ekranowego. Podczas zrzutów MSAA 2x, bez TAA.
- [Surowy pomiar](BENCH-63v.json). Próba diagnostyczna 960 x 540 na programowym OpenGL, cztery klatki rozgrzewki i dwanaście mierzonych odstępów bez pobierania PNG. Mediana 4923,888 ms, P95 9537,783 ms, maksymalna pamięć raportowana przez renderer 868 802 708 B, statyczna 129 401 104 B. Współbieżne obciążenie i wymuszony zegar symulacji. Te wartości nie reprezentują możliwości docelowych kart. Jeden z równoległych procesów renderowania został przerwany. Przetestowano wznowienie od ujęcia 06.
- [Ujęcia](VIEWS-63v.jsonl) i [ruch](MOTION-63v.jsonl) zawierają oryginalne odczyty. Szczegóły wariantów i historia dostępne w [ITERATIONS.md](ITERATIONS.md).
