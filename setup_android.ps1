# Run once from the project folder:  powershell -ExecutionPolicy Bypass -File setup_android.ps1
# Generates the android/ platform folder if missing and patches AndroidManifest.xml so the app
# may use the network (INTERNET) and talk to your local http:// backend (cleartext).
$ErrorActionPreference = 'Stop'
if (-not (Test-Path 'android')) { flutter create --platforms=android . }
$m = 'android\app\src\main\AndroidManifest.xml'
$x = Get-Content $m -Raw
if ($x -notmatch 'android.permission.INTERNET') {
  $x = $x -replace '<manifest([^>]*)>', "<manifest`$1>`n    <uses-permission android:name=`"android.permission.INTERNET`"/>"
}
if ($x -notmatch 'usesCleartextTraffic') {
  $x = $x -replace '<application', '<application android:usesCleartextTraffic="true"'
}
Set-Content $m $x -NoNewline
flutter pub get
Write-Host "Done. Android manifest patched."
