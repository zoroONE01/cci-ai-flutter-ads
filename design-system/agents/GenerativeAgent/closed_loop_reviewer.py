#!/usr/bin/env python3
"""
Closed-Loop Design Reviewer
P1c: So sánh Figma spec vs generated Flutter widget để phát hiện design drift.

Usage:
    python3 closed_loop_reviewer.py --widget rating_stars
    python3 closed_loop_reviewer.py --widget tab_bar --figma-json ../figma-raw-export/Rating.json
"""

import json, re, sys, os
from dataclasses import dataclass, field, asdict
from typing import Optional

# ── Paths ──────────────────────────────────────────────────────────────────
SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
AGENTS_DIR = os.path.dirname(SCRIPT_DIR)          # design-system/agents/
ROOT_DIR = os.path.dirname(AGENTS_DIR)           # design-system/
OUTPUTS_DIR = os.path.join(ROOT_DIR, "agents", "GenerativeAgent", "outputs")
FIGMA_EXPORT = os.path.join(ROOT_DIR, "..", "figma-raw-export")
CORE_DS = os.path.join(ROOT_DIR, "..", "src", "packages", "core_design_system", "lib", "constants")

# ── Design token maps ───────────────────────────────────────────────────────
# Maps Figma hex values → design token references
# Key insight: Figma export có thể dùng #ff379b nhưng design token định nghĩa #f21e78
# → cả hai đều map về primary (pink brand color)
#
# AUTO-GENERATED from Figma Variables via generate_figma_token_map.py
# Re-run after Figma Variables change:
#   python3 generate_figma_token_map.py --input=figma_variables_input.json
# Then copy FIGMA_TOKENS_GENERATED dict below (keep hex keys uppercase).
FIGMA_TOKENS = {
    # ── Primary / Brand ──────────────────────────────────────────────────
    "#EE3E7F": "AppColors.primary",
    "#F21E78": "AppColors.primary",
    "#FF218C": "AppColors.primary",
    "#FF379B": "AppColors.accentPink",
    "#FF1AB2": "AppColors.accentPink",
    "#FF43D6": "AppColors.brandRose",
    # ── Secondary ────────────────────────────────────────────────────────
    "#9747FF": "AppColors.secondary",
    "#9C46EE": "AppColors.secondary",
    "#563D82": "AppColors.secondarydark",
    # ── CTA / Accent ─────────────────────────────────────────────────────
    "#FF810A": "AppColors.ctaOrange",
    "#FF8900": "AppColors.ctaOrange",
    "#FF6A00": "AppColors.ctaOrange",
    "#FF6400": "AppColors.brandWarm",
    # ── Badge Colors ─────────────────────────────────────────────────────
    "#FFB81B": "AppColors.goldmedal",
    "#FFD43D": "AppColors.badgegold",
    "#FFDE67": "AppColors.badgeyellow",
    "#CD7F32": "AppColors.bronzemedal",
    "#C0C0C0": "AppColors.silvermedal",
    "#FF43D6": "AppColors.badgehotpink",
    "#FF1AB2": "AppColors.badgehotpinkdeep",
    "#FF6A00": "AppColors.badgeorange",
    "#92BDFF": "AppColors.badgeblue",
    "#1FCFAB": "AppColors.badgeteal",
    "#CFFFCE": "AppColors.badgelightgreen",
    "#E8B7FF": "AppColors.badgelightpurple",
    # ── Text ─────────────────────────────────────────────────────────────
    "#121212": "AppColors.textPrimary",
    "#1E1E1E": "AppColors.textPrimary",
    "#202020": "AppColors.textPrimary",
    "#636363": "AppColors.textTertiary",
    "#67686C": "AppColors.textMuted",
    "#969696": "AppColors.textPlaceholder",
    "#B6B6B6": "AppColors.textDisabled",
    "#3F3F3F": "AppColors.textSecondary",
    "#555658": "AppColors.textDarkMuted",
    "#010101": "AppColors.textInverse",
    # ── Surface / Background ───────────────────────────────────────────────
    "#FFFFFF": "AppColors.surfaceInverse",
    "#F8F8F8": "AppColors.surfaceSubtle",
    "#F4F4F4": "AppColors.surfaceRaised",
    "#E4E4E4": "AppColors.borderLight",
    # ── Feedback ─────────────────────────────────────────────────────────
    "#14B45A": "AppColors.success",
    "#DC0049": "AppColors.feedbackErrorDeep",
    "#1561AC": "AppColors.feedbackInfoDark",
    "#009BFF": "AppColors.feedbackInfoSky",
    # ── Legacy / Other ───────────────────────────────────────────────────
    "#2196F3": "AppColors.legacyblue",
    "#FFCFFF": "AppColors.primary",   # Figma pink tint
    "#FFF7FD": "AppColors.surfaceInverse",  # near-white surface
    "#FF58A8": "AppColors.accentPink",  # Figma pink variant
}

