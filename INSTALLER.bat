@echo off
title GTA VI Coop - Installation
if not exist "%~dp0fichiers\installer.ps1" (
  echo.
  echo  STOP : il faut d'abord EXTRAIRE le zip.
  echo  Clic droit sur le zip, puis "Extraire tout", puis relance INSTALLER.
  echo.
  pause
  exit /b 1
)
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0fichiers\installer.ps1" %*
