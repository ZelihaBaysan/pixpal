$ErrorActionPreference = "Stop"
Set-StrictMode -Version Latest

function Write-Info($msg) { Write-Host "[INFO] $msg" -ForegroundColor Cyan }

Set-Location (Split-Path -Parent $PSScriptRoot)

Write-Info "Stopping AI services..."
docker compose -f ai/docker-compose.ai.yml down

Write-Info "Stopping core services..."
docker compose down

Write-Info "Done."


