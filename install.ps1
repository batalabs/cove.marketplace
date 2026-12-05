# Installs the cove CLI from the latest release of batalabs/cove.marketplace.
#   irm https://github.com/batalabs/cove.marketplace/releases/latest/download/install.ps1 | iex
# $env:COVE_INSTALL_DIR overrides the install folder (default %LOCALAPPDATA%\Programs\cove).
# $env:COVE_VERSION installs a given release, e.g. 0.7.0 (default: latest).
# $env:COVE_NO_MODIFY_PATH=1 leaves the user PATH alone.
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'

$repo = 'batalabs/cove.marketplace'
$dir = if ($env:COVE_INSTALL_DIR) { $env:COVE_INSTALL_DIR } else { Join-Path $env:LOCALAPPDATA 'Programs\cove' }

$arch = switch ($env:PROCESSOR_ARCHITECTURE) {
  'AMD64' { 'amd64' }
  'ARM64' { 'arm64' }
  default { throw "cove install: unsupported CPU $($env:PROCESSOR_ARCHITECTURE)" }
}
if ($env:COVE_VERSION) {
  $base = "https://github.com/$repo/releases/download/v$($env:COVE_VERSION.TrimStart('v'))"
} else {
  $base = "https://github.com/$repo/releases/latest/download"
}
$asset = "cove_windows_$arch.zip"

$tmp = Join-Path ([IO.Path]::GetTempPath()) ("cove-install-" + [Guid]::NewGuid())
New-Item -ItemType Directory -Path $tmp | Out-Null
try {
  Write-Host "Downloading $asset"
  Invoke-WebRequest -UseBasicParsing "$base/$asset" -OutFile (Join-Path $tmp $asset)
  Invoke-WebRequest -UseBasicParsing "$base/checksums.txt" -OutFile (Join-Path $tmp 'checksums.txt')

  $line = Get-Content (Join-Path $tmp 'checksums.txt') | Where-Object { $_ -match " \*?$([Regex]::Escape($asset))$" } | Select-Object -First 1
  if (-not $line) { throw "cove install: $asset is not in checksums.txt" }
  $want = ($line -split '\s+')[0].ToLower()
  $got = (Get-FileHash -Algorithm SHA256 (Join-Path $tmp $asset)).Hash.ToLower()
  if ($got -ne $want) { throw "cove install: checksum mismatch for $asset" }

  Expand-Archive -Path (Join-Path $tmp $asset) -DestinationPath (Join-Path $tmp 'x')
  $bin = Get-ChildItem -Path (Join-Path $tmp 'x') -Recurse -Filter 'cove.exe' | Select-Object -First 1
  if (-not $bin) { throw "cove install: no cove.exe in $asset" }

  New-Item -ItemType Directory -Force -Path $dir | Out-Null
  Copy-Item $bin.FullName (Join-Path $dir 'cove.exe') -Force
  Write-Host "Installed $(& (Join-Path $dir 'cove.exe') version) to $dir\cove.exe"

  $userPath = [string][Environment]::GetEnvironmentVariable('Path', 'User')
  if ($env:COVE_NO_MODIFY_PATH) {
    Write-Host "Left PATH unchanged (COVE_NO_MODIFY_PATH). Add $dir to PATH to use cove."
  } elseif (-not (($userPath -split ';') -contains $dir)) {
    [Environment]::SetEnvironmentVariable('Path', (($userPath.TrimEnd(';'), $dir) -join ';').TrimStart(';'), 'User')
    Write-Host "Added $dir to your PATH. Open a new terminal to use cove."
  }
  Write-Host 'Next: cove login --server https://app.coved.sh'
} finally {
  Remove-Item -Recurse -Force $tmp -ErrorAction SilentlyContinue
}
