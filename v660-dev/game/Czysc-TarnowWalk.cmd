@echo off
setlocal
title Tarnow Walk - porzadki
echo Najpierw zobaczysz podglad. Enter anuluje usuwanie.
echo Zamknij testy i generowanie paczek przed potwierdzeniem.
if not "%~1"=="" goto packages
echo Tryb: stare kadry testowe. Aby uporzadkowac ZIP-y, przeciagnij folder na ten skrypt.
python -I -B "%~dp0qa\cleanup660.py" --ask
goto finish
:packages
echo Tryb: stare paczki ZIP W660C. Zachowam dwa najnowsze numery.
python -I -B "%~dp0qa\cleanup660.py" --packages "%~f1" --ask
:finish
pause
