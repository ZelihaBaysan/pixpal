@echo off
echo ========================================
echo    PixPal - Mobil Uygulama Başlatma
echo ========================================
echo.
echo En kapsamlı mobil deneyim başlatılıyor...
echo.

REM Ana dizine git
cd /d "%~dp0"

echo [1/5] Docker servisleri başlatılıyor...
docker-compose up -d
if %errorlevel% neq 0 (
    echo HATA: Docker servisleri başlatılamadı!
    echo Docker Desktop'un çalıştığından emin olun.
    pause
    exit /b 1
)

echo [2/5] AI servisleri başlatılıyor...
cd ai
docker-compose -f docker-compose.ai.yml up -d
if %errorlevel% neq 0 (
    echo HATA: AI servisleri başlatılamadı!
    pause
    exit /b 1
)
cd ..

echo [3/5] Backend API başlatılıyor...
cd backend
start "PixPal Backend" cmd /k "python main.py"
cd ..

echo [4/5] Android emülatörü başlatılıyor...
flutter emulators --launch Medium_Phone_API_36.1
echo Emülatör başlatılıyor, lütfen bekleyin...
timeout 20

echo [5/5] Flutter uygulaması Android'de başlatılıyor...
cd mobile
flutter run

echo.
echo ========================================
echo    Mobil Uygulama Başlatıldı!
echo ========================================
echo.
echo Servisler:
echo - Backend API: http://localhost:8000
echo - API Docs: http://localhost:8000/docs
echo - Chatbot AI: http://localhost:8001
echo - Avatar AI: http://localhost:8002
echo - Pixel AI: http://localhost:8003
echo - MinIO: http://localhost:9001
echo - Flutter App: Android emülatöründe çalışıyor
echo.
echo Hesap oluşturmak için uygulamada kayıt olun
echo.
echo Servisleri durdurmak için 'stop_mobile.bat' dosyasını çalıştırın.
echo.
pause
