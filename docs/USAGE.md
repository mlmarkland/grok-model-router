# Grok Model Router — Usage

## Quick Start (Recommended)

After cloning or having the project at `C:\dev\grok-model-router`:

```powershell
cd C:\dev\grok-model-router
.\install.ps1
```

Then:

**Windows (PowerShell):**
```powershell
& "$HOME\.grok\bin\grok-smart.ps1" "your prompt here"
```

**Windows (cmd.exe):**
```cmd
grok-smart your prompt here
```

**macOS / Linux / WSL:**
```bash
chmod +x bin/grok-smart.sh
bin/grok-smart.sh "your prompt here"
```

The launcher classifies your prompt and launches `grok` with the optimal model automatically.

## Inside Grok Build TUI

The `model-router` skill is automatically available after install.

Just start working. The agent will consult the skill and:

- Recommend `/model grok-xxx`
- Or (preferred) spawn subagents using the correct persona:
  - `long-horizon` persona → uses grok-composer-2.5-fast
  - `quick-cli` persona → uses grok-build

Example interaction:
> User: Refactor the entire classifier with tests and docs
> Agent: [consults model-router] Routing decision: grok-composer-2.5-fast
> Agent: Spawning subagent with long-horizon persona...

## Manual Classification

```powershell
cd C:\dev\grok-model-router

# Just get the model
python scripts/grok-model-router.py "prompt" --recommend

# Full analysis
python scripts/grok-model-router.py "prompt"

# Force LLM tie-breaker
python scripts/grok-model-router.py "prompt" --use-llm

# Launch directly
python scripts/grok-model-router.py "prompt" --launch
```

## Configuration

See `.grok/config.toml.example` (copied to `~/.grok/config.toml` by install).

You can add more personas or override models for subagent types.

## Testing the Launcher

```powershell
# Safe test (no launch)
powershell -ExecutionPolicy Bypass -File bin\grok-smart.ps1 "test prompt" -NoLaunch
```

## Troubleshooting

**PowerShell says scripts are disabled:**
- The `grok-smart.cmd` wrapper handles this automatically.
- Or run: `Set-ExecutionPolicy -Scope CurrentUser RemoteSigned`

**Launcher picks wrong model:**
- Try `--use-llm` on the Python script to get a model opinion.
- Edit weights in the script for your preferences.

## Project-Specific Tips

This router is especially useful when working on agentic codebases (like the original markland-makato-harness) where some tasks benefit from grok-build's parallel strengths and others from composer's long-context coherence.

Always let the system route for you.