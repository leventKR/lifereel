# LifeReel Android helper (Windows). Reads every key from env/app.json.
#
#   .\tool\android.ps1 check     # what is filled in, what is missing
#   .\tool\android.ps1 run       # run on the connected phone (debug)
#   .\tool\android.ps1 release   # run the release build on the phone
#   .\tool\android.ps1 aab       # build the Play Store bundle (.aab)
param([string]$Command = 'check')

$ErrorActionPreference = 'Stop'
Set-Location (Join-Path $PSScriptRoot '..')
$envFile = 'env/app.json'
$json = 'android/app/google-services.json'
$keyProps = 'android/key.properties'

function Test-Config {
  Write-Host '== LifeReel Android config =='
  if (-not (Test-Path $envFile)) { Write-Host "MISSING  $envFile"; exit 1 }
  $cfg = Get-Content $envFile -Raw | ConvertFrom-Json
  $key = "$($cfg.REVENUECAT_ANDROID_KEY)".Trim()
  if ($key -like 'goog_*') { Write-Host 'OK       REVENUECAT_ANDROID_KEY' }
  elseif ($key -eq '') { Write-Host 'MISSING  REVENUECAT_ANDROID_KEY  (paywall will say the store is not linked)' }
  else { Write-Host 'WRONG    REVENUECAT_ANDROID_KEY must start with goog_' }
  Write-Host "info     LEGAL_BASE_URL = $($cfg.LEGAL_BASE_URL)"
  if (Test-Path $json) { Write-Host "OK       $json (Firebase ON)" }
  else { Write-Host "MISSING  $json (app runs, Firebase OFF)" }
  if (Test-Path $keyProps) { Write-Host "OK       $keyProps (release signed with upload key)" }
  else { Write-Host "MISSING  $keyProps (release is debug-signed; Play rejects it)" }
}

switch ($Command) {
  'check' { Test-Config }
  'run' { Test-Config; flutter run --dart-define-from-file=$envFile }
  'release' { Test-Config; flutter run --release --dart-define-from-file=$envFile }
  'aab' {
    Test-Config
    flutter build appbundle --release --dart-define-from-file=$envFile
    Write-Host 'Upload build\app\outputs\bundle\release\app-release.aab in Play Console.'
  }
  default { Write-Host 'usage: .\tool\android.ps1 [check|run|release|aab]'; exit 1 }
}
