@echo off
cd /d "%~dp0"
powershell -NoProfile -ExecutionPolicy Bypass -File "files\undo.ps1"
echo.
pause
