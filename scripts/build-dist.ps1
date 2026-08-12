# build-dist.ps1 — build the HermesCoder distribution archive.

[CmdletBinding()]
param([switch]$SkipVerify)

$ErrorActionPreference = "Stop"
$Root = (Get-Item -LiteralPath $PSScriptRoot).Parent.FullName
Set-Location -LiteralPath $Root

Write-Host "== HermesCoder distribution build =="

# --- version ---
$Manifest = Get-Content -Raw -Encoding UTF8 (Join-Path $Root "manifest.json") | ConvertFrom-Json
$Version = $Manifest.version
Write-Host "Version: $Version"

$ArchiveName = "hermescoder-skill-v$Version.zip"
$RootDirName = "hermescoder-skill-v$Version"
$Archive = Join-Path $Root "dist/$ArchiveName"

# --- validators ---
if (-not $SkipVerify) {
  Write-Host ""
  Write-Host "-- Running validators --"
  py -3 scripts/validate-templates.py
  if ($LASTEXITCODE -ne 0) { throw "validate-templates.py failed" }
  if (Test-Path (Join-Path $Root "tests/run-scenarios.py")) {
    py -3 tests/run-scenarios.py
    if ($LASTEXITCODE -ne 0) { throw "run-scenarios.py failed" }
  }
} else {
  Write-Host "-- Skipping validators (-SkipVerify) --"
}

# --- stage ---
$Stage = Join-Path ([System.IO.Path]::GetTempPath()) ("hermescoder-build-" + [System.Guid]::NewGuid().ToString("N"))
$StageRoot = Join-Path $Stage $RootDirName
New-Item -ItemType Directory -Force -Path $StageRoot | Out-Null

Write-Host ""
Write-Host "-- Staging files --"
New-Item -ItemType Directory -Force -Path (Join-Path $StageRoot "skills") | Out-Null
Copy-Item -Recurse -Force (Join-Path $Root "skills/hermescoder") (Join-Path $StageRoot "skills/hermescoder")
Copy-Item -Recurse -Force (Join-Path $Root "docs") (Join-Path $StageRoot "docs")
Copy-Item -Recurse -Force (Join-Path $Root "project-bootstrap") (Join-Path $StageRoot "project-bootstrap")
foreach ($f in @("README.md","CHANGELOG.md","LICENSE","SECURITY.md","CONTRIBUTING.md","hermesaicode.png")) {
  $src = Join-Path $Root $f
  if (Test-Path -LiteralPath $src) { Copy-Item -Force -LiteralPath $src -Destination $StageRoot }
}

# --- build zip ---
Write-Host ""
Write-Host "-- Building $ArchiveName --"
$DistDir = Join-Path $Root "dist"
New-Item -ItemType Directory -Force -Path $DistDir | Out-Null
if (Test-Path -LiteralPath $Archive) { Remove-Item -Force -LiteralPath $Archive }
Compress-Archive -Path (Join-Path $StageRoot "*") -DestinationPath $Archive -CompressionLevel Optimal

# --- checksum ---
$Hash = (Get-FileHash -Algorithm SHA256 -LiteralPath $Archive).Hash.ToLowerInvariant()
"$Hash  $ArchiveName" | Set-Content -Encoding ASCII -NoNewline -Path (Join-Path $DistDir "SHA256SUMS")
Add-Content -Path (Join-Path $DistDir "SHA256SUMS") -Value ""
Write-Host "SHA256: $Hash"
Write-Host "Written: dist/SHA256SUMS"

# --- update manifest ---
$Manifest.archive.file = "dist/$ArchiveName"
$Manifest.archive.sha256 = $Hash
$Manifest | ConvertTo-Json -Depth 10 | Set-Content -Encoding UTF8 -Path (Join-Path $Root "manifest.json")
Write-Host "Updated manifest.json: archive.file=dist/$ArchiveName"

# --- integrity test ---
Write-Host ""
Write-Host "-- Archive integrity test --"
Add-Type -AssemblyName System.IO.Compression.FileSystem
$z = [System.IO.Compression.ZipFile]::OpenRead($Archive)
$expect = "$RootDirName/skills/hermescoder/SKILL.md"
$found = $z.Entries.FullName -contains $expect
$z.Dispose()
if (-not $found) { throw "archive missing $expect" }
Write-Host "archive contains: $expect"

# --- cleanup stage ---
Remove-Item -Recurse -Force -LiteralPath $Stage -ErrorAction SilentlyContinue

Write-Host ""
Write-Host "== Build complete =="
Write-Host "Archive: dist/$ArchiveName"
$Size = (Get-Item -LiteralPath $Archive).Length
Write-Host "Size: $Size bytes"
Write-Host "SHA256: $Hash"
Write-Host "Status: BUILD_OK"
