# grok-model-router

**Maximally automated model switching for Grok Build (grok-build vs grok-composer-2.5-fast and future models).**

This standalone system analyzes your prompt and routes it to the single best model available in Grok Build for the highest chance of success, best speed, and optimal quality.

Rooted at `C:\dev\grok-model-router` and designed to be mirrored to a private GitHub repo.

## Why This Exists

Different models excel at different things:
- `grok-build` — Parallel agents, images/video (Grok Imagine), CLI/git work, quick tasks, native features.
- `grok-composer-2.5-fast` — Long-horizon tasks, complex instructions, large multi-file refactors.

Manually choosing every time is tedious. This system makes it automatic.

## Quick Start

```powershell
cd C:\dev\grok-model-router
.\install.ps1
```

Then restart Grok Build.

**Best automation experience (recommended):**

```powershell
# From PowerShell (after install)
& "$HOME\.grok\bin\grok-smart.ps1" "Refactor the entire agent system..."

# From cmd.exe (uses bypass wrapper):
grok-smart "Implement the full feature following the attached spec"

# On macOS/Linux:
./bin/grok-smart.sh "Your complex task here"
```

The launcher will:
1. Classify the prompt (heuristic scoring + automatic LLM tie-breaker call on borderline/low-confidence cases)
2. Pick the optimal model
3. Launch `grok -m <chosen-model>` automatically

**Execution policy note** (Windows): If PowerShell blocks scripts, use the generated `grok-smart.cmd` (it uses `-ExecutionPolicy Bypass`) or run once:
`Set-ExecutionPolicy -Scope CurrentUser RemoteSigned`

Unix/macOS users use `bin/grok-smart.sh` (chmod +x it).

Inside the TUI, the `model-router` skill is registered and will be consulted for subagent delegation and recommendations.

## How Automation Works (Maximal)

- **Pre-launch**: `grok-smart.ps1` + Python classifier decides the model and launches with `-m`.
- **Inside TUI**: The `model-router` skill is always available. It forces analysis at the start of tasks and prefers routing work to subagents using model-carrying personas.
- **Subagent routing**: Configured personas (`long-horizon` → composer, `quick-cli` → grok-build) + roles are used when spawning child agents.
- **Hooks**: SessionStart hook reminds you the system is active.
- **Skills path**: The install adds the skills directory so Grok Build discovers `model-router` automatically.

## Project Structure

```
C:\dev\grok-model-router/
├── bin/
│   └── grok-smart.ps1          # Smart launcher (primary automation entrypoint)
├── scripts/
│   └── grok-model-router.py    # Core classifier (heuristic + extensible)
├── skills/
│   └── model-router/
│       └── SKILL.md            # The reference document + agent instructions
├── .grok/
│   ├── config.toml.example
│   └── hooks/
│       └── session-start.json
├── install.ps1
├── README.md
└── docs/
```

## Manual / In-TUI Usage

Inside Grok Build:
```
/model grok-composer-2.5-fast
/model grok-build
```

Or let the skill handle it:
> "Using model-router skill on this request..."

The skill will analyze and tell you the right switch (or spawn subagents correctly).

## Configuration

After install, look at:
- `~/.grok/config.toml` (merged by install)
- Project-local `.grok/config.toml` if working inside this folder

You can extend with more personas, models, or even route different subagent types.

## Adding New Models

1. Run `grok models`
2. Update `scripts/grok-model-router.py` weights/reasons
3. Update the SKILL.md decision matrix
4. Re-run `install.ps1` (or just restart Grok)

## GitHub Private Repo

This project is rooted at `C:\dev\grok-model-router` and mirrored to:

**https://github.com/mlmarkland/grok-model-router** (private)

To resync in the future:
```powershell
cd C:\dev\grok-model-router
git add .
git commit -m "..."
git push
```

See `docs/` for more.

## Development / Contributing to Your Own Copy

Because it's rooted at `C:\dev`, you can edit directly and re-run `install.ps1` to propagate changes to your Grok Build environment.

## Related

- Companion design document lives in the original harness project or here under `docs/`.
- This system is independent of any specific application (works for any Grok Build user).

---

**Goal**: Never manually decide "which model should I use?" again. The system decides for you, maximally automatically.
