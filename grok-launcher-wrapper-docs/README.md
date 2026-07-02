# Grok Launcher Wrapper - Dev Docs

**Folder:** grok-launcher-wrapper-docs

This directory contains the complete context, design, bootstrap, implementation, and notes for the "always on" Grok launcher wrapper system.

## Overview

The system provides an **always-on** choice when launching Grok (or agent sessions):

- On first `grok` (or `grok -p`, `grok agent`, etc.) in a PowerShell session, it prompts:
  ```
  [always-on] grok-smart (smart model routing) or plain grok? (s/p, default s)
  ```
- The choice is remembered for the duration of that shell session via `$env:GROK_SESSION_MODE`.
- No re-prompting until you start a new terminal.
- **Smart mode**: Automatically classifies prompts using the model router (with LLM tie-breaker for borderline cases) and launches the real `grok.exe` with the best `-m` model.
- **Plain mode**: Direct passthrough to the original grok.

This unifies the experience so users don't have to remember to type `grok-smart` vs `grok`.

## Project Context

This feature was developed as an enhancement to the `grok-model-router` project (rooted at `C:\dev\grok-model-router`).

Core components before this wrapper:
- `grok-smart.ps1` / `.sh` / `.cmd`: Explicit smart launcher that classifies the prompt and chooses between `grok-build` and `grok-composer-2.5-fast`.
- Python classifier: `scripts/grok-model-router.py` (heuristic + LLM fallback).
- In-TUI support: `skills/model-router/SKILL.md` + personas/roles for subagent model routing.
- Install script that deploys to `~/.grok`.

The wrapper (`grok.ps1`) makes the choice **always on** at the entry point.

## Bootstrap / Quick Setup

1. Clone or have the project at `C:\dev\grok-model-router`.
2. Run the installer (this deploys the wrapper, scripts, skill, etc.):
   ```powershell
   cd C:\dev\grok-model-router
   powershell -ExecutionPolicy Bypass -File install.ps1 -Force
   ```
3. The `~/.grok\bin` directory is added to your User PATH by the official Grok installer (confirmed permanent).
4. Restart any open PowerShell sessions.
5. Now simply run `grok` as usual — the prompt will appear on the first invocation in the session.

See `bootstrap.md` for full details.

## Key Files (in this docs folder)

- `README.md` (this file)
- `context.md` - Full conversation context and history
- `design.md` - Design decisions and brainstorming outcomes
- `implementation.md` - Wrapper code and logic
- `bootstrap.md` - Detailed setup and installation
- `testing.md` - Verification steps and live tests
- `future.md` - Ideas and next steps

## Current Status (as of last implementation)

- Wrapper: `bin/grok.ps1` (deployed to `~/.grok\bin\grok.ps1`)
- Memory: Per PowerShell session via environment variable
- Smart behavior: Classifier called for `-p` / prompt args; model injected via `-m`
- Plain: Direct to `grok.exe`
- Tested with plain/smart modes and various prompts
- Integrates with existing grok-smart explicit launcher and in-TUI skill

The system is fully live after running `install.ps1`.

---

**Note:** These docs were extracted and saved directly from the development session to preserve context for future work on the launcher wrapper.