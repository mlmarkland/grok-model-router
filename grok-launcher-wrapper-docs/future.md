# Future Work & Ideas

This document captures high-value follow-up ideas that came out of the "always on" launcher wrapper development.

## Short-term Polish

- Make the prompt nicer (use `choice` or a small menu instead of raw Read-Host)
- Add color and better formatting
- Support `GROK_LAUNCHER=smart|plain` as an environment variable that skips the prompt entirely (great for scripts/CI)
- Detect when user already passed `-m` and respect it even in smart mode

## Medium-term Enhancements

- **Per-project memory**: Store choice in a `.grok/launcher-mode` file in the current directory (or git root) so different projects can have different defaults.
- **Remember last N choices**: Persist to a small JSON file in `~/.grok` with timestamps so we can offer "use same as last time?" or statistics.
- **Agent session awareness**: When `grok agent ...` is detected, perhaps default more aggressively to smart or offer different options.
- **Cmd.exe first-class support**: Improve `grok.cmd` to do the prompt directly (or call a helper) instead of always going through PowerShell.
- **WSL / Git Bash compatibility**: Provide a bash version of the wrapper logic.

## Longer-term / "Always On" Evolution

- Integrate the choice into Grok's own config system (`[launcher] default = "smart"`)
- Make the prompt appear inside the TUI on first message instead of (or in addition to) the command line
- Telemetry / learning: Optionally record which mode users pick most often for which kinds of prompts (privacy respecting)
- Combine with the in-TUI `model-router` skill so the outer choice and inner skill are consistent

## Documentation

- Consider moving the contents of `grok-launcher-wrapper-docs/` into the main `docs/` once the feature stabilizes.
- Add a "Troubleshooting the wrapper" section to the main README.

## Related Systems

- The original `grok-model-router` classifier and skill remain useful as building blocks.
- The visual mock (`launch-choice-mock.html`) can be expanded into a proper onboarding demo.

These ideas were noted during the brainstorming and implementation but were kept out of the initial delivery to focus on the high-value "memory per session" core request.

Contributions or experiments in these directions are welcome.