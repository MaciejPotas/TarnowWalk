# Wałowa 10 - E167 - W660C71

## Podstawa rekonstrukcji

Porównano zdjęcia budynku Miejskiej Kasy Oszczędnościowej w Tarnowie z serii w Wikimedia Commons. W grze i w galerii są własne bryły, materiały i kadry. Zdjęcia służyły jako odniesienie.

- [Narożnik, zdjęcie 1](https://commons.wikimedia.org/wiki/File:Budynek_Miejskiej_Kasy_Oszcz%C4%99dno%C5%9Bciowej_w_Tarnowie_-_1.jpg) - styk brył i relacja z chodnikiem.
- [Elewacja od placu, zdjęcie 2](https://commons.wikimedia.org/wiki/File:Budynek_Miejskiej_Kasy_Oszcz%C4%99dno%C5%9Bciowej_w_Tarnowie_-_2.jpg) - otwory przyziemia, faktura kamienia, pionowe rury, medalion i zwieńczenie.
- [Wejście, zdjęcie 14](https://commons.wikimedia.org/wiki/File:Budynek_Miejskiej_Kasy_Oszcz%C4%99dno%C5%9Bciowej_w_Tarnowie_-_14.jpg) - po dwie podpory po bokach, łuk, podwójne drzwi i rozety.

Zostawiono poprzednią bryłę i podziały okien. Na czterech odcinkach od strony placu wykonano 600 odczytów terenu. Przy odsunięciu 0,60 m od elewacji uzyskano od -2,420 do 3,629 m w układzie świata. Wysokości i lokalne współrzędne otworów odnoszą się do modelu. Poziomy podłoża, rytm osi okiennych i kolorystyka wymagają porównania z budynkiem. Tablice pozostają bez inskrypcji. Ornamenty są uproszczone. Nie dodano flag.

## Kontrola

W C69 tablica zachodziła na szklenie. Funkcja check_glass w qa/test_savings.py odtwarza ten błąd z zapisanego pomiaru. W C71 nowa geometria nie przecina rzutu dwóch sprawdzanych okien. Pomiary 23/23 kontaktów parceli, pięciu otworów, czterech podpór, progu, klamki, rozet, klucza łuku i medalionu są zapisane w evidence-yardW660C71.json. Weryfikacja obejmuje też pięć rzeczywistych zdjęć z eksportu.

Wersja robocza. E167 pozostaje bez odbioru. Obowiązuje minimum 80 osobno dla architektury i wyglądu według bieżącej klasyfikacji. Nie użyto trybu dopuszczającego przybliżony odbiór zaplecza.
