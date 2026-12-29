# W660C02+wheel01 - kontrola źródeł z 29.12.2026

Punktem wyjścia jest commit 8d1e904. To identyfikator zmiany źródłowej. Nie utworzono nowego eksportu Windows.

Kamera testowa podąża za przechyłem modelu. Pozycję i cel wyznacza widoczne prawe przednie koło (Axle1). Jego obrót jest też podstawą kontroli ruchu. Dla obu ujęć sprawdzamy, czy wszystkie wierzchołki koła mieszczą się między płaszczyznami przycięcia i mają co najmniej 5% odstępu od każdej krawędzi kadru. Test dotyczy geometrii w chwili pomiaru. Przesłonięcie przez otoczenie i wygląd zdjęć wymagają osobnego sprawdzenia.

## Powtórzenie bez eksportu

W pustym katalogu utwórz pusty project.godot i skopiuj z game pliki v660/models.gd, v660/fleet_views.gd oraz qa/vehicles/wheel_frame.gd, zachowując ścieżki. Uruchom w tym katalogu poniższe polecenie.

```
godot --headless -s qa/vehicles/wheel_frame.gd
```

Godot 4.8, Linux. Test obejmuje 8 modeli, 2 rozdzielczości, 3 ustawienia podłoża, 3 kąty skrętu i 2 położenia obrotowe koła. Przechyły testowe wynoszą ±0,18 rad wokół X oraz ∓0,12 rad wokół Z. To zadane pozycje, bez przejazdu po mapie.

- Poprzednie ustawienie kamery względem pojazdu w próbie porównawczej naruszyło margines w 60/288 przypadkach, w tym 24/36 dla auta 7.
- Nowe ustawienie względem modelu zachowało margines w 288/288 przypadkach, w tym 36/36 dla auta 7.
- Zwężenie pola widzenia do 20 stopni zostało wykryte w 48/48 prób kontrolnych.

## Do sprawdzenia na Windows

Po nowym eksporcie uruchom qa/vehicles/fleet.py na wypakowanej grze w nowym katalogu wyników. Walidator wymaga teraz 88 kontroli, w tym 16 pomiarów kadru. Sprawdź obrazy car7_wheel i car7_wheel_b w pełnej rozdzielczości. Wyniki W660C02 dotyczą wyłącznie poprzedniej paczki.
