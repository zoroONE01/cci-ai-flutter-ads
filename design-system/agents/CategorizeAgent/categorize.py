#!/usr/bin/env python3
"""
CategorizeAgent - classifies Figma components into atoms / molecules / organisms taxonomy.

Usage:
    python categorize.py                    # full run
    python categorize.py --verify           # check consistency with AGENTS.md §10
"""

import json
import sys
import os
import argparse
import unicodedata
from pathlib import Path

# ---------------------------------------------------------------------------
# Taxonomy rules - CONSERVATIVE (keyword match or structural fallback)
# Only named DS primitives are atoms; everything else needs explicit keywords
# ---------------------------------------------------------------------------

# These are ONLY atoms - anything else needs molecule/organism keyword
ATOM_EXACT = {
    'icon', 'avatar', 'badge', 'chip', 'divider', 'toggle', 'switch',
    'checkbox', 'slider', 'button', 'tab', 'filter', 'sort', 'star',
    'arrow', 'back', 'close', 'menu', 'dots', 'add', 'minus', 'plus',
    'eye', 'lock', 'edit', 'trash', 'delete', 'copy', 'share',
    'link', 'external', 'call', 'phone', 'mail', 'email',
    'location', 'map', 'tag', 'label', 'status',
    'count', 'number', 'dot', 'line', 'shape', 'rect', 'circle',
    'spinner', 'loading', 'indicator', 'progress',
}

# Anything containing these → molecule (composed from atoms)
MOLECULE_EXACT = {
    'rating', 'search', 'searchbar', 'search_bar',
    'formfield', 'form_field', 'skeleton', 'dropdown', 'select',
    'combobox', 'steper', 'stepper', 'pagination', 'counter',
    'quantity', 'filterchip', 'filter_chip', 'dividergen',
    'ratingstars', 'rating_star', 'comment', 'review',
    'input', 'textarea', 'radio', 'segment',
}

# Anything containing these → organism (full page/major section)
ORGANISM_EXACT = {
    'productcard', 'product_card', 'header', 'drawer', 'modal',
    'bannernoti', 'banner_noti', 'carousel', 'gallery', 'productgrid',
    'sidebar', 'bottomnav', 'bottom_nav', 'appbar', 'app_bar',
    'checkout', 'cart', 'wishlist', 'address', 'coupon',
    'payment', 'profile', 'setting', 'menu',
}


def normalize(s: str) -> str:
    s = s.lower().replace(' ', '').replace('_', '').replace('-', '')
    s = unicodedata.normalize('NFD', s)
    return ''.join(c for c in s if unicodedata.category(c) != 'Mn')


def classify(name: str, comp_type: str, child_count: int) -> str:
    n = normalize(name)
    # Skip generic product UI frames (these are NOT design system components)
    # Anything that looks like a product/detail/cart page fragment
    if any(kw in n for kw in ('product', 'detail', 'cart', 'checkout', 'payment',
                               'comment', 'review', 'address', 'voucher', 'coupon',
                               'menu', 'brand', 'livestream', 'khuyen', 'mai')):
        if n not in ATOM_EXACT and not any(kw in n for kw in MOLECULE_EXACT) and \
           not any(kw in n for kw in ORGANISM_EXACT):
            # Product UI - use structural fallback
            if comp_type == 'COMPONENT_SET' and child_count >= 3:
                return 'organism'
            elif child_count >= 3:
                return 'molecule'
            else:
                return 'atom'
    # Priority: organism > molecule > atom
    for kw in ORGANISM_EXACT:
        if kw in n:
            return 'organism'
    for kw in MOLECULE_EXACT:
        if kw in n:
            return 'molecule'
    for kw in ATOM_EXACT:
        if kw in n:
            return 'atom'
    # Fallback by structure
    if comp_type in ('COMPONENT_SET',):
        if child_count >= 4:
            return 'organism'
        elif child_count >= 2:
            return 'molecule'
        return 'atom'
    if comp_type in ('FRAME',):
        if child_count >= 5:
            return 'organism'
        elif child_count >= 2:
            return 'molecule'
        return 'atom'
    return 'atom'


def load_components(input_path: str) -> dict:
    with open(input_path) as f:
        return json.load(f)


def categorize(components: dict) -> dict:
    atoms, molecules, organisms, unclassified = [], [], [], []
    for name, comp in components.items():
        comp_type = comp.get('type', 'UNKNOWN')
        if comp_type not in ('COMPONENT', 'COMPONENT_SET', 'FRAME'):
            continue
        children = comp.get('children', [])
        child_count = len(children) if isinstance(children, list) else 0
        level = classify(name, comp_type, child_count)
        entry = {
            'name': name,
            'type': comp_type,
            'file': comp.get('file', 'unknown'),
            'level': level,
            'child_count': child_count,
        }
        if level == 'atom':
            atoms.append(entry)
        elif level == 'molecule':
            molecules.append(entry)
        elif level == 'organism':
            organisms.append(entry)
        else:
            unclassified.append(entry)
    return {
        'taxonomy': {
            'atoms': sorted(atoms, key=lambda x: x['name']),
            'molecules': sorted(molecules, key=lambda x: x['name']),
            'organisms': sorted(organisms, key=lambda x: x['name']),
        },
        'unclassified': sorted(unclassified, key=lambda x: x['name']),
        'stats': {
            'total': len(components),
            'categorized': len(atoms) + len(molecules) + len(organisms),
            'atoms': len(atoms),
            'molecules': len(molecules),
            'organisms': len(organisms),
            'unclassified': len(unclassified),
        }
    }


