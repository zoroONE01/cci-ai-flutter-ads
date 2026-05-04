#!/usr/bin/env python3
"""
run_pipeline.py — Agentic Design System Orchestrator
────────────────────────────────────────────────────
Dispatches pipeline stages:
  status         — verify all stages exist, print summary
  design-audit   — DesignAuditAgent: scan figma-raw-export/ → component registry
  token-pull     — pull Figma Variables → tokens.json
  token-push     — push tokens.json → Figma Variables
  categorize     — CategorizeAgent: taxonomy atoms/molecules/organisms
  generate       — GenerativeAgent: generate widget from component spec

Usage:
  cd design-system/agents
  python3 run_pipeline.py --mode status
  python3 run_pipeline.py --mode generate --component rating_stars
"""

from __future__ import annotations

import argparse
import subprocess
import sys
from pathlib import Path

# ─── Paths ────────────────────────────────────────────────────────────────────
# Script lives at: cci.ai.flutter/design-system/agents/run_pipeline.py
AGENTS_DIR = Path(__file__).resolve().parent
ROOT = AGENTS_DIR.parent.parent          # cci.ai.flutter/
DESIGN_SYSTEM = ROOT / "design-system"  # cci.ai.flutter/design-system/
TOKENS_DIR = DESIGN_SYSTEM / "tokens"   # cci.ai.flutter/design-system/tokens/
AUDIT_DIR = AGENTS_DIR / "DesignAuditAgent"
GEN_DIR = AGENTS_DIR / "GenerativeAgent"


def run(cmd: list[str], cwd: Path | None = None, env: dict | None = None) -> subprocess.CompletedProcess:
    """Run a command, print it, and raise on non-zero exit."""
    print(f"\n▶  {' '.join(cmd)}")
    result = subprocess.run(cmd, cwd=cwd, env=env)
    if result.returncode != 0:
        print(f"❌ Command failed with exit code {result.returncode}")
        sys.exit(result.returncode)
    return result


def check_stage(name: str, path: Path) -> bool:
    """Check if a required file/directory exists."""
    ok = path.exists()
    status = "✅" if ok else "❌"
    print(f"  {status}  {name}: {path.relative_to(ROOT)}")
    return ok


def cmd_status() -> None:
    print("\n" + "=" * 60)
    print("  Agentic Design System — Pipeline Status")
    print("=" * 60)

    all_ok = True

    # Core pipeline files
    print("\n📁 Core Files")
    all_ok &= check_stage("AGENTS.md", ROOT / "AGENTS.md")  # root, not design-system/
    all_ok &= check_stage("tokens.json", TOKENS_DIR / "tokens.json")
    all_ok &= check_stage("build-tokens.js", TOKENS_DIR / "build-tokens.js")
    all_ok &= check_stage("figma-variables-sync.js", TOKENS_DIR / "src" / "figma-variables-sync.js")

    # Agent directories
    print("\n🤖 Agent Directories")
    all_ok &= check_stage("DesignAuditAgent", AUDIT_DIR)
    all_ok &= check_stage("GenerativeAgent", GEN_DIR)

    # Agent scripts
    print("\n⚙️  Agent Scripts")
    all_ok &= check_stage("audit.py", AUDIT_DIR / "audit.py")
    all_ok &= check_stage("generative_agent.py", GEN_DIR / "generative_agent.py")
    all_ok &= check_stage("closed_loop_reviewer.py", GEN_DIR / "closed_loop_reviewer.py")
    all_ok &= check_stage("qa_gate.py", GEN_DIR / "qa_gate.py")

    # GenerativeAgent outputs
    print("\n📦 Generated Widgets")
    outputs_dir = GEN_DIR / "outputs"
    if outputs_dir.exists():
        widgets = list(outputs_dir.glob("app_*.dart"))
        print(f"  {'✅' if widgets else '⚠️'}  {len(widgets)} widget(s) generated")
        for w in sorted(widgets):
            print(f"       • {w.name}")
    else:
        print("  ❌  outputs/ directory missing")

    # GitHub Actions
    print("\n🔁 CI/CD")
    gh_workflows = ROOT / ".github" / "workflows"
    all_ok &= check_stage("ci.yml", gh_workflows / "ci.yml")
    all_ok &= check_stage("design-system-ci.yml", gh_workflows / "design-system-ci.yml")
    all_ok &= check_stage("figma-publish.yml", gh_workflows / "figma-publish.yml")

    # Summary
    print("\n" + "─" * 60)
    if all_ok:
        print("✅  All pipeline stages verified — ready to run")
    else:
        print("⚠️  Some stages are missing — run `git stash && git checkout feature/design-system-pipeline`")
    print()

    return


