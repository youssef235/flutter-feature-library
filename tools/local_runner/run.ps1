# run.ps1: starts the Banna local build runner. Keep this window open while you build from the site.
# Run (from the repo root):  powershell -ExecutionPolicy Bypass -File .\tools\local_runner\run.ps1
$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
if (-not (Test-Path (Join-Path $root "tools\export_source.py"))) { $root = (Resolve-Path (Join-Path $root "..\..")).Path }
Set-Location $root
if (-not (Test-Path (Join-Path $root ".git"))) { throw "Run setup.ps1 first." }

$git = Get-Command git -ErrorAction Stop
$gitDir = Split-Path -Parent (Split-Path -Parent $git.Source)
foreach ($cand in @((Join-Path $gitDir "bin\bash.exe"), (Join-Path $gitDir "usr\bin\bash.exe"))) {
  if (Test-Path $cand) { $env:BANNA_BASH = $cand; break }
}
if (-not $env:BANNA_BASH) { throw "Git Bash not found. Run setup.ps1." }

$py = $null
foreach ($c in @("python", "py")) {
  $cmd = Get-Command $c -ErrorAction SilentlyContinue
  if ($cmd) { $py = $cmd.Source; break }
}
if (-not $py) { throw "Python 3 not found. Run setup.ps1." }

Write-Host "Banna local runner starting. Open the platform site in Chrome or Edge and press the local build button." -ForegroundColor Green
& $py (Join-Path $root "tools\local_runner\runner.py")