# Colors that SHOULD be mapped to a design token
DESIGN_TOKEN_COLORS = {
    "AppColors.primary",
    "AppColors.accentPink",
    "AppColors.brandRose",
    "AppColors.secondary",
    "AppColors.secondarydark",
    "AppColors.ctaOrange",
    "AppColors.brandWarm",
    "AppColors.goldmedal",
    "AppColors.silvermedal",
    "AppColors.bronzemedal",
    "AppColors.badgehotpink",
    "AppColors.badgehotpinkdeep",
    "AppColors.badgeorange",
    "AppColors.badgegold",
    "AppColors.badgeyellow",
    "AppColors.badgeblue",
    "AppColors.badgeteal",
    "AppColors.badgelightgreen",
    "AppColors.badgelightpurple",
    "AppColors.textPrimary",
    "AppColors.textTertiary",
    "AppColors.textMuted",
    "AppColors.textPlaceholder",
    "AppColors.textDisabled",
    "AppColors.textSecondary",
    "AppColors.textDarkMuted",
    "AppColors.textInverse",
    "AppColors.surfaceInverse",
    "AppColors.surfaceSubtle",
    "AppColors.surfaceRaised",
    "AppColors.borderLight",
    "AppColors.success",
    "AppColors.feedbackErrorDeep",
    "AppColors.feedbackInfoDark",
    "AppColors.feedbackInfoSky",
    "AppColors.legacyblue",
}

# Utility colors that are layout/framework helpers - NOT design token violations
UTILITY_COLORS = {
    "Color(0x00000000)",  # transparent
    "Color(0x000000)",    # black (pure black is sometimes used intentionally)
    "Colors.transparent",
    "Colors.black",
    "Colors.white",
    "Colors.red",
    "Colors.blue",
    "Colors.green",
    "Colors.yellow",
    "Colors.orange",
    "Colors.purple",
    "Colors.pink",
    "Colors.brown",
    "Colors.cyan",
    "Colors.teal",
    "Colors.indigo",
    "Colors.lime",
    "Colors.amber",
    "Colors.deepOrange",
    "Colors.deepPurple",
    "Colors.lightBlue",
    "Colors.lightGreen",
    "Colors.grey",        # spelled grey (British)
    "Colors.gray",        # spelled gray (American)
}

@dataclass
class SpecToken:
    name: str
    hex: str
    token_ref: str  # "AppColors.primary"

@dataclass
class WidgetSpec:
    colors: list[str] = field(default_factory=list)   # hex values found
    tokens_used: list[str] = field(default_factory=list)  # "AppColors.primary"
    spacing: list[str] = field(default_factory=list)  # "AppSpacing.spacing8"
    typography: list[str] = field(default_factory=list)  # font sizes
    structure: list[str] = field(default_factory=list)  # widget types
    missing_tokens: list[str] = field(default_factory=list)  # hardcoded colors
    score: float = 1.0

@dataclass
class FigmaSpec:
    name: str
    width: float
    height: float
    layout: str
    children: list[dict]
    colors: list[dict]  # [{hex, usage}]
    typography: list[dict]  # [{size, weight, color}]

@dataclass
class ParityResult:
    widget: str
    figma_file: str
    color_parity: float   # 0-1
    spacing_parity: float  # 0-1
    structure_parity: float  # 0-1
    overall: float
    drifts: list[dict]  # [{type, severity, message, figma, actual}]
    passed: bool
    recommendation: str


