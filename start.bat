@echo off
setlocal enabledelayedexpansion
chcp 65001 >nul

REM PixPal Quick Start Script (Windows)
echo 🚀 Starting PixPal Project...

REM Docker check
docker --version >nul 2>&1
if errorlevel 1 (
    echo [ERROR] Docker not found. Please install Docker Desktop.
    pause
    exit /b 1
)

docker-compose --version >nul 2>&1
if errorlevel 1 (
    echo [ERROR] Docker Compose not found. Please install Docker Desktop.
    pause
    exit /b 1
)

echo [SUCCESS] Docker and Docker Compose ready

REM Create network
echo [INFO] Creating Docker network...
docker network create pixpal-network 2>nul

REM Start main services
echo [INFO] Starting main services...
docker-compose up -d

REM Start AI services
echo [INFO] Starting AI services...
cd ai
docker-compose -f docker-compose.ai.yml up -d
cd ..

REM Check services
echo [INFO] Waiting for services to be ready...
timeout /t 10 /nobreak >nul

REM Health check function
:check_service
set url=%1
set name=%2
set attempts=0
set max_attempts=15

:check_loop
set /a attempts+=1
curl -s %url% >nul 2>&1
if errorlevel 1 (
    if %attempts% lss %max_attempts% (
        echo.
        timeout /t 2 /nobreak >nul
        goto check_loop
    ) else (
        echo [WARNING] %name% service not ready yet, continuing...
        goto :eof
    )
) else (
    echo [SUCCESS] %name% service ready!
    goto :eof
)

REM Service checks
call :check_service "http://localhost:8000/health" "Backend API"
call :check_service "http://localhost:8001/health" "Chatbot AI"
call :check_service "http://localhost:8002/health" "Avatar AI"
call :check_service "http://localhost:8003/health" "Pixel AI"

echo.
echo [SUCCESS] 🎉 All services started successfully!
echo.
echo 📱 Service URLs:
echo    Backend API:    http://localhost:8000
echo    API Docs:       http://localhost:8000/docs
echo    Chatbot AI:     http://localhost:8001
echo    Avatar AI:      http://localhost:8002
echo    Pixel AI:       http://localhost:8003
echo    MinIO Console:  http://localhost:9001
echo.
echo 📱 For Mobile App:
echo    cd mobile
echo    flutter pub get
echo    flutter run
echo.
echo 🔧 Demo Account:
echo    Email: demo@example.com
echo    Password: demo123
echo.
echo [INFO] Docker container status:
docker-compose ps
echo.
cd ai
docker-compose -f docker-compose.ai.yml ps
cd ..

echo.
echo [INFO] Run the above commands to start the mobile app.
pause
