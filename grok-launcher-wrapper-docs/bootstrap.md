# Bootstrap & Setup Guide

This document explains how to get the grok-launcher-wrapper (always-on) system running from a fresh clone.

## Prerequisites

- Windows + PowerShell 7+ (pwsh)
- Official Grok Build CLI already installed (`grok --version` works)
- `~/.grok\bin` is in your User PATH (done automatically by the Grok installer)

## One-Time Bootstrap

1. **Clone or have the project**
   ```powershell
   # Example location used during development
   cd C:\dev
   # git clone ... grok-model-router   (or just have the folder)
   cd grok-model-router
   ```

2. **Run the installer**
   ```powershell
   powershell -ExecutionPolicy Bypass -File install.ps1 -Force
   ```

   What it does:
   - Copies `grok.ps1` (the always-on wrapper) to `~/.grok\bin\grok.ps1`
   - Copies `grok-smart.ps1`, classifier scripts, skill, hooks, etc.
   - Updates `~/.grok\config.toml` with skill paths
   - Creates bypass `.cmd` wrapper

3. **Restart your shell**
   Open a brand new PowerShell window. The new `grok.ps1` will now be found before `grok.exe`.

## Verification

```powershell
# Should show the wrapper
Get-Command grok | Select Source

# First run in this shell should prompt
grok --help
```

Expected first-run output (example):
```
[always-on] grok-smart (smart model routing) or plain grok? (s/p, default s):
```

Type `s` or just press Enter for smart mode.

## Making It Permanent

No extra steps needed for PATH — the official Grok installer already added `~/.grok\bin` to your permanent User environment variable.

If you ever want to force it again:
```powershell
[Environment]::SetEnvironmentVariable("Path", $env:Path + ";$env:USERPROFILE\.grok\bin", "User")
```

## Re-deploying After Changes

If you edit files in `C:\dev\grok-model-router`:

```powershell
cd C:\dev\grok-model-router
powershell -ExecutionPolicy Bypass -File install.ps1 -Force
```

Then open a **new** terminal window to pick up the updated wrapper.

## Disabling the Wrapper Temporarily

```powershell
# For current shell only
$env:GROK_SESSION_MODE = 'plain'

# Or call the binary directly
& "$env:USERPROFILE\.grok\bin\grok.exe" ...
```

## Related Documentation

- `context.md` — Why this exists and history
- `design.md` — Decision process (chose per-session memory)
- `implementation.md` — How the wrapper actually works
- `testing.md` — How we validated it

This bootstrap process turns the entire "always on + per-session memory" feature live with a single command.