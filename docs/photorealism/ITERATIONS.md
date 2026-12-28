# Kolejne próby

## 2026-12-28 | WIP63q | kontrola startowa

Pierwotna metoda z zastępczym podglądem EGL zaniżała nasycenie i pomijała część problemów z cieniami. Zastąpiono ją zrzutami bezpośrednio z Viewport w Godocie na Xorg i programowym OpenGL. Stanowisko pomiarowe nie zastępuje testu na GPU. Oceniono widoki 01-14 z 960 x 540. Podczas osobnej próby gracz przeszedł 6,73 m, próbkowanie co 10 kroków fizyki przy 60 Hz. Widoki 15-17 dodano do protokołu po pierwszej ocenie.

Ocena C 41,13, najsłabsza kategoria 26, podobieństwo 47. Wynik FAIL. Priorytety obejmują czerwone wnętrza, czarne szyby, brak głębi i kontaktu, lewitujące podkłady, szwy śniegu i powtarzalność dekoracji. Odrzucono rozjaśnianie samego żarnika. Trwa próba przebudowy wyposażenia, koloru i geometrii.

## Kontrola wersji z 28.12.2026

Wszystkie liczby w kolumnach jakości pochodzą z oceny C. Zestaw kadrów powiększał się po zgłoszeniu nowych problemów. Wyniki nie są pomiarem odległości między pikselami.

| Wersja i commit | Średnia | Minimum | Podobieństwo | Ujęcia + ruch | Wynik |
|---|---:|---:|---:|---:|---|
| q 7d1ed625 | 41,13 | 26 | 47 | 14 + 19 | FAIL, pierwotna ocena statyczna |
| r f292025f | 51,53 | 27 | 61 | 17 + 19 | FAIL |
| s 1c50b0c9 | 49,27 | 26 | 57 | 17 + 19 | FAIL |
| t a9ccc034 | 52,73 | 19 | 64 | 22 + 19 | FAIL |
| u 547c5e09 | 57,60 | 37 | 69 | 22 + 19 | FAIL |
| v 152530b4 | 60,33 | 41 | 70 | 24 + 19 | FAIL |

- R. Wprowadzono przecięcia promieni ze sprzętami i wyposażeniem witryn, dopasowano ekspozycję wnętrz, przebudowano wagon i styk nawierzchni. Odrzucono zbyt jasne odbicia na mokrym kamieniu. 680 sprawdzeń.
- S. Dwie projekcje otoczenia odbite w szybach powstają z oryginalnych siatek miasta. To przybliżenie dla obiektów statycznych z błędem paralaksy przy dużych kątach. Poprawiono tralki, śnieg na gzymsach i wnętrze kawiarni. Zidentyfikowano regresję po podniesieniu tylnej warstwy śniegu nad pas bruku. 682 sprawdzenia po rozszerzeniu testu śladów o kontrolę obu kanałów.
- T. Przywrócono widoczność kamieni i refleksów. Skrócono szyny, uszczelniono podsufitkę, dodano ławki i siedem otworów sklepowych przy Wałowej. Ujęcie 21 wykazało, że za czterema nadal stoi druga ściana. Odrzucono też silne zaciemnienie podwozia. 692 sprawdzenia po poprawieniu testu widoczności śniegu na ławce. Dziecko ukrytego obiektu trzeba sprawdzać przez is_visible_in_tree().
- U 547c5e09. Przesunięto dolne wierzchołki dwóch ściennych trójkątów za gzyms. Zachowano oryginalne szyby oraz siatki kolizji. Poprawiono detale lipy, podwozie, śnieg przy donicach, materiały drobnych brył i powrót światła od nieba. Dodano do przeglądu widoki 18-22. Zmieniono test opadu, który zakładał 3100 zamiast 4900 cząstek, dodano kontrolę rozkładu rozmiarów. 696 sprawdzeń w 12 skryptach. PCK odtworzony bajt po bajcie po odzyskaniu bazy i odtworzeniu layout.bin, layout.json i signs.dat.

- V 152530b4. Spłycono cień kierunkowy o zmierzchu, zachowując jasność dzienną po przywróceniu profilu. Odtworzono profilowane parapety, obramowania i gzymsy Batorego oraz zimowe nakładki. Dopracowano wejścia i artykuły w sklepie W1, powierzchnie bruku, kwiaty i brzeg zwału. Zniknęły prosty pas na śniegu i dzienny cień przy Krakowskiej. Pozostały błędy wskazane w [ocenie V](AUDIT-63v.md). Zestaw 24 ujęć zawiera 14 powtórzeń pozycji, obrotu, FOV i ustawień miasta z Q. Tylko 22 obejmuje aktywny opad. Weryfikacja ruchu opiera się na 19 próbkach z opadem co 10 kroków przy 60 Hz. Odległość od pozycji startowej na końcu trasy 6,731 m. Skok między próbkami nie jest pomiarem drgań tekstur. Ujęcia V 01-05 i 06-24 wykonano w dwóch uruchomieniach po przerwaniu pierwszego procesu. Zapisano 24 kompletne rekordy parametrów oraz 19 rekordów ruchu.
