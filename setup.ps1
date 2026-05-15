# =====================================================
# Hermes Docker Setup Script (Windows PowerShell)
# Run: powershell -ExecutionPolicy Bypass -File setup.ps1
# =====================================================

$ErrorActionPreference = "Stop"

Write-Host "=== Hermes Docker Setup ===" -ForegroundColor Cyan

# 1. Check Docker
Write-Host "[1/5] Checking Docker..." -ForegroundColor Yellow
try {
    docker --version | Out-Null
    docker info 2>&1 | Out-Null
    if ($LASTEXITCODE -ne 0) { throw "Docker not running" }
    Write-Host "  Docker is running" -ForegroundColor Green
} catch {
    Write-Host "  ERROR: Docker not installed or not running." -ForegroundColor Red
    Write-Host "  Install Docker Desktop: https://www.docker.com/products/docker-desktop" -ForegroundColor Red
    exit 1
}

# 2. Generate secret key if default
Write-Host "[2/5] Generating secret key..." -ForegroundColor Yellow
$envFile = ".env"
$content = Get-Content $envFile -Raw
if ($content -match "replace_with_random_string") {
    $bytes = New-Object byte[] 32
    [System.Security.Cryptography.RandomNumberGenerator]::Create().GetBytes($bytes)
    $key = [Convert]::ToBase64String($bytes)
    $content = $content -replace "replace_with_random_string_min_32_chars_xxxxxxxx", $key
    Set-Content $envFile $content -NoNewline
    Write-Host "  Secret key generated" -ForegroundColor Green
}

# 3. Pull images
Write-Host "[3/5] Pulling Docker images..." -ForegroundColor Yellow
docker compose pull

# 4. Start stack
Write-Host "[4/5] Starting stack..." -ForegroundColor Yellow
docker compose up -d

# 5. Pull Hermes model (this takes 5-30 min depending on bandwidth)
Write-Host "[5/5] Pulling Hermes 3 model (this may take a while)..." -ForegroundColor Yellow
docker exec hermes-ollama ollama pull hermes3:latest

Write-Host ""
Write-Host "=== Setup Complete ===" -ForegroundColor Green
Write-Host "Open WebUI:    http://localhost:3000" -ForegroundColor Cyan
Write-Host "Ollama API:    http://localhost:11434" -ForegroundColor Cyan
Write-Host ""
Write-Host "Manage stack:" -ForegroundColor Yellow
Write-Host "  Stop:     docker compose down"
Write-Host "  Logs:     docker compose logs -f"
Write-Host "  Update:   docker compose pull && docker compose up -d"
Write-Host "  Upgrade Hermes: docker exec hermes-ollama ollama pull hermes3:latest"
