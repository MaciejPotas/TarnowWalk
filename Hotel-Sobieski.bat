@echo off
setlocal
cd /d "%~dp0"
set "PHOTO_OUT=%~dp0screenshots\Hotel-%RANDOM%-%RANDOM%"
mkdir "%PHOTO_OUT%" || exit /b 1
"%~dp0TarnowWalk.exe" --windowed --resolution 1920x1080 --disable-vsync --fixed-fps 60 --script res://k63/photo_walk.gd -- --sobieski-high --hotel-walk
if errorlevel 1 (echo Blad testu & pause & exit /b 1)
start "" "%PHOTO_OUT%"
