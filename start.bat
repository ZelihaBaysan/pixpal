@echo off
setlocal enabledelayedexpansion

REM PixPal Hızlı Başlangıç Script'i (Windows)
echo 🚀 PixPal Projesini Başlatıyor...

REM Docker kontrolü
docker --version >nul 2>&1
if errorlevel 1 (
    echo [ERROR] Docker bulunamadı. Lütfen Docker Desktop'ı yükleyin.
    pause
    exit /b 1
)

docker-compose --version >nul 2>&1
if errorlevel 1 (
    echo [ERROR] Docker Compose bulunamadı. Lütfen Docker Desktop'ı yükleyin.
    pause
    exit /b 1
)

echo [SUCCESS] Docker ve Docker Compose hazır

REM Network oluştur
echo [INFO] Docker network oluşturuluyor...
docker network create pixpal-network 2>nul

REM Ana servisleri başlat
echo [INFO] Ana servisleri başlatıyor...
docker-compose up -d

REM AI servislerini başlat
echo [INFO] AI servislerini başlatıyor...
cd ai
docker-compose -f docker-compose.ai.yml up -d
cd ..

REM Servisleri kontrol et
echo [INFO] Servislerin hazır olmasını bekliyor...
timeout /t 10 /nobreak >nul

REM Health check fonksiyonu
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
        echo [WARNING] %name% servisi henüz hazır değil, devam ediliyor...
        goto :eof
    )
) else (
    echo [SUCCESS] %name% servisi hazır!
    goto :eof
)

REM Servis kontrolleri
call :check_service "http://localhost:8000/health" "Backend API"
call :check_service "http://localhost:8001/health" "Chatbot AI"
call :check_service "http://localhost:8002/health" "Avatar AI"
call :check_service "http://localhost:8003/health" "Pixel AI"

echo.
echo [SUCCESS] 🎉 Tüm servisler başarıyla başlatıldı!
echo.
echo 📱 Servis URL'leri:
echo    Backend API:    http://localhost:8000
echo    API Docs:       http://localhost:8000/docs
echo    Chatbot AI:     http://localhost:8001
echo    Avatar AI:      http://localhost:8002
echo    Pixel AI:       http://localhost:8003
echo    MinIO Console:  http://localhost:9001
echo.
echo 📱 Mobile App için:
echo    cd mobile
echo    flutter pub get
echo    flutter run
echo.
echo 🔧 Demo Hesap:
echo    Email: demo@example.com
echo    Şifre: demo123
echo.
echo [INFO] Docker container durumları:
docker-compose ps
echo.
cd ai
docker-compose -f docker-compose.ai.yml ps
cd ..

echo.
echo [INFO] Mobile app'i başlatmak için yukarıdaki komutları çalıştırın.
pause
