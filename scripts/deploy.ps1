# Assemble the strawberry 1.2.31 runtime bundle into S:\app.
$ErrorActionPreference = 'Continue'
$ucrt = 'C:\msys64\ucrt64'
$app  = 'S:\app'

if (Test-Path $app) { Remove-Item $app -Recurse -Force }
New-Item -ItemType Directory -Force -Path $app | Out-Null

Write-Output '[1] strawberry.exe'
Copy-Item 'S:\stage\bin\strawberry.exe' $app -Force

Write-Output '[2] libgetopt.dll (LGPL-3.0, getopt-win32)'
Copy-Item 'S:\getopt\libgetopt.dll' $app -Force

Write-Output '[3] Qt deployment (windeployqt)'
& "$ucrt\bin\windeployqt6.exe" --release --no-compiler-runtime --no-system-d3d-compiler --no-opengl-sw "$app\strawberry.exe" 2>&1 | Select-Object -Last 8

Write-Output '[4] UCRT64 runtime DLLs'
Copy-Item "$ucrt\bin\*.dll" $app -Force

Write-Output '[5] GStreamer plugins -> gstreamer-plugins'
New-Item -ItemType Directory -Force -Path "$app\gstreamer-plugins" | Out-Null
Copy-Item "$ucrt\lib\gstreamer-1.0\*.dll" "$app\gstreamer-plugins" -Force

Write-Output '[6] GIO modules -> gio-modules'
New-Item -ItemType Directory -Force -Path "$app\gio-modules" | Out-Null
if (Test-Path "$ucrt\lib\gio\modules") { Copy-Item "$ucrt\lib\gio\modules\*.dll" "$app\gio-modules" -Force }

Write-Output '[7] summary'
$all = Get-ChildItem $app -Recurse -File
"files: $($all.Count)   size: $([math]::Round(($all | Measure-Object Length -Sum).Sum/1MB,1)) MB"
foreach ($d in @('platforms','imageformats','sqldrivers','styles','tls','translations','gstreamer-plugins','gio-modules')) {
  $n = (Get-ChildItem (Join-Path $app $d) -File -ErrorAction SilentlyContinue | Measure-Object).Count
  "{0,-20} {1}" -f $d, $n
}
"strawberry.exe : $(Test-Path "$app\strawberry.exe")"
"libgetopt.dll  : $(Test-Path "$app\libgetopt.dll")"
Write-Output '[DONE]'
