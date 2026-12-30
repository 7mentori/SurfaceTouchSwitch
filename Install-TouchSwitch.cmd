@echo off
setlocal
set "PS=%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe"
set "SCRIPT=%~dp0Install-TouchSwitch.ps1"
if not exist "%SCRIPT%" (
  echo ERROR: Cannot find Install-TouchSwitch.ps1.
  pause
  exit /b 1
)
"%PS%" -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%SCRIPT%"
set "RC=%ERRORLEVEL%"
if not "%RC%"=="0" (
  echo.
  echo Installation failed. Exit code: %RC%
  pause
  exit /b %RC%
)
endlocal
