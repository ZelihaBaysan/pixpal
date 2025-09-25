@echo off
setlocal EnableDelayedExpansion

set "SCRIPT_DIR=%~dp0"
set "PS_SCRIPT=%SCRIPT_DIR%scripts\start_all.ps1"

if not exist "%PS_SCRIPT%" (
  echo [ERROR] PowerShell script not found: "%PS_SCRIPT%"
  exit /b 1
)

where /q pwsh.exe
if %ERRORLEVEL%==0 (
  set "POWERSHELL_EXE=pwsh"
) else (
  set "POWERSHELL_EXE=powershell"
)

"%POWERSHELL_EXE%" -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%PS_SCRIPT%" %*
set "EXITCODE=%ERRORLEVEL%"
exit /b %EXITCODE%
