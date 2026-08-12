# hermes-init.ps1 — initializes a local Git project for use with HermesCoder.
#
# Creates: AGENTS.md (from template), .hermes/{state,history,plans}/,
# .hermes/config.yaml, appends HermesCoder entries to .gitignore.
# Detects stack and fills commands placeholders.
#
# Safe: never overwrites existing AGENTS.md or .hermes/config.yaml without -Force.

[CmdletBinding()]
param(
  [switch]$Force
)

$ErrorActionPreference = "Stop"
$Root = (Get-Location).Path
$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$TplDir = Join-Path $ScriptDir "init"
$Created = @()
$Skipped = @()

Write-Host "== HermesCoder project init =="
Write-Host "Path: $Root"

# --- Git check ---
$inGit = $false
try { git rev-parse --is-inside-work-tree 2>$null | Out-Null; $inGit = $true } catch {}
if (-not $inGit) {
  Write-Host "BLOCKED: not inside a git repository."
  Write-Host "Run 'git init' first or cd into a git project."
  exit 1
}

$Branch = git branch --show-current 2>$null
if (-not $Branch) { $Branch = "unknown" }
Write-Host "Git branch: $Branch"

# --- Stack detection ---
function Detect-Stack {
  $s = @()
  if (Test-Path (Join-Path $Root "package.json")) { $s += "node" }
  if ((Test-Path (Join-Path $Root "pyproject.toml")) -or (Test-Path (Join-Path $Root "requirements.txt"))) { $s += "python" }
  if (Test-Path (Join-Path $Root "go.mod")) { $s += "go" }
  if (Test-Path (Join-Path $Root "pubspec.yaml")) { $s += "flutter" }
  if (Test-Path (Join-Path $Root "composer.json")) { $s += "php" }
  if (Test-Path (Join-Path $Root "Cargo.toml")) { $s += "rust" }
  return ($s -join " ")
}

$Stack = Detect-Stack
Write-Host "Detected stack: $(if ($Stack) { $Stack } else { 'unknown' })"

# --- Commands by stack ---
function Commands-For-Stack($s) {
  switch -Wildcard ($s) {
    "*node*"    { return @("Install: ``npm install``","Dev: ``npm run dev``","Test: ``npm test``","Lint: ``npm run lint``","Build: ``npm run build``") }
    "*python*"  { return @("Install: ``pip install -r requirements.txt`` (or ``uv sync``)","Test: ``pytest``","Lint: ``ruff check .``") }
    "*go*"      { return @("Test: ``go test ./...``","Build: ``go build ./...``") }
    "*flutter*" { return @("Test: ``flutter test``","Analyze: ``flutter analyze``","Build: ``flutter build apk --debug``") }
    "*php*"     { return @("Install: ``composer install``","Test: ``composer test``") }
    "*rust*"    { return @("Build: ``cargo build``","Test: ``cargo test``") }
    default     { return @("Install: <fill>","Test: <fill>","Build: <fill>") }
  }
}

$Commands = Commands-For-Stack $Stack

# --- AGENTS.md ---
$AgentsPath = Join-Path $Root "AGENTS.md"
$AgentsTpl  = Join-Path $TplDir "AGENTS.md.tpl"
if ((Test-Path $AgentsPath) -and -not $Force) {
  $Skipped += "AGENTS.md (already exists; use -Force to overwrite)"
} elseif (Test-Path $AgentsTpl) {
  $content = Get-Content -Raw -Encoding UTF8 $AgentsTpl
  $cmdBlock = ($Commands | ForEach-Object { "- $_" }) -join "`n"
  $content = $content -replace '__STACK__', $(if ($Stack) { $Stack } else { 'unknown' })
  $content = $content -replace '__APPROVAL_CHANNEL__', 'agent-chat'
  $content = $content -replace '(?s)__COMMANDS__', $cmdBlock
  Set-Content -Encoding UTF8 -NoNewline -Path $AgentsPath -Value $content
  $Created += "AGENTS.md"
}

# --- .hermes directories ---
foreach ($d in @(".hermes/state", ".hermes/history", ".hermes/plans")) {
  $full = Join-Path $Root $d
  if (Test-Path $full) {
    $Skipped += "$d (exists)"
  } else {
    New-Item -ItemType Directory -Force -Path $full | Out-Null
    $Created += "$d/"
  }
}

# --- .hermes/config.yaml ---
$CfgPath = Join-Path $Root ".hermes/config.yaml"
$CfgTpl  = Join-Path $TplDir "project-config.yaml.tpl"
if ((Test-Path $CfgPath) -and -not $Force) {
  $Skipped += ".hermes/config.yaml (exists; use -Force to overwrite)"
} elseif (Test-Path $CfgTpl) {
  Copy-Item -LiteralPath $CfgTpl -Destination $CfgPath -Force
  $Created += ".hermes/config.yaml"
}

# --- .gitignore append ---
$GiPath = Join-Path $Root ".gitignore"
$GiTpl  = Join-Path $TplDir "gitignore.append.tpl"
$marker = "# --- HermesCoder local state"
$hasMarker = (Test-Path $GiPath) -and ((Get-Content -Raw $GiPath -ErrorAction SilentlyContinue) -match [regex]::Escape($marker))
if ($hasMarker) {
  $Skipped += ".gitignore (HermesCoder block already present)"
} elseif (Test-Path $GiTpl) {
  if (-not (Test-Path $GiPath)) { Set-Content -Path $GiPath -Value "" -Encoding UTF8 }
  Add-Content -Path $GiPath -Value ""
  Get-Content $GiTpl | Add-Content -Path $GiPath -Encoding UTF8
  $Created += ".gitignore (appended HermesCoder block)"
}

# --- Report ---
Write-Host ""
Write-Host "== Summary =="
if ($Created.Count -gt 0) {
  Write-Host "Created:"
  $Created | ForEach-Object { Write-Host "  - $_" }
}
if ($Skipped.Count -gt 0) {
  Write-Host "Skipped:"
  $Skipped | ForEach-Object { Write-Host "  - $_" }
}
Write-Host ""
Write-Host "Workstation level: 2 (working) — isolated branch + checks available."
Write-Host "Approval channel: agent-chat (change in .hermes/config.yaml)"
Write-Host ""
Write-Host "Next: ask your agent to use HermesCoder for the next task."
Write-Host "Status: INITIALIZED"
