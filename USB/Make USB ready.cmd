@echo off
cd /d "%~dp0"
powershell -NoProfile -ExecutionPolicy Bypass -File "make-usb.ps1"
echo.
pause
