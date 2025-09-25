Param(
  [string]$EmulatorId = "",
  [switch]$NoEmulator,
  [switch]$NoMobileRun,
  [bool]$WithAI = $false
)

$ErrorActionPreference = "Stop"
Set-StrictMode -Version Latest

function Write-Info($msg) { Write-Host "[INFO] $msg" -ForegroundColor Cyan }
function Write-Warn($msg) { Write-Host "[WARN] $msg" -ForegroundColor Yellow }
function Write-Err($msg) { Write-Host "[ERROR] $msg" -ForegroundColor Red }

$root = Split-Path -Parent $PSScriptRoot
Set-Location $root

function Ensure-DockerNetwork {
  $net = "pixpal-network"
  try {
    docker network inspect $net | Out-Null
    Write-Info "Docker network '$net' exists."
  } catch {
    Write-Info "Creating docker network '$net'..."
    docker network create $net | Out-Null
  }
}

function Start-ComposeStacks {
  Write-Info "Starting core services (DB/Redis/MinIO/backend)..."
  docker compose up -d --build
  if ($WithAI) {
    Write-Info "Starting AI services (chatbot/avatar/pixel)..."
    docker compose -f ai/docker-compose.ai.yml up -d --build
  } else {
    Write-Info "Skipping AI services. Use -WithAI:$true to start them."
  }
}

function Wait-Health($Url, $Name, [int]$Retries = 30) {
  for ($i = 1; $i -le $Retries; $i++) {
    try {
      $resp = Invoke-WebRequest -Uri $Url -UseBasicParsing -TimeoutSec 5
      if ($resp.StatusCode -eq 200) { Write-Info "$Name healthy"; return }
    } catch {}
    Start-Sleep -Seconds 2
  }
  Write-Warn "$Name did not report healthy in time ($Url)"
}

function Launch-Emulator {
  param([string]$Id)
  if ($Id -ne "") {
    Write-Info "Launching emulator '$Id'..."
    flutter emulators --launch $Id | Out-Null
    Start-Sleep -Seconds 8
    return $Id
  }
  try {
    $ems = flutter emulators --machine | ConvertFrom-Json
    if ($ems -and $ems.Count -gt 0) {
      $first = $ems[0].id
      Write-Info "Launching emulator '$first'..."
      flutter emulators --launch $first | Out-Null
      Start-Sleep -Seconds 8
      return $first
    }
  } catch {}
  Write-Warn "No emulator found via Flutter. Please create one in Android Studio and re-run with -EmulatorId."
  return ""
}

function Get-AdbAndroidDeviceId {
  try {
    $out = & adb devices
    foreach ($line in $out) {
      if ($line -match "^\s*(.+?)\s+device\s*$" -and $matches[1] -ne "List of devices attached") {
        return $matches[1]
      }
    }
  } catch {}
  return ""
}

function Get-FlutterAndroidDeviceId {
  try {
    $devs = flutter devices --machine | ConvertFrom-Json
    if ($null -eq $devs) { return "" }
    foreach ($d in $devs) {
      $id = $d.id
      $name = $d.name
      $platform = ($d.platform, $d.platformType, $d.targetPlatform | Where-Object { $_ }) -join ","
      if ($id -match "emulator-\d+" -or $name -match "Android" -or $platform -match "android") {
        return $id
      }
    }
  } catch {}
  return ""
}

function Wait-ForAndroidDevice {
  param([int]$TimeoutSec = 120)
  $start = Get-Date
  while ((Get-Date) - $start -lt [TimeSpan]::FromSeconds($TimeoutSec)) {
    $id = Get-AdbAndroidDeviceId
    if (-not [string]::IsNullOrWhiteSpace($id)) { return $id }
    $id = Get-FlutterAndroidDeviceId
    if (-not [string]::IsNullOrWhiteSpace($id)) { return $id }
    Start-Sleep -Seconds 2
  }
  return ""
}

# Execute
Write-Info "Ensuring Docker is available..."
try { docker info | Out-Null } catch { Write-Err "Docker is not running. Please start Docker Desktop and retry."; exit 1 }

Ensure-DockerNetwork
Start-ComposeStacks

Write-Info "Waiting for services health..."
Wait-Health "http://localhost:8000/health" "Backend"
if ($WithAI) {
  Wait-Health "http://localhost:8001/health" "Chatbot"
  Wait-Health "http://localhost:8002/health" "Avatar"
  Wait-Health "http://localhost:8003/health" "Pixel"
}

$flutterCmd = Get-Command flutter -ErrorAction SilentlyContinue
if (-not $flutterCmd) {
  Write-Warn "Flutter CLI not found on PATH. Skipping mobile launch."
  $NoEmulator = $true
  $NoMobileRun = $true
}

if (-not $NoEmulator) {
  $launchedId = Launch-Emulator -Id $EmulatorId
  if (-not $NoMobileRun) {
    Write-Info "Waiting for Android device..."
    $deviceId = Wait-ForAndroidDevice -TimeoutSec 180
    if ($deviceId -eq "") { Write-Warn "No Android device detected. Skipping Flutter run."; exit 0 }
    Write-Info "Running Flutter app on '$deviceId'..."
    pushd mobile
    try {
      flutter pub get | Out-Null
      flutter run -d $deviceId
    } finally { popd }
  }
}

Write-Info "All set."


