@echo off
setlocal EnableDelayedExpansion

REM ---------------------------------------------------------------------------
REM  PixPal shutdown helper
REM  Stops AI + core services started via start_all.bat / start_all.ps1
REM ---------------------------------------------------------------------------

set "SCRIPT_DIR=%~dp0"
set "PS_SCRIPT=%SCRIPT_DIR%scripts\stop_all.ps1"

if not exist "%PS_SCRIPT%" (
  echo [ERROR] stop_all.ps1 not found at "%PS_SCRIPT%"
  call :maybePause 1
  exit /b 1
)

set "POWERSHELL_EXE="
where /q pwsh.exe
if %ERRORLEVEL%==0 (
  set "POWERSHELL_EXE=pwsh"
) else (
  set "POWERSHELL_EXE=powershell"
)

set "PS_COMMAND=-File \"%PS_SCRIPT%\" %*"
"%POWERSHELL_EXE%" -NoLogo -NoProfile -ExecutionPolicy Bypass %PS_COMMAND%
set "EXITCODE=%ERRORLEVEL%"

if NOT "%EXITCODE%"=="0" (
  echo.
  echo [ERROR] PixPal shutdown encountered issues (exit code %EXITCODE%).
  call :maybePause %EXITCODE%
  exit /b %EXITCODE%
)

echo [INFO] PixPal services stopped.
call :maybePause 0
exit /b 0

:maybePause
set "CODE=%~1"
if "%PIXPAL_NO_PAUSE%"=="1" exit /b %CODE%
if %CODE% neq 0 (
  echo Press any key to close this window...
  pause >nul
)
exit /b %CODE%


