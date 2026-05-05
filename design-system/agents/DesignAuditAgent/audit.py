#!/usr/bin/env python3
"""
DesignAuditAgent - Phase 1: Figma JSON → Component Registry
─────────────────────────────────────────────────────────────
Scans figma-raw-export/ JSON files and produces:
  1. components.json   - all discovered components with properties
  2. design_tokens.json - raw color/spacing/typography values found
  3. AUDIT_REPORT.md   - human-readable findings
"""

from __future__ import annotations

import json
import re
import sys
from dataclasses import dataclass, field, asdict
from pathlib import Path
from typing import Optional
from collections import defaultdict

# ─── Path setup ────────────────────────────────────────────────
# audit.py is at: cci.ai.flutter/design-system/agents/DesignAuditAgent/audit.py
# ROOT = cci.ai.flutter/ (4 parents up)
ROOT = Path(__file__).resolve().parent.parent.parent.parent
EXPORT_DIR = ROOT / "figma-raw-export"
OUTPUT_DIR = Path(__file__).resolve().parent / "outputs"


# ─── Data Models ──────────────────────────────────────────────

@dataclass
class TokenRef:
    raw: str          # hex, number, or token name
    kind: str         # "color" | "radius" | "shadow" | "spacing" | "font"
    file: str
    confidence: float = 1.0


@dataclass
class DiscoveredComponent:
    name: str
    type: str                   # COMPONENT | COMPONENT_SET | FRAME
    file: str
    width: float | None
    height: float | None
    corner_radius: float | None
    layout_mode: str | None
    fills: list[dict]
    strokes: list[dict]
    stroke_weight: float | None
    padding: dict               # {top, bottom, left, right}
    item_spacing: float | None
    variants: list[dict] = field(default_factory=list)
    children: list[dict] = field(default_factory=list)
    component_props: dict = field(default_factory=dict)
    token_refs: list[TokenRef] = field(default_factory=list)
    issues: list[str] = field(default_factory=list)


# ─── Token extraction helpers ─────────────────────────────────

HEX_RE = re.compile(r"^#([0-9a-fA-F]{6}|[0-9a-fA-F]{8})$")
TOKEN_NAME_RE = re.compile(r"\{([^}]+)\}")   # e.g. {AppColors.primary}


def normalize_hex(color: dict) -> Optional[str]:
    """Extract #RRGGBB from Figma color dict."""
    try:
        r = int(color.get("r", 0) * 255)
        g = int(color.get("g", 0) * 255)
        b = int(color.get("b", 0) * 255)
        return f"#{r:02X}{g:02X}{b:02X}"
    except (TypeError, ValueError):
        return color.get("hex") or None


def extract_color_tokens(obj: dict, file: str, path: str = "") -> list[TokenRef]:
    refs = []
    for key in ("fills", "strokes", "background", "border"):
        if key not in obj:
            continue
        items = obj[key]
        if not isinstance(items, list):
            items = [items]
        for item in items:
            if not isinstance(item, dict):
                continue
            c = item.get("color")
            if c:
                hex_val = normalize_hex(c)
                if hex_val:
                    refs.append(TokenRef(raw=hex_val, kind="color", file=file, confidence=0.95))
            # Check for token references
            for field in ("boundVariables", "variableId"):
                val = item.get(field)
                if val:
                    refs.append(TokenRef(raw=str(val), kind="color", file=file, confidence=0.7))
    return refs


def extract_spacing_tokens(obj: dict, file: str) -> list[TokenRef]:
    refs = []
    for key in ("paddingLeft", "paddingRight", "paddingTop", "paddingBottom",
                "itemSpacing", "gridRowGap", "gridColumnGap"):
        val = obj.get(key)
        if val is not None:
            refs.append(TokenRef(raw=str(val), kind="spacing", file=file))
    return refs


def extract_radius_tokens(obj: dict, file: str) -> list[TokenRef]:
    refs = []
    radius = obj.get("cornerRadius")
    if radius:
        refs.append(TokenRef(raw=str(radius), kind="radius", file=file))
    return refs