# ── Figma spec extraction ────────────────────────────────────────────────────
def extract_figma_spec(json_path: str) -> FigmaSpec:
    """Extract design specs from a Figma JSON export."""
    with open(json_path, 'r') as f:
        data = json.load(f)

    name = data.get('name', 'Unknown')
    width = data.get('width', 0)
    height = data.get('height', 0)
    layout = data.get('layoutMode', 'NONE')

    colors = []
    typography = []
    children = data.get('children', [])

    def extract_from_node(node):
        # Fills
        for fill in node.get('fills', []):
            if fill.get('type') == 'SOLID':
                c = fill.get('color', {})
                r = int(c.get('r', 0) * 255)
                g = int(c.get('g', 0) * 255)
                b = int(c.get('b', 0) * 255)
                hex_val = f"#{r:02x}{g:02x}{b:02x}"
                colors.append({"hex": hex_val, "usage": node.get('type', 'FILL')})
        # Strokes
        for stroke in node.get('strokes', []):
            if stroke.get('type') == 'SOLID':
                c = stroke.get('color', {})
                r = int(c.get('r', 0) * 255)
                g = int(c.get('g', 0) * 255)
                b = int(c.get('b', 0) * 255)
                hex_val = f"#{r:02x}{g:02x}{b:02x}"
                colors.append({"hex": hex_val, "usage": "STROKE"})
        # Text style
        if node.get('type') == 'TEXT':
            style = node.get('style', {})
            typography.append({
                "fontSize": style.get('fontSize'),
                "fontWeight": style.get('fontWeight'),
            })
        for child in node.get('children', []):
            extract_from_node(child)

    for child in children:
        extract_from_node(child)

    return FigmaSpec(
        name=name, width=width, height=height,
        layout=layout, children=children,
        colors=colors, typography=typography
    )


# ── Widget spec extraction ───────────────────────────────────────────────────
def extract_widget_spec(dart_path: str) -> WidgetSpec:
    """Extract design specs from a generated Flutter widget."""
    with open(dart_path, 'r') as f:
        code = f.read()

    spec = WidgetSpec()

    # Extract hex colors
    hex_pattern = re.compile(r'Color\(0x([0-9A-Fa-f]{6,8})\)')
    for m in hex_pattern.finditer(code):
        hex_full = m.group(1)  # e.g. 'FFE9E9E9' or 'E9E9E9'
        # Use last 6 chars for RGB (ignore leading alpha if 8-digit)
        rgb = hex_full[-6:]
        r = int(rgb[0:2], 16)
        g = int(rgb[2:4], 16)
        b = int(rgb[4:6], 16)
        if r or g or b:
            spec.colors.append(f"#{r:02x}{g:02x}{b:02x}")

    # Also find named hex like #ff379b
    named_hex = re.compile(r'#(?:[0-9a-fA-F]{6}|[0-9a-fA-F]{3})')
    for m in named_hex.finditer(code):
        if m.group() not in spec.colors:
            spec.colors.append(m.group())

    # Extract design token references
    token_patterns = [
        (r'AppColors\.(\w+)', 'AppColors'),
        (r'AppSpacing\.(\w+)', 'AppSpacing'),
        (r'AppTypography\.(\w+)', 'AppTypography'),
        (r'AppShadows\.(\w+)', 'AppShadows'),
    ]
    for pattern, prefix in token_patterns:
        for m in re.finditer(pattern, code):
            ref = f"{prefix}.{m.group(1)}"
            if ref not in spec.tokens_used:
                spec.tokens_used.append(ref)

    # Extract spacing values
    spacing_pattern = re.compile(r'AppSpacing\.(\w+)|EdgeInsets\.(\w+)\.(\w+)|\.spacing(\d+)')
    for m in re.finditer(spacing_pattern, code):
        if m.group(1):
            spec.spacing.append(f"AppSpacing.{m.group(1)}")
        elif m.group(3):
            spec.spacing.append(f"{m.group(2)}.{m.group(3)}")

    # Extract font sizes
    font_sizes = re.findall(r'fontSize:\s*(\d+(?:\.\d+)?)', code)
    for fs in font_sizes:
        spec.typography.append(f"{fs}px")

    # Extract widget structure
    widget_types = re.findall(r'(?:Widget|Container|Text|Row|Column|Expanded|Padding|Align|Center|Stack|Opacity|DecoratedBox|SizedBox|AspectRatio)\b', code)
    spec.structure = list(set(widget_types))

    # Detect missing tokens (hardcoded colors not using design tokens)
    # Skip utility colors (transparent, pure black/white, Material Colors)
    spec.missing_tokens = []
    for hex_val in spec.colors:
        if hex_val in FIGMA_TOKENS:
            token = FIGMA_TOKENS[hex_val]
            if token not in spec.tokens_used and token != 'Colors.white':
                # Also skip if it's a utility color
                is_utility = token in UTILITY_COLORS or token.lower() in UTILITY_COLORS
                if not is_utility:
                    spec.missing_tokens.append(f"{hex_val} → {token}")

    # Score: how well tokens are used
    total_colors = len(spec.colors)
    tokenized_colors = total_colors - len(spec.missing_tokens)
    if total_colors > 0:
        spec.score = tokenized_colors / total_colors

    return spec


