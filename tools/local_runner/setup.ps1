# setup.ps1: one-time check and preparation of this computer for the Banna local build runner.
# Run (from the repo root):  powershell -ExecutionPolicy Bypass -File .\tools\local_runner\setup.ps1
# It changes nothing outside this folder except accepting the Android SDK licenses.
$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
if (-not (Test-Path (Join-Path $root "tools\export_source.py"))) { $root = (Resolve-Path (Join-Path $root "..\..")).Path }
Set-Location $root
$missing = @()

function Find-Python {
  foreach ($c in @("python", "py")) {
    $cmd = Get-Command $c -ErrorAction SilentlyContinue
    if ($cmd) {
      $args2 = @("-c", "import sys; print(sys.version_info[0])")
      $v = & $cmd.Source $args2 2>$null
      if ($LASTEXITCODE -eq 0 -and $v -eq "3") { return $cmd.Source }
    }
  }
  return $null
}

Write-Host "Checking this computer..." -ForegroundColor Cyan
if (Get-Command flutter -ErrorAction SilentlyContinue) { Write-Host "OK flutter" } else { $missing += "Flutter (flutter must work in a new PowerShell window)" }
$javaOk = (Get-Command java -ErrorAction SilentlyContinue) -or ($env:JAVA_HOME -and (Test-Path (Join-Path $env:JAVA_HOME "bin\java.exe")))
if ($javaOk) { Write-Host "OK java" } else { $missing += "Java JDK 17 (JAVA_HOME or java on PATH)" }
$py = Find-Python
if ($py) { Write-Host "OK python ($py)" } else { $missing += "Python 3. Easiest: run  winget install -e --id Python.Python.3.12  then open a NEW PowerShell window (or install from python.org and tick 'Add python.exe to PATH')" }
$git = Get-Command git -ErrorAction SilentlyContinue
$bash = $null
if ($git) {
  Write-Host "OK git"
  $gitDir = Split-Path -Parent (Split-Path -Parent $git.Source)
  foreach ($cand in @((Join-Path $gitDir "bin\bash.exe"), (Join-Path $gitDir "usr\bin\bash.exe"))) {
    if (Test-Path $cand) { $bash = $cand; break }
  }
}
if (-not $git) { $missing += "Git for Windows (git-scm.com, includes Git Bash)" }
elseif (-not $bash) { $missing += "Git Bash (reinstall Git for Windows with the default options)" }
else { Write-Host "OK git bash ($bash)" }

if ($missing.Count -gt 0) {
  Write-Host ""
  Write-Host "Missing:" -ForegroundColor Red
  $missing | ForEach-Object { Write-Host " - $_" -ForegroundColor Red }
  Write-Host "Install these, open a NEW PowerShell window, and run setup.ps1 again."
  exit 1
}

# The export reads the committed tree, so this folder needs one snapshot commit.
if (-not (Test-Path (Join-Path $root ".git"))) {
  Write-Host "Preparing the source snapshot..." -ForegroundColor Cyan
  git init -q
  git config core.autocrlf false
  git add -A
  git -c user.name=banna -c user.email=banna@local commit -q -m "runner snapshot"
  if ($LASTEXITCODE -ne 0) { throw "git snapshot failed" }
}

Write-Host "Accepting Android licenses (harmless if already accepted)..." -ForegroundColor Cyan
(1..30 | ForEach-Object { "y" }) | flutter doctor --android-licenses | Out-Null

Write-Host ""
Write-Host "Setup done. Next, run these two lines:" -ForegroundColor Green
Write-Host "  cd $root"
Write-Host "  powershell -ExecutionPolicy Bypass -File .\tools\local_runner\run.ps1" -ForegroundColor Green
