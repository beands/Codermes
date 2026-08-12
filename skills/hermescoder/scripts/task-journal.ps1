# task-journal.ps1 — append/query HermesCoder task journal.
#
# Journal lives in .hermes/history/<YYYYMMDD>-<task-slug>.jsonl (one JSON object per line).
# Used for audit and resume-after-restart.

[CmdletBinding()]
param(
  [Parameter(Position=0)][string]$Command,
  [Parameter(Position=1, ValueFromRemainingArguments=$true)][string[]]$Rest
)

$ErrorActionPreference = "Stop"
$Root = (Get-Location).Path
$HistoryDir = Join-Path $Root ".hermes/history"
$Today = (Get-Date).ToUniversalTime().ToString("yyyyMMdd")

function Die($m) { Write-Host "ERROR: $m" -ForegroundColor Red; exit 1 }
function NowIso { (Get-Date).ToUniversalTime().ToString("yyyy-MM-ddTHH:mm:ssZ") }
function Slugify($s) { return ($s.ToLower() -replace '[^a-z0-9]+','-' -replace '^-|-$','') }

function Find-Journal($key) {
  if (Test-Path -LiteralPath $key) { return $key }
  $slug = Slugify $key
  $matches = Get-ChildItem -LiteralPath $HistoryDir -Filter "*-$slug.jsonl" -ErrorAction SilentlyContinue | Sort-Object LastWriteTime -Descending
  if ($matches) { return $matches[0].FullName }
  return $null
}

function Cmd-Append($args) {
  if ($args.Count -lt 2) { Die "append needs <task-id> <event>" }
  $taskId = $args[0]; $event = $args[1]
  $rest = if ($args.Count -gt 2) { $args[2..($args.Count-1)] } else { @() }
  $status = "info"; $taskSlug = ""
  $extra = @{}
  for ($i=0; $i -lt $rest.Count; $i++) {
    switch -Wildcard ($rest[$i]) {
      "--slug" { $taskSlug = $rest[$i+1]; $i++ }
      "--slug=*" { $taskSlug = $rest[$i] -replace '^--slug=','' }
      "--field" {
        $kv = $rest[$i+1]; $i++
        $k = ($kv -split '=',2)[0]; $v = ($kv -split '=',2)[1]
        $extra[$k] = $v
      }
      default { if ($status -eq "info" -and $rest[$i] -notlike "--*") { $status = $rest[$i] } }
    }
  }
  if (-not $taskSlug) { $taskSlug = Slugify $taskId }
  New-Item -ItemType Directory -Force -Path $HistoryDir | Out-Null
  $file = Join-Path $HistoryDir "$Today-$taskSlug.jsonl"
  $obj = [ordered]@{ ts = (NowIso); task_id = $taskId; task_slug = $taskSlug; event = $event; status = $status }
  foreach ($k in $extra.Keys) { $obj[$k] = $extra[$k] }
  $line = $obj | ConvertTo-Json -Compress -Depth 5
  Add-Content -LiteralPath $file -Value $line -Encoding UTF8
  Write-Host "Appended to $file"
  Write-Host $line
}

function Cmd-Last {
  $f = Get-ChildItem -LiteralPath $HistoryDir -Filter "*.jsonl" -ErrorAction SilentlyContinue | Sort-Object LastWriteTime -Descending | Select-Object -First 1
  if (-not $f) { Die "no journal files found in $HistoryDir" }
  Write-Host "Journal: $($f.FullName)"
  Get-Content -LiteralPath $f.FullName -Tail 1
}

function Cmd-List {
  if (-not (Test-Path $HistoryDir)) { Die "no $HistoryDir" }
  Write-Host "== Task journals =="
  Get-ChildItem -LiteralPath $HistoryDir -Filter "*.jsonl" | Sort-Object Name | ForEach-Object {
    $lines = Get-Content -LiteralPath $_.FullName
    $count = $lines.Count
    $last = $lines[-1] | ConvertFrom-Json
    Write-Host ("  {0}  entries={1}  task={2}" -f $_.Name, $count, $last.task_id)
  }
}

function Cmd-Show($args) {
  if ($args.Count -lt 1) { Die "show needs <task-id | file>" }
  $f = Find-Journal $args[0]
  if (-not $f) { Die "journal not found for: $($args[0])" }
  Write-Host "== Journal: $f =="
  Get-Content -LiteralPath $f
}

function Cmd-Resume($args) {
  if ($args.Count -lt 1) { Die "resume needs <task-id | file>" }
  $f = Find-Journal $args[0]
  if (-not $f) { Die "journal not found for: $($args[0])" }
  $entries = Get-Content -LiteralPath $f | Where-Object { $_.Trim() } | ForEach-Object { $_ | ConvertFrom-Json }
  if (-not $entries) { Write-Host "EMPTY"; return }
  $first = $entries[0]; $last = $entries[-1]
  $events = $entries | ForEach-Object { $_.event }
  $doneSteps = $entries | Where-Object { $_.event -in @("step_done","verification") -and $_.step_id } | ForEach-Object { $_.step_id } | Sort-Object -Unique
  $failedSteps = $entries | Where-Object { $_.event -eq "step_failed" -and $_.step_id } | ForEach-Object { $_.step_id } | Sort-Object -Unique
  $commits = $entries | Where-Object { $_.commit } | ForEach-Object { $_.commit }
  $pushed = ($events -contains "pushed")
  $approved = ($events -contains "approval_received")
  Write-Host "# Resume context for task $($first.task_id) (slug: $($first.task_slug))"
  Write-Host "Journal: $f"
  Write-Host "Events recorded: $($entries.Count)"
  Write-Host "Last event: $($last.event) / $($last.status)"
  Write-Host ""
  Write-Host "## Already done"
  Write-Host "- steps completed: $(($doneSteps -join ', '))"
  Write-Host "- steps failed: $(($failedSteps -join ', '))"
  Write-Host "- approval received: $approved"
  Write-Host "- pushed: $pushed"
  Write-Host "- commits: $(($commits -join ', '))"
  Write-Host ""
  Write-Host "## Next likely action"
  if (-not $doneSteps -and ($events -notcontains "plan_selected")) {
    Write-Host "- Create/select a plan, then start implementation."
  } elseif ($failedSteps) {
    Write-Host "- Fix failing steps: $($failedSteps -join ', ')"
  } elseif ($events -notcontains "verification") {
    Write-Host "- Run verification on completed steps."
  } elseif ($events -notcontains "security_check") {
    Write-Host "- Run security + agentic checks."
  } elseif (-not $approved) {
    Write-Host "- Send completion report and wait for approval command."
  } elseif (-not $pushed) {
    Write-Host "- After approval: create date-prefixed branch, commit, push."
  } else {
    Write-Host "- Task looks complete; send final report if not done."
  }
}

switch ($Command) {
  "append" { Cmd-Append $Rest }
  "last"   { Cmd-Last }
  "list"   { Cmd-List }
  "show"   { Cmd-Show $Rest }
  "resume" { Cmd-Resume $Rest }
  default  { Write-Host "Usage: task-journal.ps1 <append|last|list|show|resume> ..."; exit 2 }
}