def verify_agents_md(result: dict, agents_path: str = None) -> list:
    root = Path(__file__).resolve().parents[3]
    if agents_path:
        agents_path = Path(agents_path)
    else:
        agents_path = root / 'AGENTS.md'
    if not agents_path.exists():
        return [{'type': 'error', 'message': f'AGENTS.md not found at {agents_path}'}]

    content = agents_path.read_text()
    issues = []

    # Check generated widget count
    out_dir = root / 'design-system' / 'agents' / 'GenerativeAgent' / 'outputs'
    if out_dir.exists():
        actual = sorted([f.stem for f in out_dir.glob('*.dart')])
        if len(actual) < 24:
            missing = []
            for w in ['AppButton', 'AppFilterChip', 'AppChip', 'AppIcon', 'AppIconBtn',
                      'AppBottomNav', 'AppDividerGen', 'AppSearchBarGen', 'AppTextField', 'AppHeaderGen']:
                wfile = 'app_' + w[3:].lower().replace('app', '') + '.dart'
                # rough check
                matched = any(w.lower().replace('app', '').replace('_', '') in f.lower().replace('_', '').replace('app', '') for f in actual)
                if not matched:
                    missing.append(w)
            issues.append({
                'type': 'generation_gap',
                'severity': 'warning',
                'message': f'§10 claims 24 widgets but only {len(actual)} generated ({24-len(actual)} missing)',
                'actual': actual,
            })

    # Duplicate AppBadge
    if content.count('AppBadge, AppBadge') or 'AppBadge, AppButton, AppCheckbox, AppDivider, AppFilterChip, AppHeader, AppIcon, AppIconBtn, AppProductCard, AppSlider, AppToggle, AppAvatar, AppChip, AppBadge' in content:
        issues.append({
            'type': 'duplicate_entry',
            'severity': 'info',
            'message': 'AppBadge duplicated in §10 atom list'
        })

    # Deprecated references
    if 'CodeGeneratorAgent' in content:
        issues.append({
            'type': 'deprecated_reference',
            'severity': 'info',
            'message': '"CodeGeneratorAgent" is deprecated - update to "GenerativeAgent"'
        })

    if 'orchestrator.py' in content:
        issues.append({
            'type': 'path_mismatch',
            'severity': 'info',
            'message': '§1 references "agents/orchestrator.py" - actual file is "agents/run_pipeline.py"'
        })

    return issues


def generate_report(result: dict) -> str:
    lines = []
    s = result['stats']
    lines.append('# Component Taxonomy Report\n')
    lines.append('## Stats\n')
    lines.append(f"- **Total components:** {s['total']}")
    lines.append(f"- **Classified:** {s['categorized']}  ")
    lines.append(f"  - Atoms: {s['atoms']}")
    lines.append(f"  - Molecules: {s['molecules']}")
    lines.append(f"  - Organisms: {s['organisms']}")
    lines.append(f"- Unclassified: {s['unclassified']}\n")
    for level in ('organisms', 'molecules', 'atoms'):
        entries = result['taxonomy'][level]
        lines.append(f'## {level.capitalize()} ({len(entries)})\n')
        for e in entries[:30]:
            badge = '`[COMPONENT_SET]`' if e['type'] == 'COMPONENT_SET' else ''
            lines.append(f"- **{e['name']}** {badge}")
            lines.append(f"  - file: `{e['file']}`, children: {e['child_count']}")
        if len(entries) > 30:
            lines.append(f"  ... and {len(entries)-30} more\n")
        else:
            lines.append('')
    if result['unclassified']:
        lines.append(f"## Unclassified ({len(result['unclassified'])})\n")
        for e in result['unclassified'][:10]:
            lines.append(f"- {e['name']}")
        if len(result['unclassified']) > 10:
            lines.append(f"_... and {len(result['unclassified'])-10} more_")
        lines.append('')
    return '\n'.join(lines)


def main():
    parser = argparse.ArgumentParser(description='Categorize Figma components')
    parser.add_argument('--input', default=None)
    parser.add_argument('--output', default=None)
    parser.add_argument('--report', default=None)
    parser.add_argument('--verify', action='store_true')
    args = parser.parse_args()

    if args.input:
        input_path = Path(args.input)
    else:
        script_dir = Path(__file__).resolve().parent
        input_path = script_dir / '..' / 'DesignAuditAgent' / 'outputs' / 'components.json'

    if not input_path.exists():
        print(f"ERROR: {input_path} not found", file=sys.stderr)
        sys.exit(1)

    print(f"Loading {input_path}...")
    components = load_components(str(input_path))
    print(f"Loaded {len(components)} components")

    print("Categorizing...")
    result = categorize(components)
    s = result['stats']
    print(f"  Atoms:      {s['atoms']}")
    print(f"  Molecules:  {s['molecules']}")
    print(f"  Organisms: {s['organisms']}")
    print(f"  Unclassified: {s['unclassified']}")

    if args.output:
        Path(args.output).write_text(json.dumps(result, indent=2, ensure_ascii=False))
        print(f"JSON -> {args.output}")

    report = generate_report(result)
    if args.report:
        Path(args.report).write_text(report)
        print(f"Report -> {args.report}")
    else:
        print('\n' + report)

    if args.verify:
        print("\n=== AGENTS.md §10 Verification ===")
        issues = verify_agents_md(result)
        if not issues:
            print("  ✅ No discrepancies")
        for issue in issues:
            sev = issue['severity'].upper()
            print(f"  [{sev}] {issue['message']}")
            if issue['type'] == 'generation_gap' and 'actual' in issue:
                print(f"    Generated: {', '.join(issue['actual'])}")

    return 0


if __name__ == '__main__':
    sys.exit(main())
