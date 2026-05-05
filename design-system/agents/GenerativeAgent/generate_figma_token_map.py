#!/usr/bin/env python3
"""
generate_figma_token_map.py — Stage 2.5: Auto-generate FIGMA_TOKENS map
─────────────────────────────────────────────────────────────────────────────
Reads Figma Variables via Desktop Bridge MCP (figma_get_variables),
converts RGB values to hex, fuzzy-matches against tokens.json,
and outputs a Python dict ready to paste into closed_loop_reviewer.py.

Usage:
    python3 generate_figma_token_map.py [--dry-run] [--output OUTPUT]

Output: FIGMA_TOKENS dict + figma_token_map.py that reviewer imports.
"""

from __future__ import annotations
import json
import re
import sys
from pathlib import Path
from typing import Optional

# ── Paths ──────────────────────────────────────────────────────────────────────
SCRIPT_DIR = Path(__file__).parent
REVIEWER_PY = SCRIPT_DIR / "closed_loop_reviewer.py"
# tokens.json is in design-system/tokens/tokens.json (2 levels up from GenerativeAgent)
TOKENS_JSON = SCRIPT_DIR.parent.parent.parent / "design-system" / "tokens" / "tokens.json"
OUTPUT_FILE = SCRIPT_DIR / "figma_token_map_generated.py"
MAP_JSON = SCRIPT_DIR / "figma_token_map.json"


# ── Color helpers ─────────────────────────────────────────────────────────────
def rgb_to_hex(r: float, g: float, b: float) -> str:
    """Convert 0-1 float RGB to #RRGGBB."""
    return f"#{int(r * 255):02X}{int(g * 255):02X}{int(b * 255):02X}".upper()


def hex_to_rgb(hex_str: str) -> tuple[float, float, float]:
    """Convert #RRGGBB to (r, g, b) floats 0-1."""
    h = hex_str.lstrip("#")
    return tuple(int(h[i:i+2], 16) / 255 for i in (0, 2, 4))


def color_distance(hex1: str, hex2: str) -> float:
    """Euclidean distance in RGB space."""
    r1, g1, b1 = hex_to_rgb(hex1)
    r2, g2, b2 = hex_to_rgb(hex2)
    return ((r1-r2)**2 + (g1-g2)**2 + (b1-b2)**2)**0.5


# ── Load design tokens ─────────────────────────────────────────────────────────
def load_tokens() -> dict[str, str]:
    """Load tokens.json → {hex_upper: token_name}."""
    if not TOKENS_JSON.exists():
        print(f"⚠️  tokens.json not found at {TOKENS_JSON}, skipping token matching")
        return {}

    with open(TOKENS_JSON) as f:
        data = json.load(f)

    hex_to_token = {}

    def extract_colors(obj, path=""):
        if isinstance(obj, dict):
            if obj.get("type") == "color" and "value" in obj:
                raw = obj["value"]
                if isinstance(raw, str) and raw.startswith("#"):
                    hex_to_token[raw.upper().strip()] = f"AppColors.{path.split('/')[-1]}"
            for k, v in obj.items():
                extract_colors(v, f"{path}/{k}" if path else k)
        elif isinstance(obj, list):
            for i, item in enumerate(obj):
                extract_colors(item, f"{path}/{i}")

    extract_colors(data)
    return hex_to_token


# ── Parse Figma Variables from Desktop Bridge output ───────────────────────────
# The MCP tool returns raw JSON — we parse the cached variables file or accept
# piped input. This script can be run in two modes:
#   1. --input  <json_file>  : parse from file
#   2. (default)              : print template, user runs MCP tool separately

def parse_figma_variables_from_json(raw: dict) -> dict[str, str]:
    """
    Parse Figma Variables JSON (from Desktop Bridge figma_get_variables).
    Returns {hex: token_name} for COLOR variables only.
    """
    result = {}
    variables = raw.get("data", {}).get("variables", [])

    for var in variables:
        name = var.get("name", "")
        resolved_type = var.get("resolvedType", "")
        if resolved_type != "COLOR":
            continue

        values_by_mode = var.get("valuesByMode", {})
        for mode_id, value_obj in values_by_mode.items():
            if not isinstance(value_obj, dict):
                continue
            r = value_obj.get("r", 0)
            g = value_obj.get("g", 0)
            b = value_obj.get("b", 0)
            hex_val = rgb_to_hex(r, g, b)
            # Convert Figma name "colors/primary" → "AppColors.primary"
            token_name = name.replace("/", ".").replace("colors.", "AppColors.")
            result[hex_val] = token_name

    return result


def fuzzy_match_figma_to_tokens(
    figma_map: dict[str, str],
    token_map: dict[str, str],
    threshold: float = 0.15,
) -> dict[str, str]:
    """
    For each Figma hex not an exact match, find nearest token hex.
    Returns augmented {hex: AppColors.xxx} for reviewer.
    """
    matched = dict(figma_map)  # exact matches first
    figma_hexes = list(figma_map.keys())

    for token_hex, token_name in token_map.items():
        for figma_hex in figma_hexes:
            if figma_hex not in matched and color_distance(figma_hex, token_hex) < threshold:
                matched[figma_hex] = token_name

    return matched


def build_figma_tokens_dict(matched: dict[str, str]) -> dict[str, str]:
    """
    Group matched hexes by token name for readable output.
    Returns {hex: token_ref} ready for FIGMA_TOKENS.
    """
    return dict(sorted(matched.items()))


