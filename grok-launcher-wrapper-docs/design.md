# Design Decisions - "Always On" Grok Launcher Wrapper

## Goal
Make launching Grok (TUI, headless, agent sessions) an "always on" experience that asks the user whether to use the intelligent model router (grok-smart) or plain Grok, without being intrusive.

## Brainstorming Options Considered

We explored several strategies for the prompt timing and memory:

1. **Every single launch** (including every `grok -p` and sub-commands)
2. **With memory per session** ← Selected (Option 2)
3. **Only interactive TUI** (headless always smart)
4. **Persistent config** (never asks after first time unless flag used)

## Selected Design: Memory Per Session

**Behavior:**
- On the very first `grok` (or `grok -p ...` / `grok agent`) in a fresh PowerShell session, show a one-time prompt.
- Store the choice in `$env:GROK_SESSION_MODE` (persists only for the lifetime of that pwsh process).
- All subsequent `grok` invocations in the same shell use the remembered choice silently.
- New terminal window = new prompt.

**Rationale (high value conclusions):**
- Gives the "always on" feeling the user wanted.
- Avoids prompt fatigue inside a long working session.
- Simple to implement (no files, no config mutation).
- Easy to override mid-session: `$env:GROK_SESSION_MODE = 'plain'`
- Works naturally with both interactive TUI and prompt-based launches.

## Prompt Style

Interactive and minimal:
```
[always-on] grok-smart (smart model routing) or plain grok? (s/p, default s):
```

Defaults to smart (the more powerful experience).

## Smart Mode Behavior

When session mode = `smart`:
- If a prompt is detected in the arguments (`-p`, `--single`, etc.):
  - Run the classifier (`grok-model-router.py --recommend`)
  - Launch real `grok.exe` with `-m <chosen-model>` + original args
  - Classifier may invoke LLM tie-breaker for borderline cases
- If no prompt (plain TUI start or most agent commands):
  - Just delegate to `grok.exe` (the in-TUI `model-router` skill can still be used inside)

## Plain Mode Behavior

Direct passthrough:
```powershell
& "$PSScriptRoot\grok.exe" @args
```

## Wrapper Location & Precedence

- Deployed to `~/.grok\bin\grok.ps1`
- Because `~/.grok\bin` is early in PATH, PowerShell finds `grok.ps1` before `grok.exe`
- `grok.exe` remains untouched for direct calls or other shells
- Also deploys `grok-smart.cmd` for cmd.exe bypass scenarios

## Scope Decisions

- **Agent sessions**: Wrapper intercepts `grok agent ...` but usually delegates (no initial prompt to classify). Future enhancement possible.
- **Headless with -p**: Full smart classification + model injection.
- **Bypass**: `$env:GROK_SESSION_MODE` or `GROK_LAUNCHER=plain`
- **Cross-shell**: Memory is per-PowerShell process (not shared with cmd or WSL in same terminal).

## Visual / UX

A local HTML mock was created during development:
`docs/launch-choice-mock.html`

It demonstrates the per-session memory flow vs always-asking.

## Trade-offs Accepted

- Prompt only works nicely in interactive PowerShell (Read-Host).
- For pure non-interactive / CI use, users should pre-set the env var or use `grok-smart` explicitly.
- No persistent preference across days (by design for "always on" freshness).

This design was the high-value conclusion from the brainstorming session.