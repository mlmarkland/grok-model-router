# grok-smart.ps1
# Maximally automated launcher for Grok Build with intelligent model selection.
#
# Usage:
#   .\bin\grok-smart.ps1 "Your task description here"
#   grok-smart "Implement the full feature following the spec"
#
# It will classify the prompt using the router and launch `grok` with the optimal model.
# This is the primary way to get automatic model switching before even entering the TUI.

param(
    [Parameter(Mandatory=$true, Position=0)]
    [string]$Prompt,

    [switch]$NoLaunch,   # Just recommend, don't launch
    [switch]$Json        # Output JSON from router
)

$Root = Split-Path -Parent $PSScriptRoot
$Router = Join-Path $Root "scripts\grok-model-router.py"

if (-not (Test-Path $Router)) {
    Write-Error "Router script not found at $Router"
    exit 1
}

Write-Host "=== grok-smart: Analyzing prompt for best model ===" -ForegroundColor Cyan

$args = @($Prompt)
if ($Json) { $args += "--json" }
if (-not $NoLaunch) { $args += "--launch" }

& python $Router @args

if ($LASTEXITCODE -ne 0) {
    Write-Warning "Router failed. Falling back to default grok-build"
    if (-not $NoLaunch) {
        & grok -m grok-build -p $Prompt
    }
}
