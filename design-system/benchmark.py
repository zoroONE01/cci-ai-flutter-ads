#!/usr/bin/env python3
"""
Benchmark - scores the Agentic Design System pipeline against industry standards.

Scoring rubric (10/10 max):
  Coverage      2.0pt  - how many components are in the registry
  Tokenization  2.0pt  - design tokens defined and in use
  Generative    2.0pt  - LLM-powered generation capability
  QA Gate       1.5pt  - automated validation
  CI/CD         1.5pt  - GitHub Actions pipeline
  Documentation 1.0pt  - docs, prompts, examples

Target: ≥ 8.0/10
"""

import json
import re
import subprocess
import sys
from datetime import datetime
from pathlib import Path

# ── Config ────────────────────────────────────────────────────────────────────

DESIGN_SYSTEM = Path("/Users/tuthanhnguyen/CONCUNG/cci.ai.flutter/design-system")
CORE_DS = Path("/Users/tuthanhnguyen/CONCUNG/cci.ai.flutter/src/packages/core_design_system")
AGENTS = DESIGN_SYSTEM / "agents"
GENERATIVE = AGENTS / "GenerativeAgent"

# ── Scoring helpers ───────────────────────────────────────────────────────────

def score_covregistry() -> tuple[float, str]:
    """Coverage/registry: generated widgets from design system.

    Reads taxonomy.json (CategorizeAgent output) for accurate component counts.
    Falls back to AGENTS.md §10 table only if taxonomy.json unavailable.
    """
    try:
        import re

        # Primary: read taxonomy.json directly for accurate counts
        taxonomy_path = AGENTS / "CategorizeAgent" / "outputs" / "taxonomy.json"
        if taxonomy_path.exists():
            import json as json_mod
            with open(taxonomy_path, encoding="utf-8") as f:
                data = json_mod.load(f)
            stats = data.get("stats", {})
            atoms_count = stats.get("atoms", 0)
            molecules_count = stats.get("molecules", 0)
            organisms_count = stats.get("organisms", 0)
            total = stats.get("total", atoms_count + molecules_count + organisms_count)
            details = f"taxonomy: {total} components ({atoms_count}A/{molecules_count}M/{organisms_count}O)"
            score = min(2.0, atoms_count * 0.5 + molecules_count * 0.3 + organisms_count * 0.2)
            return round(score, 2), details

        # Fallback: parse §10 Component Inventory table from AGENTS.md
        agents_md = DESIGN_SYSTEM.parent / "AGENTS.md"
        content = agents_md.read_text()
        # Match "| AppBadge | Atom |" rows in the Generated Widgets table
        atom_rows = re.findall(r"^\| (App\w+) \| (Atom|Molecule|Organism)", content, re.MULTILINE)
        atoms_count = sum(1 for _, level in atom_rows if level == "Atom")
        molecules_count = sum(1 for _, level in atom_rows if level == "Molecule")
        organisms_count = sum(1 for _, level in atom_rows if level == "Organism")
        total = atoms_count + molecules_count + organisms_count
        score = min(2.0, atoms_count * 0.5 + molecules_count * 0.3 + organisms_count * 0.2)
        details = f"AGENTS.md §10 fallback: {total} components ({atoms_count}A/{molecules_count}M/{organisms_count}O)"
        return round(score, 2), details
    except Exception as exc:
        return 0.0, f"Error reading registry: {exc}"


