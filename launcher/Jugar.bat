@echo off
setlocal
title VIctory - Scarlett NVIDIA + Belobug NVIDIA (shaders-perfectos) + Respaldo getea67
set "RUN=C:\Games\Rockstar\Grand Theft Auto Vi\_victory\run\run.ps1"

:menu
cls
echo ============================================================================
echo   VIctory - RTX 2060 SUPER 8GB + Ryzen 5 5600G + 16GB RAM (codewtato/getea67)
echo ============================================================================
echo.
echo   --- 1. BELOBUG-NVIDIA (Carga de Shaders Solida + Fix FPS y Fix 0x8007000E) ---
echo   1. Jugar Belobug-NVIDIA @ 540p (Shaders solidos + Fix 44ms heap_buffers) [SEGURO]
echo   2. Jugar Belobug-NVIDIA @ 480p (Shaders solidos + Maximos FPS, sin crash RAM)
echo.
echo   --- 2. OP-LITE / VICTORY-SCARLETT (Nuevo Fork NVIDIA RTX: TABLE_MEMO + Wave32) ---
echo   3. Jugar Victory-Scarlett @ 540p (TABLE_MEMO + LIST_HOLD + 26 Shaders Wave32)
echo   4. Jugar Victory-Scarlett @ 540p + HLE Hooks (-15ms CPU WriteWatch, Max FPS)
echo   5. Jugar Victory-Scarlett @ 480p + HLE Hooks (Ultra FPS para 8GB VRAM)
echo.
echo   --- 3. RESPALDO ORIGINAL VIctory-NVIDIA (Rama main en getea67) ---
echo   6. Jugar Respaldo VIctory-NVIDIA @ 540p
echo.
echo   --- HERRAMIENTAS ---
echo   7. Precalentar shaders de Victory-Scarlett
echo   8. Abrir carpeta de logs
echo   0. Salir
echo.
set "OP="
set /p "OP=Elegi una opcion: "

if "%OP%"=="1" set "ARGS=-Runtime belobug -Console series-s -RenderHeight 540 -SkipIntro" & goto run
if "%OP%"=="2" set "ARGS=-Runtime belobug -Console series-s -RenderHeight 480 -SkipIntro" & goto run
if "%OP%"=="3" set "ARGS=-Runtime scarlett -Console series-s -RenderHeight 540 -SkipIntro" & goto run
if "%OP%"=="4" set "ARGS=-Runtime scarlett -Console series-s -RenderHeight 540 -Hooks -SkipIntro" & goto run
if "%OP%"=="5" set "ARGS=-Runtime scarlett -Console series-s -RenderHeight 480 -Hooks -SkipIntro" & goto run
if "%OP%"=="6" set "ARGS=-Runtime trustno1 -Console series-s -RenderHeight 540 -SkipIntro" & goto run
if "%OP%"=="7" set "ARGS=-Runtime scarlett -Warm" & goto run
if "%OP%"=="8" start "" explorer "C:\Games\Rockstar\Grand Theft Auto Vi\_victory\run" & goto menu
if "%OP%"=="0" exit /b 0
goto menu

:run
echo.
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%RUN%" %ARGS%
echo.
echo Termino. Presiona una tecla para volver al menu...
pause >nul
goto menu
