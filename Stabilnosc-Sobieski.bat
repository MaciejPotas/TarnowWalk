@echo off
setlocal
cd /d "%~dp0"
set "PAIR=%~dp0screenshots\F8-%RANDOM%-%RANDOM%"
mkdir "%PAIR%" || exit /b 1
call :sample 01-Zwykly
if errorlevel 1 goto failed
call :sample 02-Stabilizacja --stability
if errorlevel 1 goto failed
start "" "%PAIR%"
exit /b 0

:sample
set "PHOTO_OUT=%PAIR%\%~1"
mkdir "%PHOTO_OUT%" || exit /b 1
echo %~1
"%~dp0TarnowWalk.exe" --windowed --resolution 1920x1080 --disable-vsync --fixed-fps 60 --script res://k63/photo_benchmark.gd -- --sobieski-high %~2
if errorlevel 1 exit /b 1
if not exist "%PHOTO_OUT%\benchmark.json" exit /b 1
exit /b 0

:failed
echo Pomiar przerwany. Sprawdz zapisane wyniki w folderze screenshots.
pause
exit /b 1