def score_tokenization() -> tuple[float, str]:
    """Tokenization: design tokens defined in constants files."""
    tokens_found = []
    missing = []

    # Colors
    colors_path = CORE_DS / "lib" / "constants" / "app_colors.dart"
    if colors_path.exists():
        content = colors_path.read_text()
        if "static const Color" in content or "static const Color " in content:
            count = content.count("static const Color ")
            tokens_found.append(f"app_colors.dart ({count} tokens)")
        else:
            missing.append("app_colors.dart")
    else:
        missing.append("app_colors.dart")

    # Spacing
    spacing_path = CORE_DS / "lib" / "constants" / "app_spacing.dart"
    if spacing_path.exists():
        tokens_found.append("app_spacing.dart")
    else:
        missing.append("app_spacing.dart")

    # Typography
    typography_path = CORE_DS / "lib" / "constants" / "app_typography.dart"
    if typography_path.exists():
        tokens_found.append("app_typography.dart")
    else:
        missing.append("app_typography.dart")

    # Shadows
    shadows_path = CORE_DS / "lib" / "constants" / "app_shadows.dart"
    if shadows_path.exists():
        tokens_found.append("app_shadows.dart")
    else:
        missing.append("app_shadows.dart")

    # Score: 0.5pt per file found (max 2.0)
    score = len(tokens_found) * 0.5
    details = ", ".join(tokens_found) if tokens_found else "MISSING"
    if missing:
        details += f" | Missing: {', '.join(missing)}"
    return round(score, 2), details


def score_generative() -> tuple[float, str]:
    """Generative: LLM-powered generation capability."""
    checks = []

    # Check generative_agent.py exists and has LLM call
    gen_agent = GENERATIVE / "generative_agent.py"
    if gen_agent.exists():
        content = gen_agent.read_text()
        has_llm_call = any(kw in content for kw in [
            "openai", "anthropic", "github", "minimax",
            "chat.completions", "chat_completions", "inference"
        ])
        has_figma_mcp = "figma" in content.lower()
        if has_llm_call:
            checks.append("LLM integration")
        if has_figma_mcp:
            checks.append("Figma MCP integration")

    # Check ds_context_bundle exists (now in GenerativeAgent/)
    bundle = GENERATIVE / "ds_context_bundle.json"
    if bundle.exists():
        checks.append("DS context bundle")

    # Check qa_gate exists
    qa = GENERATIVE / "qa_gate.py"
    if qa.exists():
        checks.append("QA gate")

    # Check outputs
    outputs_dir = GENERATIVE / "outputs"
    output_count = len(list(outputs_dir.glob("*.dart"))) if outputs_dir.exists() else 0
    if output_count > 0:
        checks.append(f"{output_count} generated outputs")

    # Score: 0.4pt per check (max 2.0)
    score = min(2.0, len(checks) * 0.4)
    details = " | ".join(checks) if checks else "No generative capability"
    return round(score, 2), details


def score_qa_gate() -> tuple[float, str]:
    """QA Gate: automated validation."""
    qa = GENERATIVE / "qa_gate.py"
    if not qa.exists():
        return 0.0, "qa_gate.py not found"

    content = qa.read_text()

    # Count checks
    check_count = content.count("def check_")
    has_gen_marker = "GEN_MARKER" in content
    has_colors = "AppColors" in content
    has_spacing = "AppSpacing" in content
    has_hardcoded = "hardcoded" in content.lower()
    has_structure = "StatelessWidget" in content or "StatefulWidget" in content

    passed = sum([has_gen_marker, has_colors, has_spacing, has_hardcoded, has_structure])
    score = min(1.5, passed * 0.3 + check_count * 0.1)
    details = f"{check_count} checks, {passed}/5 essential ({'✅' if has_gen_marker else '❌'} marker, {'✅' if has_colors else '❌'} colors, {'✅' if has_spacing else '❌'} spacing, {'✅' if has_hardcoded else '❌'} hex, {'✅' if has_structure else '❌'} structure)"
    return round(score, 2), details


def score_cicd() -> tuple[float, str]:
    """CI/CD: GitHub Actions pipeline."""
    gh_workflows = DESIGN_SYSTEM.parent / ".github" / "workflows"
    checks = []

    if not gh_workflows.exists():
        return 0.0, "No .github/workflows directory"

    # Check main CI
    ci_yml = gh_workflows / "ci.yml"
    if ci_yml.exists():
        content = ci_yml.read_text()
        has_analyze = "flutter analyze" in content or "analyze" in content.lower()
        has_test = "test" in content.lower()
        has_build = "build" in content.lower()
        if has_analyze:
            checks.append("analyze")
        if has_test:
            checks.append("test")
        if has_build:
            checks.append("build")

    # Check design-system-ci
    ds_ci = gh_workflows / "design-system-ci.yml"
    has_ds_ci = ds_ci.exists()
    if has_ds_ci:
        content = ds_ci.read_text()
        has_pipeline = "pipeline-status" in content or "status" in content
        has_generative = "generative-generation" in content or "generate" in content
        if has_pipeline:
            checks.append("pipeline-status")
        if has_generative:
            checks.append("generative-generation")

    score = min(1.5, len(checks) * 0.375)
    details = ", ".join(checks) if checks else "No CI found"
    return round(score, 2), details


