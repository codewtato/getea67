@echo off
setlocal
title VIctory - Save de Jason + Shaders/Paredes/Pieles Completos (RTX 2060S 8GB)
set "RUN=C:\Games\Rockstar\Grand Theft Auto Vi\_victory\run\run.ps1"

:menu
cls
echo ============================================================================
echo   VIctory - RTX 2060 SUPER 8GB + Ryzen 5 5600G + 16GB RAM (codewtato/getea67)
echo   PARTIDA ACTIVA: SAVE DE JASON (Manual Save instalada en jason_save\data)
echo ============================================================================
echo.
echo   --- 1. VICTORY-SCARLETT + SAVE DE JASON (Pieles + Paredes + TABLE_MEMO) ---
echo   1. Jugar Save de Jason con Victory-Scarlett @ 540p [RECOMENDADO PARA JASON]
echo   2. Jugar Save de Jason con Victory-Scarlett @ 480p (Mas FPS en Mundo Abierto)
echo.
echo   --- 2. BELOBUG-NVIDIA + SAVE DE JASON (Shaders Solidos Restaurados + FPS) ---
echo   3. Jugar Save de Jason con Belobug-NVIDIA @ 540p (Shaders/Paredes/Caras OK)
echo   4. Jugar Save de Jason con Belobug-NVIDIA @ 480p (Mas FPS)
echo.
echo   --- 3. PARTIDA ANTERIOR (Carcel) / RESPALDO ---
echo   5. Jugar Partida Anterior (Carcel) con Belobug-NVIDIA @ 540p
echo   6. Jugar Partida Anterior (Carcel) con Victory-Scarlett @ 540p
echo   7. Jugar Respaldo VIctory-NVIDIA @ 540p (Save de Jason)
echo.
echo   8. Abrir carpeta de logs
echo   0. Salir
echo.
set "OP="
set /p "OP=Elegi una opcion: "

if "%OP%"=="1" set "ARGS=-Runtime scarlett -Console series-s -RenderHeight 540" & goto run
if "%OP%"=="2" set "ARGS=-Runtime scarlett -Console series-s -RenderHeight 480" & goto run
if "%OP%"=="3" set "ARGS=-Runtime belobug -Console series-s -RenderHeight 540" & goto run
if "%OP%"=="4" set "ARGS=-Runtime belobug -Console series-s -RenderHeight 480" & goto run
if "%OP%"=="5" set "ARGS=-Runtime belobug -Console series-s -RenderHeight 540 -PrisonSave" & goto run
if "%OP%"=="6" set "ARGS=-Runtime scarlett -Console series-s -RenderHeight 540 -PrisonSave" & goto run
if "%OP%"=="7" set "ARGS=-Runtime trustno1 -Console series-s -RenderHeight 540" & goto run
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
