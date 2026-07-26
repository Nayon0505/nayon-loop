param(
  [string]$LinearTeam = $env:LINEAR_TEAM_KEY
)

$errors = @()
$warnings = @()

function Test-Command {
  param([string]$Name)
  return $null -ne (Get-Command $Name -ErrorAction SilentlyContinue)
}

function Get-NodeMajor {
  if (-not (Test-Command "node")) {
    return $null
  }

  try {
    $versionText = (& node --version 2>$null)
    if ($LASTEXITCODE -ne 0 -or [string]::IsNullOrWhiteSpace($versionText)) {
      return $null
    }

    if ($versionText -match 'v(?<major>\d+)') {
      return [int]$Matches.major
    }
  }
  catch {
    return $null
  }

  return $null
}

Write-Host "Checking Codex prerequisites..."

if (-not (Test-Command "git")) { $errors += "git is not installed or not on PATH" }
else {
  try {
    git rev-parse --is-inside-work-tree | Out-Null
    if ($LASTEXITCODE -ne 0) {
      $errors += "The current folder is not a Git repository. Run the setup from inside the cloned Finn-loop repo."
    }
  }
  catch {
    $errors += "Git is installed, but the repository status could not be verified."
  }
}
if (-not (Test-Command "gh")) { $errors += "GitHub CLI (gh) is not installed or not on PATH" }
if (-not (Test-Command "node")) {
  $errors += "Node.js is not installed or not on PATH"
}
else {
  $nodeMajor = Get-NodeMajor
  if ($null -eq $nodeMajor -or $nodeMajor -lt 20) {
    $errors += "Node.js 20+ is required"
  }
}
if (-not (Test-Command "codex")) { $warnings += "Codex CLI is not installed yet. Install it first, then run 'codex auth login'." }

if (-not $env:LINEAR_API_KEY) {
  $errors += "LINEAR_API_KEY is not set"
}

if (-not $LinearTeam -and -not $env:LINEAR_TEAM_KEY) {
  $errors += "LINEAR_TEAM_KEY is not set"
}

if (Test-Command "gh") {
  try {
    gh auth status | Out-Null
    if ($LASTEXITCODE -ne 0) {
      $warnings += "gh is installed but auth status did not succeed"
    }
  }
  catch {
    $warnings += "gh is installed but auth status could not be verified"
  }
}

if ($warnings.Count -gt 0) {
  Write-Host "Warnings:"
  foreach ($warning in $warnings) { Write-Host " - $warning" }
}

if ($errors.Count -gt 0) {
  Write-Host "Errors:"
  foreach ($err in $errors) { Write-Host " - $err" }
  Write-Host ""
  Write-Host "Please fix the missing prerequisites before using the Codex workflow."
  exit 1
}

Write-Host "Prerequisites look ready."
Write-Host "Next steps:"
Write-Host " - run 'gh auth login' if needed"
Write-Host " - install Codex CLI and run 'codex auth login'"
Write-Host " - set LINEAR_API_KEY and LINEAR_TEAM_KEY (or pass -LinearTeam)"
Write-Host " - run this script from inside the cloned Finn-loop repository"
Write-Host " - start with the spec prompt in codex/prompts/spec.md"