# ─── Core scanner ──────────────────────────────────────────────

def scan_file(json_path: Path) -> list[DiscoveredComponent]:
    components = []
    try:
        with open(json_path, encoding="utf-8") as f:
            data = json.load(f)
    except (json.JSONDecodeError, UnicodeDecodeError) as e:
        print(f"  ⚠ Skipping {json_path.name}: {e}", file=sys.stderr)
        return []

    discovered = _extract_components(data, json_path.name, "")
    components.extend(discovered)
    return components


def _extract_components(node: dict, file: str, path: str) -> list[DiscoveredComponent]:
    results = []
    node_type = node.get("type", "")
    name = node.get("name", "")

    # Skip irrelevant node types
    if node_type not in ("COMPONENT", "COMPONENT_SET", "FRAME", "DOCUMENT"):
        # Still recurse into children
        for child in node.get("children", []):
            results.extend(_extract_components(child, file, f"{path}/{name}"))
        return results

    fills = node.get("fills", [])
    if isinstance(fills, dict):
        fills = [fills]
    strokes = node.get("strokes", [])
    if isinstance(strokes, dict):
        strokes = [strokes]

    comp = DiscoveredComponent(
        name=name,
        type=node_type,
        file=file,
        width=node.get("width"),
        height=node.get("height"),
        corner_radius=node.get("cornerRadius"),
        layout_mode=node.get("layoutMode"),
        fills=fills if isinstance(fills, list) else [],
        strokes=strokes if isinstance(strokes, list) else [],
        stroke_weight=node.get("strokeWeight"),
        padding={
            "top": node.get("paddingTop"),
            "bottom": node.get("paddingBottom"),
            "left": node.get("paddingLeft"),
            "right": node.get("paddingRight"),
        },
        item_spacing=node.get("itemSpacing"),
        component_props=node.get("componentInterface", {}),
        token_refs=(
            extract_color_tokens(node, file) +
            extract_spacing_tokens(node, file) +
            extract_radius_tokens(node, file)
        ),
    )

    # Validate and flag issues
    if node_type == "COMPONENT_SET":
        variants = []
        for child in node.get("children", []):
            if child.get("type") == "COMPONENT":
                variants.append({
                    "name": child.get("name"),
                    "width": child.get("width"),
                    "height": child.get("height"),
                })
            results.extend(_extract_components(child, file, f"{path}/{name}"))
        comp.variants = variants
    else:
        for child in node.get("children", []):
            results.extend(_extract_components(child, file, f"{path}/{name}"))

    # Flag issues
    if not name or name.startswith("."):
        comp.issues.append("unnamed_component")
    if node_type in ("COMPONENT", "COMPONENT_SET") and not comp.component_props:
        comp.issues.append("missing_component_props")
    if comp.token_refs and comp.token_refs[0].kind == "color":
        # Check if colors are hardcoded vs tokenized
        hardcoded = [t for t in comp.token_refs if t.confidence >= 0.95]
        if len(hardcoded) > 3:
            comp.issues.append("possible_hardcoded_colors")

    results.append(comp)
    return results


# ─── Report generators ────────────────────────────────────────

