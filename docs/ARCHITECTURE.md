# Grok Model Router — Architecture

## High-Level Flow

```
User Prompt
    │
    ▼
Launcher (grok-smart.ps1 / .sh)
    │
    ▼
Classifier (grok-model-router.py)
    ├── Heuristic scoring
    ├── (Borderline?) LLM tie-breaker via grok CLI
    └── Output: model + reasons + BEST_MODEL=
    │
    ▼
Launch: grok -m <chosen> -p "prompt"
    │
    OR (inside TUI)
    │
    ▼
model-router Skill
    │
    ▼
spawn_subagent(..., persona=long-horizon or quick-cli)
    │
    ▼
Persona forces the correct model for that subagent
```

## Components

### 1. Classification Engine
- Pure Python, no external deps.
- `classify(prompt)` returns structured dict.
- `query_model_for_classification()` for LLM fallback (only on low confidence or explicit flag).
- Designed to be fast and deterministic for most cases.

### 2. Launchers
- Thin wrappers that call the classifier then exec the grok binary.
- Handle platform differences (PowerShell policy on Windows).
- Support both interactive TUI and scripted use.

### 3. In-TUI System
- **Skill**: Loaded via skills paths. Description makes it trigger on most real tasks.
- **Personas**: Defined in config. Attached to subagents to override model without changing parent.
- **Hooks**: SessionStart for awareness.
- **Config**: Central place for personas, roles, and additional skill directories.

### 4. Install System
- Copies skills and hooks.
- Generates bypass wrapper.
- Merges config safely.
- Idempotent with `--force`.

## Model Routing Heuristics

See `scripts/grok-model-router.py` for exact implementation.

Strong signals for `grok-composer-2.5-fast`:
- Long prompts
- "refactor", "full implementation", "multi-file", "detailed", "long-horizon"
- Complex instruction following

Strong signals for `grok-build`:
- "quick", "fix", "single file"
- Images, video, generate
- Git, terminal, ops, parallel agents

LLM tie-breaker activates below ~68% confidence or on explicit request.

## Extensibility

- Add new models: extend the classifier + update skill matrix + config.
- New personas: add to `.grok/config.toml.example` and document.
- Custom agents: define in `.grok/agents/`.

## Data Flow for Subagents

When the main agent calls `spawn_subagent`:
1. Grok Build looks up the persona (if provided via context or role).
2. Persona definition supplies `model = "grok-..."`.
3. The subagent session starts with that model.

This is the cleanest way to get model-per-task without restarting the whole session.

## Design Decisions

- **Launcher first**: Best UX for most users.
- **Subagent preference inside TUI**: Avoids model switching friction for the user.
- **Heuristic + LLM hybrid**: Fast default, smart fallback only when needed.
- **Standalone root at C:\dev**: Easy to edit, version, and mirror privately while being usable from any Grok Build session via install.

This architecture keeps model choice mostly invisible while giving power users full control.