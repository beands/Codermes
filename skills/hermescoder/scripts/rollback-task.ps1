# rollback-task.ps1 — dry-run or apply a rollback of a task's commits.

[CmdletBinding()]
param(
  [Parameter(Position=0)][string]$Target,
  [switch]$Apply,
  [switch]$Reset
)

$ErrorActionPreference = "Stop"
$Root = (Get-Location).Path
$HistoryDir = Join-Path $Root ".hermes/history"
$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path

function Die($m) { Write-Host "ERROR: $m" -ForegroundColor Red; exit 1 }

if (-not $Target) { Write-Host "Usage: rollback-task.ps1 <task-id | journal-file> [-Apply] [-Reset]"; exit 2 }
$inGit = $false
try { git rev-parse --is-inside-work-tree 2>$null | Out-Null; $inGit = $true } catch {}
if (-not $inGit) { Die "not inside a git repository" }

# --- find journal ---
$Journal = $null
if (Test-Path -LiteralPath $Target) { $Journal = $Target }
else {
  $slug = ($Target.ToLower() -replace '[^a-z0-9]+','-').Trim('-')
  $m = Get-ChildItem -LiteralPath $HistoryDir -Filter "*-$slug.jsonl" -ErrorAction SilentlyContinue | Sort-Object LastWriteTime -Descending | Select-Object -First 1
  if ($m) { $Journal = $m.FullName }
}
if (-not $Journal) { Die "journal not found for: $Target" }

# --- extract commits + branch from journal ---
$entries = Get-Content -LiteralPath $Journal | Where-Object { $_.Trim() } | ForEach-Object { $_ | ConvertFrom-Json }
$commits = @()
$branch = ""
foreach ($e in $entries) {
  if ($e.commit -and $commits -notcontains $e.commit) { $commits += $e.commit }
  if ($e.commits) { foreach ($c in $e.commits) { if ($commits -notcontains $c) { $commits += $c } } }
  if ($e.branch -and -not $branch) { $branch = $e.branch }
}
if ($commits.Count -eq 0) { Die "no commits recorded in journal: $Journal" }

Write-Host "== HermesCoder rollback =="
Write-Host "Journal: $Journal"
Write-Host "Commits found ($($commits.Count)):"
foreach ($c in $commits) {
  $subj = git log -1 --format='%s' $c 2>$null
  if (-not $subj) { $subj = '<unknown>' }
  Write-Host "  - $c  $subj"
}
Write-Host "Branch (from journal): $(if ($branch) { $branch } else { '<none>' })"

# --- dry-run ---
if (-not $Apply) {
  Write-Host ""
  Write-Host "DRY-RUN (no changes). To apply:"
  Write-Host "  rollback-task.ps1 '$Target' -Apply"
  if ($Reset) {
    Write-Host "--Reset requested: would run: git reset --hard <base>"
    Write-Host "WARNING: dangerous, loses uncommitted work."
  } else {
    Write-Host "Would run (per commit):"
    foreach ($c in $commits) { Write-Host "  git revert --no-edit $c" }
  }
  exit 0
}

# --- apply ---
$Current = git branch --show-current 2>$null
Write-Host "Current branch: $Current"

if ($Reset) {
  Write-Host "WARNING: -Reset -Apply will run 'git reset --hard'."
  $confirm = Read-Host "Type the branch name '$Current' to confirm hard reset"
  if ($confirm -ne $Current) { Die "confirmation mismatch; aborting" }
  $oldest = $commits[0]
  $base = git rev-parse "$oldest^" 2>$null
  if (-not $base) { Die "cannot resolve parent of oldest commit $oldest" }
  Write-Host "Resetting $Current to $base ..."
  git reset --hard $base
} else {
  Write-Host "Reverting $($commits.Count) commit(s) (oldest first)..."
  # oldest first: reverse array
  $rev = $commits.ToArray(); [array]::Reverse($rev)
  foreach ($c in $rev) {
    Write-Host "git revert --no-edit $c"
    git revert --no-edit $c
    if ($LASTEXITCODE -ne 0) { Die "revert failed at $c; resolve conflicts and re-run" }
  }
}

# --- record in journal ---
$tj = Join-Path $ScriptDir "task-journal.ps1"
if (Test-Path $tj) {
  $mode = if ($Reset) { "reset" } else { "revert" }
  & $tj append $Target rollback info --field commits="$($commits -join ',')" --field mode=$mode --field branch=$Current 2>$null | Out-Null
}

Write-Host ""
Write-Host "Rollback applied. No force-push performed."
Write-Host "To push the revert commits, follow the normal approval flow (config/approval.yaml)."
Write-Host "Status: ROLLBACK_DONE"
