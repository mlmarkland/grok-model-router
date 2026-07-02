# grok-smart.ps1
# Maximally automated launcher for Grok Build with intelligent model selection.
#
# Usage (recommended):
#   From PowerShell:   & "$HOME\.grok\bin\grok-smart.ps1" "your prompt"
#   From cmd:          grok-smart "your prompt"
#
# This script handles Windows ExecutionPolicy issues automatically by offering
# a bypass wrapper when needed. It classifies the prompt and launches grok
# with the optimal model (grok-build or grok-composer-2.5-fast).

param(
    [Parameter(Mandatory=$true, Position=0)]
    [string]$Prompt,

    [switch]$NoLaunch,   # Just recommend, don't launch
    [switch]$Json        # Output JSON from router
)

$ErrorActionPreference = 'Stop'

# Resolve the Python classifier location portably.
# Works both from source tree and after install to ~/.grok
$possibleScriptRoots = @(
    (Split-Path -Parent $PSScriptRoot),                    # dev: next to bin/
    "$HOME\.grok",                                         # installed location
    $PSScriptRoot                                          # fallback
)

$Router = $null
foreach ($root in $possibleScriptRoots) {
    $candidate = Join-Path $root "scripts\grok-model-router.py"
    if (Test-Path $candidate) {
        $Router = $candidate
        break
    }
}

if (-not $Router) {
    Write-Error "Could not locate grok-model-router.py. Expected in one of: $($possibleScriptRoots -join ', ')\scripts"
    exit 1
}

# Helper to run Python router (with fallback)
function Invoke-Router {
    param([string[]]$RouterArgs)
    try {
        & python $Router @RouterArgs 2>&1
    } catch {
        Write-Warning "Failed to run classifier: $_"
        return $null
    }
}

Write-Host "=== grok-smart: Analyzing prompt for best model ===" -ForegroundColor Cyan

$routerArgs = @($Prompt)
if ($Json) { $routerArgs += "--json" }
if (-not $NoLaunch) { $routerArgs += "--launch" }

$result = Invoke-Router -RouterArgs $routerArgs

# Always surface the classifier output
if ($result) {
    $result | Out-Host
}

if ($LASTEXITCODE -ne 0 -or -not $result) {
    Write-Warning "Router failed or returned no result. Falling back to grok-build."
    if (-not $NoLaunch) {
        & grok -m grok-build -p $Prompt
    }
    exit 0
}

# Execution policy helper (called if user pastes or we detect issue)
function Show-ExecutionPolicyHelp {
    Write-Host ""
    Write-Host "If you see 'running scripts is disabled', run this once (as current user):" -ForegroundColor Yellow
    Write-Host 'Set-ExecutionPolicy -Scope CurrentUser -ExecutionPolicy RemoteSigned' -ForegroundColor Cyan
    Write-Host ""
    Write-Host "Easier alternative (bypass for this call only):" -ForegroundColor Yellow
    Write-Host "powershell -ExecutionPolicy Bypass -File `"$PSScriptRoot\grok-smart.ps1`" `"$Prompt`"" -ForegroundColor Cyan
}

# If we got here, the router ran successfully (it prints the selection).
# The --launch flag inside the python script already tries to exec grok.

# If the user is calling this from a restricted context, show help
$currentPolicy = Get-ExecutionPolicy -Scope CurrentUser -ErrorAction SilentlyContinue
if ($currentPolicy -eq 'Restricted' -or $currentPolicy -eq 'AllSigned') {
    Show-ExecutionPolicyHelp
}

# Provide a one-line bypass command the user can copy if this invocation was blocked
if ($env:GROK_SMART_SHOW_BYPASS) {
    Show-ExecutionPolicyHelp
}
