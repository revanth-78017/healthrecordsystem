# Healthcare Application Startup Script
# This script starts the complete application stack

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Healthcare Records Management System" -ForegroundColor Cyan
Write-Host "Starting Full Stack Application..." -ForegroundColor Cyan
Write-Host "========================================`n" -ForegroundColor Cyan

# Check if Docker is running
Write-Host "[1/5] Checking Docker status..." -ForegroundColor Yellow
try {
    docker info | Out-Null
    Write-Host "✓ Docker is running`n" -ForegroundColor Green
} catch {
    Write-Host "✗ Docker is not running!" -ForegroundColor Red
    Write-Host "Please start Docker Desktop and try again.`n" -ForegroundColor Red
    exit 1
}

# Stop any existing containers
Write-Host "[2/5] Stopping existing containers..." -ForegroundColor Yellow
docker compose down 2>$null
Write-Host "✓ Cleaned up existing containers`n" -ForegroundColor Green

# Build and start services
Write-Host "[3/5] Building Docker images (this may take 5-10 minutes on first run)..." -ForegroundColor Yellow
Write-Host "Building backend (Spring Boot + Maven)..." -ForegroundColor Gray
Write-Host "Building frontend (React + Vite + Nginx)..." -ForegroundColor Gray
docker compose up -d --build

if ($LASTEXITCODE -eq 0) {
    Write-Host "✓ Services started successfully`n" -ForegroundColor Green
} else {
    Write-Host "✗ Failed to start services`n" -ForegroundColor Red
    exit 1
}

# Wait for services to be healthy
Write-Host "[4/5] Waiting for services to be healthy..." -ForegroundColor Yellow
Write-Host "This may take 30-60 seconds...`n" -ForegroundColor Gray

Start-Sleep -Seconds 10

# Check service status
Write-Host "[5/5] Checking service status..." -ForegroundColor Yellow
docker compose ps

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "Application Status" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

# Get container status
$postgres = docker ps --filter "name=healthcare-postgres" --format "{{.Status}}"
$backend = docker ps --filter "name=healthcare-backend" --format "{{.Status}}"
$frontend = docker ps --filter "name=healthcare-frontend" --format "{{.Status}}"

if ($postgres) {
    Write-Host "✓ PostgreSQL: $postgres" -ForegroundColor Green
} else {
    Write-Host "✗ PostgreSQL: Not running" -ForegroundColor Red
}

if ($backend) {
    Write-Host "✓ Backend: $backend" -ForegroundColor Green
} else {
    Write-Host "✗ Backend: Not running" -ForegroundColor Red
}

if ($frontend) {
    Write-Host "✓ Frontend: $frontend" -ForegroundColor Green
} else {
    Write-Host "✗ Frontend: Not running" -ForegroundColor Red
}

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "Access Your Application" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Frontend:  http://localhost" -ForegroundColor Green
Write-Host "Backend:   http://localhost:8080" -ForegroundColor Green
Write-Host "API Docs:  http://localhost:8080/swagger-ui/index.html" -ForegroundColor Green
Write-Host "Database:  localhost:5432 (healthuser/healthpass123)" -ForegroundColor Green

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "Default Login Credentials" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Admin:   admin@health.com / admin123" -ForegroundColor Yellow
Write-Host "Doctor:  doctor@health.com / doctor123" -ForegroundColor Yellow
Write-Host "Patient: patient@health.com / patient123" -ForegroundColor Yellow

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "Useful Commands" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "View logs:        docker compose logs -f" -ForegroundColor Gray
Write-Host "Stop services:    docker compose down" -ForegroundColor Gray
Write-Host "Restart services: docker compose restart" -ForegroundColor Gray
Write-Host "View status:      docker compose ps" -ForegroundColor Gray

Write-Host "`n✓ Application started successfully!" -ForegroundColor Green
Write-Host "Opening browser in 5 seconds...`n" -ForegroundColor Cyan

Start-Sleep -Seconds 5
Start-Process "http://localhost"
