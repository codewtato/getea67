@echo off
setlocal
title GETEA67 - VIctory para PC de gama media
set "PS1=%~dp0scripts\jugar-gama-media.ps1"
if not exist "%PS1%" (
  echo Falta %PS1%
  pause
  exit /b 1
)

:menu
cls
echo ============================================================================
echo   GETEA67 - VIctory para PC de gama media
echo   Probado en: Ryzen 5 5600G, RTX 2060 SUPER 8 GB, 16 GB de RAM, Windows 11
echo ============================================================================
echo.
echo   1. Jugar
echo   2. Precargar y jugar   (la primera vez, o despues de actualizar)
echo   3. Abrir la carpeta de logs (para reportar un problema)
echo   0. Salir
echo.
echo   Antes de jugar: cerra Discord, el navegador y lo que tengas de fondo.
echo   Para salir del juego cerra su ventana, no esta consola.
echo.
set "OP="
set /p "OP=Elegi una opcion: "
if "%OP%"=="1" set "ACT=play" & goto run
if "%OP%"=="2" set "ACT=preload" & goto run
if "%OP%"=="3" set "ACT=logs" & goto run
if "%OP%"=="0" exit /b 0
goto menu

:run
echo.
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%PS1%" -Action %ACT%
echo.
echo Termino. Presiona una tecla para volver al menu...
pause >nul
goto menu
