# Grok Model Router — Design

**Version:** Standalone at C:\dev\grok-model-router  
**Goal:** Maximally automate selection between Grok Build models (`grok-build` vs `grok-composer-2.5-fast`) for the best outcome on any prompt.

## Core Principles

1. **Pre-launch decision** — Use launcher (`grok-smart`) to pick model before starting the TUI.
2. **Subagent + Persona routing** — For work inside sessions, spawn subagents with model-specific personas instead of thrashing the main model.
3. **Proactive skill** — The `model-router` skill forces analysis at the start of tasks.
4. **Single source of truth** — `scripts/grok-model-router.py` for classification (heuristic + optional LLM tie-breaker).
5. **Easy install** — One script wires skills, hooks, launcher, and config into the user's Grok Build environment.
6. **Extensibility** — Support new models easily; LLM fallback for ambiguous cases.

## Architecture

### Classification Engine (`scripts/grok-model-router.py`)
- Heuristic scoring on:
  - Length
  - Keywords (long-horizon vs quick/git/image/parallel)
  - Strong phrases ("refactor the entire", "build the full", etc.)
- Returns: recommended model, confidence, reasons, BEST_MODEL=...
- **LLM Tie-Breaker**: When confidence < 68% or delta small (or `--use-llm`), calls the current Grok model with a constrained prompt asking only for the model name.
- Supports `--recommend`, `--launch`, `--json`, `--use-llm`.

### Launchers
- **Windows**: `bin/grok-smart.ps1` + `grok-smart.cmd` (bypass wrapper for execution policy)
- **Unix/macOS**: `bin/grok-smart.sh`
- Both run the classifier then exec `grok -m <model> -p "prompt"`

### In-TUI Automation
- `skills/model-router/SKILL.md`: Agentic instructions. Agent must consult it first.
- Strongly prefers `spawn_subagent` using personas that carry the model (`long-horizon` → composer, `quick-cli` → grok-build).
- Example baked-in spawn patterns are provided in the skill.

### Configuration & Hooks
- `.grok/config.toml.example`: personas, roles, subagent model routing, skills paths.
- SessionStart hook reminds user the system is active.
- Install script merges everything into `~/.grok`.

## Decision Matrix (Summary)

| Prompt Type                      | Model                  | Why |
|----------------------------------|------------------------|-----|
| Quick edits, single file, git, images | grok-build            | Native strengths, fast |
| Long-horizon, complex multi-file, detailed specs | grok-composer-2.5-fast | Better coherence & instruction following |
| Borderline / mixed signals       | LLM tie-breaker or heuristic default | Uses model for final call when unsure |

## Testing & Verification

- Direct classifier tests
- Launcher tests (with Bypass)
- LLM tie-breaker via `--use-llm` or automatic on low confidence
- Live usage: launcher + actual doc creation + commit (this document)

## Future Work

- Dynamic model discovery from `grok models`
- MCP tool for live classification inside sessions
- Learning from user overrides / feedback
- More personas and custom agent definitions

This system makes model choice invisible and optimal for Grok Build users.