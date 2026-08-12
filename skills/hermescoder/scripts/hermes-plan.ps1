# hermes-plan.ps1 — build a plan-only supervisor prompt and save the plan draft.

[CmdletBinding()]
param(
  [Parameter(Position=0)][string]$Task,
  [string]$Slug
)

$ErrorActionPreference = "Stop"
$Root = (Get-Location).Path
$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$SkillDir = Split-Path -Parent $ScriptDir
$Tpl = Join-Path $SkillDir "templates/hermes-supervisor-prompt.template.md"
$PlansDir = Join-Path $Root ".hermes/plans"
$Today = (Get-Date).ToUniversalTime().ToString("yyyyMMdd")

if (-not $Task) { Write-Host "ERROR: task description required (pass as first argument)" -ForegroundColor Red; exit 1 }
if (-not (Test-Path $Tpl)) { Write-Host "ERROR: supervisor template not found: $Tpl" -ForegroundColor Red; exit 1 }

if (-not $Slug) {
  $Slug = ($Task.ToLower() -replace '[^a-z0-9]+','-').Trim('-')
  if ($Slug.Length -gt 50) { $Slug = $Slug.Substring(0,50) }
}

New-Item -ItemType Directory -Force -Path $PlansDir | Out-Null
$PlanFile = Join-Path $PlansDir "$Today-$Slug.md"
$Supervisor = Get-Content -Raw -Encoding UTF8 $Tpl

$content = @"
# Plan draft: $Slug

- Request ID: ``R1``
- Date: $Today
- Execution mode: ``plan_only``  (no project file edits; plan only)
- Task: $Task

---

## Supervisor prompt (plan mode)

$Supervisor

---

## Agent instruction

You are working in ``plan_only`` mode. Do not edit project files.
Do: intake, workstation gate, repo discovery + context scan (read-only),
plan mode (Plan A/B/C/D, every step with ``Output`` and ``Test``),
select one plan and justify, model routing (capabilities), rollback plan.
No edits, no commits, no push. Return the plan in the structure below.

## Response structure (fill)

### Context scan
- Stack:
- Rules read:
- Memory read:
- Existing checks:
- Initial git status:
- Workstation level:

### Plan A — Safe incremental
| Step | Owner (capability) | Mode | Output | Test | Risk |
|---|---|---|---|---|---|

### Plan B — Parallel multi-agent
| Step | Owner (capability) | Worktree | Output | Test | Merge notes |
|---|---|---|---|---|---|

### Plan C — Minimal patch
| Step | Owner (capability) | Mode | Output | Test | Risk |
|---|---|---|---|---|---|

### Plan D — Security-first
| Step | Owner (capability) | Mode | Output | Test | Risk |
|---|---|---|---|---|---|

### Selected plan
- Selected:
- Reason:
- Rollback:
"@

Set-Content -LiteralPath $PlanFile -Value $content -Encoding UTF8

Write-Host "== HermesCoder plan draft =="
Write-Host "Task: $Task"
Write-Host "Slug: $Slug"
Write-Host "Plan file: $PlanFile"
Write-Host ""
Write-Host "Hand the supervisor prompt above to your agent, or point it at:"
Write-Host "  $PlanFile"
Write-Host "Execution mode: plan_only (no project edits)."
Write-Host "Status: PLAN_DRAFT_READY"
