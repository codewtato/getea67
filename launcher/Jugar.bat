@echo off
setlocal
title VIctory - Belobug-AMD en NVIDIA (Renderer Ports 1,2,5,6,7) + Respaldo getea67
set "RUN=C:\Games\Rockstar\Grand Theft Auto Vi\_victory\run\run.ps1"

:menu
cls
echo ============================================================================
echo   VIctory - Belobug/VIctory-Belobug-AMD adaptado para NVIDIA (RTX 2060S 8GB)
echo   (Renderer Ports 1, 2, 5, 6, 7 + Texturas en preludio + Luz por tiempo)
echo ============================================================================
echo.
echo   --- BELOBUG-AMD ADAPTADO A NVIDIA (Mas avanzado) ---
echo   1. Jugar DIRECTO (Belobug-NVIDIA, Series S @ 540p, Ports 1,2,5,6,7) [RECOMENDADO]
echo   2. Jugar DIRECTO (Belobug-NVIDIA, Series S @ 480p, Maximos FPS)
echo   3. Jugar DIRECTO (Belobug-NVIDIA, Series S @ 540p, Modo Calidad CARD_STEPS=0)
echo   4. Precalentar shaders y pipelines de Belobug-NVIDIA
echo.
echo   --- RESPALDO VIctory-NVIDIA (codewtato/getea67, con fix 0x8007000E) ---
echo   5. Jugar DIRECTO (Respaldo VIctory-NVIDIA @ 540p, ~7 FPS)
echo   6. Jugar DIRECTO (Respaldo VIctory-NVIDIA @ 720p)
echo.
echo   7. Abrir carpeta de logs
echo   0. Salir
echo.
set "OP="
set /p "OP=Elegi una opcion: "

if "%OP%"=="1" set "ARGS=-Runtime belobug -Console series-s -RenderHeight 540 -SkipIntro" & goto run
if "%OP%"=="2" set "ARGS=-Runtime belobug -Console series-s -RenderHeight 480 -SkipIntro" & goto run
if "%OP%"=="3" set "ARGS=-Runtime belobug -Console series-s -RenderHeight 540 -Quality -SkipIntro" & goto run
if "%OP%"=="4" set "ARGS=-Runtime belobug -Warm" & goto run
if "%OP%"=="5" set "ARGS=-Runtime trustno1 -Console series-s -RenderHeight 540 -SkipIntro" & goto run
if "%OP%"=="6" set "ARGS=-Runtime trustno1 -Console series-s -RenderHeight 720 -SkipIntro" & goto run
if "%OP%"=="7" start "" explorer "C:\Games\Rockstar\Grand Theft Auto Vi\_victory\run" & goto menu
if "%OP%"=="0" exit /b 0
goto menu

:run
echo.
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%RUN%" %ARGS%
echo.
echo Termino. Presiona una tecla para volver al menu...
pause >nul
goto menu
