@echo off
setlocal
title VIctory Belobug-NVIDIA Zen3 + Scarlett CPU (RTX 2060S 8GB + R5 5600G)
set "RUN=C:\Games\Rockstar\Grand Theft Auto Vi\_victory\run\run.ps1"

:menu
cls
echo ============================================================================
echo   VIctory Belobug-NVIDIA Turbo Zen3 (RTX 2060 SUPER 8GB + Ryzen 5 5600G)
echo   PARTIDA ACTIVA: SAVE DE JASON (settings.xml optimizado para 15+ FPS)
echo ============================================================================
echo.
echo   --- 1. BELOBUG-NVIDIA RELEASE ZEN3 + OPTIMIZACIONES SCARLETT (PRINCIPAL) ---
echo   1. Belobug-NVIDIA @ 540p Release Zen3 [RECOMENDADO - Shaders Solidos + FPS]
echo   2. Belobug-NVIDIA @ 432p Release Zen3 [MAXIMOS FPS - Reescalado FSR a 1080p]
echo   3. Belobug-NVIDIA @ 480p Release Zen3 [Equilibrado 480p - Save de Jason]
echo   4. Belobug-NVIDIA @ 540p Turbo Sync   [Experimental - Fast Descriptor Sync]
echo   5. Belobug-NVIDIA @ 540p Diagnostico  [Genera telemetria detallada en .log]
echo.
echo   --- 2. PARTIDA ANTERIOR (Carcel) / OTROS MOTORES ---
echo   6. Partida Anterior (Carcel) con Belobug-NVIDIA @ 540p Release Zen3
echo   7. Save de Jason con Victory-Scarlett @ 540p
echo   8. Abrir carpeta de logs
echo   0. Salir
echo.
set "OP="
set /p "OP=Elegi una opcion: "

if "%OP%"=="1" set "ARGS=-Runtime belobug -Console series-s -RenderHeight 540" & goto run
if "%OP%"=="2" set "ARGS=-Runtime belobug -Console series-s -RenderHeight 432" & goto run
if "%OP%"=="3" set "ARGS=-Runtime belobug -Console series-s -RenderHeight 480" & goto run
if "%OP%"=="4" set "ARGS=-Runtime belobug -Console series-s -RenderHeight 540 -FastSync" & goto run
if "%OP%"=="5" set "ARGS=-Runtime belobug -Console series-s -RenderHeight 540 -Diag" & goto run
if "%OP%"=="6" set "ARGS=-Runtime belobug -Console series-s -RenderHeight 540 -PrisonSave" & goto run
if "%OP%"=="7" set "ARGS=-Runtime scarlett -Console series-s -RenderHeight 540" & goto run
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
