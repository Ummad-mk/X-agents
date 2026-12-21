<#
.SYNOPSIS
  Sync X-Agents to Antigravity and OpenCode using either a lean 'core' profile
  (low always-on token tax for daily dev) or 'full' (all 37 agents & 96 skills).
.EXAMPLE
  .\scripts\sync.ps1 -Profile core
  .\scripts\sync.ps1 -Profile full
#>
param(
  [ValidateSet("core", "full")]
  [string]$Profile = "core"
)

$ErrorActionPreference = "Stop"
$RepoRoot = Split-Path -Parent $PSScriptRoot

$CoreAgents = @(
  "boss", "manager", "self-improving-agent",
  "modular-coder", "api-designer", "data-engineer", "ui-engineer", "mobile-engineer", "brand-designer",
  "debugger", "test-writer", "qa-engineer", "ux-auditor", "dead-code-auditor",
  "code-reviewer", "cyberagent", "pentester",
  "fullstack-guard", "frontend-guard", "backend-guard", "release-manager",
  "devops", "researcher", "doc-writer", "cleaner"
)

$CoreSkills = @(
  # Orchestration, workflow & engineering core
  "team-handbook", "brainstorming", "co-work", "clean-code", "verification-before-completion",
  "systematic-debugging", "git-ops", "windows-dev", "graphify", "find-skills",
  # API & Data
  "openapi-contract-design", "api-design-principles", "graphql-schema",
  "supabase-postgres-best-practices", "prisma-database-setup",
  # Frontend, UX & Design
  "frontend-design", "unslop", "impeccable", "design-system", "mobile-responsive",
  "web-design-guidelines", "vercel-react-best-practices", "color-palette",
  "algorithmic-color-palette", "color-mode-and-theme", "ui-ux-pro-max", "ux-copy",
  "accessibility", "nielsen-usability-heuristics",
  # Mobile
  "expo-native-ui", "expo-router", "react-native-best-practices", "flutter-apply-architecture-best-practices",
  # Testing, QA, Dead Code & Security
  "test-driven-development", "webapp-testing", "playwright-best-practices", "vitest",
  "pytest-coverage", "dogfood", "exploratory-testing", "bug-report-writer",
  "dead-code", "knip-deadcode", "diff-review-protocol", "owasp-top10",
  "web-app-penetration-testing", "web-security-review", "api-security-testing",
  # DevOps, Release, Cleanup & Slash wrappers
  "containerization", "ci-pipelines", "deep-research", "github-versions", "cleaner",
  "scout", "ux", "prune", "qa"
)

