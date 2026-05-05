#!/usr/bin/env python3
"""
ds_context_bundle.py - Design System Context Bundle Generator
Reads tokens.json and generates a human-readable context string for LLM prompts.

Usage:
  python3 ds_context_bundle.py
  # OR called by load_ds_context() in generative_agent.py
"""

import json
import sys
from pathlib import Path
from typing import Any


def load_tokens_json(tokens_path: Path) -> dict[str, Any]:
    """Load tokens.json file."""
    with open(tokens_path, "r", encoding="utf-8") as f:
        return json.load(f)


def format_token_section(name: str, tokens: dict[str, Any]) -> str:
    """Format a single token category as a readable string."""
    lines = [f"\n### {name.capitalize()} Tokens"]
    for key, val in tokens.items():
        value = val.get("value", "N/A")
        desc = val.get("description", "")
        token_type = val.get("type", "")
        lines.append(f"- **{key}**: `{value}` — {desc} [{token_type}]")
    return "\n".join(lines)


def generate_context_bundle(tokens_data: dict[str, Any]) -> str:
    """Generate a full context bundle string from tokens data."""
    sections = [
        "## Design System Token Reference (CCI.AI Flutter)",
        "\nUse these tokens in generated Flutter code via:",
        "  AppColors.<token>  → Color",
        "  AppSpacing.<token> → double (logical pixels)",
        "  AppRadius.<token>  → double (border radius)",
        "  AppShadows.<token> → BoxShadow",
        "  AppTypography.fontSize<Token> → double",
    ]

    # Color tokens
    if "color" in tokens_data:
        colors = tokens_data["color"]
        sections.append(format_token_section("color", colors))

    # Spacing tokens
    if "spacing" in tokens_data:
        spacing = tokens_data["spacing"]
        sections.append(format_token_section("spacing", spacing))

    # Radius tokens
    if "radius" in tokens_data:
        radius = tokens_data["radius"]
        sections.append(format_token_section("radius", radius))

    # Shadow tokens
    if "shadow" in tokens_data:
        shadow = tokens_data["shadow"]
        sections.append(format_token_section("shadow", shadow))

    # FontSize tokens
    if "fontSize" in tokens_data:
        font_sizes = tokens_data["fontSize"]
        sections.append(format_token_section("fontSize", font_sizes))

    # Summary
    total_tokens = sum(
        len(v) for k, v in tokens_data.items() if isinstance(v, dict)
    )
    sections.append(f"\n---\nTotal: {total_tokens} design tokens available")

    return "\n".join(sections)


def main():
    # Default path: tokens.json in design-system/tokens/
    default_tokens_path = Path(__file__).resolve().parent.parent / "tokens" / "tokens.json"

    # Allow override via CLI argument
    if len(sys.argv) > 1:
        tokens_path = Path(sys.argv[1])
    else:
        tokens_path = default_tokens_path

    if not tokens_path.exists():
        print(f"ERROR: tokens.json not found at {tokens_path}", file=sys.stderr)
        sys.exit(1)

    try:
        tokens_data = load_tokens_json(tokens_path)
        context = generate_context_bundle(tokens_data)
        print(context)
    except Exception as e:
        print(f"ERROR: Failed to generate context bundle: {e}", file=sys.stderr)
        sys.exit(1)


if __name__ == "__main__":
    main()
