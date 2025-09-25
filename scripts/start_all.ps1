Param(
  [switch]$WithAI,
  [switch]$SkipGit,
  [string]$EmulatorId = "pixpal"
)

$ErrorActionPreference = "Stop"
Set-StrictMode -Version Latest
$global:skipPull = $false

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
  else {
    Write-Info "Skipped git pull due to local changes."
  }
}

Write-Info "Ensuring Docker is available..."
try { docker info | Out-Null } catch { Write-Err "Docker is not running. Start Docker Desktop."; exit 1 }

docker compose down --remove-orphans | Out-Null
Write-Info "Starting backend/docker compose stack..."
docker compose up -d --build

Write-Info "Waiting for backend health..."
$backendHealthy = $false
for ($i = 0; $i -lt 30; $i++) {
  try {
    $resp = Invoke-WebRequest -Uri "http://localhost:8000/health" -UseBasicParsing -TimeoutSec 5
    if ($resp.StatusCode -eq 200) {
      Write-Info "Backend healthy."
      $backendHealthy = $true
      break
    }
  } catch {}
  Start-Sleep -Seconds 2
}
if (-not $backendHealthy) {
  Write-Warn "Backend health check timed out."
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

function Get-AndroidDeviceId {
  param([switch]$Quiet)
  $devices = @()
  try {
    $jsonOutput = flutter devices --machine
    if ($jsonOutput) {
      $devices = ($jsonOutput -join "") | ConvertFrom-Json
    }
  } catch {
    if (-not $Quiet) {
      Write-Warn "flutter devices --machine komutu hata verdi: $_"
    }
    return ""
  }
  foreach ($device in $devices) {
    if ($device.platform -like "android*" -and $device.id) {
      return $device.id
    }
  }
  return ""
}

function Detect-EmulatorId {
  param([string]$Preferred)
  if (-not [string]::IsNullOrWhiteSpace($Preferred)) { return $Preferred }
  $ids = @()
  try {
    $emuOutput = flutter emulators
    foreach ($line in $emuOutput) {
      $parts = ($line.Trim() -split '\s+')
      if ($parts.Length -ge 4 -and $parts[-1] -like 'android*') {
        $ids += $parts[0]
      }
    }
  } catch {}
  if ($ids.Count -gt 0) { return $ids[0] }
  return ""
}

function Wait-ForDevice {
  $start = Get-Date
  $lastLog = (Get-Date).AddSeconds(-999)
  while ((Get-Date) - $start -lt [TimeSpan]::FromSeconds(180)) {
    $deviceId = Get-AndroidDeviceId -Quiet
    if (-not [string]::IsNullOrWhiteSpace($deviceId)) {
      return $deviceId
    }
    if ((Get-Date) - $lastLog -gt [TimeSpan]::FromSeconds(10)) {
      Write-Info "Waiting for Android device..."
      $lastLog = Get-Date
    }
    Start-Sleep -Seconds 2
  }
  Write-Warn "Android cihaz 180 saniye içinde hazır olmadı. Lütfen Android Studio'dan emülatörü manuel başlatıp tekrar deneyin."
  return ""
}

$deviceId = Get-AndroidDeviceId
if (-not [string]::IsNullOrWhiteSpace($deviceId)) {
  Write-Info "Zaten çalışan Android cihaz bulundu ('$deviceId'); emülatör başlatma adımı atlanıyor."
} else {
  $emulator = Detect-EmulatorId -Preferred $EmulatorId
  if ([string]::IsNullOrWhiteSpace($emulator)) {
    Write-Warn "No Android emulator detected; please launch one manually."
    return
  }

  Write-Info "Launching emulator '$emulator'..."
  try {
    flutter emulators --launch $emulator | Out-Null
    if ($LASTEXITCODE -ne 0) {
      throw "flutter emulators exited with code $LASTEXITCODE"
    }
  }
  catch {
    Write-Warn "Emulator launch command reported an issue: $_. Manuel olarak Android Studio'dan başlatabilirsiniz."
  }
  Start-Sleep -Seconds 8

  $deviceId = Wait-ForDevice
  if ([string]::IsNullOrWhiteSpace($deviceId)) {
    Write-Warn "Android device not ready; skipping Flutter run."
    return
  }
}

Write-Info "Running Flutter app on '$deviceId'..."
Push-Location mobile
flutter pub get | Out-Null
flutter run -d $deviceId
Pop-Location