# ── Parity checking ──────────────────────────────────────────────────────────
def check_parity(widget_name: str, figma_spec: FigmaSpec, widget_spec: WidgetSpec) -> ParityResult:
    """Compare Figma spec vs widget spec and report drifts."""
    drifts = []

    # Build reverse map: Figma hex → design token name
    figma_hex_to_token = {}
    for figma_hex, token_ref in FIGMA_TOKENS.items():
        figma_hex_to_token[figma_hex.lower()] = token_ref

    # Also build forward map: token name → hex (for widget token matching)
    token_to_hex = {}
    for figma_hex, token_ref in FIGMA_TOKENS.items():
        if token_ref not in token_to_hex:
            token_to_hex[token_ref.lower()] = figma_hex.lower()

    # Extract unique Figma colors
    figma_unique_hexes = list({c['hex'].lower() for c in figma_spec.colors})

    # Check each Figma color: does widget use the right token?
    matched_colors = []
    missed_colors = []
    for fc in figma_unique_hexes:
        figma_token = figma_hex_to_token.get(fc)
        if figma_token:
            # Skip utility colors - they are framework/layout helpers, not design tokens
            if figma_token in UTILITY_COLORS or figma_token.lower() in UTILITY_COLORS:
                continue
            # Does widget use this token?
            if any(figma_token.lower() in t.lower() for t in widget_spec.tokens_used):
                matched_colors.append((fc, figma_token))
            else:
                missed_colors.append((fc, figma_token))
                drifts.append({
                    "type": "color",
                    "severity": "high",
                    "message": f"Figma uses {fc} → {figma_token}, but widget doesn't use {figma_token}",
                    "figma": f"{fc} → {figma_token}",
                    "actual": f"not in {widget_spec.tokens_used}",
                })

    # Color parity: matched / total
    total_figma_colors = len(figma_unique_hexes)
    if total_figma_colors > 0:
        color_parity = len(matched_colors) / total_figma_colors
    else:
        color_parity = 1.0

    # Check spacing parity
    figma_spacing_hints = []
    for child in figma_spec.children:
        if child.get('itemSpacing') is not None:
            figma_spacing_hints.append(f"itemSpacing={child['itemSpacing']}")

    # Structure parity
    structure_score = 0.5
    if 'Row' in widget_spec.structure or 'Column' in widget_spec.structure:
        structure_score = 0.8
    if figma_spec.layout in ['HORIZONTAL', 'VERTICAL']:
        if (figma_spec.layout == 'HORIZONTAL' and 'Row' in widget_spec.structure) or \
           (figma_spec.layout == 'VERTICAL' and 'Column' in widget_spec.structure):
            structure_score = 1.0

    spacing_parity = 1.0 if widget_spec.spacing else 0.5

    # High-severity drifts only kill the pass
    high_drifts = [d for d in drifts if d['severity'] == 'high']
    overall = (color_parity * 0.5 + spacing_parity * 0.2 + structure_score * 0.3)
    overall = max(0.0, min(1.0, overall))

    passed = overall >= 0.6 and len(high_drifts) == 0

    if high_drifts:
        recommendation = "Fix color token usage: " + "; ".join(f"{d['figma']} {d['actual']}" for d in high_drifts[:2])
    elif structure_score < 0.8:
        recommendation = "Verify layout matches Figma spec"
    else:
        recommendation = "PASS - well tokenized"

    return ParityResult(
        widget=widget_name,
        figma_file=figma_spec.name,
        color_parity=round(color_parity, 2),
        spacing_parity=round(spacing_parity, 2),
        structure_parity=round(structure_score, 2),
        overall=round(overall, 2),
        drifts=drifts,
        passed=passed,
        recommendation=recommendation,
    )


# ── Widget → Figma mapping ───────────────────────────────────────────────────
WIDGET_FIGMA_MAP = {
    "rating_stars": "Rating",
    "tab_bar": "Tab Section",
    "badge": None,
    "search_bar": "Search Bar",
    "dropdown": None,
    "divider": None,
}


