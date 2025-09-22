Param(
  [string]$AvdName = "PixPal_AVD_API_34",
  [string]$ApiLevel = "34",
  [string]$DeviceId = "pixel_6"
)

$ErrorActionPreference = "Stop"
Set-StrictMode -Version Latest

function Write-Info($msg) { Write-Host "[INFO] $msg" -ForegroundColor Cyan }
function Write-Warn($msg) { Write-Host "[WARN] $msg" -ForegroundColor Yellow }
function Write-Err($msg) { Write-Host "[ERROR] $msg" -ForegroundColor Red }

$commonJavaDirs = @(
  "$env:ProgramFiles\Android\Android Studio\jbr",
  "$env:ProgramFiles\Android\Android Studio\jre",
  "$env:LOCALAPPDATA\Programs\Android Studio\jbr",
  "$env:LOCALAPPDATA\Programs\Android Studio\jre",
  "$env:ProgramFiles\Java\jdk-17",
  "$env:ProgramFiles\Java\jdk-21"
)

function Ensure-Java() {
  if ($env:JAVA_HOME -and (Test-Path (Join-Path $env:JAVA_HOME "bin\java.exe"))) {
    Write-Info "Using JAVA_HOME: $($env:JAVA_HOME)"
    return
  }
  foreach ($dir in $commonJavaDirs) {
    if (Test-Path (Join-Path $dir "bin\java.exe")) {
      $env:JAVA_HOME = $dir
      $env:PATH = (Join-Path $dir "bin") + ";" + $env:PATH
      Write-Info "JAVA_HOME set to: $dir"
      return
    }
  }
  Write-Err "Java JDK not found. Install Android Studio (bundled JBR) or JDK 17, then re-run."
  exit 1
}

$sdkRoot = $env:ANDROID_SDK_ROOT
if (-not $sdkRoot -or -not (Test-Path $sdkRoot)) { $sdkRoot = $env:ANDROID_HOME }
if (-not $sdkRoot -or -not (Test-Path $sdkRoot)) { $sdkRoot = Join-Path $env:LOCALAPPDATA "Android\Sdk" }
if (-not (Test-Path $sdkRoot)) { Write-Err "Android SDK not found. Please install Android Studio and SDK, or set ANDROID_SDK_ROOT."; exit 1 }

$sdkmanager = Join-Path $sdkRoot "cmdline-tools\latest\bin\sdkmanager.bat"
if (-not (Test-Path $sdkmanager)) {
  $sdkmanager = Join-Path $sdkRoot "cmdline-tools\bin\sdkmanager.bat"
}
if (-not (Test-Path $sdkmanager)) {
  $sdkmanager = "sdkmanager"
}

$avdmanager = Join-Path $sdkRoot "cmdline-tools\latest\bin\avdmanager.bat"
if (-not (Test-Path $avdmanager)) {
  $avdmanager = Join-Path $sdkRoot "cmdline-tools\bin\avdmanager.bat"
}
if (-not (Test-Path $avdmanager)) {
  $avdmanager = "avdmanager"
}

$emulatorExe = Join-Path $sdkRoot "emulator\emulator.exe"
if (-not (Test-Path $emulatorExe)) { $emulatorExe = "emulator" }

Write-Info "Using SDK root: $sdkRoot"

Ensure-Java

Write-Info "Installing required SDK packages..."
& $sdkmanager "--install" "platform-tools" "emulator" "cmdline-tools;latest" "platforms;android-$ApiLevel" "system-images;android-$ApiLevel;google_apis;x86_64" | Out-Host

Write-Info "Accepting SDK licenses..."
cmd /c "(echo y & echo y & echo y & echo y & echo y & echo y & echo y & echo y) | `"$sdkmanager`" --licenses" | Out-Null

Write-Info "Creating AVD '$AvdName' (API $ApiLevel, device $DeviceId)..."
try {
  & $avdmanager create avd -n $AvdName -k "system-images;android-$ApiLevel;google_apis;x86_64" --device $DeviceId --force | Out-Host
} catch {
  Write-Warn "AVD creation command threw an exception: $($_.Exception.Message). Continuing if AVD exists."
}

Write-Info "Launching emulator..."
Start-Process -FilePath $emulatorExe -ArgumentList @("-avd", $AvdName) | Out-Null
Write-Info "Emulator launch requested. It may take some time to boot."


