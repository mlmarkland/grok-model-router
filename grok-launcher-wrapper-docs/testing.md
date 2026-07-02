# Testing & Verification Guide

This document records how the always-on launcher wrapper was tested during development.

## Pre-Test Setup

All tests below were run from PowerShell with execution policy bypass when needed:

```powershell
powershell -ExecutionPolicy Bypass -File ...
```

## 1. Basic Deployment Verification

After `install.ps1 -Force`:

```powershell
$homeGrok = "$env:USERPROFILE\.grok"
Test-Path "$homeGrok\bin\grok.ps1"          # True
Test-Path "$homeGrok\bin\grok-smart.ps1"    # True
Test-Path "$homeGrok\scripts\grok-model-router.py"  # True
```

Also confirmed `grok.ps1` appears in `Get-Command grok`.

## 2. Session Memory Test (Option 2)

**Plain mode simulation** (pre-setting the env skips the interactive prompt):

```powershell
$env:GROK_SESSION_MODE = 'plain'
& "$homeGrok\bin\grok.ps1" --version
# Expected: grok 0.2.81 ... (direct from grok.exe)
```

**Smart mode + quick prompt**:

```powershell
$env:GROK_SESSION_MODE = 'smart'
& "$homeGrok\bin\grok.ps1" -p "Quick fix a small bug in one file"
# Expected output includes:
# [always-on] smart → using model: grok-build
```

**Smart mode + complex prompt**:

```powershell
$env:GROK_SESSION_MODE = 'smart'
& "$homeGrok\bin\grok.ps1" -p "Refactor the entire model router with long-horizon planning, docs and tests"
# Expected: model often becomes grok-composer-2.5-fast (or whatever classifier chooses)
```

## 3. LLM Tie-Breaker Test

```powershell
python scripts\grok-model-router.py "Write a short improvement note and sketch a small refactor" --use-llm
# Should show "LLM tie-breaker" in reasons and potentially switch models
```

## 4. Real Interactive Behavior (in a fresh shell)

1. Close all PowerShell windows.
2. Open a brand new one.
3. Type `grok --help`
4. You should see the one-time prompt:
   ```
   [always-on] grok-smart (smart model routing) or plain grok? (s/p, default s):
   ```
5. Answer once. Subsequent `grok` commands in the same window should not re-ask.

## 5. Edge Cases Verified

- No prompt argument (plain TUI): delegates cleanly
- Agent command: `grok agent stdio` delegates (wrapper still intercepts the choice logic)
- Passing existing `-m`: currently overridden by smart (known limitation, acceptable for v1)
- Classifier failure: falls back to `grok-build`
- Setting env mid-session changes behavior for next call

## 6. Visual Artifacts

- `docs/launch-choice-mock.html` — Browser mockups of the per-session prompt flow (created during visual companion phase)

## Recommended Regression Suite

After any change to `bin\grok.ps1` or `install.ps1`:

1. Run `install.ps1 -Force`
2. Open **new** shell
3. Test one plain + one smart prompt invocation
4. Confirm no re-prompt within the shell
5. Confirm correct model selection for a complex prompt

All of the above passed during the development session. The system is considered live and functional.