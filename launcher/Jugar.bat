@echo off
setlocal
title VIctory - Belobug NVIDIA (10 FPS + Fix 2da Mision) + Scarlett NVIDIA (Partida Unificada)
set "RUN=C:\Games\Rockstar\Grand Theft Auto Vi\_victory\run\run.ps1"

:menu
cls
echo ============================================================================
echo   VIctory - RTX 2060 SUPER 8GB + Ryzen 5 5600G + 16GB RAM (codewtato/getea67)
echo   (Todas las opciones cargan tu MISMA partida guardada automaticamente!)
echo ============================================================================
echo.
echo   --- 1. BELOBUG-NVIDIA (10 FPS Carcel + Optimizacion Mundo Abierto / Mision 2) ---
echo   1. Jugar Belobug-NVIDIA @ 540p (PORT_DESCRIPTORS + INPLACE + Fix RAM Mision 2) [RECOMENDADO]
echo   2. Jugar Belobug-NVIDIA @ 480p (Maximos FPS en Mundo Abierto / Mision 2)
echo.
echo   --- 2. VICTORY-SCARLETT (Estable SIN Hooks + Partida Guardada + PAGE_POOL) ---
echo   3. Jugar Victory-Scarlett @ 540p (TABLE_MEMO + PAGE_POOL +WINDOW_UNMAP, sin crash)
echo   4. Jugar Victory-Scarlett @ 480p (Ultra ligero en VRAM y RAM, sin crash)
echo.
echo   --- 3. RESPALDO ORIGINAL VIctory-NVIDIA (Rama main en getea67) ---
echo   5. Jugar Respaldo VIctory-NVIDIA @ 540p
echo.
echo   --- HERRAMIENTAS ---
echo   6. Iniciar desde cero saltando intro (Belobug-NVIDIA @ 540p + SkipIntro)
echo   7. Abrir carpeta de logs
echo   0. Salir
echo.
set "OP="
set /p "OP=Elegi una opcion: "

if "%OP%"=="1" set "ARGS=-Runtime belobug -Console series-s -RenderHeight 540" & goto run
if "%OP%"=="2" set "ARGS=-Runtime belobug -Console series-s -RenderHeight 480" & goto run
if "%OP%"=="3" set "ARGS=-Runtime scarlett -Console series-s -RenderHeight 540" & goto run
if "%OP%"=="4" set "ARGS=-Runtime scarlett -Console series-s -RenderHeight 480" & goto run
if "%OP%"=="5" set "ARGS=-Runtime trustno1 -Console series-s -RenderHeight 540" & goto run
if "%OP%"=="6" set "ARGS=-Runtime belobug -Console series-s -RenderHeight 540 -SkipIntro" & goto run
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
