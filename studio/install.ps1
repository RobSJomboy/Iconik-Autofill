# Studio Transfer installer (Jomboy Media), for Windows PowerShell:
#   irm https://robsjomboy.github.io/Iconik-Autofill/studio/install.ps1 | iex
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$base = 'https://robsjomboy.github.io/Iconik-Autofill/studio'
$version = '1.0.0'
$parts = 3
$sha256 = '3dbd5377b974ae1939b9769263288719233a0dbcea01adfb9926bc654b821d6b'
$dir = Join-Path $env:TEMP ('studio-transfer-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $dir | Out-Null
$setup = Join-Path $dir "Studio-Transfer-Setup-$version.exe"
$out = [IO.File]::Create($setup)
try {
  for ($i = 1; $i -le $parts; $i++) {
    Write-Host "Downloading Studio Transfer ($i of $parts)..."
    $piece = Join-Path $dir "$i.bin"
    Invoke-WebRequest -UseBasicParsing -Uri "$base/StudioTransfer-$version.$i.bin" -OutFile $piece
    $in = [IO.File]::OpenRead($piece)
    try { $in.CopyTo($out) } finally { $in.Close() }
    Remove-Item $piece
  }
} finally { $out.Close() }
if ((Get-FileHash $setup -Algorithm SHA256).Hash -ne $sha256) { throw 'The download was damaged. Run the command again.' }
Write-Host 'Installing...'
Start-Process $setup -Wait
Remove-Item $dir -Recurse -Force -ErrorAction SilentlyContinue
Write-Host 'Done. Studio Transfer is on the desktop.'
