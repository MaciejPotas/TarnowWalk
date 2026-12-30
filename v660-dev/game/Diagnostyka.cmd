@echo off
setlocal
cd /d "%~dp0"
echo Tarnow Walk  /  W660C105-DIAGNOSTICS
echo Zamknij poprzednia gre przed zmiana renderera.
echo 1  Forward+ / Vulkan
echo 2  Mobile / Vulkan
echo 3  Compatibility / OpenGL 3
echo 4  Forward+ / D3D12 (jesli ten eksport i sterownik obsluguja)
echo 5  Benchmark / Forward+ Vulkan (ok. 2 GB wolnego miejsca)
choice /c 12345 /n /m "Wybor: "
set "mode=%errorlevel%"
if "%mode%"=="3" goto gl
set "method=forward_plus"
set "driver=vulkan"
set "bench="
if "%mode%"=="2" set "method=mobile"
if "%mode%"=="4" set "driver=d3d12"
if "%mode%"=="5" if exist "Diagnostics\benchmark" (
 echo Zachowaj poprzedni pomiar pod inna nazwa przed uruchomieniem.
 pause
 exit /b 1
)
if "%mode%"=="5" set "bench=-- --diag-bench"
echo A  Automatycznie    0  GPU 0    1  GPU 1    2  GPU 2
echo Numery urzadzen dla wybranego backendu sprawdz w GPU.log po starcie A.
choice /c A012 /n /m "GPU: "
set "gpu="
if errorlevel 2 set "gpu=--gpu-index 0"
if errorlevel 3 set "gpu=--gpu-index 1"
if errorlevel 4 set "gpu=--gpu-index 2"
if "%mode%"=="5" (
 python -B "%~dp0engine660.py" --mode interactive --timeout 1800 "%~dp0." --verbose --log-file GPU.log --rendering-method %method% --rendering-driver %driver% %gpu% %bench%
) else (
 start "" /wait "%~dp0TarnowWalk.exe" --verbose --log-file GPU.log --rendering-method %method% --rendering-driver %driver% %gpu%
)
if errorlevel 1 goto fail
if not "%mode%"=="5" exit /b 0
where node >nul 2>nul
if errorlevel 1 (
 echo Dane w Diagnostics\benchmark. Analiza wymaga Node.js.
 pause
 exit /b 0
)
node diag_metrics.cjs Diagnostics\benchmark
node diag_geometry.cjs Diagnostics\benchmark
pause
exit /b
:gl
start "" /wait "%~dp0TarnowWalk.exe" --rendering-method gl_compatibility --rendering-driver opengl3 --log-file GPU.log
if not errorlevel 1 exit /b 0
:fail
echo Sprawdz GPU.log lub uruchom TarnowWalk.exe bez wymuszania GPU.
pause
exit /b 1
