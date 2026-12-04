# Installs the latest browsy for Windows (x64).
#   irm https://raw.githubusercontent.com/codepoint-vc/wubly-releases/main/install.ps1 | iex
# Downloads the newest release's installer, checks its sha256 against the .sha256 file published beside it, and runs
# it. The installer is for the current user only (no administrator rights).
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue' # Invoke-WebRequest is many times slower with the progress bar
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

$repo = 'codepoint-vc/wubly-releases'
Write-Host 'Looking up the latest browsy...'
$release = Invoke-RestMethod "https://api.github.com/repos/$repo/releases/latest" -Headers @{ 'User-Agent' = 'browsy-install' }
$exe = $release.assets | Where-Object { $_.name -like '*_x64-setup.exe' } | Select-Object -First 1
$sum = $release.assets | Where-Object { $_.name -eq "$($exe.name).sha256" } | Select-Object -First 1
if (-not $exe) { throw "The release $($release.tag_name) has no Windows installer." }
if (-not $sum) { throw "The release $($release.tag_name) has no checksum for $($exe.name)." }

$dir = Join-Path $env:TEMP "browsy-install-$([guid]::NewGuid())"
New-Item -ItemType Directory -Path $dir | Out-Null
$path = Join-Path $dir $exe.name
try {
  Write-Host "Downloading $($exe.name) ($([math]::Round($exe.size / 1MB)) MB)..."
  Invoke-WebRequest $exe.browser_download_url -OutFile $path -UseBasicParsing
  # Saved to a file and read as text: Windows PowerShell 5.1 returns an octet-stream response's Content as bytes.
  Invoke-WebRequest $sum.browser_download_url -OutFile "$path.sha256" -UseBasicParsing
  $expected = ((Get-Content "$path.sha256" -Raw).Trim() -split '\s+')[0].ToLower()
  $actual = (Get-FileHash $path -Algorithm SHA256).Hash.ToLower()
  if ($actual -ne $expected) { throw "Checksum mismatch: expected $expected, got $actual. Not installing." }

  Write-Host "Installing browsy $($release.tag_name)..."
  $p = Start-Process -FilePath $path -Wait -PassThru
  if ($p.ExitCode -ne 0) { throw "The installer exited with code $($p.ExitCode)." }
  Write-Host 'browsy is installed. Open it from the Start menu.'
} finally {
  Remove-Item -Recurse -Force $dir -ErrorAction SilentlyContinue
}