# ── Main review function ─────────────────────────────────────────────────────
def review_widget(widget_name: str, figma_json: str = None) -> ParityResult:
    """Review a single widget against its Figma source."""
    widget_file = os.path.join(OUTPUTS_DIR, f"app_{widget_name}.dart")
    if not os.path.exists(widget_file):
        print(f"ERROR: Widget not found: {widget_file}")
        sys.exit(1)

    # Resolve Figma JSON
    if figma_json:
        figma_path = figma_json if os.path.isabs(figma_json) else os.path.join(FIGMA_EXPORT, figma_json)
    else:
        figma_name = WIDGET_FIGMA_MAP.get(widget_name)
        if figma_name:
            figma_path = os.path.join(FIGMA_EXPORT, f"{figma_name}.json")
        else:
            figma_path = None

    print(f"Widget: app_{widget_name}.dart")
    if figma_path and os.path.exists(figma_path):
        print(f"Figma:  {figma_path}")
    else:
        print(f"Figma:   (no Figma source mapped)")

    # Extract specs
    widget_spec = extract_widget_spec(widget_file)
    print(f"\n  Widget spec:")
    print(f"    Colors: {widget_spec.colors}")
    print(f"    Tokens: {widget_spec.tokens_used}")
    print(f"    Spacing: {widget_spec.spacing}")
    print(f"    Missing tokens: {widget_spec.missing_tokens}")
    print(f"    Tokenization score: {widget_spec.score:.2f}")

    if figma_path and os.path.exists(figma_path):
        figma_spec = extract_figma_spec(figma_path)
        print(f"\n  Figma spec ({figma_spec.name}):")
        print(f"    Size: {figma_spec.width}x{figma_spec.height}")
        print(f"    Layout: {figma_spec.layout}")
        print(f"    Colors: {[c['hex'] for c in figma_spec.colors]}")

        result = check_parity(widget_name, figma_spec, widget_spec)
    else:
        # No Figma source - just analyze widget quality
        result = ParityResult(
            widget=widget_name,
            figma_file="N/A",
            color_parity=round(widget_spec.score, 2),
            spacing_parity=1.0 if widget_spec.spacing else 0.5,
            structure_parity=1.0 if any(s in widget_spec.structure for s in ['Row', 'Column', 'Stack']) else 0.5,
            overall=round(0.5 + widget_spec.score * 0.5, 2),
            drifts=[],
            passed=widget_spec.score >= 0.8,
            recommendation="Widget quality OK" if widget_spec.score >= 0.8 else "Use more design tokens",
        )

    print(f"\n  Parity Result:")
    print(f"    Color:      {result.color_parity:.0%}")
    print(f"    Spacing:    {result.spacing_parity:.0%}")
    print(f"    Structure:  {result.structure_parity:.0%}")
    print(f"    Overall:    {result.overall:.0%}")
    print(f"    Status:     {'✅ PASS' if result.passed else '⚠️ REVIEW'}")
    if result.drifts:
        for d in result.drifts:
            print(f"    [{d['severity'].upper()}] {d['message']}")
            print(f"             Figma: {d.get('figma','')}")
            print(f"             Actual: {d.get('actual','')}")

    return result


def review_all() -> dict:
    """Review all generated widgets."""
    results = {}
    for fname in os.listdir(OUTPUTS_DIR):
        if fname.startswith('app_') and fname.endswith('.dart'):
            widget_name = fname[4:-5]  # remove 'app_' prefix and '.dart' suffix
            figma_name = WIDGET_FIGMA_MAP.get(widget_name)
            try:
                result = review_widget(widget_name)
                results[widget_name] = asdict(result)
            except Exception as e:
                print(f"  ERROR reviewing {widget_name}: {e}")
                results[widget_name] = {"error": str(e)}
            print()
    return results


# ── CLI ─────────────────────────────────────────────────────────────────────
if __name__ == "__main__":
    import argparse
    parser = argparse.ArgumentParser(description="Closed-loop design review")
    parser.add_argument("--widget", help="Widget name (e.g. rating_stars)")
    parser.add_argument("--figma-json", help="Custom Figma JSON path")
    parser.add_argument("--all", action="store_true", help="Review all widgets")
    parser.add_argument("--json", action="store_true", help="Output JSON")
    args = parser.parse_args()

    if args.all:
        results = review_all()
        if args.json:
            print(json.dumps(results, indent=2))
    elif args.widget:
        result = review_widget(args.widget, args.figma_json)
        if args.json:
            print(json.dumps(asdict(result), indent=2))
    else:
        parser.print_help()
        sys.exit(1)