def generate_audit_report(components: list[DiscoveredComponent]) -> str:
    total = len(components)
    by_type = defaultdict(int)
    by_issue = defaultdict(list)
    color_palette: dict[str, int] = defaultdict(int)
    hardcoded_count = 0

    for c in components:
        by_type[c.type] += 1
        for issue in c.issues:
            by_issue[issue].append(c.name)
        for t in c.token_refs:
            if t.kind == "color" and t.confidence >= 0.95:
                color_palette[t.raw] += 1
                hardcoded_count += 1

    lines = [
        "# 🔍 Design Audit Report - Phase 1",
        "",
        f"**Generated**: {Path(__file__).name}",
        f"**Source**: `figma-raw-export/` ({len(list(EXPORT_DIR.glob('*.json')))} files)",
        f"**Components found**: {total}",
        "",
        "---",
        "",
        "## Component Counts",
        "",
        "| Type | Count |",
        "|------|-------|",
    ]
    for t, cnt in sorted(by_type.items()):
        lines.append(f"| {t} | {cnt} |")

    lines += [
        "",
        "## Design Quality Issues",
        "",
    ]
    if by_issue:
        lines += ["| Issue | Affected Components |", "|-------|---------------------|"]
        for issue, names in sorted(by_issue.items()):
            lines.append(f"| `{issue}` | {', '.join(names[:5])}{'...' if len(names)>5 else ''} |")
    else:
        lines.append("*No issues detected.*")

    lines += [
        "",
        "## Color Palette (top 20 hardcoded values)",
        "",
        "| Hex | Usage Count |",
        "|-----|------------|",
    ]
    for hex_val, count in sorted(color_palette.items(), key=lambda x: -x[1])[:20]:
        lines.append(f"| `{hex_val}` | {count} |")

    lines += [
        "",
        "## Top-Level Components (COMPONENT / COMPONENT_SET)",
        "",
        "| Name | Type | File | Issues |",
        "|------|------|------|--------|",
    ]
    for c in components:
        if c.type in ("COMPONENT", "COMPONENT_SET"):
            issues_str = ", ".join(c.issues) if c.issues else "-"
            lines.append(f"| {c.name} | {c.type} | {c.file} | {issues_str} |")

    return "\n".join(lines)


# ─── CLI ──────────────────────────────────────────────────────

def run_audit(export_dir: str = None, output_dir: str = None) -> None:
    if export_dir:
        export_path = Path(export_dir)
    else:
        export_path = EXPORT_DIR
    if output_dir:
        output_path = Path(output_dir)
    else:
        output_path = OUTPUT_DIR
    output_path.mkdir(parents=True, exist_ok=True)

    json_files = sorted(export_path.glob("*.json"))
    if not json_files:
        print(f"⚠ No JSON files found in {export_path}", file=sys.stderr)
        return

    print(f"🔍 Scanning {len(json_files)} Figma JSON files...")

    all_components: list[DiscoveredComponent] = []
    for f in json_files:
        components = scan_file(f)
        all_components.extend(components)

    # Write components.json
    comps_out = output_path / "components.json"
    with open(comps_out, "w", encoding="utf-8") as f:
        json.dump(
            {c.name: {k: v for k, v in asdict(c).items() if k != "token_refs"}
             for c in all_components},
            f, indent=2, ensure_ascii=False
        )

    # Write design_tokens.json
    all_tokens: dict[str, list] = defaultdict(list)
    for c in all_components:
        for t in c.token_refs:
            all_tokens[t.kind].append({"raw": t.raw, "file": t.file, "confidence": t.confidence})
    tokens_out = output_path / "design_tokens.json"
    with open(tokens_out, "w", encoding="utf-8") as f:
        json.dump(dict(all_tokens), f, indent=2, ensure_ascii=False)

    # Write AUDIT_REPORT.md
    report = generate_audit_report(all_components)
    report_out = output_path / "AUDIT_REPORT.md"
    with open(report_out, "w", encoding="utf-8") as f:
        f.write(report)

    print(f"✅ Audit complete:")
    print(f"   • components.json    → {comps_out}")
    print(f"   • design_tokens.json → {tokens_out}")
    print(f"   • AUDIT_REPORT.md     → {report_out}")
    print(f"   • Total components:   {len(all_components)}")


if __name__ == "__main__":
    import argparse
    parser = argparse.ArgumentParser(description="DesignAuditAgent - Phase 1")
    parser.add_argument("--export-dir", default=None)
    parser.add_argument("--output-dir", default=None)
    args = parser.parse_args()
    run_audit(export_dir=args.export_dir, output_dir=args.output_dir)

