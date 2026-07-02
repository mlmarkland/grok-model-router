# Context and History

This document captures the development context for the Grok "always on" launcher wrapper with per-session memory.

## Background

We had previously built `grok-model-router` (at C:\dev\grok-model-router) to provide intelligent model selection between:
- `grok-build` (good for quick tasks, images, parallel work, CLI-native)
- `grok-composer-2.5-fast` (excellent for long-horizon, complex instructions, large refactors)

The explicit way to use it was `grok-smart "prompt..."` or the in-TUI `model-router` skill.

The user wanted a more seamless, "always on" experience:

> "implement a system where launching grok/agent sessions immediately ask me on run live whether I want grok-smart or grok"

## Evolution of Requirements

- Add `~/.grok\bin` to permanent PATH → Already handled by official installer (confirmed via `[Environment]::GetEnvironmentVariable`).
- Test real interactive launch.
- Not just test: implement the asking system.
- Use `/brainstorming` for the "always on" concept.
- Chose Option 2: Memory per session (ask once, remember for the shell via env var, no re-prompting until new terminal).

## Key Technical Constraints

- Grok CLI binary: `~/.grok\bin\grok.exe`
- PATH already includes `~/.grok\bin` at user level.
- Must support:
  - Plain TUI launch (`grok`)
  - Headless with prompt (`grok -p "..."`)
  - Agent sessions (`grok agent ...`)
- PowerShell preferred (user on pwsh).
- Need to avoid infinite recursion when calling the real grok.
- Classifier lives in `scripts/grok-model-router.py` (supports `--recommend`).
- Existing `grok-smart.ps1` provides the classification + launch logic.

## Brainstorming Outcome

After exploring the Grok Build launch mechanisms (from `~/.grok\docs/user-guide/`), we considered several prompting strategies. Selected "memory per session" because it provides the "always on" feeling without being annoying on every single sub-command within a working session.

## Artifacts Created During Session

- `bin/grok.ps1` — The core always-on wrapper (prompts, remembers via `$env:GROK_SESSION_MODE`, delegates with model injection when appropriate).
- Updates to `install.ps1` to deploy the wrapper.
- Documentation updates in README.
- Visual mock HTML for prompt UIs (in `docs/launch-choice-mock.html`).
- Multiple test runs confirming plain vs smart behavior and classification.

## Environment Notes

- OS: Windows (pwsh)
- Project root: `C:\dev\grok-model-router`
- Live installation target: `C:\Users\...\ .grok\`
- The wrapper must be robust to execution policy (we use Bypass for testing; `.cmd` wrapper exists for bypass in cmd.exe).

This context was saved to preserve the full rationale, decisions, and implementation details for future maintenance or extension of the launcher wrapper.