@echo off
setlocal
set "PS=%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe"
set "SCRIPT=%~dp0TouchSwitch.ps1"
set "PREFLIGHT=%~dp0Preflight.ps1"
set "LOGDIR=%LOCALAPPDATA%\SurfaceTouchSwitch"
set "LOG=%LOGDIR%\startup.log"

if not exist "%LOGDIR%" mkdir "%LOGDIR%" >nul 2>&1
echo [%date% %time%] Launcher started>"%LOG%"

echo Surface Touch Switch - startup diagnostics
echo Log: "%LOG%"
echo.

if not exist "%SCRIPT%" (
  echo ERROR: Cannot find TouchSwitch.ps1.
  pause
  exit /b 1
)
if not exist "%PREFLIGHT%" (
  echo ERROR: Cannot find Preflight.ps1.
  pause
  exit /b 1
)

"%PS%" -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%PREFLIGHT%" "%SCRIPT%"
set "RC=%ERRORLEVEL%"
if not "%RC%"=="0" (
  echo.
  echo Startup preflight FAILED. Exit code: %RC%
  echo Please send the error shown above and startup.log.
  pause
  exit /b %RC%
)

echo.
echo Starting the tray application. If UAC appears, choose Yes.
start "" "%PS%" -NoLogo -NoProfile -STA -ExecutionPolicy Bypass -WindowStyle Hidden -File "%SCRIPT%"
endlocal
