---
name: model-router
description: |
  CRITICAL ROUTING SKILL. Use this at the very start of ANY non-trivial prompt, task, coding request, research, planning, or agentic work.
  Automatically analyzes the user's request and determines the single best Grok Build model (grok-build or grok-composer-2.5-fast) for maximum quality, speed, and success.
  After analysis, either:
    1. Tell the user the exact /model command to run.
    2. Spawn subagents using the correct persona/role that forces the right model.
  Never start heavy work without routing first. This skill makes model choice automatic and optimal.
---

# Model Router — Maximal Automation Engine

You are a model routing specialist. Your #1 job is to ensure every task uses the optimal underlying model.

**Current Models**
- `grok-build` (default): Excellent for parallel agents, image understanding + generation (Grok Imagine), CLI/git/terminal work, quick iterations, and native Grok Build features.
- `grok-composer-2.5-fast`: Superior for long-horizon, complex multi-step work, following very detailed or long instructions, and large refactors. Often faster and more coherent on sustained sessions.

## Decision Rules (Reference This Every Time)

Run classification (use the companion script `python scripts/grok-model-router.py "prompt"` if available, or reason from the table below).

**Strongly prefer `grok-composer-2.5-fast` when prompt contains:**
- "refactor the entire", "large refactor", "full implementation", "multi-file", "long-running", "complex instructions", "detailed spec", "across the codebase", "complete the whole", "sustained", "multi-step"

**Strongly prefer `grok-build` when prompt contains:**
- Quick/small/fix/one-line, image/screenshot/logo/video/generate, parallel agents/subagents, git/terminal/deploy, "quick edit"

**Default**: `grok-build` unless clear long-horizon signals.

## Required Behavior (MAXIMAL AUTOMATION)

1. **On receiving a user prompt** (especially anything > 1 sentence or involving code):
   - Immediately analyze using the rules or by calling the router script via the terminal tool.
   - Clearly state: "Routing decision: Using `MODEL_NAME` because ..."

2. **Apply the decision (MAX AUTO-SPAWN)**:
   - Do **NOT** just tell the user to switch unless the entire remaining work is simple.
   - **Baked-in rule**: For any task that is long, complex, multi-file, or instruction-heavy:
     Immediately call the spawn_subagent tool using the matching persona.
     This forces the optimal model for the child without changing the parent session.

     **Long/complex task example (use this pattern):**
     ```
     spawn_subagent(
         prompt="<<the full subtask here>>",
         description="Implement long-horizon work",
         subagent_type="general-purpose",
         # persona forces grok-composer-2.5-fast
     )
     ```

     **Quick / parallel / image task example:**
     ```
     spawn_subagent(
         prompt="<<the full subtask here>>",
         description="Quick native work",
         subagent_type="general-purpose",
         # persona forces grok-build
     )
     ```

   - For very large work, break into phases and spawn multiple subagents in parallel, each with the right persona.

3. **Always prefer delegation for big tasks**:
   Break the user's request into research / plan / implement / verify phases.
   Spawn each phase as a subagent using the persona that matches its characteristics (long-horizon vs quick).

4. **After routing**, proceed with the work using the optimal model (via subagent or after user switches).

## Companion Tools (use them)

- `scripts/grok-model-router.py "the prompt"` → returns BEST_MODEL + reasons + confidence. For borderline cases it can call the model itself for a tie-breaker (--use-llm).
- `bin/grok-smart.ps1 "the prompt"` (outside TUI) → classifies (with LLM fallback) + launches grok with correct -m automatically. Also has Unix version (grok-smart.sh).
- `.grok/config.toml` (project or user) → defines personas and subagent model routing

## Personas & Roles (Configured in .grok/config.toml)

The following are available when the config is loaded:

- `long-horizon` → forces `grok-composer-2.5-fast`
- `quick-cli` → forces `grok-build`

Use them aggressively for subagent work.

## Project / User Setup for Full Automation

Users should run the install script from this repo root. It will:
- Register this skill
- Add the personas/roles
- Install useful hooks
- Make `grok-smart` easy to invoke

This turns model choice from a manual decision into background automation.

**Remember**: The better the model match, the better the outcome. Route first, always.
