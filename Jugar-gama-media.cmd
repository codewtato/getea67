@echo off
setlocal
title VIctory - PC de gama media (probado en Ryzen 5 5600G + RTX 2060 SUPER 8 GB + 16 GB)
set "PS1=%~dp0scripts\jugar-gama-media.ps1"
if not exist "%PS1%" (
  echo Falta %PS1%
  pause
  exit /b 1
)

:menu
cls
echo ============================================================================
echo   VIctory - PC de gama media
echo   Probado en: Ryzen 5 5600G, RTX 2060 SUPER 8 GB, 16 GB DDR4, Windows 11
echo ============================================================================
echo.
echo   1. Jugar                 [la primera vez ofrece precargar los shaders]
echo   2. Precargar y jugar     [despues de actualizar victory.exe, o si hay tirones
echo                             nuevos: traduce shaders y arma los pipelines usados]
echo   3. Jugar manejo liviano  [el juego carga menos lejos: menos tirones en auto]
echo   4. Revisar que este todo [victory.exe y el juego encontrados]
echo   5. Abrir la carpeta de logs
echo   0. Salir
echo.
echo   La primera vez victory.exe puede preguntar si descarga los archivos de DLSS
echo   (NVIDIA) o FSR 3 (AMD) desde sus GitHub oficiales: responde Y.
echo   Para salir del juego cerra su ventana, no esta consola.
echo.
set "OP="
set /p "OP=Elegi una opcion: "
if "%OP%"=="1" set "ACT=play" & goto run
if "%OP%"=="2" set "ACT=preload" & goto run
if "%OP%"=="3" set "ACT=litedrive" & goto run
if "%OP%"=="4" set "ACT=check" & goto run
if "%OP%"=="5" set "ACT=logs" & goto run
if "%OP%"=="0" exit /b 0
goto menu

:run
echo.
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%PS1%" -Action %ACT%
echo.
echo Termino. Presiona una tecla para volver al menu...
pause >nul
goto menu
