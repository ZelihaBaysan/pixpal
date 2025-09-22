@echo off
setlocal

REM Stop all services (AI + core)
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\stop_all.ps1"

exit /b %errorlevel%


