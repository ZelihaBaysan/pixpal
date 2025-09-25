@echo off
setlocal EnableDelayedExpansion

REM ---------------------------------------------------------------------------
REM  PixPal bootstrapper
REM  Starts Docker services (core + optional AI) and optionally launches mobile
REM ---------------------------------------------------------------------------

set "SCRIPT_DIR=%~dp0"
set "PS_SCRIPT=%SCRIPT_DIR%scripts\start_all.ps1"

if not exist "%PS_SCRIPT%" (
  echo [ERROR] start_all.ps1 not found at "%PS_SCRIPT%"
  call :maybePause 1
  exit /b 1
)

REM Prefer PowerShell Core if available
set "POWERSHELL_EXE="
where /q pwsh.exe
if %ERRORLEVEL%==0 (
  set "POWERSHELL_EXE=pwsh"
) else (
  set "POWERSHELL_EXE=powershell"
)

set "RUN_AI=$true"
set "PS_ARGS="
set "EMULATOR_ARG="
set "NO_EMULATOR_SWITCH="
set "NO_MOBILE_SWITCH="

:parse
if "%~1"=="" goto build_cmd

if /I "%~1"=="--no-ai" (
  set "RUN_AI=$false"
) else if /I "%~1"=="--ai" (
  set "RUN_AI=$true"
) else if /I "%~1"=="--no-emulator" (
  set "NO_EMULATOR_SWITCH= -NoEmulator"
) else if /I "%~1"=="--no-mobile" (
  set "NO_MOBILE_SWITCH= -NoMobileRun"
) else if /I "%~1"=="--emulator" (
  shift
  if "%~1"=="" (
    echo [ERROR] --emulator requires an emulator identifier.
    call :maybePause 1
    exit /b 1
  )
  set "EMULATOR_ARG= -EmulatorId \"%~1\""
) else (
  set "PS_ARGS=!PS_ARGS! \"%~1\""
)
shift
goto parse

:build_cmd
set "PS_COMMAND=%NO_EMULATOR_SWITCH%%NO_MOBILE_SWITCH%%EMULATOR_ARG% -WithAI:%RUN_AI% %PS_ARGS%"

"%POWERSHELL_EXE%" -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%PS_SCRIPT%" %PS_COMMAND%
set "EXITCODE=%ERRORLEVEL%"

if NOT "%EXITCODE%"=="0" (
  echo.
  echo [ERROR] PixPal startup failed (exit code %EXITCODE%).
  call :maybePause %EXITCODE%
  exit /b %EXITCODE%
)

echo [INFO] PixPal stack started successfully.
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


