@echo off
echo ========================================
echo    PixPal - Mobil Servisleri Durdurma
echo ========================================
echo.
echo Durduruluyor...
echo.

REM Ana dizine git
cd /d "%~dp0"

echo [1/3] Flutter uygulaması durduruluyor...
taskkill /f /im flutter.exe 2>nul
taskkill /f /im dart.exe 2>nul

echo [2/3] Backend API durduruluyor...
taskkill /f /im python.exe 2>nul

echo [3/3] Docker servisleri durduruluyor...
docker-compose down
cd ai
docker-compose -f docker-compose.ai.yml down
cd ..

echo.
echo ========================================
echo    Tüm mobil servisler durduruldu!
echo ========================================
echo.
pause
