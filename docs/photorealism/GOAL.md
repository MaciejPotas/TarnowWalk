# Tarnów Walk 3D - zimowy plac Sobieskiego

Cel pozostaje aktywny na gałęzi `tarnow-walk/winter`. Punktem wyjścia jest WIP63q, commit `7d1ed625ca8637a8f94bfc072879997df2f9fb51`. Projekt zachowuje interaktywny spacer i istniejące profile. O jakości artystycznej decyduje obraz Blue Hour Café Tram in Tarnów.png (wariant 2), o architekturze fotografie miejsca. Nie publikujemy prywatnych materiałów wejściowych w tym repozytorium.

## Podział pracy

A prowadzi kolejkę, dobiera testy, porównuje ujęcia i publikuje odwracalne punkty kontrolne. B implementuje materiały, światło i geometrię. Niezależny C ogląda bezpośrednie zrzuty bez informacji o zmianach i ocenach. Najpierw porównuje je ze wzorcem i fotografiami, później z poprzednią iteracją. C ma prawo odrzucić rezultat. Po jego akceptacji potrzebna jest druga, niezależna ocena bez historii i wyników.

## Pętla

1. Zweryfikuj branch i bazę PCK. Uruchom grę. Zapisz zestaw widoków, ruch oraz dodatkowe ujęcia wskazane przez C.
2. Oceń materiały wejściowe i zapisz problemy z lokalizacją, hipotezą przyczyny, oczekiwanym efektem i sposobem retestu.
3. Popraw najważniejsze problemy w grze, uruchom identyczne ujęcia i przekaż je C. Porównuj te same ustawienia i metody renderowania. Nie retuszuj wyników.
4. Sprawdź regresje i zapisz checkpoint z wynikami, ograniczeniami i następnym działaniem. Po odrzuceniu wracaj do pracy. Po trzech próbach bez postępu w danym obszarze zmień metodę po analizie przyczyn.

## Analiza referencji

Światło nieba jest rozproszone, chłodne, z jaśniejszym pasem nad dachami z lewej. Pod gzymsami i przy ziemi zostaje czytelna struktura. Ocieplenie przy lampach wygasa stopniowo. Lampy na różnych głębokościach za szybami mają małe jasne rdzenie, ciemne oprawy i osobne odbicia. Wygaszone szyby mają chłodny błękit i odbicia nieba. Linia śniegu na dachu jest nieregularna, na ziemi ślady mają obniżony środek i podniesione krawędzie. Na mokrej kostce odbicia dzielą się wzdłuż fug. Na lakierze widać zwierciadlane odbicie rozmyte chropowatością i patyną. Opad podkreśla odległość kolejnych planów bez zasłaniania architektury.

## Fotografie kontrolne

- [Fasada dawnego starostwa](https://upload.wikimedia.org/wikipedia/commons/0/0e/Pa%C5%82ac_Sanguszk%C3%B3w_w_Tarnowie_-_1.jpg) - podział osi, okna pod balkonem i bankomat, latarnie z nierównymi ramionami.
- [Widok boczny wagonu](https://www.trasadlabobasa.pl/image/10525.jpg) - numer 7, herb, ścięte naroża i podwozie.
- [Widok od strony wejścia](https://malopolskatogo.pl/wp-content/uploads/2023/09/kopia-2_placsobieskiego-612x515-1.jpg) - świetliki, ramy, położenie stopni, donice.

Fotografie służą wyłącznie weryfikacji. Należy zachować faktyczne proporcje oraz podziały także tam, gdzie koncepcja przedstawia inny układ.
