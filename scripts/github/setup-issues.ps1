<#
.SYNOPSIS
  Creates ahead's labels, weekly milestones (one per Friday) and the weekly Issues
  (one Maya + one Dina per Friday) from scripts/github/backlog.json.
  DRY RUN by default; pass -Apply to create anything.

.DESCRIPTION
  Idempotent: labels are created or updated; existing milestones and Issues (same title)
  are skipped. Maya's Issues are assigned to her login. Dina's Issues are assigned only
  when -DinaLogin is given (or "login" is filled in backlog.json); otherwise they get the
  owner:dina label and stay unassigned. Owner of this script: Maya.

.EXAMPLE
  powershell -ExecutionPolicy Bypass -File scripts/github/setup-issues.ps1
  powershell -ExecutionPolicy Bypass -File scripts/github/setup-issues.ps1 -Apply -DinaLogin dina-nash
  powershell -ExecutionPolicy Bypass -File scripts/github/setup-issues.ps1 -Apply -Weeks 1,2
#>
param(
  [switch]$Apply,
  [string]$DinaLogin = '',
  [int[]]$Weeks = @()
)

$ErrorActionPreference = 'Stop'
$gh = (Get-Command gh -ErrorAction SilentlyContinue).Source
if (-not $gh) { $gh = 'C:\Program Files\GitHub CLI\gh.exe' }
$utf8 = New-Object System.Text.UTF8Encoding($false)

# Runs gh and STOPS on any failure. PowerShell 5.1 doesn't stop on a native command's
# non-zero exit code, so without this a failed create could be skipped silently.
function Invoke-Gh {
  $out = & $gh @args
  if ($LASTEXITCODE -ne 0) {
    throw "gh $($args[0]) $($args[1]) failed (exit code $LASTEXITCODE). Nothing after this point was created; fix the error and re-run (existing items are skipped)."
  }
  return $out
}
$data = [IO.File]::ReadAllText((Join-Path $PSScriptRoot 'backlog.json'), $utf8) | ConvertFrom-Json
$repo = $data.repo
$mayaLogin = $data.people.maya.login
if (-not $DinaLogin) { $DinaLogin = $data.people.dina.login }
$mode = $(if ($Apply) { 'APPLY' } else { 'DRY RUN (nothing is created; add -Apply)' })
Write-Host "Repository: $repo   Mode: $mode   Dina login: $(if ($DinaLogin) { $DinaLogin } else { '(not set - Dina issues stay unassigned)' })" -ForegroundColor Cyan

function MilestoneTitle($w) { 'Week {0:D2} - Fri {1}' -f [int]$w.week, $w.friday }
$weekList = @($data.weeks | Where-Object { $Weeks.Count -eq 0 -or $Weeks -contains [int]$_.week })

# --- labels ---------------------------------------------------------------------------
Write-Host "`n== Labels ($($data.labels.Count))"
foreach ($l in $data.labels) {
  Write-Host "  label    $($l.name)"
  if ($Apply) { Invoke-Gh label create $l.name --repo $repo --color $l.color --description $l.description --force | Out-Null }
}

# --- milestones (one per Friday) ------------------------------------------------------
Write-Host "`n== Milestones ($($weekList.Count))"
$existingMs = @(Invoke-Gh api "repos/$repo/milestones?state=all&per_page=100" --jq '.[].title')
foreach ($w in $weekList) {
  $t = MilestoneTitle $w
  if ($existingMs -contains $t) { Write-Host "  exists   $t"; continue }
  Write-Host "  create   $t"
  if ($Apply) {
    Invoke-Gh api -X POST "repos/$repo/milestones" -f "title=$t" -f "due_on=$($w.friday)T21:00:00Z" `
      -f "description=Friday delivery: one Maya feature + one Dina feature, each tested, reviewed and merged." | Out-Null
  }
}

# --- issues ---------------------------------------------------------------------------
$issues = @($data.issues | Where-Object { $Weeks.Count -eq 0 -or $Weeks -contains [int]$_.week })
Write-Host "`n== Issues ($($issues.Count))"
$existingIssues = @(Invoke-Gh issue list --repo $repo --state all --limit 500 --json title --jq '.[].title')
$tmp = Join-Path ([IO.Path]::GetTempPath()) 'ahead-issue-body.md'

foreach ($i in $issues) {
  $w = $data.weeks | Where-Object { [int]$_.week -eq [int]$i.week }
  $ms = MilestoneTitle $w
  $isMaya = ($i.owner -eq 'maya')
  $person = $(if ($isMaya) { $data.people.maya } else { $data.people.dina })
  $assignee = $(if ($isMaya) { $mayaLogin } else { $DinaLogin })
  $labels = @("owner:$($i.owner)", "area:$($i.area)", "priority:$($i.priority)", 'type:feature')
  if ($i.contract) { $labels += 'contract-change' }
  $title = "[W$($i.week)] $($i.title)"

  $state = $(if ($existingIssues -contains $title) { 'exists ' } else { 'create ' })
  Write-Host ("  {0} {1} | {2} | {3} | {4}" -f $state, $ms, $(if ($assignee) { "@$assignee" } else { "owner:$($i.owner) (unassigned)" }), $i.branch, $title)
  if (-not $Apply -or ($existingIssues -contains $title)) { continue }

  $body = @"
**Owner:** $($person.name)$(if ($assignee) { " (@$assignee)" }) · **Due:** Friday $($w.friday) · **Branch:** ``$($i.branch)``

## PRD references
$($i.prd)
Source: ``docs/prd/Ahead_PRD_v1.0.pdf`` (index: ``docs/PRD.md``)

## Goal
$($i.goal)

## Scope
$($i.scope)

## Acceptance criteria
$($i.acceptance)

## Dependencies / interface contract
$($i.deps)
If the other developer's part isn't merged yet, build against the ``lib/domain`` interfaces with the fakes in ``test/fakes`` and switch providers when it lands.

## Security requirements
$($i.security)

## Test requirements
$($i.tests)

## Expected deliverables
$($i.deliverables)

## Done means
Tested (``flutter analyze``, ``flutter test``, ``scripts/security-scan.ps1`` / CI green), **reviewed by the other developer, and merged into ``main``**. Report the true status on Friday; never merge unfinished or insecure work to meet the deadline. Workflow: ``CLAUDE.md`` §2–§5.
"@
  [IO.File]::WriteAllText($tmp, $body, $utf8)
  $ghArgs = @('issue', 'create', '--repo', $repo, '--title', $title, '--body-file', $tmp, '--milestone', $ms)
  foreach ($lb in $labels) { $ghArgs += @('--label', $lb) }
  if ($assignee) { $ghArgs += @('--assignee', $assignee) }
  $url = Invoke-Gh @ghArgs
  Write-Host "           created: $url" -ForegroundColor Green
}
if (Test-Path $tmp) { Remove-Item $tmp }
Write-Host "`nDone ($mode)." -ForegroundColor Cyan
