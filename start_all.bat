@echo off
setlocal

REM Start all services (core + AI) and attempt to launch emulator + Flutter app
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\start_all.ps1" -WithAI

exit /b %errorlevel%


