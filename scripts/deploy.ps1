# Assemble the strawberry runtime bundle.
#
# Copies strawberry.exe, the runtime DLLs, the GStreamer plugins, the GIO
# modules and the Qt plugins into one directory, ready to be zipped as the
# portable build or fed to the NSIS installer.
#
# Usage:
#   .\deploy.ps1 -Source <dir containing strawberry.exe> -Output <target dir>
#
# The defaults below match a build laid out as described in README.md.

param(
    [string]$Source = 'S:\stage\bin',
    [string]$Output = 'S:\app',
    [string]$Ucrt   = 'C:\msys64\ucrt64'
)

$ErrorActionPreference = 'Continue'

if (Test-Path $Output) { Remove-Item $Output -Recurse -Force }
New-Item -ItemType Directory -Force -Path $Output | Out-Null

Write-Output '[1] strawberry.exe'
Copy-Item (Join-Path $Source 'strawberry.exe') $Output -Force

Write-Output '[2] application fonts'
$fonts = Join-Path $Source 'fonts'
if (Test-Path $fonts) {
    New-Item -ItemType Directory -Force -Path (Join-Path $Output 'fonts') | Out-Null
    Copy-Item "$fonts\*" (Join-Path $Output 'fonts') -Recurse -Force
}

Write-Output '[3] libgetopt.dll (LGPL-3.0, getopt-win32)'
$opt = Join-Path $Source 'libgetopt.dll'
if (Test-Path $opt) { Copy-Item $opt $Output -Force }

Write-Output '[4] Qt deployment (windeployqt)'
& "$Ucrt\bin\windeployqt6.exe" --release --no-compiler-runtime --no-system-d3d-compiler --no-opengl-sw (Join-Path $Output 'strawberry.exe') 2>&1 | Select-Object -Last 6

Write-Output '[5] UCRT64 runtime DLLs'
Copy-Item "$Ucrt\bin\*.dll" $Output -Force

Write-Output '[6] GStreamer plugins'
New-Item -ItemType Directory -Force -Path (Join-Path $Output 'gstreamer-plugins') | Out-Null
Copy-Item "$Ucrt\lib\gstreamer-1.0\*.dll" (Join-Path $Output 'gstreamer-plugins') -Force

Write-Output '[7] GIO modules'
New-Item -ItemType Directory -Force -Path (Join-Path $Output 'gio-modules') | Out-Null
if (Test-Path "$Ucrt\lib\gio\modules") {
    Copy-Item "$Ucrt\lib\gio\modules\*.dll" (Join-Path $Output 'gio-modules') -Force
}

Write-Output '[8] summary'
$all = Get-ChildItem $Output -Recurse -File
"files: $($all.Count)   size: $([math]::Round(($all | Measure-Object Length -Sum).Sum/1MB,1)) MB"
foreach ($d in @('platforms','imageformats','sqldrivers','styles','tls','fonts','gstreamer-plugins','gio-modules')) {
    $n = (Get-ChildItem (Join-Path $Output $d) -File -ErrorAction SilentlyContinue | Measure-Object).Count
    '{0,-20} {1}' -f $d, $n
}
Write-Output '[DONE]'
