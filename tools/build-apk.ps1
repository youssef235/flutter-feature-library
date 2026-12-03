# build-apk.ps1: builds the Android APK of a generated app on this Windows laptop.
# Needs: Flutter and the Android SDK (Flutter's Windows setup) and a JDK. No VS Code, no Android Studio window.
# Usage (PowerShell):
#   powershell -ExecutionPolicy Bypass -File .\build-apk.ps1 -SourceZip "$HOME\Downloads\app-source.zip"
param(
  [Parameter(Mandatory = $true)][string]$SourceZip,
  [string]$ApiBase = "https://binaa-api-proxy.ynader2017.workers.dev",
  [string]$WorkDir = "C:\banna-build"
)
$ErrorActionPreference = "Stop"
function Step($m) { Write-Host ""; Write-Host "==> $m" -ForegroundColor Cyan }

Step "Checking Flutter"
if (-not (Get-Command flutter -ErrorAction SilentlyContinue)) {
  throw "flutter was not found on PATH. Open a NEW PowerShell window after installing Flutter, then run this again."
}
flutter --version
if ($LASTEXITCODE -ne 0) { throw "flutter --version failed" }

if (-not (Test-Path -LiteralPath $SourceZip)) { throw "Source zip not found: $SourceZip" }
$SourceZip = (Resolve-Path -LiteralPath $SourceZip).Path

Step "Unpacking the source into $WorkDir"
if (Test-Path -LiteralPath $WorkDir) { Remove-Item -LiteralPath $WorkDir -Recurse -Force }
New-Item -ItemType Directory -Path $WorkDir | Out-Null
$zipCopy = Join-Path $WorkDir "source.zip"
Copy-Item -LiteralPath $SourceZip -Destination $zipCopy
Expand-Archive -LiteralPath $zipCopy -DestinationPath $WorkDir -Force
Remove-Item -LiteralPath $zipCopy -Force

$metaPath = Join-Path $WorkDir "build-metadata.json"
$bpPath = Join-Path $WorkDir "blueprint.json"
if (-not (Test-Path -LiteralPath $metaPath) -or -not (Test-Path -LiteralPath $bpPath)) {
  throw "This is not an app source zip (build-metadata.json or blueprint.json is missing)."
}
$meta = Get-Content -LiteralPath $metaPath -Raw -Encoding UTF8 | ConvertFrom-Json
$bp = Get-Content -LiteralPath $bpPath -Raw -Encoding UTF8 | ConvertFrom-Json
$s = $bp.settings

Step "Writing the build settings"
# A JSON file keeps Arabic names intact (no command-line encoding problems).
$defines = [ordered]@{
  BANNA_AUTH_MODE   = "app"
  API_BASE_URL      = $ApiBase
  BANNA_APP_ID      = [string]$meta.app_id
  BANNA_APP_NAME    = [string]$meta.app_name
  BANNA_TEMPLATE    = [string]$s.template
  BANNA_FEATURES    = (@($s.features) -join ",")
  BANNA_THEME_MODE  = [string]$s.themeMode
  BANNA_PRIMARY     = [string]$s.primaryColor
  BANNA_SECONDARY   = [string]$s.secondaryColor
}
$defsPath = Join-Path $WorkDir "defines.json"
[System.IO.File]::WriteAllText($defsPath, ($defines | ConvertTo-Json), (New-Object System.Text.UTF8Encoding($false)))
Write-Host ("App: " + $meta.app_name + "  id: " + $meta.app_id + "  template: " + $s.template)

$appDir = Join-Path $WorkDir "app"
Push-Location $appDir
try {
  Step "Accepting Android licenses (if needed)"
  # Answers "y" to every prompt; harmless when they are already accepted.
  (1..30 | ForEach-Object { "y" }) | flutter doctor --android-licenses | Out-Null

  Step "Downloading packages (flutter pub get)"
  flutter pub get
  if ($LASTEXITCODE -ne 0) { throw "flutter pub get failed" }

  Step "Building the APK (first time takes 5 to 15 minutes)"
  flutter build apk --release -t lib/main_generated.dart "--dart-define-from-file=$defsPath"
  if ($LASTEXITCODE -ne 0) { throw "flutter build apk failed. Run 'flutter doctor -v' and send me the output." }
}
finally {
  Pop-Location
}

$apk = Join-Path $appDir "build\app\outputs\flutter-apk\app-release.apk"
if (-not (Test-Path -LiteralPath $apk)) { throw "Build finished but the APK was not found at $apk" }
$desktop = [Environment]::GetFolderPath("Desktop")
$out = Join-Path $desktop ("banna-" + $meta.app_id + ".apk")
Copy-Item -LiteralPath $apk -Destination $out -Force
$mb = [math]::Round((Get-Item -LiteralPath $out).Length / 1MB, 1)

Step "Done"
Write-Host "APK: $out  ($mb MB)" -ForegroundColor Green
Write-Host "Copy it to the phone and open it (allow installing from this source). Debug-signed, not for the Play Store."