function Sync-Target {
  param([string]$TargetDir, [bool]$IsPlugin)

  if (-not (Test-Path $TargetDir)) { return }
  $agDir = Join-Path $TargetDir "agents"
  $skDir = Join-Path $TargetDir "skills"
  $cmDir = Join-Path $TargetDir "commands"
  New-Item -ItemType Directory -Force -Path $agDir, $skDir, $cmDir | Out-Null

  if ($Profile -eq "full") {
    Copy-Item "$RepoRoot\agents\*.md" $agDir -Force
    Copy-Item "$RepoRoot\skills\*" $skDir -Recurse -Force
    Copy-Item "$RepoRoot\commands\*.md" $cmDir -Force
  } else {
    $desiredCmds = @()
    foreach ($cf in (Get-ChildItem "$RepoRoot\commands\*.md")) {
      $cRaw = Get-Content $cf.FullName -Raw -Encoding UTF8
      $fmMatch = [regex]::Match($cRaw, "(?s)^---\r?\n(.*?)\r?\n---")
      $include = $true
      if ($fmMatch.Success) {
        $agMatch = [regex]::Match($fmMatch.Groups[1].Value, "(?m)^agent:\s*(.+)$")
        if ($agMatch.Success) {
          $targetAg = $agMatch.Groups[1].Value.Trim().Trim('"', "'")
          $include = ($CoreAgents -contains $targetAg)
        }
      }
      if ($include) { $desiredCmds += $cf.Name }
    }

    # Remove only stale entries not in the 'core' profile (avoids Windows file locks on kept dirs)
    Get-ChildItem $agDir -Filter "*.md" | Where-Object { $CoreAgents -notcontains $_.BaseName } | Remove-Item -Force
    Get-ChildItem $skDir -Directory | Where-Object { $CoreSkills -notcontains $_.Name } | Remove-Item -Recurse -Force
    Get-ChildItem $cmDir -Filter "*.md" | Where-Object { $desiredCmds -notcontains $_.Name } | Remove-Item -Force

    foreach ($a in $CoreAgents) {
      $src = Join-Path $RepoRoot "agents\$a.md"
      if (Test-Path $src) { Copy-Item $src $agDir -Force }
    }
    foreach ($s in $CoreSkills) {
      $src = Join-Path $RepoRoot "skills\$s"
      if (Test-Path $src) { Copy-Item $src $skDir -Recurse -Force }
    }
    foreach ($cn in $desiredCmds) {
      Copy-Item (Join-Path $RepoRoot "commands\$cn") $cmDir -Force
    }
  }

  $agCount = (Get-ChildItem $agDir -Filter "*.md").Count
  $skCount = (Get-ChildItem $skDir -Directory).Count
  $cmCount = (Get-ChildItem $cmDir -Filter "*.md").Count

  # Sync plugin.json and profile-aware rules/AGENTS.md for Antigravity
  if ($IsPlugin) {
    $pluginSrc = Join-Path $RepoRoot "plugin.json"
    if (Test-Path $pluginSrc) { Copy-Item $pluginSrc (Join-Path $TargetDir "plugin.json") -Force }

    $rulesSrc = Join-Path $RepoRoot "rules\AGENTS.md"
    if (Test-Path $rulesSrc) {
      $rulesDstDir = Join-Path $TargetDir "rules"
      New-Item -ItemType Directory -Force -Path $rulesDstDir | Out-Null
      $rulesTxt = Get-Content $rulesSrc -Raw -Encoding UTF8
      $rulesTxt = [regex]::Replace(
        $rulesTxt,
        "(?m)^\d+ specialist agents, \d+ skill packs, \d+ slash commands\.(?: \([^\)]+\))?$",
        "$agCount specialist agents, $skCount skill packs, $cmCount slash commands. (active profile: $Profile)"
      )

      if ($Profile -eq "core") {
        $installedCmds = @((Get-ChildItem $cmDir -Filter "*.md").BaseName)
        $dot = [string][char]0x00B7
        $sep = " $dot "
        $arrow = [string][char]0x2192

        # Filter Callsign = Agent ID lookup list to installed core agents
        $rulesTxt = [regex]::Replace(
          $rulesTxt,
          '(?m)^(\*\*Callsign = Agent ID:\*\* )(.+)$',
          {
            param($m)
            $kept = ($m.Groups[2].Value -split [regex]::Escape($sep)) | Where-Object {
              $_ -match '=`([^`]+)`' -and ($CoreAgents -contains $Matches[1])
            }
            $m.Groups[1].Value + ($kept -join $sep)
          }
        )
        # Filter Slash Commands list to installed core commands
        $cmdPattern = '(?m)^(\x60/[a-z0-9-]+\x60' + [regex]::Escape($arrow) + '.+)$'
        $rulesTxt = [regex]::Replace(
          $rulesTxt,
          $cmdPattern,
          {
            param($m)
            $kept = ($m.Groups[1].Value -split [regex]::Escape($sep)) | Where-Object {
              $_ -match '^\x60/([a-z0-9-]+)\x60' -and ($installedCmds -contains $Matches[1])
            }
            $kept -join $sep
          }
        )
      }

      [System.IO.File]::WriteAllText((Join-Path $rulesDstDir "AGENTS.md"), $rulesTxt, [System.Text.UTF8Encoding]::new($false))
    }
  }

  Write-Output "Synced [$Profile] -> $TargetDir ($agCount agents, $skCount skills, $cmCount commands)"
}

Sync-Target -TargetDir "$env:USERPROFILE\.gemini\config\plugins\x-agents" -IsPlugin $true
if (Test-Path "$env:USERPROFILE\.config\opencode") {
  Sync-Target -TargetDir "$env:USERPROFILE\.config\opencode" -IsPlugin $false
}