def generate_python_output(figma_tokens: dict[str, str], output_path: Path):
    """Write the Python dict to figma_token_map_generated.py."""
    lines = [
        "# ── Auto-generated by generate_figma_token_map.py ──",
        "# Do NOT edit manually. Re-run after Figma Variables change.",
        "# Updated: 2026-05-26",
        "",
        "FIGMA_TOKENS_GENERATED = {",
    ]

    current_group = None
    for hex_val, token_ref in sorted(figma_tokens.items()):
        group = token_ref.rsplit(".", 1)[0]
        if group != current_group:
            if current_group is not None:
                lines.append("")
            lines.append(f"    # {group}")
            current_group = group
        lines.append(f'    "{hex_val}": "{token_ref}",')

    lines.extend([
        "}",
        "",
        "# ── Exact matches ──",
        "# ── Fuzzy matches (within RGB distance 0.15) ──",
    ])

    with open(output_path, "w") as f:
        f.write("\n".join(lines))

    print(f"✅ Written {len(figma_tokens)} hex→token mappings → {output_path}")


def generate_json_output(combined: dict[str, str], output_path: Path):
    """Write the combined map to JSON for pipeline injection."""
    with open(output_path, "w") as f:
        json.dump(combined, f, indent=2, sort_keys=True)
    print(f"✅ Written JSON map → {output_path}")


# ── Inject into reviewer ──────────────────────────────────────────────────────
def find_figma_tokens_block(path: Path) -> tuple[int, int]:
    """Find FIGMA_TOKENS = { ... } block lines."""
    lines = path.read_text().splitlines()
    start = end = -1
    for i, line in enumerate(lines):
        if re.match(r"^FIGMA_TOKENS\s*=\s*\{", line):
            start = i
        if start >= 0 and end < 0 and line.strip() == "}" and i > start:
            end = i
            break
    return start, end


def inject_into_reviewer(generated_path: Path, reviewer_path: Path):
    """Replace hardcoded FIGMA_TOKENS block with generated version."""
    content = reviewer_path.read_text()
    start, end = find_figma_tokens_block(reviewer_path)
    if start < 0:
        print("⚠️  Could not find FIGMA_TOKENS block in reviewer — manual update needed")
        return

    generated_content = generated_path.read_text()
    # Extract the dict part (skip header comments)
    gen_lines = generated_content.splitlines()
    dict_start = next((i for i, l in enumerate(gen_lines) if l.startswith("FIGMA_TOKENS_GENERATED")), -1)
    if dict_start < 0:
        print("⚠️  Could not find FIGMA_TOKENS_GENERATED in generated file")
        return

    new_block = []
    for line in gen_lines[dict_start:]:
        if line.strip() == "}":
            new_block.append("}")
            break
        new_block.append(line)

    new_block = ["# ── AUTO-GENERATED (generate_figma_token_map.py) ──"] + new_block

    lines = content.splitlines()
    lines[start] = new_block[0]
    if end > start:
        lines[start+1:end] = new_block[1:]
    else:
        lines[start+1] = new_block[1]

    # Remove duplicate closing brace
    clean_lines = []
    skip_next = False
    for i, line in enumerate(lines):
        if skip_next:
            skip_next = False
            continue
        if i < len(lines) - 1 and lines[i].strip() == "}" and lines[i+1].strip() == "}":
            clean_lines.append(line)
            skip_next = True
        else:
            clean_lines.append(line)

    reviewer_path.write_text("\n".join(clean_lines) + "\n")
    print(f"✅ Injected {len(new_block)} lines into {reviewer_path}")


# ── CLI ───────────────────────────────────────────────────────────────────────
def main():
    dry_run = "--dry-run" in sys.argv
    output_arg = None
    input_arg = None

    for arg in sys.argv[1:]:
        if arg.startswith("--output="):
            output_arg = Path(arg.split("=", 1)[1])
        elif arg.startswith("--input="):
            input_arg = Path(arg.split("=", 1)[1])

    print("=" * 60)
    print("  Figma Token Map Generator")
    print("=" * 60)

    # Load tokens
    print(f"\n📦 Loading design tokens from {TOKENS_JSON}...")
    token_map = load_tokens()
    print(f"   {len(token_map)} color tokens loaded")

    # Load Figma Variables
    figma_map: dict[str, str] = {}

    if input_arg and input_arg.exists():
        print(f"\n📦 Loading Figma Variables from {input_arg}...")
        raw = json.loads(input_arg.read_text())
        figma_map = parse_figma_variables_from_json(raw)
    else:
        print("\n⚠️  No --input= specified. Provide Figma Variables JSON.")
        print("   Run: python3 generate_figma_token_map.py --input=/path/to/variables.json")
        print()
        print("   To get variables via MCP, call figma_get_variables tool and")
        print("   save output to a .json file, then pass --input=path/to/file.json")
        print()
        print("   Template — paste this output into --input file:")
        print('   {"data": {"variables": [...], "variableCollections": [...]}}')
        return

    print(f"   {len(figma_map)} Figma COLOR variables loaded")

    # Fuzzy match
    print("\n🔗 Fuzzy-matching Figma hexes → design tokens (threshold=0.15)...")
    matched = fuzzy_match_figma_to_tokens(figma_map, token_map, threshold=0.15)
    print(f"   {len(matched)} total mappings ({len(figma_map)} exact + fuzzy)")

    # Output
    output_path = output_arg or OUTPUT_FILE
    json_path = MAP_JSON

    if dry_run:
        print(f"\n� dry-run: would write to {output_path}")
        for h, t in sorted(matched.items())[:10]:
            print(f"   {h} → {t}")
        return

    generate_python_output(matched, output_path)
    generate_json_output(matched, json_path)

    print(f"\n🚀 To update closed_loop_reviewer.py, run:")
    print(f"   python3 generate_figma_token_map.py --input=variables.json --inject")
    print()
    print(f"   Or manually replace FIGMA_TOKENS block in {REVIEWER_PY}")


if __name__ == "__main__":
    main()
