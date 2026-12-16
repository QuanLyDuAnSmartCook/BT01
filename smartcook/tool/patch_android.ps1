# Thêm quyền INTERNET và cho phép HTTP (chỉ để dev) vào AndroidManifest.xml.
$m = Join-Path $PSScriptRoot "..\android\app\src\main\AndroidManifest.xml"
if (-not (Test-Path $m)) { Write-Host "Chua co $m (hay chay flutter create truoc)."; exit 1 }
$t = Get-Content $m -Raw -Encoding UTF8
$changed = $false
if ($t -notmatch 'android.permission.INTERNET') {
  $t = $t -replace '<application', "<uses-permission android:name=`"android.permission.INTERNET`"/>`r`n    <application"
  $changed = $true
}
if ($t -notmatch 'usesCleartextTraffic') {
  $t = $t -replace '<application', '<application android:usesCleartextTraffic="true"'
  $changed = $true
}
if ($t -notmatch 'android.intent.action.VIEW') {
  $t = $t -replace '<application', "<queries><intent><action android:name=`"android.intent.action.VIEW`"/><data android:scheme=`"https`"/></intent></queries>`r`n    <application"
  $changed = $true
}
if ($changed) {
  [System.IO.File]::WriteAllText($m, $t, (New-Object System.Text.UTF8Encoding($false)))
  Write-Host "Da cap nhat AndroidManifest.xml (INTERNET + usesCleartextTraffic)."
} else {
  Write-Host "AndroidManifest.xml da dung, khong can sua."
}
