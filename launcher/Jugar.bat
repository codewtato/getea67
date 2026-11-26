@echo off
setlocal
title VIctory-NVIDIA - Perfil Original Estable (~7 FPS, RTX 2060 SUPER 8GB / 16GB RAM)
set "RUN=C:\Games\Rockstar\Grand Theft Auto Vi\_victory\run\run.ps1"

:menu
cls
echo ============================================================================
echo   VIctory-NVIDIA - Perfil Original que anduvo perfecto (~7 FPS + 59k texturas)
echo   (RTX 2060 SUPER 8GB / 16GB RAM - Luces, Pieles y Shaders funcionando)
echo ============================================================================
echo.
echo   1. Jugar DIRECTO AL JUEGO (Series S @ 540p, ~7 FPS - Perfil Original) [RECOMENDADO]
echo   2. Jugar DIRECTO AL JUEGO (Series S @ 720p, Mas nitidez - Perfil Original)
echo   3. Jugar DIRECTO AL JUEGO (Series S @ 480p, Maximos FPS)
echo   4. Jugar DIRECTO AL JUEGO (Series S @ 540p, Modo Calidad sin flickeo CARD_STEPS=0)
echo   5. Jugar con Intro normal (Series S @ 720p - Tal cual la primera corrida)
echo   6. Precalentar pipelines usados en tu partida
echo   7. Abrir carpeta de logs
echo   0. Salir
echo.
set "OP="
set /p "OP=Elegi una opcion: "

if "%OP%"=="1" set "ARGS=-Runtime trustno1 -Console series-s -RenderHeight 540 -SkipIntro" & goto run
if "%OP%"=="2" set "ARGS=-Runtime trustno1 -Console series-s -RenderHeight 720 -SkipIntro" & goto run
if "%OP%"=="3" set "ARGS=-Runtime trustno1 -Console series-s -RenderHeight 480 -SkipIntro" & goto run
if "%OP%"=="4" set "ARGS=-Runtime trustno1 -Console series-s -RenderHeight 540 -Quality -SkipIntro" & goto run
if "%OP%"=="5" set "ARGS=-Runtime trustno1 -Console series-s -RenderHeight 720" & goto run
if "%OP%"=="6" set "ARGS=-Runtime trustno1 -Warm" & goto run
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
