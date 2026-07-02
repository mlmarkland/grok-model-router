# Grok Model Router — Design (Standalone Version)

This is the standalone, maximally automated version of the model routing system.

See the full original design at the time of extraction in the harness repo (or the version in this docs folder).

## Core Principles for Maximal Automation

1. Decide **before** work starts when possible (launcher).
2. Use subagents + personas for delegation (no main session model thrashing).
3. Make the skill proactive and hard to ignore.
4. One source of truth for classification (the Python script).
5. Easy install that wires everything into the user's Grok Build environment.

## Key Components

- `bin/grok-smart.ps1` — pre-TUI automation
- `scripts/grok-model-router.py` — pure classification engine
- `skills/model-router/SKILL.md` — agentic reference + instructions
- Config + hooks for persistence

## Future Enhancements (ideas)

- Support more models dynamically by querying `grok models`
- Add a small MCP server or tool for live classification
- Background learning from user overrides
- Integration with custom agents

This system is designed to live at C:\dev\grok-model-router and be mirrored privately.
