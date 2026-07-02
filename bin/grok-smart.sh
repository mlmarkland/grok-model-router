#!/usr/bin/env bash
# grok-smart.sh
# Unix/macOS launcher for Grok Build with intelligent model selection.
#
# Usage:
#   ./bin/grok-smart.sh "Your task description here"
#   grok-smart "Implement the full feature..."
#
# Make executable: chmod +x bin/grok-smart.sh
# Then add to PATH or symlink.

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
ROUTER="$ROOT/scripts/grok-model-router.py"

if [[ ! -f "$ROUTER" ]]; then
  echo "Error: Router not found at $ROUTER" >&2
  exit 1
fi

PROMPT="$*"
if [[ -z "$PROMPT" ]]; then
  echo "Usage: $0 \"your prompt here\""
  exit 1
fi

echo "=== grok-smart: Analyzing prompt for best model ==="

# Run classifier and capture BEST_MODEL
BEST_MODEL=$(python3 "$ROUTER" "$PROMPT" --recommend 2>/dev/null || echo "grok-build")

echo "Selected model: $BEST_MODEL"

# Launch grok with the model
exec grok -m "$BEST_MODEL" -p "$PROMPT"
