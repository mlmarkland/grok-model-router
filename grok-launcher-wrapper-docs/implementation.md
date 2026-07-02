# Implementation - grok.ps1 Always-On Wrapper

## Core File
`bin/grok.ps1` (deployed by install to `~/.grok\bin\grok.ps1`)

## Full Source (at time of saving)

```powershell
# grok.ps1 - Always-on wrapper for grok (grok-model-router)
# ... (see the actual file for latest version)

$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$exe = Join-Path $here 'grok.exe'
$classifier = Join-Path $here 'scripts\grok-model-router.py'

if (-not $env:GROK_SESSION_MODE) {
    Write-Host "[always-on] grok-smart (smart model routing) or plain grok? (s/p, default s): " -NoNewline -ForegroundColor Yellow
    $ans = Read-Host
    if ([string]::IsNullOrWhiteSpace($ans) -or $ans.ToLower().StartsWith('s')) {
        $env:GROK_SESSION_MODE = 'smart'
    } else {
        $env:GROK_SESSION_MODE = 'plain'
    }
    Write-Host "  Session mode set to: $($env:GROK_SESSION_MODE) (remembered until this shell ends)" -ForegroundColor DarkGray
}

if ($env:GROK_SESSION_MODE -eq 'plain') {
    & $exe @args
    exit $LASTEXITCODE
}

# Smart mode - detect prompt
$promptText = $null
$forwardArgs = @()
# ... parsing logic for -p / --single ...

if ($promptText) {
    $model = (& python $classifier $promptText --recommend 2>$null).Trim()
    if (-not $model) { $model = 'grok-build' }

    Write-Host "[always-on] smart → using model: $model" -ForegroundColor DarkCyan
    & $exe -m $model @forwardArgs
    exit $LASTEXITCODE
}

& $exe @args
exit $LASTEXITCODE
```

## Key Logic

1. **Session Memory**
   - Uses `$env:GROK_SESSION_MODE`
   - Set once via interactive prompt on first use in the shell.

2. **Prompt Detection**
   - Scans args for `-p`, `--single`, `--prompt`
   - Extracts the following value as the prompt text for classification.

3. **Classification**
   - Calls `python scripts/grok-model-router.py <prompt> --recommend`
   - Falls back to `grok-build` if classifier fails.
   - The Python script itself may call an LLM for borderline cases when `--use-llm` or low confidence.

4. **Delegation**
   - Smart + prompt → `grok.exe -m <chosen> ...`
   - Everything else → direct to `grok.exe`

## Why .ps1 (not .cmd for the main wrapper)

- Better interactive experience with `Read-Host` and colored output.
- PowerShell users (primary audience) get first-class support.
- A companion `grok-smart.cmd` (and the original `grok.exe`) remain available for cmd.exe or bypass scenarios.

## Integration Points

- Works alongside the explicit `grok-smart.ps1`
- Compatible with existing `~/.grok\config.toml` model settings
- The in-TUI `model-router` skill remains available as a second layer of intelligence inside sessions.

## Changes to Install Process

The `install.ps1` was extended to copy `bin\grok.ps1` into `~/.grok\bin\grok.ps1` and announce:
"Installed always-on grok wrapper (grok.ps1 takes precedence in PowerShell)"

## Testing Approach Used

Pre-set the environment variable to simulate choices without triggering Read-Host:
```powershell
$env:GROK_SESSION_MODE = 'smart'
& "$homeGrok\bin\grok.ps1" -p "some prompt"
```

Verified:
- Plain mode passes through cleanly (`grok --version`)
- Smart mode triggers classification and injects `-m`
- Different models chosen for quick vs complex prompts

## Edge Cases Handled

- No prompt present (plain TUI or agent start) → delegates
- Classifier returns nothing → falls back to grok-build
- User overrides mid-session via `$env:GROK_SESSION_MODE`
- Execution policy (users should rely on the `.cmd` bypass or set policy)

This implementation delivers the high-value "memory per session" experience requested.