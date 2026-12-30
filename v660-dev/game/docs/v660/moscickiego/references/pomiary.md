# Pomiary 221 obrysów przy Mościckiego

Karty pomiarowe z 30 grudnia 2026 r. Łączyć po ID z [inwentaryzacją i obrysami](../INVENTORY.csv), [porównaniem 221 obrysów z EGiB](egib.md), [źródłami](../REFERENCES.md), [kondygnacjami](../levels.csv) i [ortofotomapą całej ulicy](ulica.md). Kolejność od centrum. Adresy i obrysy bez LoD2 pochodzą z [OpenStreetMap](https://www.openstreetmap.org/copyright). Pozostałe obrysy i pomiary dachu pochodzą z [GUGiK LoD2](https://opendata.geoportal.gov.pl/InneDane/Budynki3D/LOD2/1263_gml.zip), a liczby kondygnacji w większości z [BDOT10k](https://opendata.geoportal.gov.pl/bdot10k/12/1263_GML.zip). Pomiar nie potwierdza stanu po przebudowach. Kreska oznacza brak ustalenia.

- ID prowadzi do dopasowanego obiektu OSM. Kilku bryłom może odpowiadać jedna pozycja OSM. WGS84 to szerokość i długość środka obrysu. Odległość od osi dotyczy najbliższego punktu obrysu.
- Ściana to pojedynczy odcinek najbardziej zwrócony do osi Mościckiego według miary długość × kwadrat dodatniej części cosinusa kąta między normalną a kierunkiem na oś / (odległość od osi + 2 m). Podano długość odcinka i azymut normalnej zewnętrznej od północy zgodnie z ruchem wskazówek zegara. To oszacowanie do ustawienia kamery o średniej pewności, niższej przy bryłach dzielonych i narożnych. Sumę szerokości ryzalitów i korpusu oraz orientację wejścia zweryfikować osobno. Sąsiad to najbliższa inna bryła z listy wraz z minimalną odległością obrysów.
- Dach podaje liczbę powierzchni RoofSurface w modelu oraz najniższy i najwyższy punkt względem poziomu podstawy budynku. Wysoka pewność geometrii źródłowej. Z liczby powierzchni nie wynika rodzaj pokrycia ani to, ile połaci widać od ulicy.
- Przy kondygnacjach G oznacza zgodność pełnego identyfikatora GUGiK, M dopasowanie na podstawie obrysu OSM, O wartość z tagu OSM. F oznacza kondygnację widoczną na fotografii z 2021 r. Pewność przypisania odpowiednio wysoka, średnia i zależna od aktualności wpisu. Przy braku poziomów potrzebny dodatkowy pomiar.
- Kolumna „Widok” oznacza „elewacja” dla kart ze zdjęciem ulicznym, w tym widokiem częściowym. „Z góry” oznacza karty samego dachu lub rzutu, bez czytelnej fasady. Pozycja osm-221183006 dokumentuje zmianę obrysu według późniejszej ewidencji i skanu terenu. Dla każdej pozycji bez ujęcia ulicznego pozostają niepotwierdzone osie i podziały okien, kolorystyka, materiały, gzymsy, drzwi i bramy, balkony, witryny oraz szyldy. Przed oceną wymagane jest porównanie z widokami ulicznymi odpowiedniej posesji.

## Sektor 1

| ID | Adres | WGS84 | m² | Od osi m | Ściana m / ° | Dach / m | Kond. | Sąsiad / m | Widok |
|---|---|---|---:|---:|---:|---:|---:|---|---|
| [DA14](https://www.openstreetmap.org/way/221182635) | Nowy Świat 5 | 50.011761, 20.982790 | 299 | 39.8 | 8.1 / 167 | 7 / 4.4–12.6 | 3 G | D9AB / 3.8 | [z góry](zaplecza.md) |
| [D9AB](https://www.openstreetmap.org/way/221183150) | Nowy Świat 3 | 50.011520, 20.982798 | 364 | 10.5 | 27.5 / 254 | 8 / 14.5–21.1 | 4 G | DA14 / 3.8 | [elewacja](nid.md) |
| [E4BE](https://www.openstreetmap.org/way/221182552) | Krakowska 13 | 50.011129, 20.982369 | 348 | 7.1 | 7.2 / 26 | 7 / 19.1–24.4 | 5 G | E4BF / 0.0 | [elewacja](narozniki.md) |
| [E4C0](https://www.openstreetmap.org/way/221182595) | Krakowska 15 | 50.011045, 20.982127 | 290 | 20.3 | 12.2 / 59 | 6 / 10.0–13.1 | 2 G | E0E6 / 0.0 | [elewacja](narozniki.md) |
| [E4BF](https://www.openstreetmap.org/way/221182516) | Mościckiego 4 | 50.011236, 20.982227 | 166 | 6.3 | 18.5 / 25 | 5 / 19.2–24.9 | 5 G | E0D4 / 0.0 | [elewacja](starowolskiego.md) |
| [D7DA](https://www.openstreetmap.org/way/221182661) | Krakowska 11a | 50.011553, 20.982380 | 543 | 9.0 | 16.0 / 180 | 1 / 21.9–21.9 | 4 G | D7DB / 0.0 | [elewacja](poczatek.md) |
| [D7DB](https://www.openstreetmap.org/way/221182917) | Nowy Świat 4 | 50.011751, 20.982342 | 222 | 32.4 | 13.6 / 163 | 1 / 17.1–18.6 | 4 G | D7DA / 0.0 | [z góry](zaplecza.md) |
| [E0D4](https://www.openstreetmap.org/way/221182501) | Mościckiego 6 | 50.011297, 20.982012 | 223 | 5.9 | 18.4 / 22 | 4 / 7.0–9.2 | 2 G | D760 / 0.0 | [elewacja](starowolskiego.md) |
| [E0E6](https://www.openstreetmap.org/way/221182657) | Krakowska 17 | 50.010965, 20.981762 | 973 | 25.3 | 15.1 / 59 | 8 / 14.9–19.4 | 3 G | E253 / 0.0 | [elewacja](narozniki.md) |
| [DC6F](https://www.openstreetmap.org/way/221183194) | — | 50.011685, 20.982207 | 53 | 27.9 | 6.3 / 164 | 2 / 3.3–4.2 | 1 G | D7DA / 0.0 | [z góry](zaplecza.md) |
| [E253](https://www.openstreetmap.org/way/221182975) | — | 50.011024, 20.981759 | 129 | 39.7 | 15.9 / 59 | 2 / 6.0–15.5 | 1 G | E0E6 / 0.0 | [z góry](zaplecza.md) |
| [osm-221182696](https://www.openstreetmap.org/way/221182696) | — | 50.011183, 20.981770 | 36 | 26.4 | 9.0 / 341 | — | — | E0E6 / 0.0 | [z góry](zaplecza.md) |
| [D7D4](https://www.openstreetmap.org/way/221182505) | Józefa Sowińskiego 2 | 50.011550, 20.981918 | 218 | 4.6 | 17.1 / 202 | 5 / 10.7–13.5 | 3 G | D7D3 / 0.0 | [elewacja](poczatek.md) |
| [D7D3](https://www.openstreetmap.org/way/221183074) | Józefa Sowińskiego 4 | 50.011684, 20.981904 | 164 | 15.2 | 9.8 / 169 | 2 / 7.8–11.6 | 2 G | D7D4 / 0.0 | [elewacja](poczatek.md) |
| [D760](https://www.openstreetmap.org/way/221182934) | Mościckiego 8 | 50.011378, 20.981682 | 498 | 5.4 | 29.5 / 21 | 5 / 3.1–12.1 | 1 G | E0D4 / 0.0 | [z góry](dachy.md) |
| [DA5D](https://www.openstreetmap.org/way/221183023) | — | 50.011655, 20.981784 | 66 | 12.1 | 10.8 / 256 | 2 / 3.4–7.8 | 1 G | D7D3 / 0.0 | [z góry](dachy.md) |
| [osm-1077489184](https://www.openstreetmap.org/way/1077489184) | — | 50.011762, 20.981747 | 30 | 24.5 | 5.7 / 165 | — | — | D7D5 / 0.1 | [z góry](zaplecza.md) |
| [D724](https://www.openstreetmap.org/way/221182586) | Józefa Sowińskiego 6 | 50.011918, 20.981820 | 179 | 37.9 | 6.0 / 168 | 3 / 4.4–8.3 | 1 G | D7D5 / 0.0 | [z góry](zaplecza.md) |
| [E022](https://www.openstreetmap.org/way/221182754) | — | 50.011167, 20.981235 | 91 | 38.9 | 6.1 / 351 | 1 / 3.2–3.4 | 1 G | E0D3 / 0.1 | [z góry](zaplecza.md) |
| [D7D5](https://www.openstreetmap.org/way/221183189) | — | 50.011837, 20.981620 | 171 | 20.7 | 9.4 / 165 | 7 / 3.2–6.6 | 1 G | D724 / 0.0 | [z góry](zaplecza.md) |
| [osm-1076154096](https://www.openstreetmap.org/way/1076154096) | — | 50.011255, 20.981022 | 25 | 40.3 | 4.8 / 351 | — | — | E0D3 / 3.2 | [z góry](zaplecza.md) |
| [D7D6](https://www.openstreetmap.org/way/221183083) | Mościckiego 5 | 50.011728, 20.981327 | 311 | 5.8 | 20.4 / 202 | 5 / 7.4–12.0 | 2 G | D7D7 / 0.0 | [elewacja](poczatek.md) |
| [E0D3](https://www.openstreetmap.org/way/221182546) | Mościckiego 10 | 50.011382, 20.981085 | 604 | 12.2 | 34.0 / 351 | 10 / 10.9–16.6 | 3 G | E022 / 0.1 | [elewacja](poczatek.md) |
| [D7D7](https://www.openstreetmap.org/way/221183044) | Mościckiego 7 | 50.011791, 20.981023 | 342 | 5.8 | 23.3 / 194 | 2 / 13.4–17.8 | 3 G | D6AD / 0.0 | [elewacja](poczatek.md) |
| [D6AD](https://www.openstreetmap.org/way/221182662) | Mościckiego 9 | 50.011891, 20.980729 | 674 | 5.7 | 11.9 / 176 | 11 / 10.6–15.1 | 2 G | D7D7 / 0.0 | [elewacja](poczatek.md) |
| [E0CF](https://www.openstreetmap.org/way/221182912) | Mościckiego 12 | 50.011597, 20.980626 | 256 | 4.5 | 19.3 / 351 | 2 / 9.3–12.5 | 2 G | osm-221183006 / 0.0 | [elewacja](starowolskiego.md) |
| [E0D2](https://www.openstreetmap.org/way/221182903) | Mościckiego 12 | 50.011351, 20.980575 | 186 | 27.1 | 6.6 / 345 | 2 / 10.6–14.0 | 2 G | E0D1 / 0.0 | [z góry](dziedzince.md) |
| [E0D1](https://www.openstreetmap.org/way/221182907) | — | 50.011468, 20.980518 | 28 | 22.7 | 3.7 / 345 | 3 / 3.4–3.9 | 1 G | E0D2 / 0.0 | [z góry](dziedzince.md) |
| [osm-221183006](https://www.openstreetmap.org/way/221183006) | Mościckiego 12 | 50.011558, 20.980471 | 67 | 6.9 | 5.0 / 345 | — | 1 M | E0CF / 0.0 | [z góry](dachy.md) |
| [D7F4](https://www.openstreetmap.org/way/221182518) | Mościckiego 14 | 50.011448, 20.980296 | 541 | 8.1 | 18.3 / 346 | 8 / 18.3–23.5 | 5 G | osm-221183006 / 0.1 | [elewacja](starowolskiego.md) |

## Sektor 2

| ID | Adres | WGS84 | m² | Od osi m | Ściana m / ° | Dach / m | Kond. | Sąsiad / m | Widok |
|---|---|---|---:|---:|---:|---:|---:|---|---|
| [DA5F](https://www.openstreetmap.org/way/221182953) | Szymona Starowolskiego 4 | 50.011984, 20.979767 | 164 | 36.4 | 11.3 / 166 | 2 / 6.4–10.4 | 1 G | E013 / 0.0 | [z góry](dziedzince.md) |
| [E013](https://www.openstreetmap.org/way/221183190) | Szymona Starowolskiego 2a | 50.011851, 20.979802 | 193 | 20.3 | 7.5 / 166 | 2 / 21.0–23.3 | 5 G | DA5F / 0.0 | [z góry](dziedzince.md) |
| [DF80](https://www.openstreetmap.org/way/221182574) | Mościckiego 16 | 50.011467, 20.979932 | 184 | 7.6 | 6.7 / 341 | 7 / 10.9–15.0 | 3 G | DF7E / 0.0 | [elewacja](nid.md) |
| [E012](https://www.openstreetmap.org/way/221182569) | Mościckiego 13 / Szymona Starowolskiego 2 | 50.011712, 20.979798 | 260 | 7.5 | 13.5 / 159 | 7 / 20.9–27.0 | 5 G | DB29 / 0.0 | [elewacja](starowolskiego.md) |
| [DC72](https://www.openstreetmap.org/way/221182534) | Mościckiego 15a | 50.011980, 20.979502 | 79 | 44.3 | 6.7 / 167 | 2 / 4.8–7.9 | 1 G | E011 / 0.0 | [z góry](dziedzince.md) |
| [E010](https://www.openstreetmap.org/way/221182952) | — | 50.011783, 20.979598 | 40 | 21.7 | 3.8 / 164 | 1 / 2.4–4.6 | 1 G | E011 / 1.0 | [z góry](dziedzince.md) |
| [E011](https://www.openstreetmap.org/way/221182483) | Mościckiego 15a | 50.011879, 20.979544 | 91 | 31.8 | 7.0 / 165 | 1 / 4.0–7.7 | 1 G | DC72 / 0.0 | [z góry](dziedzince.md) |
| [DF7E](https://www.openstreetmap.org/way/221182643) | Mościckiego 18 | 50.011302, 20.979770 | 540 | 17.6 | 9.1 / 341 | 15 / 10.5–15.3 | 3 G | DF7D / 0.0 | [z góry](dachy.md) |
| [DB29](https://www.openstreetmap.org/way/221182532) | Mościckiego 15 | 50.011657, 20.979529 | 308 | 7.2 | 21.2 / 161 | 4 / 2.7–9.2 | 1 G | E012 / 0.0 | [elewacja](nid.md) |
| [osm-1144163856](https://www.openstreetmap.org/way/1144163856) | — | 50.011883, 20.979338 | 10 | 41.0 | 2.5 / 165 | — | — | DF5C / 5.5 | [z góry](zaplecza.md) |
| [DF7F](https://www.openstreetmap.org/way/221182829) | — | 50.011126, 20.979660 | 63 | 39.4 | 7.0 / 340 | 1 / 5.3–5.8 | 1 G | DF7D / 0.0 | [z góry](zaplecza.md) |
| [DF5C](https://www.openstreetmap.org/way/221182769) | Zygmunta Krasińskiego 21 | 50.011882, 20.979188 | 101 | 39.2 | 7.2 / 164 | 1 / 9.8–12.6 | 4 G | osm-1144163856 / 5.5 | [z góry](zaplecza.md) |
| [DF7D](https://www.openstreetmap.org/way/221182651) | Mościckiego 20 | 50.011231, 20.979416 | 379 | 17.6 | 11.4 / 340 | 3 / 9.6–14.8 | 2 G | DF7C / 0.0 | [z góry](dachy.md) |
| [E00F](https://www.openstreetmap.org/way/221182537) | Mościckiego 17 | 50.011623, 20.979178 | 544 | 7.1 | 22.6 / 161 | 9 / 1.4–19.5 | 3 G | DB29 / 2.8 | [elewacja](starowolskiego.md) |
| [D67A](https://www.openstreetmap.org/way/221183033) | Zygmunta Krasińskiego 15 | 50.011166, 20.979203 | 91 | 22.0 | 5.4 / 346 | 2 / 7.0–8.5 | 2 G | DF7D / 0.2 | [z góry](zaplecza.md) |
| [DF7C](https://www.openstreetmap.org/way/221182543) | Mościckiego 22 | 50.011288, 20.979041 | 231 | 7.1 | 9.5 / 343 | 7 / 13.2–16.5 | 3 G | DF7D / 0.0 | [elewacja](starowolskiego.md) |
| [osm-1144163767](https://www.openstreetmap.org/way/1144163767) | — | 50.011671, 20.978830 | 5 | 30.3 | 2.5 / 165 | — | — | E00F / 9.5 | [z góry](zaplecza.md) |
| [DF7B](https://www.openstreetmap.org/way/221182625) | Mościckiego 24 | 50.011204, 20.978679 | 295 | 7.4 | 17.3 / 345 | 7 / 8.8–12.2 | 2 G | DF79 / 0.0 | [z góry](zaplecza.md) |
| [E10E](https://www.openstreetmap.org/way/221182568) | Zygmunta Krasińskiego 10 / Zygmunta Krasińskiego 10a | 50.010930, 20.978760 | 395 | 28.1 | 6.1 / 351 | 3 / 11.3–11.9 | 3 G | DF7B / 0.0 | [z góry](zaplecza.md) |
| [DF38](https://www.openstreetmap.org/way/221182617) | Zygmunta Krasińskiego 16 | 50.011651, 20.978515 | 270 | 23.8 | 9.5 / 166 | 8 / 10.0–12.7 | 3 G | DF37 / 0.0 | [elewacja](nid.md) |
| [DF37](https://www.openstreetmap.org/way/221182882) | Mościckiego 19 | 50.011453, 20.978449 | 453 | 7.6 | 24.8 / 166 | 5 / 14.2–16.0 | 4 G | DA10 / 0.0 | [elewacja](nid.md) |
| [DF7A](https://www.openstreetmap.org/way/221183162) | — | 50.011103, 20.978529 | 47 | 20.3 | 3.2 / 347 | 1 / 3.2–3.9 | 1 G | DF79 / 0.0 | [z góry](zaplecza.md) |
| [osm-1141781255](https://www.openstreetmap.org/way/1141781255) | — | 50.011709, 20.978291 | 30 | 41.8 | 6.0 / 168 | — | — | DF38 / 1.2 | [z góry](zaplecza.md) |
| [DF79](https://www.openstreetmap.org/way/221183021) | Mościckiego 26 | 50.011190, 20.978449 | 159 | 7.9 | 11.8 / 345 | 3 / 11.9–15.9 | 3 G | DF7A / 0.0 | [z góry](zaplecza.md) |
| [osm-1490284855](https://www.openstreetmap.org/way/1490284855) | — | 50.011681, 20.978180 | 7 | 42.0 | 2.8 / 169 | — | — | osm-1141781255 / 3.7 | [z góry](zaplecza.md) |
| [E0D5](https://www.openstreetmap.org/way/221183203) | Przecznica Strusińska 16 | 50.010953, 20.978183 | 85 | 31.1 | 4.0 / 354 | 2 / 8.1–8.9 | 2 G | E0D6 / 0.0 | [z góry](zaplecza.md) |
| [E0D6](https://www.openstreetmap.org/way/221183198) | Przecznica Strusińska 14 | 50.010867, 20.978190 | 89 | 41.5 | 9.0 / 354 | 3 / 4.5–8.5 | 2 G | E0D5 / 0.0 | [z góry](zaplecza.md) |
| [E056](https://www.openstreetmap.org/way/221182646) | Mościckiego 28 | 50.011131, 20.978125 | 240 | 10.0 | 18.8 / 348 | 10 / 17.6–21.3 | 6 G | D74B / 0.0 | [z góry](zaplecza.md) |
| [osm-1036991611](https://www.openstreetmap.org/way/1036991611) | — | 50.011012, 20.978048 | 22 | 26.9 | 5.9 / 358 | — | — | E0D5 / 2.1 | [z góry](zaplecza.md) |
| [DA10](https://www.openstreetmap.org/way/221182615) | Mościckiego 23 | 50.011414, 20.977923 | 540 | 6.2 | 16.3 / 168 | 9 / 10.2–15.8 | 2 G | DF37 / 0.0 | [z góry](zaplecza.md) |
| [DA11](https://www.openstreetmap.org/way/221183063) | Powstańców Warszawy 13 | 50.012145, 20.977674 | 1503 | 40.6 | 12.9 / 171 | 2 / 18.1–19.6 | 5 G | DA10 / 9.4 | [z góry](zaplecza.md) |
| [D74B](https://www.openstreetmap.org/way/221182572) | Mościckiego 30 | 50.011080, 20.977872 | 315 | 9.3 | 16.4 / 350 | 9 / 18.8–21.4 | 4 G | E056 / 0.0 | [z góry](zaplecza.md) |
| [E192](https://www.openstreetmap.org/way/221182730) | Powstańców Warszawy 7 | 50.010909, 20.977867 | 130 | 32.2 | 10.7 / 356 | 1 / 10.0–13.8 | 3 G | D74B / 0.0 | [elewacja](narozniki.md) |
| [E6C1](https://www.openstreetmap.org/way/221182948) | — | 50.011111, 20.977510 | 40 | 9.9 | 5.1 / 351 | 2 / 2.6–3.1 | 1 G | E191 / 1.8 | [z góry](zaplecza.md) |
| [E191](https://www.openstreetmap.org/way/221182974) | Powstańców Warszawy 6 | 50.010805, 20.977516 | 575 | 18.8 | 10.1 / 352 | 2 / 18.4–20.5 | 5 G | E6C1 / 1.8 | [z góry](zaplecza.md) |
| [DF78](https://www.openstreetmap.org/way/221182675) | Mościckiego 32 | 50.011080, 20.977269 | 149 | 10.2 | 13.0 / 353 | 1 / 15.8–16.7 | 5 G | DF77 / 0.0 | [z góry](zaplecza.md) |
| [D967](https://www.openstreetmap.org/way/221182511) | Mościckiego 25 | 50.011423, 20.977221 | 426 | 12.4 | 7.6 / 170 | 11 / 9.6–12.2 | 2 G | DA10 / 21.5 | [z góry](zaplecza.md) |
| [E0E2](https://www.openstreetmap.org/way/221182809) | — | 50.010791, 20.977233 | 81 | 40.9 | 6.4 / 4 | 1 / 3.0–3.9 | 1 G | E191 / 11.9 | [z góry](zaplecza.md) |
| [DF77](https://www.openstreetmap.org/way/221182636) | Mościckiego 34 | 50.010957, 20.976928 | 787 | 10.5 | 18.0 / 352 | 29 / 3.7–17.5 | 5 G | DF78 / 0.0 | [z góry](zaplecza.md) |

## Sektor 3

| ID | Adres | WGS84 | m² | Od osi m | Ściana m / ° | Dach / m | Kond. | Sąsiad / m | Widok |
|---|---|---|---:|---:|---:|---:|---:|---|---|
| [DEBC](https://www.openstreetmap.org/way/229322984) | Mościckiego 36 | 50.011061, 20.976247 | 47 | 9.7 | 3.7 / 1 | 2 / 2.7–5.6 | 2 G | DA70 / 0.0 | [z góry](zaplecza.md) |
| [E86B](https://www.openstreetmap.org/way/229322998) | — | 50.010809, 20.976235 | 206 | 31.0 | 6.6 / 5 | 3 / 3.3–5.4 | 1 G | DA70 / 0.0 | [z góry](zaplecza.md) |
| [DA70](https://www.openstreetmap.org/way/229322697) | — | 50.010974, 20.976213 | 157 | 17.6 | 7.1 / 2 | 4 / 4.3–5.8 | 2 G | DEBC / 0.0 | [z góry](zaplecza.md) |
| [osm-229322869](https://www.openstreetmap.org/way/229322869) | Kornela Ujejskiego 13a | 50.010815, 20.976144 | 35 | 39.3 | 8.0 / 5 | — | — | E86B / 0.0 | [z góry](zaplecza.md) |
| [DEBD](https://www.openstreetmap.org/way/229322937) | Mościckiego 40 | 50.011069, 20.976120 | 100 | 9.3 | 12.2 / 1 | 2 / 2.7–5.6 | 2 G | DA70 / 0.0 | [z góry](zaplecza.md) |
| [DF45](https://www.openstreetmap.org/way/229322824) | — | 50.011410, 20.976030 | 226 | 18.5 | 22.5 / 176 | 2 / 4.3–7.7 | 1 G | DF44 / 9.9 | [elewacja](skrzyzowania.md) |
| [DEBE](https://www.openstreetmap.org/way/229322928) | Mościckiego 40 | 50.011071, 20.975987 | 55 | 9.2 | 4.2 / 1 | 2 / 2.7–5.6 | 2 G | DEBD / 0.0 | [z góry](zaplecza.md) |
| [DEBA](https://www.openstreetmap.org/way/229323007) | Kornela Ujejskiego 13 | 50.010813, 20.975976 | 164 | 34.2 | 9.6 / 5 | 4 / 5.2–8.5 | 1 G | osm-229322869 / 0.3 | [z góry](zaplecza.md) |
| [osm-229322765](https://www.openstreetmap.org/way/229322765) | — | 50.010973, 20.975957 | 36 | 20.1 | 4.2 / 5 | — | — | DEBE / 2.6 | [z góry](zaplecza.md) |
| [DEB9](https://www.openstreetmap.org/way/229323008) | Kornela Ujejskiego 26 | 50.011047, 20.975675 | 188 | 8.7 | 10.7 / 1 | 4 / 12.2–14.9 | 3 G | DEB8 / 0.0 | [z góry](zaplecza.md) |
| [DEB8](https://www.openstreetmap.org/way/229322976) | Kornela Ujejskiego 24 | 50.010898, 20.975636 | 171 | 26.9 | 6.3 / 0 | 2 / 12.9–17.3 | 3 G | DDFF / 0.0 | [z góry](zaplecza.md) |
| [DDFF](https://www.openstreetmap.org/way/229322952) | Kornela Ujejskiego 22 | 50.010782, 20.975625 | 150 | 40.0 | 11.7 / 1 | 1 / 14.1–15.5 | 4 G | DEB8 / 0.0 | [z góry](zaplecza.md) |
| [DEBF](https://www.openstreetmap.org/way/229322850) | Mościckiego 44 | 50.011070, 20.975492 | 163 | 8.7 | 13.6 / 0 | 1 / 9.2–10.2 | 2 G | DEB9 / 0.0 | [z góry](zaplecza.md) |
| [DF44](https://www.openstreetmap.org/way/229323017) | Mościckiego 27 / Mościckiego 27A | 50.011445, 20.975502 | 375 | 19.9 | 32.8 / 176 | 4 / 5.6–9.2 | 2 G | DF43 / 9.8 | [z góry](zaplecza.md) |
| [DEC0](https://www.openstreetmap.org/way/229322728) | Mościckiego 46 | 50.010794, 20.975154 | 180 | 37.7 | 7.3 / 5 | 3 / 5.0–9.2 | 2 G | DEC2 / 10.5 | [elewacja](nid.md) |
| [DF43](https://www.openstreetmap.org/way/229322797) | Mościckiego 29 | 50.011379, 20.974999 | 199 | 12.1 | 20.4 / 177 | 2 / 3.8–6.7 | 1 G | DF44 / 9.8 | [z góry](zaplecza.md) |
| [DEC2](https://www.openstreetmap.org/way/229322747) | Mościckiego 48 | 50.010964, 20.974796 | 706 | 8.8 | 17.9 / 0 | 10 / 14.4–18.3 | 5 G | DC7B / 1.1 | [elewacja](pulaskiego.md) |
| [DB21](https://www.openstreetmap.org/way/229322898) | Mościckiego 27a | 50.012020, 20.974702 | 2824 | 42.1 | 20.5 / 176 | 24 / 3.4–13.1 | 2 G | E7E6 / 11.8 | [z góry](zaplecza.md) |
| [E0E1](https://www.openstreetmap.org/way/229322855) | Sokoła 2 / Sokoła 4 | 50.010876, 20.974520 | 79 | 35.0 | 12.0 / 7 | 1 / 6.5–7.1 | 2 G | DEC2 / 12.7 | [z góry](zaplecza.md) |
| [E7E6](https://www.openstreetmap.org/way/229323022) | Mościckiego 31 | 50.011502, 20.974533 | 109 | 24.5 | 9.3 / 179 | 4 / 5.1–9.2 | 1 G | E8F1 / 0.0 | [z góry](zaplecza.md) |
| [E8F1](https://www.openstreetmap.org/way/229323022) | Mościckiego 31 | 50.011400, 20.974521 | 98 | 14.0 | 9.3 / 179 | 5 / 1.5–9.0 | 2 G | E7E6 / 0.0 | [z góry](zaplecza.md) |
| [DC7B](https://www.openstreetmap.org/way/229322734) | — | 50.011094, 20.974454 | 25 | 11.4 | 4.6 / 0 | 1 / 2.7–3.2 | 1 G | DEC2 / 1.1 | [z góry](zaplecza.md) |
| [osm-1021606367](https://www.openstreetmap.org/way/1021606367) | Mościckiego 31B | 50.011433, 20.974267 | 112 | 11.7 | 3.8 / 178 | — | 2 M | D6A9 / 6.5 | [z góry](zaplecza.md) |
| [E84A](https://www.openstreetmap.org/way/229322963) | Mościckiego 50 | 50.011094, 20.974142 | 270 | 8.8 | 21.2 / 0 | 3 / 4.7–9.4 | 1 G | DEC3 / 0.0 | [elewacja](nid.md) |
| [DC7C](https://www.openstreetmap.org/way/229323033) | Sokoła 3 | 50.010812, 20.974120 | 275 | 38.0 | 11.4 / 2 | 3 / 4.1–9.4 | 1 G | DF76 / 0.0 | [z góry](zaplecza.md) |
| [DF76](https://www.openstreetmap.org/way/229322980) | — | 50.010937, 20.974070 | 109 | 27.2 | 7.3 / 2 | 2 / 4.2–7.0 | 1 G | DC7C / 0.0 | [z góry](zaplecza.md) |
| [D6A9](https://www.openstreetmap.org/way/229322716) | Mościckiego 33 | 50.011553, 20.974058 | 85 | 28.7 | 3.4 / 177 | 5 / 3.7–9.5 | 3 G | DF41 / 0.0 | [z góry](zaplecza.md) |
| [DF41](https://www.openstreetmap.org/way/229322999) | — | 50.011515, 20.973970 | 101 | 21.4 | 4.8 / 177 | 2 / 1.8–5.3 | 1 G | D6A9 / 0.0 | [z góry](zaplecza.md) |
| [E01C](https://www.openstreetmap.org/way/229322681) | Mościckiego 52 | 50.011095, 20.973928 | 171 | 8.9 | 13.3 / 1 | 3 / 5.7–8.2 | 2 G | DEC3 / 0.0 | [elewacja](nid.md) |
| [osm-229322893](https://www.openstreetmap.org/way/229322893) | — | 50.010905, 20.973910 | 25 | 36.0 | 12.5 / 1 | — | — | DC7C / 0.0 | [z góry](zaplecza.md) |
| [DF42](https://www.openstreetmap.org/way/229322677) | Mościckiego 35 | 50.011390, 20.973923 | 140 | 10.6 | 11.3 / 180 | 2 / 6.7–8.8 | 1 G | DE7A / 0.0 | [z góry](zaplecza.md) |
| [DEC3](https://www.openstreetmap.org/way/229322722) | Mościckiego 52 | 50.010983, 20.973898 | 181 | 19.1 | 8.9 / 0 | 8 / 6.3–8.1 | 2 G | DF76 / 0.0 | [elewacja](nid.md) |
| [DC79](https://www.openstreetmap.org/way/229322864) | Kazimierza Pułaskiego 27 | 50.010846, 20.973712 | 184 | 36.0 | 11.1 / 1 | 2 / 8.3–12.0 | 2 G | DEC3 / 1.8 | [elewacja](nid.md) |
| [DE7A](https://www.openstreetmap.org/way/229322700) | Kazimierza Pułaskiego 31 | 50.011430, 20.973729 | 283 | 10.2 | 11.7 / 179 | 2 / 13.5–14.9 | 3 G | DF42 / 0.0 | [z góry](zaplecza.md) |
| [DD24](https://www.openstreetmap.org/way/229322685) | Kazimierza Pułaskiego 33 | 50.011676, 20.973713 | 91 | 41.2 | 7.7 / 176 | 3 / 1.9–5.9 | 1 G | DE7A / 8.8 | [z góry](zaplecza.md) |

## Sektor 4

| ID | Adres | WGS84 | m² | Od osi m | Ściana m / ° | Dach / m | Kond. | Sąsiad / m | Widok |
|---|---|---|---:|---:|---:|---:|---:|---|---|
| [D80E](https://www.openstreetmap.org/way/229327150) | Kazimierza Pułaskiego 26 | 50.010969, 20.973338 | 86 | 27.7 | 10.2 / 0 | 4 / 9.7–11.0 | 3 G | DBBB / 8.1 | [z góry](zachod-dachy.md) |
| [DBBB](https://www.openstreetmap.org/way/229327195) | Mościckiego 54 | 50.011129, 20.973278 | 194 | 9.3 | 18.7 / 1 | 2 / 4.0–7.0 | 1 G | DBBA / 0.0 | [elewacja](pulaskiego.md) |
| [DC0E](https://www.openstreetmap.org/way/229323028) | Kazimierza Pułaskiego 30 | 50.011449, 20.973156 | 507 | 12.3 | 39.4 / 176 | 1 / 15.4–16.2 | 5 G | DF14 / 0.1 | [elewacja](pulaskiego.md) |
| [DBBA](https://www.openstreetmap.org/way/229327394) | — | 50.011104, 20.973124 | 40 | 11.3 | 3.0 / 1 | 1 / 3.3–3.9 | 1 G | DBBB / 0.0 | [z góry](zachod-dachy.md) |
| [DBB9](https://www.openstreetmap.org/way/229326652) | Mościckiego 56 | 50.010982, 20.972984 | 93 | 27.3 | 6.4 / 0 | 2 / 9.9–12.3 | 2 G | DB08 / 0.0 | [z góry](zachod-dachy.md) |
| [DA2A](https://www.openstreetmap.org/way/229322694) | Kazimierza Pułaskiego 30a | 50.011710, 20.972925 | 186 | 40.3 | 11.0 / 176 | 18 / 5.6–9.0 | 2 G | DC0E / 15.1 | [z góry](zachod-dachy.md) |
| [osm-946412136](https://www.openstreetmap.org/way/946412136) | Mościckiego 58a | 50.010587, 20.972822 | 189 | 65.9 | 9.2 / 358 | — | 2 M | DB08 / 24.6 | [z góry](zachod-dachy.md) |
| [DB08](https://www.openstreetmap.org/way/229326692) | Mościckiego 58 | 50.010979, 20.972843 | 134 | 25.1 | 6.4 / 0 | 10 / 2.1–12.4 | 2 G | DBB9 / 0.0 | [z góry](zachod-dachy.md) |
| [DF14](https://www.openstreetmap.org/way/229322827) | Mościckiego 41 | 50.011409, 20.972781 | 140 | 9.6 | 7.5 / 181 | 2 / 5.4–9.0 | 1 G | DC0E / 0.1 | [elewacja](pulaskiego.md) |
| [E8A5](https://www.openstreetmap.org/way/229326954) | Mościckiego 60 | 50.011137, 20.972531 | 89 | 10.3 | 7.4 / 0 | 2 / 10.3–11.7 | 2 M | DB06 / 0.0 | [z góry](zachod-dachy.md) |
| [DA6D](https://www.openstreetmap.org/way/229326789) | — | 50.010980, 20.972429 | 47 | 30.1 | 6.0 / 1 | 1 / 2.7–2.9 | 1 G | DB02 / 7.5 | [z góry](zachod-dachy.md) |
| [DB06](https://www.openstreetmap.org/way/229327221) | Mościckiego 62 | 50.011139, 20.972386 | 161 | 10.3 | 13.3 / 0 | 1 / 8.1–10.2 | 2 M | DB02 / 0.0 | [elewacja](wilsona-zachod.md) |
| [DF13](https://www.openstreetmap.org/way/229322819) | Mościckiego 43 | 50.011911, 20.972411 | 840 | 36.3 | 12.9 / 176 | 1 / 15.4–16.3 | 5 M | DF12 / 16.7 | [z góry](zachod-dachy.md) |
| [DF12](https://www.openstreetmap.org/way/229322847) | Mościckiego 45 | 50.011421, 20.972329 | 148 | 9.2 | 14.3 / 180 | 2 / 4.3–7.5 | 1 G | DF11 / 0.0 | [z góry](zachod-dachy.md) |
| [DB05](https://www.openstreetmap.org/way/229327257) | Mościckiego 64 | 50.011137, 20.972208 | 126 | 12.2 | 12.0 / 1 | 2 / 9.1–11.1 | 3 G | DB02 / 0.0 | [z góry](zachod-dachy.md) |
| [DB02](https://www.openstreetmap.org/way/229327291) | — | 50.011039, 20.972179 | 124 | 22.7 | 10.9 / 0 | 4 / 2.4–4.8 | 1 G | DB05 / 0.0 | [z góry](zachod-dachy.md) |
| [DB00](https://www.openstreetmap.org/way/229326772) | Mościckiego 64b | 50.010849, 20.972087 | 78 | 45.6 | 9.0 / 0 | 1 / 9.2–9.7 | 2 G | DB01 / 0.0 | [z góry](zachod-dachy.md) |
| [DB01](https://www.openstreetmap.org/way/229327154) | Mościckiego 64a | 50.010926, 20.972091 | 78 | 37.0 | 9.0 / 0 | 1 / 9.3–9.9 | 2 G | DB00 / 0.0 | [z góry](zachod-dachy.md) |
| [DB03](https://www.openstreetmap.org/way/229327244) | — | 50.011114, 20.972060 | 51 | 17.8 | 5.2 / 1 | 1 / 5.3–5.7 | 1 G | DB04 / 0.0 | [z góry](zachod-dachy.md) |
| [DB04](https://www.openstreetmap.org/way/229327054) | — | 50.011163, 20.972063 | 48 | 12.4 | 9.0 / 1 | 1 / 2.9–3.2 | 1 G | DB03 / 0.0 | [z góry](zachod-dachy.md) |
| [DF11](https://www.openstreetmap.org/way/229323040) | Mościckiego 47 | 50.011447, 20.972133 | 161 | 9.2 | 15.8 / 194 | 4 / 8.0–12.0 | 2 G | DF12 / 0.0 | [z góry](zachod-dachy.md) |
| [D870](https://www.openstreetmap.org/way/229322995) | Woodrowa Wilsona 1 | 50.011595, 20.972041 | 87 | 25.5 | 5.2 / 171 | 3 / 10.5–13.4 | 3 G | D86F / 0.0 | [z góry](zachod-dachy.md) |
| [D86F](https://www.openstreetmap.org/way/229322960) | Woodrowa Wilsona 3 | 50.011698, 20.972016 | 136 | 33.3 | 9.1 / 173 | 2 / 7.3–10.7 | 2 G | D870 / 0.0 | [z góry](zachod-dachy.md) |
| [E36B](https://www.openstreetmap.org/way/229326811) | Mościckiego 66a | 50.010980, 20.971750 | 227 | 30.1 | 12.1 / 359 | 4 / 4.2–10.3 | 2 G | E1B1 / 0.0 | [elewacja](wilsona-zachod.md) |
| [E1B1](https://www.openstreetmap.org/way/229326619) | Mościckiego 66 | 50.011110, 20.971759 | 122 | 20.1 | 11.9 / 359 | 5 / 6.1–10.3 | 2 G | E36B / 0.0 | [z góry](zachod-dachy.md) |
| [E3B7](https://www.openstreetmap.org/way/229327284) | — | 50.011119, 20.971579 | 67 | 20.6 | 7.3 / 1 | 2 / 2.3–6.0 | 1 G | E1B1 / 3.2 | [z góry](zachod-dachy.md) |
| [E0FE](https://www.openstreetmap.org/way/229322719) | Woodrowa Wilsona 2 | 50.011654, 20.971554 | 574 | 12.3 | 12.4 / 190 | 9 / 3.3–4.2 | 1 G | D96F / 0.0 | [z góry](zachod-dachy.md) |
| [DAFF](https://www.openstreetmap.org/way/229327360) | Mościckiego 68 | 50.011172, 20.971410 | 82 | 17.3 | 6.3 / 2 | 1 / 8.5–9.2 | 3 G | D766 / 0.0 | [z góry](zachod-dachy.md) |
| [D766](https://www.openstreetmap.org/way/229327279) | Mościckiego 70 | 50.011175, 20.971296 | 80 | 17.6 | 5.9 / 2 | 1 / 8.7–9.3 | 3 G | DAFF / 0.0 | [z góry](zachod-dachy.md) |
| [D96F](https://www.openstreetmap.org/way/229322822) | — | 50.011799, 20.971422 | 75 | 39.6 | 6.0 / 188 | 1 / 3.3–3.5 | 1 G | E0FE / 0.0 | [z góry](zachod-dachy.md) |
| [DAFE](https://www.openstreetmap.org/way/229326809) | — | 50.011277, 20.971207 | 26 | 10.8 | 4.3 / 1 | 1 / 3.0–3.1 | 1 G | D766 / 3.6 | [z góry](zachod-dachy.md) |
| [DF10](https://www.openstreetmap.org/way/229322702) | Mościckiego 51 | 50.011617, 20.971228 | 268 | 16.6 | 20.7 / 193 | 10 / 8.6–12.4 | 2 G | E0FE / 2.1 | [elewacja](wilsona-zachod.md) |
| [E0E0](https://www.openstreetmap.org/way/229327353) | Mościckiego 72 / Mościckiego 72/1 | 50.011277, 20.971016 | 155 | 10.1 | 12.6 / 9 | 4 / 9.6–12.9 | 3 G | DAFD / 0.0 | [elewacja](nid.md) |
| [DAFD](https://www.openstreetmap.org/way/229326736) | Mościckiego 74 | 50.011284, 20.970774 | 271 | 10.8 | 7.7 / 9 | 4 / 11.2–14.0 | 3 G | DA4E / 0.0 | [z góry](zachod-dachy.md) |
| [DA4E](https://www.openstreetmap.org/way/229327170) | Mościckiego 76 | 50.011343, 20.970584 | 83 | 8.7 | 8.3 / 7 | 1 / 10.2–11.0 | 3 G | DA4D / 0.0 | [z góry](zachod-dachy.md) |
| DF0E | — | 50.011890, 20.970687 | 117 | 40.9 | 11.1 / 171 | 2 / 5.7–9.3 | 1 G | DF0D / 11.6 | [z góry](zachod-dachy.md) |
| [DA4D](https://www.openstreetmap.org/way/229327566) | Mościckiego 78 | 50.011355, 20.970453 | 109 | 8.6 | 5.7 / 7 | 3 / 10.2–11.6 | 3 G | DA4E / 0.0 | [z góry](zachod-dachy.md) |
| [DF0D](https://www.openstreetmap.org/way/229322841) | Mościckiego 55 | 50.011693, 20.970461 | 163 | 17.3 | 15.1 / 181 | 4 / 5.8–9.2 | 1 G | DF0E / 11.6 | [elewacja](nid.md) |
| [DA4C](https://www.openstreetmap.org/way/229327433) | — | 50.011342, 20.970085 | 105 | 15.9 | 11.2 / 10 | 3 / 4.8–16.7 | 1 G | DA48 / 0.0 | [z góry](zachod-dachy.md) |
| [DA48](https://www.openstreetmap.org/way/229326667) | Władysława Reymonta 35 | 50.011235, 20.970052 | 331 | 22.0 | 18.2 / 9 | 2 / 16.4–17.3 | 5 G | DA4C / 0.0 | [z góry](zachod-dachy.md) |
| [DF0B](https://www.openstreetmap.org/way/229322676) | Mościckiego 57 | 50.011703, 20.970065 | 147 | 13.8 | 8.6 / 188 | 1 / 10.7–11.8 | 3 G | DF0C / 5.8 | [elewacja](wilsona-zachod.md) |
| [DF0C](https://www.openstreetmap.org/way/229322781) | — | 50.011885, 20.970007 | 96 | 30.6 | 5.9 / 181 | 4 / 2.5–2.8 | 1 G | DF0B / 5.8 | [z góry](zachod-dachy.md) |
| [DF0A](https://www.openstreetmap.org/way/229322866) | Mościckiego 59a | 50.011694, 20.969809 | 81 | 10.7 | 8.0 / 187 | 2 / 4.1–7.4 | 1 G | DE54 / 0.0 | [z góry](zachod-dachy.md) |
| [DE54](https://www.openstreetmap.org/way/229322813) | Mościckiego 59 | 50.011705, 20.969700 | 79 | 10.5 | 7.9 / 187 | 2 / 4.2–7.5 | 1 G | DF0A / 0.0 | [z góry](zachod-dachy.md) |
| [DC10](https://www.openstreetmap.org/way/229322888) | Rolnicza 2 | 50.012030, 20.969225 | 1103 | 28.7 | 91.3 / 179 | 1 / 16.0–17.2 | 5 G | DF0C / 8.2 | [z góry](zachod-dachy.md) |

## Sektor 5

| ID | Adres | WGS84 | m² | Od osi m | Ściana m / ° | Dach / m | Kond. | Sąsiad / m | Widok |
|---|---|---|---:|---:|---:|---:|---:|---|---|
| [DA4B](https://www.openstreetmap.org/way/229326768) | Mościckiego 86 | 50.011487, 20.968684 | 1241 | 14.5 | 33.8 / 12 | 6 / 3.6–16.0 | 5 G | DA4A / 8.4 | [z góry](zachod-dachy.md) |
| [DA63](https://www.openstreetmap.org/way/229326676) | Mościckiego 86a | 50.011304, 20.968098 | 125 | 48.6 | 6.9 / 15 | 4 / 7.2–7.5 | 2 G | E0CD / 13.7 | [z góry](zachod-dachy.md) |
| [DE52](https://www.openstreetmap.org/way/229322973) | Mościckiego 65 | 50.012163, 20.968335 | 195 | 34.8 | 11.5 / 179 | 5 / 8.7–12.6 | 2 G | DD2C / 0.0 | [z góry](zachod-dachy.md) |
| [DA4A](https://www.openstreetmap.org/way/229326659) | — | 50.011635, 20.967880 | 50 | 19.3 | 5.5 / 11 | 1 / 2.5–3.1 | 1 G | DA4B / 8.4 | [z góry](zachod-dachy.md) |
| [E0CD](https://www.openstreetmap.org/way/229326906) | Mościckiego 88 | 50.011517, 20.967618 | 673 | 18.1 | 62.9 / 74 | 1 / 12.6–13.0 | 5 G | DA4A / 11.3 | [z góry](zachod-dachy.md) |
| [DD2C](https://www.openstreetmap.org/way/229322839) | Mościckiego 67 | 50.012170, 20.968145 | 102 | 30.3 | 9.2 / 179 | 2 / 9.2–12.7 | 2 G | DE52 / 0.0 | [z góry](zachod-dachy.md) |
| [DE50](https://www.openstreetmap.org/way/229322713) | Mościckiego 69 | 50.012315, 20.967837 | 167 | 33.6 | 9.6 / 182 | 4 / 5.0–9.4 | 2 G | DD2C / 11.4 | [z góry](zachod-dachy.md) |
| [osm-229322773](https://www.openstreetmap.org/way/229322773) | Mościckiego 69 | 50.012610, 20.967926 | 137 | 65.0 | 12.2 / 182 | — | 2 M | DE50 / 20.5 | [z góry](zachod-dachy.md) |
| [E0CB](https://www.openstreetmap.org/way/229327299) | Mościckiego 90 | 50.011730, 20.967010 | 687 | 17.8 | 61.5 / 74 | 1 / 12.5–13.0 | 5 G | E0CC / 9.9 | [z góry](zachod-dachy.md) |
| [DE4E](https://www.openstreetmap.org/way/229322673) | Mościckiego 75 | 50.012317, 20.967112 | 248 | 10.0 | 10.7 / 206 | 3 / 5.2–9.3 | 2 G | DE4D / 19.5 | [z góry](zachod-dachy.md) |
| [DE4D](https://www.openstreetmap.org/way/229322895) | — | 50.012613, 20.967083 | 54 | 40.2 | 8.5 / 189 | 1 / 3.7–5.8 | 1 G | E0FD / 6.9 | [z góry](zachod-dachy.md) |
| [E0CC](https://www.openstreetmap.org/way/229326992) | Mościckiego 92 | 50.012059, 20.966615 | 140 | 19.6 | 13.6 / 19 | 2 / 5.3–9.2 | 1 G | E0CA / 5.6 | [z góry](zachod-dachy.md) |
| [E0CA](https://www.openstreetmap.org/way/229326827) | Mościckiego 94 | 50.011969, 20.966368 | 661 | 17.6 | 59.5 / 74 | 1 / 15.5–16.0 | 5 G | E0CC / 5.6 | [z góry](zachod-dachy.md) |
| [E0FD](https://www.openstreetmap.org/way/229322727) | Mościckiego 77 | 50.012805, 20.966967 | 175 | 47.9 | 6.7 / 195 | 2 / 7.1–10.1 | 2 G | DE4D / 6.9 | [z góry](zachod-dachy.md) |
| [osm-1569562350](https://www.openstreetmap.org/way/1569562350) | — | 50.012591, 20.966563 | 44 | 20.7 | 11.4 / 187 | — | 1 M | DD97 / 0.1 | [z góry](zachod-dachy.md) |
| [DD97](https://www.openstreetmap.org/way/229323047) | Mościckiego 79 | 50.012664, 20.966571 | 118 | 24.5 | 9.8 / 187 | 4 / 9.5–10.5 | 4 G | DD98 / 0.0 | [z góry](zachod-dachy.md) |
| [DD98](https://www.openstreetmap.org/way/229322936) | — | 50.012765, 20.966573 | 57 | 36.6 | 5.3 / 187 | 1 / 6.4–8.6 | 2 G | DD97 / 0.0 | [z góry](zachod-dachy.md) |
| [osm-1017772985](https://www.openstreetmap.org/way/1017772985) | — | 50.012809, 20.966454 | 24 | 39.1 | 5.9 / 183 | — | 2 O | DD96 / 2.6 | [z góry](zachod-dachy.md) |
| [DD96](https://www.openstreetmap.org/way/229323045) | Mościckiego 79a | 50.012725, 20.966351 | 112 | 23.5 | 10.3 / 188 | 1 / 10.1–11.0 | 4 G | osm-1017772985 / 2.6 | [z góry](zachod-dachy.md) |
| [DE49](https://www.openstreetmap.org/way/229323019) | Mościckiego 79b | 50.012914, 20.966497 | 85 | 47.3 | 8.2 / 183 | 7 / 5.6–9.6 | 2 G | osm-1017772985 / 4.6 | [z góry](zachod-dachy.md) |
| [D75E](https://www.openstreetmap.org/way/229326950) | Mościckiego 96 | 50.012240, 20.965663 | 666 | 17.6 | 59.5 / 65 | 1 / 15.5–16.0 | 5 G | E0C9 / 12.0 | [z góry](zachod-dachy.md) |
| [E080](https://www.openstreetmap.org/way/229322997) | Mościckiego 81 | 50.012920, 20.966075 | 87 | 33.6 | 8.4 / 182 | 1 / 9.9–10.6 | 2 G | D96A / 0.0 | [z góry](zachod-dachy.md) |
| [D96A](https://www.openstreetmap.org/way/229323018) | Mościckiego 81a | 50.012925, 20.965946 | 89 | 30.0 | 8.7 / 182 | 1 / 9.9–10.5 | 2 G | E080 / 0.0 | [z góry](zachod-dachy.md) |
| [E0C9](https://www.openstreetmap.org/way/229326637) | Mościckiego 98 | 50.012367, 20.965221 | 100 | 35.1 | 6.1 / 359 | 2 / 3.5–7.8 | 1 G | D75E / 12.0 | [z góry](zachod-dachy.md) |
| [E07E](https://www.openstreetmap.org/way/229323002) | Mościckiego 83 | 50.013030, 20.965637 | 85 | 30.0 | 9.8 / 182 | 1 / 9.2–10.0 | 2 G | D96A / 12.5 | [z góry](zachod-dachy.md) |
| [osm-229326940](https://www.openstreetmap.org/way/229326940) | — | 50.012609, 20.964944 | 124 | 18.0 | 5.9 / 358 | — | 1 M | E0C8 / 3.5 | [z góry](zachod-dachy.md) |
| [DFC5](https://www.openstreetmap.org/way/229322671) | Mościckiego 85 | 50.013211, 20.965217 | 80 | 34.5 | 5.5 / 183 | 2 / 9.3–10.8 | 2 G | DFC2 / 0.0 | [z góry](zachod-dachy.md) |
| [E0C8](https://www.openstreetmap.org/way/229327405) | Mościckiego 102 | 50.012733, 20.964790 | 112 | 14.8 | 3.3 / 28 | 4 / 4.3–9.1 | 1 G | osm-229326940 / 3.5 | [z góry](zachod-dachy.md) |
| [DFC2](https://www.openstreetmap.org/way/229322691) | Mościckiego 85a | 50.013217, 20.965081 | 78 | 29.7 | 5.5 / 183 | 2 / 8.8–10.2 | 2 G | DFC5 / 0.0 | [z góry](zachod-dachy.md) |
| [DFC3](https://www.openstreetmap.org/way/229322890) | Mościckiego 87 | 50.013163, 20.964746 | 185 | 12.9 | 13.5 / 208 | 3 / 6.6–9.7 | 1 G | DFC2 / 9.8 | [z góry](zachod-dachy.md) |

## Sektor 6

| ID | Adres | WGS84 | m² | Od osi m | Ściana m / ° | Dach / m | Kond. | Sąsiad / m | Widok |
|---|---|---|---:|---:|---:|---:|---:|---|---|
| [E0C7](https://www.openstreetmap.org/way/229327467) | Mościckiego 104 | 50.012915, 20.964310 | 125 | 14.5 | 4.9 / 27 | 9 / 5.2–9.8 | 2 G | osm-1569562351 / 2.1 | [elewacja](wilsona-zachod.md) |
| [osm-1569562351](https://www.openstreetmap.org/way/1569562351) | — | 50.012869, 20.964136 | 31 | 26.7 | 4.0 / 26 | — | — | E0C7 / 2.1 | [z góry](zachod-dachy.md) |
| [E0C6](https://www.openstreetmap.org/way/229327112) | — | 50.012963, 20.964023 | 52 | 19.1 | 4.8 / 356 | 1 / 2.3–2.7 | 1 G | E0C5 / 0.0 | [z góry](zachod-dachy.md) |
| [E13D](https://www.openstreetmap.org/way/229322729) | Mościckiego 89 / Osiedle 2 | 50.013323, 20.964292 | 208 | 13.1 | 14.7 / 208 | 6 / 4.8–11.1 | 2 G | DFC1 / 0.0 | [z góry](zachod-dachy.md) |
| [E0C5](https://www.openstreetmap.org/way/229326920) | — | 50.012962, 20.963954 | 55 | 21.6 | 5.0 / 356 | 1 / 2.8–3.0 | 1 G | E0C6 / 0.0 | [z góry](zachod-dachy.md) |
| [DFC1](https://www.openstreetmap.org/way/229322896) | — | 50.013360, 20.964119 | 58 | 13.4 | 7.9 / 205 | 2 / 8.6–9.9 | 2 G | E13D / 0.0 | [z góry](zachod-dachy.md) |
| [DF5F](https://www.openstreetmap.org/way/229326996) | Mościckiego 106 | 50.013111, 20.963815 | 100 | 13.0 | 10.9 / 27 | 5 / 5.8–9.0 | 1 G | E0C5 / 6.5 | [z góry](zachod-dachy.md) |
| [E0C2](https://www.openstreetmap.org/way/229327290) | — | 50.012974, 20.963316 | 408 | 32.6 | 15.6 / 355 | 2 / 4.5–8.5 | 1 G | E0C3 / 0.0 | [z góry](zachod-dachy.md) |
| [osm-833077269](https://www.openstreetmap.org/way/833077269) | — | 50.013552, 20.963789 | 94 | 18.2 | 7.2 / 207 | — | — | osm-1157729925 / 0.0 | [elewacja](valdi.md) |
| [osm-1157729925](https://www.openstreetmap.org/way/1157729925) | — | 50.013630, 20.963798 | 19 | 28.4 | 3.3 / 207 | — | — | osm-229322884 / 0.0 | [elewacja](valdi.md) |
| [E0C3](https://www.openstreetmap.org/way/229327514) | — | 50.012909, 20.963166 | 289 | 40.7 | 26.1 / 85 | 1 / 4.2–6.1 | 1 G | E0C2 / 0.0 | [z góry](zachod-dachy.md) |
| [osm-229322884](https://www.openstreetmap.org/way/229322884) | Mościckiego 91 | 50.013709, 20.963820 | 154 | 32.6 | 5.6 / 176 | — | 1 M | osm-1157729925 / 0.0 | [elewacja](valdi.md) |
| [E00D](https://www.openstreetmap.org/way/229327624) | Mościckiego 108 | 50.013229, 20.963277 | 133 | 17.2 | 5.1 / 355 | 6 / 4.0–8.6 | 2 G | E00E / 0.0 | [z góry](zachod-dachy.md) |
| [osm-833077268](https://www.openstreetmap.org/way/833077268) | — | 50.013702, 20.963671 | 82 | 28.4 | 6.5 / 177 | — | — | osm-229322884 / 1.5 | [elewacja](valdi.md) |
| [E00E](https://www.openstreetmap.org/way/229326722) | Mościckiego 108a | 50.013279, 20.963109 | 175 | 16.5 | 5.1 / 355 | 9 / 0.2–6.0 | 1 G | E00D / 0.0 | [z góry](zachod-dachy.md) |
| [E00B](https://www.openstreetmap.org/way/229327585) | Mościckiego 114 | 50.013077, 20.962475 | 127 | 58.5 | 8.5 / 346 | 7 / 5.0–8.6 | 1 G | E00C / 8.2 | [z góry](zachod-dachy.md) |
| [E082](https://www.openstreetmap.org/way/229322709) | Józefa Szujskiego 66 | 50.014082, 20.963295 | 737 | 35.4 | 11.7 / 175 | 6 / 5.1–21.0 | 5 G | osm-833077268 / 27.8 | [elewacja](valdi.md) |
| [E00C](https://www.openstreetmap.org/way/229326639) | Mościckiego 114a | 50.013279, 20.962336 | 197 | 41.5 | 8.9 / 346 | 11 / 5.6–9.6 | 2 G | E00B / 8.2 | [z góry](zachod-dachy.md) |
| [E0DC](https://www.openstreetmap.org/way/229327327) | Chyszowska 32 | 50.013474, 20.961878 | 132 | 39.4 | 9.0 / 348 | 7 / 3.8–8.3 | 2 G | E18E / 5.6 | [z góry](zachod-dachy.md) |
| [E18E](https://www.openstreetmap.org/way/229326786) | — | 50.013613, 20.961718 | 60 | 33.8 | 6.0 / 354 | 1 / 2.6–3.8 | 1 G | osm-229326944 / 2.5 | [z góry](zachod-dachy.md) |
| [osm-229326944](https://www.openstreetmap.org/way/229326944) | — | 50.013705, 20.961762 | 49 | 24.4 | 9.9 / 355 | — | 1 M | E18E / 2.5 | [z góry](zachod-dachy.md) |
| [E18D](https://www.openstreetmap.org/way/229327163) | Mościckiego 118 | 50.013837, 20.961775 | 90 | 8.9 | 8.9 / 349 | 2 / 4.3–6.9 | 1 G | osm-229326944 / 6.6 | [z góry](zachod-dachy.md) |
| [E18C](https://www.openstreetmap.org/way/229326642) | Mościckiego 120 | 50.013713, 20.961448 | 154 | 30.6 | 5.1 / 355 | 4 / 7.6–11.5 | 2 G | E84D / 8.5 | [z góry](zachod-dachy.md) |
| [E84D](https://www.openstreetmap.org/way/229327333) | — | 50.013695, 20.961158 | 149 | 40.3 | 5.7 / 356 | 4 / 2.8–7.0 | 1 G | E18A / 0.0 | [z góry](zachod-dachy.md) |
| [E18A](https://www.openstreetmap.org/way/229327650) | Mościckiego 124 | 50.013572, 20.961060 | 119 | 58.1 | 4.1 / 354 | 4 / 5.2–9.7 | 1 G | E84D / 0.0 | [z góry](zachod-dachy.md) |
| [E84C](https://www.openstreetmap.org/way/229327123) | — | 50.013805, 20.961165 | 45 | 32.9 | 5.7 / 356 | 1 / 2.9–3.4 | 1 G | E18B / 0.0 | [z góry](zachod-dachy.md) |
| [E18B](https://www.openstreetmap.org/way/229327317) | Mościckiego 122 | 50.013981, 20.961153 | 182 | 6.9 | 8.9 / 17 | 3 / 5.2–10.5 | 2 G | E84C / 0.0 | [z góry](zachod-dachy.md) |
| [E189](https://www.openstreetmap.org/way/229327610) | — | 50.014098, 20.960925 | 36 | 8.7 | 2.1 / 359 | 3 / 3.0–4.0 | 1 G | E18B / 9.2 | [z góry](zachod-dachy.md) |
| [D671](https://www.openstreetmap.org/way/229327062) | Dobra 4 | 50.013874, 20.960568 | 103 | 37.3 | 9.3 / 359 | 2 / 5.3–9.3 | 1 G | osm-1095487842 / 0.0 | [z góry](zachod-dachy.md) |
| [osm-1095487842](https://www.openstreetmap.org/way/1095487842) | — | 50.013941, 20.960589 | 49 | 32.7 | 10.7 / 359 | — | 1 M | D671 / 0.0 | [z góry](zachod-dachy.md) |
| [E8C5](https://www.openstreetmap.org/way/229327130) | Mościckiego 128 | 50.014109, 20.960625 | 148 | 10.3 | 12.6 / 359 | 7 / 3.0–7.7 | 2 G | osm-1095487842 / 10.6 | [z góry](zachod-dachy.md) |
| [E8C4](https://www.openstreetmap.org/way/229326807) | Mościckiego 130 | 50.014081, 20.960223 | 180 | 21.6 | 17.0 / 1 | 6 / 3.2–8.5 | 2 G | E8C3 / 0.0 | [z góry](zachod-dachy.md) |
| [E8C3](https://www.openstreetmap.org/way/229326928) | Mościckiego 132 | 50.014088, 20.959969 | 206 | 26.9 | 19.5 / 1 | 6 / 3.3–8.6 | 2 G | E8C4 / 0.0 | [z góry](zachod-dachy.md) |

## Sektor 7

| ID | Adres | WGS84 | m² | Od osi m | Ściana m / ° | Dach / m | Kond. | Sąsiad / m | Widok |
|---|---|---|---:|---:|---:|---:|---:|---|---|
| [osm-906074649](https://www.openstreetmap.org/way/906074649) | — | 50.014389, 20.959572 | 7 | 10.1 | 2.6 / 7 | — | 1 F | osm-229459938 / 27.3 | [elewacja](skrzyzowania.md) |
| [osm-229459938](https://www.openstreetmap.org/way/229459938) | — | 50.014196, 20.959211 | 35 | 36.7 | 5.6 / 6 | — | 1 M | osm-229460089 / 0.0 | [z góry](hodowlana.md) |
| [E846](https://www.openstreetmap.org/way/229459435) | Mościckiego 134A | 50.014098, 20.959140 | 129 | 44.8 | 11.8 / 6 | 6 / 4.8–8.8 | 2 G | osm-229459938 / 4.0 | [z góry](hodowlana.md) |
| [osm-229460089](https://www.openstreetmap.org/way/229460089) | — | 50.014246, 20.959157 | 36 | 31.8 | 4.9 / 4 | — | — | osm-229459938 / 0.0 | [z góry](hodowlana.md) |
| [0EE5](https://www.openstreetmap.org/way/229459635) | Mościckiego 134 | 50.014322, 20.959108 | 46 | 21.9 | 4.4 / 3 | 1 / 2.8–4.6 | 1 G | osm-229460089 / 0.4 | [z góry](hodowlana.md) |
| [D4CC](https://www.openstreetmap.org/way/229345891) | Mościckiego 111 | 50.014999, 20.958890 | 132 | 40.5 | 8.7 / 188 | 2 / 8.8–9.7 | 3 G | 0469 / 0.0 | [z góry](hodowlana.md) |
| [0469](https://www.openstreetmap.org/way/229346482) | Mościckiego 113 | 50.015014, 20.958724 | 84 | 48.7 | 9.4 / 188 | 1 / 8.8–9.5 | 3 G | D4CC / 0.0 | [z góry](hodowlana.md) |
| [0EE4](https://www.openstreetmap.org/way/229459670) | Mościckiego 136 | 50.014465, 20.958818 | 140 | 15.3 | 5.8 / 13 | 4 / 8.2–11.3 | 3 G | 0EE5 / 14.0 | [z góry](hodowlana.md) |
| [osm-229346363](https://www.openstreetmap.org/way/229346363) | Mościckiego 115 | 50.015047, 20.958379 | 130 | 64.8 | 11.2 / 98 | — | 2 M | 0469 / 14.9 | [z góry](hodowlana.md) |
