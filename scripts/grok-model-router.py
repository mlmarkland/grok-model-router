#!/usr/bin/env python3
"""
Grok Model Router - Maximally Automated Model Selection

Classifies prompts and recommends the best Grok Build model.

Models:
- grok-build         : Default, strong for parallel, images, CLI-native, quick work
- grok-composer-2.5-fast : Best for long-horizon, complex instructions, large refactors

Usage (max automation):
  python scripts/grok-model-router.py "prompt text" --json
  python scripts/grok-model-router.py "prompt" --recommend   # just the model id
  python scripts/grok-model-router.py "prompt" --launch      # launch grok with chosen model (if prompt provided)

The script is the core of the automated switching system.
"""

import sys
import re
import json
import argparse
import subprocess
from typing import Dict, Any, Optional

DEFAULT_MODEL = "grok-build"
COMPOSER_MODEL = "grok-composer-2.5-fast"

WEIGHTS = {
    "length_threshold": 100,
    "complex_keywords": [
        "long", "complex", "detailed", "refactor", "multi-file", "large",
        "long-running", "sustained", "full implementation", "across many",
        "follow this spec", "exactly as", "long horizon", "deep", "complete",
        "multi step", "entire", "whole codebase"
    ],
    "build_keywords": [
        "quick", "small", "fix", "single file", "add test for", "git ",
        "terminal", "parallel", "image", "screenshot", "generate image",
        "video", "migration batch", "subagents", "worktree", "one line"
    ],
}

def classify(prompt: str) -> Dict[str, Any]:
    text = prompt.lower()
    words = re.findall(r'\b\w+\b', prompt)
    word_count = len(words)
    reasons = []
    composer_score = 45
    build_score = 55

    # Length
    if word_count > WEIGHTS["length_threshold"]:
        composer_score += 30
        reasons.append(f"long prompt ({word_count} words)")
    elif word_count < 30:
        build_score += 15

    # Complex signals (strong boost)
    hits = [kw for kw in WEIGHTS["complex_keywords"] if kw in text]
    if hits:
        boost = min(50, 14 * len(hits))
        composer_score += boost
        reasons.append(f"long-horizon signals: {', '.join(hits[:3])}")

    # Extra strong phrases
    strong_phrases = ["refactor the entire", "full refactor", "implement the full", 
                      "large refactor", "complete the", "build the whole", 
                      "across the entire", "multi-file refactor", "complete new feature",
                      "long-horizon", "multi step planning", "full implementation"]
    for phrase in strong_phrases:
        if phrase in text:
            composer_score += 40
            reasons.append(f"strong full-scale signal: '{phrase}'")
            break

    # "Build a complete..." style language
    if "build a complete" in text or "create a complete" in text or "new feature with" in text:
        composer_score += 25
        reasons.append("large-scale build/create language detected")

    # Build signals
    b_hits = [kw for kw in WEIGHTS["build_keywords"] if kw in text]
    if b_hits:
        boost = min(40, 10 * len(b_hits))
        build_score += boost
        reasons.append(f"native build signals: {', '.join(b_hits[:3])}")

    # Visual / creative
    if any(k in text for k in ["image", "screenshot", "diagram", "logo", "video", "imagine"]):
        build_score += 35
        reasons.append("visual/image generation detected")

    # Parallel / agent coordination
    if any(k in text for k in ["parallel", "subagent", "many agents", "batch"]):
        build_score += 25
        reasons.append("parallel or multi-agent work")

    # Git / ops / terminal
    if any(k in text for k in ["git ", "commit", "deploy", "terminal", "pwsh", "shell command"]):
        build_score += 20
        reasons.append("git/terminal/ops focus")

    delta = composer_score - build_score
    if delta > 20:
        recommended = COMPOSER_MODEL
        confidence = min(92, 65 + int(delta / 2))
    else:
        recommended = DEFAULT_MODEL
        confidence = min(88, 60 + int(abs(delta) / 2))

    return {
        "recommended": recommended,
        "confidence": confidence,
        "composer_score": composer_score,
        "build_score": build_score,
        "delta": delta,
        "word_count": word_count,
        "reasons": reasons or ["balanced default"],
        "prompt_preview": (prompt[:100] + "...") if len(prompt) > 100 else prompt,
    }

def launch_grok(prompt: str, model: str) -> None:
    """Attempt to launch grok with the chosen model and the prompt."""
    try:
        cmd = ["grok", "-m", model, "-p", prompt]
        print(f"[router] Launching with model: {model}")
        subprocess.run(cmd)
    except Exception as e:
        print(f"[router] Could not auto-launch: {e}")
        print(f"Manually run: grok -m {model} -p \"{prompt[:60]}...\"")

def main():
    parser = argparse.ArgumentParser(description="Grok Model Router - maximally automated switching")
    parser.add_argument("prompt", nargs="?", default=None)
    parser.add_argument("--json", action="store_true")
    parser.add_argument("--recommend", action="store_true", help="Output only the model name")
    parser.add_argument("--launch", action="store_true", help="Launch grok -m <model> with the prompt")
    args = parser.parse_args()

    if args.prompt:
        prompt = args.prompt
    else:
        prompt = sys.stdin.read().strip() if not sys.stdin.isatty() else None

    if not prompt:
        parser.print_help()
        sys.exit(1)

    result = classify(prompt)

    if args.json:
        print(json.dumps(result, indent=2))
        return

    if args.recommend:
        print(result["recommended"])
        return

    print("=== Grok Model Router ===")
    print(f"Recommended: {result['recommended']} (confidence: {result['confidence']}%)")
    print("Reasons:", "; ".join(result["reasons"]))

    if args.launch:
        launch_grok(prompt, result["recommended"])
    else:
        print(f"\nTo use: grok -m {result['recommended']}")
        print(f"Or inside TUI: /model {result['recommended']}")

    print(f"\nBEST_MODEL={result['recommended']}")

if __name__ == "__main__":
    main()
