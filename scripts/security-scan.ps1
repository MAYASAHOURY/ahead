<#
.SYNOPSIS
  Runs ahead's security checks: Gitleaks (secrets), OSV-Scanner (vulnerable
  dependencies), flutter analyze (strict lints) and Semgrep (custom rules, in WSL).

.DESCRIPTION
  Read-only: it never changes source files, except with -RefreshAndroidLocks, which
  regenerates android/app/gradle.lockfile. Exit code 0 = all checks passed,
  1 = at least one check failed. See .claude/skills/ahead-security/SKILL.md for triage.

.EXAMPLE
  powershell -ExecutionPolicy Bypass -File scripts/security-scan.ps1
  powershell -ExecutionPolicy Bypass -File scripts/security-scan.ps1 -RefreshAndroidLocks
#>
param(
  [switch]$SkipSemgrep,
  [switch]$RefreshAndroidLocks
)

$ErrorActionPreference = 'Continue'
$root = Split-Path -Parent $PSScriptRoot
Set-Location $root
[Environment]::CurrentDirectory = $root   # so cmd.exe / native tools also start in the project root

# Pinned tool versions (update deliberately, after checking release notes and checksums).
$expected = @{ gitleaks = '8.30.1'; osv = '2.7.1'; semgrep = '1.185.0' }

# Make sure user-level tools are visible even in an older terminal.
$env:Path = [Environment]::GetEnvironmentVariable('Path', 'Machine') + ';' + [Environment]::GetEnvironmentVariable('Path', 'User')

$results = New-Object System.Collections.Generic.List[object]
function Add-Result($name, $ok, $detail) {
  $results.Add([pscustomobject]@{ Check = $name; Result = $(if ($ok) { 'PASS' } else { 'FAIL' }); Detail = $detail })
}
function Section($title) { Write-Host ''; Write-Host "=== $title ===" -ForegroundColor Cyan }

function Test-Tool($exe) { return [bool](Get-Command $exe -ErrorAction SilentlyContinue) }

# --- optional: refresh Android dependency locks -----------------------------------
if ($RefreshAndroidLocks) {
  Section 'Refreshing Android Gradle dependency locks'
  if (-not $env:JAVA_HOME -and (Test-Path 'C:\Program Files\Android\Android Studio\jbr')) {
    $env:JAVA_HOME = 'C:\Program Files\Android\Android Studio\jbr'
  }
  $android = Join-Path $root 'android'
  & (Join-Path $android 'gradlew.bat') -p $android --quiet :app:dependencies --write-locks | Out-Null
  $code = $LASTEXITCODE
  Add-Result 'Android lock refresh' ($code -eq 0) "gradlew exit $code"
}

# --- 1. Gitleaks: secrets ------------------------------------------------------------
Section 'Gitleaks (secrets)'
if (Test-Tool 'gitleaks') {
  $v = (& gitleaks version).Trim()
  if ($v -ne $expected.gitleaks) { Write-Warning "gitleaks $v installed, expected $($expected.gitleaks)" }
  & gitleaks dir . --config .gitleaks.toml --redact --no-banner --exit-code 1
  $code = $LASTEXITCODE
  Add-Result 'Gitleaks: working tree' ($code -eq 0) $(if ($code -eq 0) { 'no secrets found' } else { "exit $code (see output above)" })

  & git rev-parse --verify --quiet HEAD *> $null
  if ($LASTEXITCODE -eq 0) {
    & gitleaks git . --config .gitleaks.toml --redact --no-banner --exit-code 1
    $code = $LASTEXITCODE
    Add-Result 'Gitleaks: git history' ($code -eq 0) $(if ($code -eq 0) { 'no secrets in history' } else { "exit $code" })
  } else {
    Add-Result 'Gitleaks: git history' $true 'skipped: no commits yet'
  }
} else {
  Add-Result 'Gitleaks' $false 'gitleaks not found (expected in C:\Users\2026\.local\bin)'
}

# --- 2. OSV-Scanner: vulnerable dependencies ----------------------------------------
Section 'OSV-Scanner (dependencies)'
if (Test-Tool 'osv-scanner') {
  $lockArgs = @('-L', 'pubspec.lock')
  $gradleLock = 'android/app/gradle.lockfile'
  if (Test-Path $gradleLock) { $lockArgs += @('-L', $gradleLock) } else { Write-Warning "$gradleLock missing: run with -RefreshAndroidLocks" }
  & osv-scanner scan source --config osv-scanner.toml @lockArgs
  $code = $LASTEXITCODE
  $detail = switch ($code) { 0 { 'no known vulnerabilities' } 1 { 'vulnerabilities found (see output)' } 128 { 'no packages found' } default { "error, exit $code" } }
  Add-Result 'OSV-Scanner' ($code -eq 0) $detail
  if ((Test-Path $gradleLock) -and ((Get-Item $gradleLock).LastWriteTime -lt (Get-Item 'pubspec.lock').LastWriteTime)) {
    Write-Warning 'gradle.lockfile is older than pubspec.lock; plugins may have changed. Re-run with -RefreshAndroidLocks.'
  }
} else {
  Add-Result 'OSV-Scanner' $false 'osv-scanner not found (expected in C:\Users\2026\.local\bin)'
}

# --- 3. flutter analyze: strict lints -----------------------------------------------
Section 'flutter analyze'
if (Test-Tool 'flutter') {
  cmd /c "flutter analyze --no-pub 2>&1"
  $code = $LASTEXITCODE
  Add-Result 'flutter analyze' ($code -eq 0) $(if ($code -eq 0) { 'no issues' } else { "exit $code" })
} else {
  Add-Result 'flutter analyze' $false 'flutter not found on PATH'
}

# --- 4. Semgrep (WSL): custom rules -------------------------------------------------
if (-not $SkipSemgrep) {
  Section 'Semgrep (WSL)'
  if (Test-Tool 'wsl') {
    & wsl.exe -d Ubuntu --cd $root -- bash scripts/semgrep-scan.sh
    $code = $LASTEXITCODE
    Add-Result 'Semgrep: rule tests + scan' ($code -eq 0) $(if ($code -eq 0) { 'rule tests pass, no findings' } else { "exit $code (see output)" })
  } else {
    Add-Result 'Semgrep' $false 'WSL not available'
  }
}

# --- summary -------------------------------------------------------------------------
Section 'Summary'
$results | Format-Table -AutoSize | Out-String -Width 200 | Write-Host
if ($results | Where-Object { $_.Result -eq 'FAIL' }) { exit 1 } else { exit 0 }
