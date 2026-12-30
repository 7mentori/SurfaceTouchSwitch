@echo off
setlocal
set "PS=%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe"
set "SCRIPT=%~dp0Uninstall-TouchSwitch.ps1"

if not exist "%SCRIPT%" (
  echo ERROR: Cannot find Uninstall-TouchSwitch.ps1.
  echo Please run this file from the extracted Surface Touch Switch folder.
  pause
  exit /b 1
)

"%PS%" -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%SCRIPT%"
set "RC=%ERRORLEVEL%"
if not "%RC%"=="0" (
  echo.
  echo Uninstall failed. Exit code: %RC%
  pause
  exit /b %RC%
)
endlocal