def score_documentation() -> tuple[float, str]:
    """Documentation: AGENTS.md, examples, benchmark."""
    checks = []

    # Check for AGENTS.md (root - the main doc)
    agents_md = Path("/Users/tuthanhnguyen/CONCUNG/cci.ai.flutter/AGENTS.md")
    if agents_md.exists():
        checks.append("AGENTS.md")

    # Check for README
    readme = DESIGN_SYSTEM / "README.md"
    if readme.exists():
        checks.append("README.md")

    # Check for example outputs
    outputs_dir = GENERATIVE / "outputs"
    if outputs_dir.exists():
        output_count = len(list(outputs_dir.glob("*.dart")))
        if output_count > 0:
            checks.append(f"{output_count} example outputs")

    # Check for benchmark.py
    benchmark_path = DESIGN_SYSTEM / "benchmark.py"
    if benchmark_path.exists():
        checks.append("benchmark.py")

    score = min(1.0, len(checks) * 0.25)
    details = " | ".join(checks) if checks else "No documentation found"
    return round(score, 2), details


# ── Benchmark ─────────────────────────────────────────────────────────────────

CATEGORIES = [
    ("Coverage",      2.0, score_covregistry),
    ("Tokenization",  2.0, score_tokenization),
    ("Generative",    2.0, score_generative),
    ("QA Gate",       1.5, score_qa_gate),
    ("CI/CD",         1.5, score_cicd),
    ("Documentation", 1.0, score_documentation),
]

TARGET = 8.0


def run_benchmark() -> tuple[float, list[dict]]:
    results = []
    total = 0.0

    for name, max_pts, scorer in CATEGORIES:
        score, details = scorer()
        weighted = score  # already weighted by max_pts
        total += score
        results.append({
            "category": name,
            "score": score,
            "max": max_pts,
            "details": details,
        })

    return round(total, 2), results


def print_benchmark_report(total_score: float, results: list[dict]):
    print(f"\n{'='*62}")
    print(f"  Agentic Design System - Benchmark Report")
    print(f"  {datetime.now().strftime('%Y-%m-%d %H:%M')}")
    print(f"{'='*62}")

    for r in results:
        pct = r["score"] / r["max"] * 100
        bar_len = int(pct / 100 * 20)
        bar = "█" * bar_len + "░" * (20 - bar_len)
        icon = "🟢" if r["score"] == r["max"] else "🟡" if r["score"] > 0 else "🔴"
        print(f"  {icon} {r['category']:16s}  {r['score']:4.2f}/{r['max']:.1f}  [{bar}] {pct:5.1f}%")
        print(f"      {r['details']}")

    print(f"{'-'*62}")
    pct = total_score / 10 * 100
    bar_len = int(pct / 100 * 30)
    bar = "█" * bar_len + "░" * (30 - bar_len)
    print(f"  {'TOTAL':16s}  {total_score:4.2f}/10.0  [{bar}] {pct:5.1f}%")
    print(f"{'='*62}")

    if total_score >= TARGET:
        print(f"\n  ✅ PASS - Benchmark score {total_score}/10 meets target {TARGET}/10")
    else:
        gap = TARGET - total_score
        print(f"\n  ⚠️  BELOW TARGET - {total_score}/10 (gap: {gap:.2f})")
        print(f"  To reach {TARGET}/10, focus on:")
        for r in results:
            if r["score"] < r["max"]:
                print(f"    • {r['category']}: +{r['max'] - r['score']:.2f}pt possible")

    print()


if __name__ == "__main__":
    total, results = run_benchmark()
    print_benchmark_report(total, results)
    sys.exit(0 if total >= TARGET else 1)
