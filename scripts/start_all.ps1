Param(
  [switch]$WithAI,
  [switch]$SkipGit,
  [string]$EmulatorId = ""
)

$ErrorActionPreference = "Stop"
Set-StrictMode -Version Latest

function Write-Info($msg) { Write-Host "[INFO] $msg" -ForegroundColor Cyan }
function Write-Warn($msg) { Write-Host "[WARN] $msg" -ForegroundColor Yellow }
function Write-Err($msg) { Write-Host "[ERROR] $msg" -ForegroundColor Red }

$root = Split-Path -Parent $PSScriptRoot
Set-Location $root

if (-not $SkipGit) {
  Write-Info "Pulling latest git changes..."
  git status --short | Out-String | ForEach-Object {
    if ($_ -match '^\s*[MAD]') {
      Write-Warn "Working tree has changes; skipping git pull."
      $global:skipPull = $true
    }
  }
  if (-not $global:skipPull) {
    git pull | Out-Null
  }
}

Write-Info "Ensuring Docker is available..."
try { docker info | Out-Null } catch { Write-Err "Docker is not running. Start Docker Desktop."; exit 1 }

docker compose down --remove-orphans | Out-Null
Write-Info "Starting backend/docker compose stack..."
docker compose up -d --build

Write-Info "Waiting for backend health..."
for ($i = 0; $i -lt 30; $i++) {
  try {
    $resp = Invoke-WebRequest -Uri "http://localhost:8000/health" -UseBasicParsing -TimeoutSec 5
    if ($resp.StatusCode -eq 200) { Write-Info "Backend healthy."; break }
  } catch {}
  Start-Sleep -Seconds 2
  if ($i -eq 29) { Write-Warn "Backend health check timed out." }
}

if ($WithAI) {
  Write-Info "Rebuilding AI services..."
  Push-Location ai
  docker compose -f docker-compose.ai.yml down --remove-orphans | Out-Null
  docker compose -f docker-compose.ai.yml up -d --build
  Pop-Location
}

$flutterCmd = Get-Command flutter -ErrorAction SilentlyContinue
if (-not $flutterCmd) {
  Write-Warn "Flutter CLI not found; skipping mobile launch."
  return
}

function Detect-EmulatorId {
  param([string]$Preferred)
  if (-not [string]::IsNullOrWhiteSpace($Preferred)) { return $Preferred }
  $ids = @()
  try {
    $emuOutput = flutter emulators
    foreach ($line in $emuOutput) {
      if ($line -match '^\s*([A-Za-z0-9._-]+)\s+•\s+.*android') {
        $ids += $matches[1]
      }
    }
  } catch {}
  if ($ids.Count -gt 0) { return $ids[0] }
  return ""
}

$emulator = Detect-EmulatorId -Preferred $EmulatorId
if ([string]::IsNullOrWhiteSpace($emulator)) {
  Write-Warn "No Android emulator detected; please launch one manually."
  return
}

Write-Info "Launching emulator '$emulator'..."
flutter emulators --launch $emulator | Out-Null
Start-Sleep -Seconds 8

function Wait-ForDevice {
  $start = Get-Date
  $lastLog = Get-Date -Seconds -999
  while ((Get-Date) - $start -lt [TimeSpan]::FromSeconds(180)) {
    $out = flutter devices
    foreach ($line in $out) {
      if ($line -match '^\s*([A-Za-z0-9._-]+)\s+•\s+.*android') {
        return $matches[1]
      }
    }
    if ((Get-Date) - $lastLog -gt [TimeSpan]::FromSeconds(10)) {
      Write-Info "Waiting for Android device..."
      $lastLog = Get-Date
    }
    Start-Sleep -Seconds 2
  }
  return ""
}

$deviceId = Wait-ForDevice
if ([string]::IsNullOrWhiteSpace($deviceId)) {
  Write-Warn "Android device not ready; skipping Flutter run."
  return
}

Write-Info "Running Flutter app on '$deviceId'..."
Push-Location mobile
flutter pub get | Out-Null
flutter run -d $deviceId
Pop-Location
