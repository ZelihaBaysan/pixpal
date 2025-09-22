#!/bin/bash

# PixPal Quick Start Script
echo "🚀 Starting PixPal Project..."

# Color codes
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

# Docker check
check_docker() {
    if ! command -v docker &> /dev/null; then
        print_error "Docker not found. Please install Docker."
        exit 1
    fi
    
    if ! command -v docker-compose &> /dev/null; then
        print_error "Docker Compose not found. Please install Docker Compose."
        exit 1
    fi
    
    print_success "Docker and Docker Compose ready"
}

# Service check
check_service() {
    local url=$1
    local name=$2
    local max_attempts=30
    local attempt=1
    
    print_status "Checking $name service..."
    
    while [ $attempt -le $max_attempts ]; do
        if curl -s "$url" > /dev/null 2>&1; then
            print_success "$name service ready!"
            return 0
        fi
        
        echo -n "."
        sleep 2
        ((attempt++))
    done
    
    print_error "$name service failed to start"
    return 1
}

# Go to main directory
cd "$(dirname "$0")"

print_status "Starting PixPal project..."

# 1. Docker check
check_docker

# 2. Create network
print_status "Creating Docker network..."
docker network create pixpal-network 2>/dev/null || true

# 3. Start main services
print_status "Starting main services..."
docker-compose up -d

# 4. Start AI services
print_status "Starting AI services..."
cd ai
docker-compose -f docker-compose.ai.yml up -d
cd ..

# 5. Check services
print_status "Waiting for services to be ready..."

check_service "http://localhost:8000/health" "Backend API"
check_service "http://localhost:8001/health" "Chatbot AI"
check_service "http://localhost:8002/health" "Avatar AI"
check_service "http://localhost:8003/health" "Pixel AI"

# 6. Status report
echo ""
print_success "🎉 All services started successfully!"
echo ""
echo "📱 Service URLs:"
echo "   Backend API:    http://localhost:8000"
echo "   API Docs:       http://localhost:8000/docs"
echo "   Chatbot AI:     http://localhost:8001"
echo "   Avatar AI:      http://localhost:8002"
echo "   Pixel AI:       http://localhost:8003"
echo "   MinIO Console:  http://localhost:9001"
echo ""
echo "📱 For Mobile App:"
echo "   cd mobile"
echo "   flutter pub get"
echo "   flutter run"
echo ""
echo "🔧 Demo Account:"
echo "   Email: demo@example.com"
echo "   Password: demo123"
echo ""
print_warning "Run the above commands to start the mobile app."

# Show service status
echo ""
print_status "Docker container status:"
docker-compose ps
echo ""
cd ai && docker-compose -f docker-compose.ai.yml ps
cd ..
