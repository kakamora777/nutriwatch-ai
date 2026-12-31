@echo off
setlocal
cd /d "%~dp0"
title NutriWatch AI - Local Lab
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\start-windows.ps1"
if errorlevel 1 (
  echo.
  echo NutriWatch could not start. Read the error message above.
  pause
)
endlocal
