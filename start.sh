#!/bin/bash

# PixPal Hızlı Başlangıç Script'i
echo "🚀 PixPal Projesini Başlatıyor..."

# Renk kodları
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Fonksiyonlar
print_status() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Docker kontrolü
check_docker() {
    if ! command -v docker &> /dev/null; then
        print_error "Docker bulunamadı. Lütfen Docker'ı yükleyin."
        exit 1
    fi
    
    if ! command -v docker-compose &> /dev/null; then
        print_error "Docker Compose bulunamadı. Lütfen Docker Compose'u yükleyin."
        exit 1
    fi
    
    print_success "Docker ve Docker Compose hazır"
}

# Servis kontrolü
check_service() {
    local url=$1
    local name=$2
    local max_attempts=30
    local attempt=1
    
    print_status "$name servisini kontrol ediyor..."
    
    while [ $attempt -le $max_attempts ]; do
        if curl -s "$url" > /dev/null 2>&1; then
            print_success "$name servisi hazır!"
            return 0
        fi
        
        echo -n "."
        sleep 2
        ((attempt++))
    done
    
    print_error "$name servisi başlatılamadı"
    return 1
}

# Ana dizine geç
cd "$(dirname "$0")"

print_status "PixPal projesi başlatılıyor..."

# 1. Docker kontrolü
check_docker

# 2. Network oluştur
print_status "Docker network oluşturuluyor..."
docker network create pixpal-network 2>/dev/null || true

# 3. Ana servisleri başlat
print_status "Ana servisleri başlatıyor..."
docker-compose up -d

# 4. AI servislerini başlat
print_status "AI servislerini başlatıyor..."
cd ai
docker-compose -f docker-compose.ai.yml up -d
cd ..

# 5. Servisleri kontrol et
print_status "Servislerin hazır olmasını bekliyor..."

check_service "http://localhost:8000/health" "Backend API"
check_service "http://localhost:8001/health" "Chatbot AI"
check_service "http://localhost:8002/health" "Avatar AI"
check_service "http://localhost:8003/health" "Pixel AI"

# 6. Durum raporu
echo ""
print_success "🎉 Tüm servisler başarıyla başlatıldı!"
echo ""
echo "📱 Servis URL'leri:"
echo "   Backend API:    http://localhost:8000"
echo "   API Docs:       http://localhost:8000/docs"
echo "   Chatbot AI:     http://localhost:8001"
echo "   Avatar AI:      http://localhost:8002"
echo "   Pixel AI:       http://localhost:8003"
echo "   MinIO Console:  http://localhost:9001"
echo ""
echo "📱 Mobile App için:"
echo "   cd mobile"
echo "   flutter pub get"
echo "   flutter run"
echo ""
echo "🔧 Demo Hesap:"
echo "   Email: demo@example.com"
echo "   Şifre: demo123"
echo ""
print_warning "Mobile app'i başlatmak için yukarıdaki komutları çalıştırın."

# Servis durumlarını göster
echo ""
print_status "Docker container durumları:"
docker-compose ps
echo ""
cd ai && docker-compose -f docker-compose.ai.yml ps
cd ..
