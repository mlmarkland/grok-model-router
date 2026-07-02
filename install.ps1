<#
.SYNOPSIS
  Maximally installs the grok-model-router system for automatic model switching.

.DESCRIPTION
  - Registers the model-router skill
  - Merges configuration (personas, subagent routing, hooks)
  - Makes the smart launcher discoverable
  - Updates ~/.grok/config.toml with additional skill paths

.USAGE
  cd C:\dev\grok-model-router
  .\install.ps1
#>

param(
    [switch]$Force
)

$ErrorActionPreference = "Stop"
$Root = $PSScriptRoot
$UserGrok = "$HOME\.grok"

Write-Host "=== Installing grok-model-router for maximal automation ===" -ForegroundColor Cyan

# 1. Ensure directories
New-Item -ItemType Directory -Force -Path "$UserGrok\skills", "$UserGrok\hooks", "$UserGrok\bin" | Out-Null

# 2. Link / copy the skill (use junction for live updates if possible)
$SkillSource = Join-Path $Root "skills\model-router"
$SkillDest = Join-Path $UserGrok "skills\model-router"

if (Test-Path $SkillDest) {
    if ($Force) { Remove-Item $SkillDest -Recurse -Force }
    else { Write-Host "Skill already exists. Use -Force to overwrite." -ForegroundColor Yellow }
} 

if (-not (Test-Path $SkillDest)) {
    # Copy for simplicity and portability (user can re-run install after changes)
    Copy-Item -Recurse -Force $SkillSource $SkillDest
    Write-Host "Installed skill: model-router" -ForegroundColor Green
}

# 3. Install the smart launcher to user bin
$Launcher = Join-Path $Root "bin\grok-smart.ps1"
$LauncherDest = Join-Path $UserGrok "bin\grok-smart.ps1"
Copy-Item -Force $Launcher $LauncherDest
Write-Host "Installed launcher: grok-smart.ps1" -ForegroundColor Green

# 3b. Copy the Python classifier scripts (needed by launcher)
$ScriptsSource = Join-Path $Root "scripts"
$ScriptsDest = Join-Path $UserGrok "scripts"
New-Item -ItemType Directory -Force -Path $ScriptsDest | Out-Null
Copy-Item -Recurse -Force (Join-Path $ScriptsSource "*") $ScriptsDest
Write-Host "Installed classifier scripts" -ForegroundColor Green

# 3c. Deploy the always-on grok wrapper (intercepts `grok` in this PATH dir)
# This makes "grok" always-on: prompts once per shell session for grok-smart vs plain.
$WrapperSource = Join-Path $Root "bin\grok.ps1"
$WrapperDest = Join-Path $UserGrok "bin\grok.ps1"
Copy-Item -Force $WrapperSource $WrapperDest
Write-Host "Installed always-on grok wrapper (grok.ps1 takes precedence in PowerShell)" -ForegroundColor Green

# 3c. Create a .cmd wrapper that bypasses execution policy (for cmd.exe and restricted PowerShell)
$CmdWrapper = Join-Path $UserGrok "bin\grok-smart.cmd"
@"
@echo off
powershell -ExecutionPolicy Bypass -File "%~dp0grok-smart.ps1" %*
"@ | Out-File -FilePath $CmdWrapper -Encoding ASCII -Force
Write-Host "Installed bypass wrapper: grok-smart.cmd (use from cmd or when policy blocks)" -ForegroundColor Green

# 4. Merge config (personas + subagent models + skill paths)
$ConfigPath = Join-Path $UserGrok "config.toml"
$ConfigExample = Join-Path $Root ".grok\config.toml.example"

if (-not (Test-Path $ConfigPath)) {
    Copy-Item $ConfigExample $ConfigPath
    Write-Host "Created initial ~/.grok/config.toml" -ForegroundColor Green
}

# Append our paths if not present
$ConfigContent = Get-Content $ConfigPath -Raw

$PathsBlock = @"

[skills]
paths = [
    "$($Root -replace '\\','/')/skills"
]

"@

if ($ConfigContent -notmatch "grok-model-router") {
    Add-Content -Path $ConfigPath -Value $PathsBlock
    Write-Host "Added skill path to config" -ForegroundColor Green
}

# 5. Install hooks
$HookSource = Join-Path $Root ".grok\hooks\session-start.json"
$HookDest = Join-Path $UserGrok "hooks\session-start-router.json"
Copy-Item -Force $HookSource $HookDest
Write-Host "Installed SessionStart hook for router awareness" -ForegroundColor Green

# 6. Make launcher easy to call (add to PATH suggestion)
Write-Host ""
Write-Host "=== Installation complete ===" -ForegroundColor Green
Write-Host "Recommended next steps:"
Write-Host "1. Restart any running Grok Build sessions (or run 'grok' again)"
Write-Host "2. Use the smart launcher from anywhere:"
Write-Host "     powershell -File $LauncherDest `"your prompt here`""
Write-Host "   or add $UserGrok\bin to your PATH and call: grok-smart `"prompt`""
Write-Host "3. Inside TUI, the 'model-router' skill is now active and will be consulted automatically."
Write-Host ""
Write-Host "To get the absolute latest automation, re-run this install after pulling updates."
