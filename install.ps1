$ErrorActionPreference = "Stop"

$Root = Split-Path -Parent $MyInvocation.MyCommand.Path
$ManifestPath = Join-Path $Root "manifest.json"
$ArchiveRel = "dist/hermescoder-skill-v2.1.0.zip"
$ArchivePath = Join-Path $Root $ArchiveRel
$DefaultDest = Join-Path $HOME ".hermes\skills\beandsmedia\hermescoder"
$Dest = if ($env:HERMESCODER_INSTALL_DIR) { $env:HERMESCODER_INSTALL_DIR } else { $DefaultDest }

foreach ($cmd in @("git")) {
  if (-not (Get-Command $cmd -ErrorAction SilentlyContinue)) {
    throw "Required command not found: $cmd"
  }
}

if (-not (Test-Path -LiteralPath $ManifestPath)) {
  throw "manifest.json not found"
}

if (-not (Test-Path -LiteralPath $ArchivePath)) {
  throw "Archive not found: $ArchiveRel"
}

$Manifest = Get-Content -Raw -Encoding UTF8 $ManifestPath | ConvertFrom-Json
$Expected = $Manifest.archive.sha256
$Actual = (Get-FileHash -Algorithm SHA256 -LiteralPath $ArchivePath).Hash.ToLowerInvariant()

if ($Expected -ne $Actual) {
  throw "Checksum mismatch. Expected: $Expected Actual: $Actual"
}

$Tmp = Join-Path ([System.IO.Path]::GetTempPath()) ("hermescoder-" + [System.Guid]::NewGuid().ToString("N"))
New-Item -ItemType Directory -Force -Path $Tmp | Out-Null

try {
  Expand-Archive -LiteralPath $ArchivePath -DestinationPath $Tmp -Force
  $Src = Join-Path $Tmp "hermescoder-skill-v2.1.0\skills\hermescoder"
  if (-not (Test-Path -LiteralPath (Join-Path $Src "SKILL.md"))) {
    throw "Unpacked archive does not contain skills/hermescoder/SKILL.md"
  }

  $Parent = Split-Path -Parent $Dest
  New-Item -ItemType Directory -Force -Path $Parent | Out-Null

  if (Test-Path -LiteralPath $Dest) {
    $Backup = "$Dest.backup.$(Get-Date -Format 'yyyyMMdd-HHmmss')"
    Move-Item -LiteralPath $Dest -Destination $Backup
    Write-Host "Backup: $Backup"
  }

  Copy-Item -LiteralPath $Src -Destination $Dest -Recurse
  Write-Host "Installed: $Dest"
  Write-Host "Status: INSTALLED"
}
finally {
  Remove-Item -LiteralPath $Tmp -Recurse -Force -ErrorAction SilentlyContinue
}
