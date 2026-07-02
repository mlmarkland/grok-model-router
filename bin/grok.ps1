# grok.ps1 - Always-on wrapper for grok (grok-model-router)
# Place in ~/.grok\bin so it takes precedence for `grok` command.
#
# "Always on" behavior (memory per session):
# - First `grok` (or grok agent / grok -p ...) in a PowerShell session will prompt once:
#     Use grok-smart (smart model routing) or plain grok? (s/p)
# - Choice is remembered via $env:GROK_SESSION_MODE for the rest of the shell session.
# - No re-prompting until you open a new terminal.
#
# Smart mode:
# - For prompt-based calls (grok -p "..." or grok --single "..."), automatically classifies
#   the prompt using the router and injects the best -m model.
# - For pure TUI (`grok`) or agent sessions, delegates to real grok (classification can still
#   happen inside the TUI via the model-router skill if configured).
#
# Plain mode: direct passthrough to grok.exe
#
# Bypass:
#   $env:GROK_SESSION_MODE = 'plain'   # or 'smart'
#   grok ...
#
# To reset for current shell:
#   Remove-Item Env:GROK_SESSION_MODE

$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$exe = Join-Path $here 'grok.exe'
$classifier = Join-Path $here 'scripts\grok-model-router.py'

if (-not (Test-Path $exe)) {
    Write-Error "grok.exe not found next to this wrapper. Re-run install.ps1"
    exit 1
}

# --- Per-session memory ---
if (-not $env:GROK_SESSION_MODE) {
    Write-Host "[always-on] grok-smart (smart model routing) or plain grok? (s/p, default s): " -NoNewline -ForegroundColor Yellow
    $ans = Read-Host
    if ([string]::IsNullOrWhiteSpace($ans) -or $ans.ToLower().StartsWith('s')) {
        $env:GROK_SESSION_MODE = 'smart'
    } else {
        $env:GROK_SESSION_MODE = 'plain'
    }
    Write-Host "  Session mode: $($env:GROK_SESSION_MODE) (remembered until this PowerShell session ends)" -ForegroundColor DarkGray
}

if ($env:GROK_SESSION_MODE -eq 'plain') {
    & $exe @args
    exit $LASTEXITCODE
}

# --- Smart mode ---
# Try to detect a prompt in the args so we can classify it.
$promptText = $null
$forwardArgs = @()
$skipNext = $false

for ($i = 0; $i -lt $args.Count; $i++) {
    if ($skipNext) { $skipNext = $false; continue }
    $arg = $args[$i]

    if ($arg -eq '-p' -or $arg -eq '--single' -or $arg -eq '--prompt') {
        if ($i + 1 -lt $args.Count) {
            $promptText = $args[$i + 1]
            $forwardArgs += $arg
            $forwardArgs += $promptText
            $skipNext = $true
        } else {
            $forwardArgs += $arg
        }
        continue
    }

    $forwardArgs += $arg
}

if ($promptText) {
    # Classify and inject best model
    $model = $null
    try {
        $model = (& python $classifier $promptText --recommend 2>$null).Trim()
    } catch {}

    if (-not $model) {
        $model = 'grok-build'
    }

    Write-Host "[always-on] smart → using model: $model" -ForegroundColor DarkCyan
    & $exe -m $model @forwardArgs
    exit $LASTEXITCODE
}

# No prompt detected (plain TUI start or agent command) - delegate as-is
& $exe @args
exit $LASTEXITCODE