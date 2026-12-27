@echo off
cd /d "%~dp0"
if not exist "files\install.ps1" (
  echo.
  echo   Files are missing. Right-click the ZIP, choose "Extract All",
  echo   then run Install.cmd from the new folder.
  echo.
  pause
  exit /b 1
)
powershell -NoProfile -ExecutionPolicy Bypass -File "files\install.ps1"
echo.
pause