def cmd_design_audit() -> None:
    print("\n" + "=" * 60)
    print("  Stage 1: Design Audit")
    print("=" * 60)
    export_dir = ROOT / "figma-raw-export"
    if not export_dir.exists():
        print(f"⚠️  figma-raw-export/ not found at {export_dir}")
        print("    Skipping audit (expected in CI without Figma export)")
        return
    run(["python3", "audit.py"], cwd=AUDIT_DIR)


def cmd_token_pull() -> None:
    print("\n" + "=" * 60)
    print("  Stage 2a: Token Pull (Figma Variables → tokens.json)")
    print("=" * 60)
    token = _get_figma_token()
    if not token:
        print("⚠️  FIGMA_ACCESS_TOKEN not set — skipping token pull")
        print("    Set in GitHub Secrets or local .env: export FIGMA_ACCESS_TOKEN=...")
        return
    figma_key = _get_figma_file_key()
    env = {"FIGMA_ACCESS_TOKEN": token, "FIGMA_FILE_KEY": figma_key}
    my_env = {}
    my_env.update(env or {})
    run(["node", "src", "figma-variables-sync.js", "pull"], cwd=TOKENS_DIR, env=my_env)


def cmd_token_push() -> None:
    print("\n" + "=" * 60)
    print("  Stage 2b: Token Push (tokens.json → Figma Variables)")
    print("=" * 60)
    token = _get_figma_token()
    if not token:
        print("⚠️  FIGMA_ACCESS_TOKEN not set — skipping token push")
        return
    figma_key = _get_figma_file_key()
    env = {"FIGMA_ACCESS_TOKEN": token, "FIGMA_FILE_KEY": figma_key}
    run(["node", "src", "figma-variables-sync.js", "push"], cwd=TOKENS_DIR, env=env)


def cmd_categorize() -> None:
    print("\n" + "=" * 60)
    print("  Stage 3: Categorization")
    print("=" * 60)
    cat_file = AGENTS_DIR / "CategorizeAgent" / "categorize.py"
    if not cat_file.exists():
        print(f"⚠️  CategorizeAgent not yet implemented — {cat_file}")
        return
    run(["python3", "categorize.py"], cwd=AGENTS_DIR / "CategorizeAgent")


def cmd_generate(component: str, provider: str = "github") -> None:
    print("\n" + "=" * 60)
    print(f"  Stage 4: Generate Widget — {component}")
    print("=" * 60)

    # Check required files
    spec_dir = AUDIT_DIR / "outputs"
    spec_file = spec_dir / "components.json"
    if not spec_file.exists():
        print(f"⚠️  {spec_file} not found — run design-audit first")
        print("    Skipping generation")
        return

    env = {"GITHUB_TOKEN": _get_github_token()}

    run([
        "python3", "generative_agent.py",
        "--component", component,
        "--provider", provider,
        "--spec", str(spec_file),
    ], cwd=GEN_DIR, env=env)

    # Run QA Gate after generation
    output_file = GEN_DIR / "outputs" / f"app_{component}.dart"
    if output_file.exists():
        print("\n" + "=" * 60)
        print("  Stage 5: QA Gate")
        print("=" * 60)
        run([
            "python3", "closed_loop_reviewer.py",
            "--file", str(output_file),
            "--component", component,
        ], cwd=GEN_DIR)
    else:
        print(f"⚠️  Output file not found: {output_file}")


def _get_figma_token() -> str | None:
    import os
    return os.environ.get("FIGMA_ACCESS_TOKEN")


def _get_figma_file_key() -> str:
    import os
    return os.environ.get("FIGMA_FILE_KEY", "1O6qQncl8HXD1ZhmVNhQXI")


def _get_github_token() -> str:
    import os
    return os.environ.get("GITHUB_TOKEN", "")


# ─── Main ─────────────────────────────────────────────────────────────────────
def main() -> None:
    parser = argparse.ArgumentParser(description="Agentic Design System Orchestrator")
    parser.add_argument("--mode", required=True,
                        choices=["status", "design-audit", "token-pull", "token-push",
                                "categorize", "generate"],
                        help="Pipeline stage to run")
    parser.add_argument("--component", default="rating_stars",
                        help="Component name (for generate mode)")
    parser.add_argument("--provider", default="github",
                        help="LLM provider (github, openai, anthropic)")
    args = parser.parse_args()

    if args.mode == "status":
        cmd_status()
    elif args.mode == "design-audit":
        cmd_design_audit()
    elif args.mode == "token-pull":
        cmd_token_pull()
    elif args.mode == "token-push":
        cmd_token_push()
    elif args.mode == "categorize":
        cmd_categorize()
    elif args.mode == "generate":
        cmd_generate(component=args.component, provider=args.provider)


if __name__ == "__main__":
    main()
