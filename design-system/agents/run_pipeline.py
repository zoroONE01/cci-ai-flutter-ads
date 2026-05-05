#!/usr/bin/env python3
"""
run_pipeline.py - Agentic Design System Orchestrator
────────────────────────────────────────────────────
Dispatches pipeline stages:
  status         - verify all stages exist, print summary
  design-audit   - DesignAuditAgent: scan figma-raw-export/ → component registry
  token-pull     - pull Figma Variables → tokens.json
  token-push     - push tokens.json → Figma Variables
  categorize     - CategorizeAgent: taxonomy atoms/molecules/organisms
  generate       - GenerativeAgent: generate widget from component spec
  all            - run all stages sequentially (audit → token-pull → categorize → generate)

CI Usage (structured JSON output):
  python3 run_pipeline.py --mode all --json --component rating_stars
  python3 run_pipeline.py --mode design-audit --json

Exit codes:
  0  = all stages passed
  1  = stage failed
  2  = CLI argument error
"""

from __future__ import annotations

import argparse
import json
import os
import subprocess
import sys
from datetime import datetime, timezone
from pathlib import Path

# ─── Load .env file (manual parser, no external deps) ───────────────────────
# Looks for .env in the project root (cci.ai.flutter/)
ROOT_PATH = Path(__file__).resolve().parent.parent.parent  # agents/ → design-system/ → cci.ai.flutter/
_dotenv_path = ROOT_PATH / ".env"
if _dotenv_path.exists():
    for line in _dotenv_path.read_text().splitlines():
        line = line.strip()
        if not line or line.startswith("#"):
            continue
        if "=" in line:
            key, _, val = line.partition("=")
            os.environ.setdefault(key.strip(), val.strip())

# ─── Paths ────────────────────────────────────────────────────────────────────
# Script lives at: cci.ai.flutter/design-system/agents/run_pipeline.py
AGENTS_DIR = Path(__file__).resolve().parent
ROOT = AGENTS_DIR.parent.parent          # cci.ai.flutter/
DESIGN_SYSTEM = ROOT / "design-system"  # cci.ai.flutter/design-system/
TOKENS_DIR = DESIGN_SYSTEM / "tokens"   # cci.ai.flutter/design-system/tokens/
AUDIT_DIR = AGENTS_DIR / "DesignAuditAgent"
GEN_DIR = AGENTS_DIR / "GenerativeAgent"


# Global JSON mode flag (set by --json arg)
_json_mode = False


def _stamp() -> str:
    """ISO timestamp for JSON log entries."""
    return datetime.now(timezone.utc).isoformat(timespec="seconds")


def run(cmd: list[str], cwd: Path | None = None, env: dict | None = None,
        stage_name: str = "") -> subprocess.CompletedProcess:
    """Run a command, print it, and raise on non-zero exit. Tracks elapsed time."""
    import time
    start = time.monotonic()
    print(f"\n▶  {' '.join(cmd)}")
    result = subprocess.run(cmd, cwd=cwd, env=env)
    elapsed = round(time.monotonic() - start, 2)

    if _json_mode:
        entry = {
            "ts": _stamp(),
            "stage": stage_name,
            "cmd": " ".join(cmd),
            "elapsed_s": elapsed,
            "exit_code": result.returncode,
        }
        if result.returncode != 0:
            print(f"::group::❌ {stage_name} failed")
            print(json.dumps(entry, indent=2))
            print("::endgroup::")
        # else: suppress on success in JSON mode
        _append_report_entry(entry)
    else:
        if result.returncode != 0:
            print(f"❌ Command failed with exit code {result.returncode}")
            sys.exit(result.returncode)

    if result.returncode != 0:
        sys.exit(1)
    return result


# JSON report accumulator (populated when --json is set)
_report_entries: list[dict] = []


def _append_report_entry(entry: dict) -> None:
    _report_entries.append(entry)


def check_stage(name: str, path: Path) -> bool:
    """Check if a required file/directory exists."""
    ok = path.exists()
    status = "✅" if ok else "❌"
    print(f"  {status}  {name}: {path.relative_to(ROOT)}")
    return ok


def cmd_status() -> dict | None:
    """Run status check. Returns stage results dict in JSON mode, None otherwise."""
    print("\n" + "=" * 60)
    print("  Agentic Design System - Pipeline Status")
    print("=" * 60)

    stages: dict = {}
    all_ok = True

    # Core pipeline files
    print("\n📁 Core Files")
    stages["core_files"] = {}
    for label, path in [
        ("AGENTS.md",        ROOT / "AGENTS.md"),
        ("tokens.json",      TOKENS_DIR / "tokens.json"),
        ("build-tokens.js",  TOKENS_DIR / "build-tokens.js"),
        ("figma-sync.js",    TOKENS_DIR / "src" / "figma-variables-sync.js"),
    ]:
        ok = path.exists()
        stages["core_files"][label] = {"found": ok, "path": str(path.relative_to(ROOT))}
        status = "✅" if ok else "❌"
        print(f"  {status}  {label}: {path.relative_to(ROOT)}")
        all_ok &= ok

    # Agent directories
    print("\n🤖 Agent Directories")
    stages["agents"] = {}
    for label, path in [("DesignAuditAgent", AUDIT_DIR), ("GenerativeAgent", GEN_DIR)]:
        ok = path.exists()
        stages["agents"][label] = {"found": ok}
        status = "✅" if ok else "❌"
        print(f"  {status}  {label}")
        all_ok &= ok

    # Agent scripts
    print("\n⚙️  Agent Scripts")
    stages["scripts"] = {}
    for label, path in [
        ("audit.py",                  AUDIT_DIR / "audit.py"),
        ("generative_agent.py",       GEN_DIR / "generative_agent.py"),
        ("closed_loop_reviewer.py",   GEN_DIR / "closed_loop_reviewer.py"),
        ("qa_gate.py",                GEN_DIR / "qa_gate.py"),
        ("categorize.py",             AGENTS_DIR / "CategorizeAgent" / "categorize.py"),
    ]:
        ok = path.exists()
        stages["scripts"][label] = {"found": ok, "path": str(path.relative_to(ROOT))}
        status = "✅" if ok else "❌"
        print(f"  {status}  {label}")
        all_ok &= ok

    # GenerativeAgent outputs
    print("\n📦 Generated Widgets")
    outputs_dir = GEN_DIR / "outputs"
    widgets = list(outputs_dir.glob("app_*.dart")) if outputs_dir.exists() else []
    stages["widgets"] = {"count": len(widgets), "files": [w.name for w in widgets]}
    print(f"  {'✅' if widgets else '⚠️'}  {len(widgets)} widget(s) generated")
    for w in sorted(widgets):
        print(f"       • {w.name}")

    # GitHub Actions
    print("\n🔁 CI/CD")
    stages["ci"] = {}
    gh_workflows = ROOT / ".github" / "workflows"
    for label in ["ci.yml", "design-system-ci.yml", "figma-publish.yml"]:
        path = gh_workflows / label
        ok = path.exists()
        stages["ci"][label] = ok
        status = "✅" if ok else "❌"
        print(f"  {status}  {label}")

    stages["all_ok"] = all_ok

    # Summary
    print("\n" + "─" * 60)
    if all_ok:
        print("✅  All pipeline stages verified - ready to run")
    else:
        print("⚠️  Some stages are missing")
    print()

    if _json_mode:
        return stages
    return None


def cmd_design_audit() -> dict:
    """Run DesignAuditAgent. Returns stage result dict."""
    print("\n" + "=" * 60)
    print("  Stage 1: Design Audit")
    print("=" * 60)
    export_dir = ROOT / "figma-raw-export"
    if not export_dir.exists():
        msg = f"figma-raw-export/ not found at {export_dir} - skipping audit"
        print(f"⚠️  {msg}")
        return {"stage": "design-audit", "skipped": True, "reason": msg}
    run(["python3", "audit.py"], cwd=AUDIT_DIR, stage_name="design-audit")
    return {"stage": "design-audit", "status": "ok"}


def cmd_token_pull() -> dict:
    """Pull Figma Variables → tokens.json + build Flutter constants. Returns stage result dict."""
    print("\n" + "=" * 60)
    print("  Stage 2a: Token Pull (Figma Variables → tokens.json)")
    print("=" * 60)
    token = _get_figma_token()
    if not token:
        msg = "FIGMA_ACCESS_TOKEN not set - skipping token pull"
        print(f"⚠️  {msg}")
        return {"stage": "token-pull", "skipped": True, "reason": msg}
    figma_key = _get_figma_file_key()
    env = dict(os.environ)
    env.update({
        "FIGMA_ACCESS_TOKEN": token,
        "FIGMA_FILE_KEY": figma_key,
    })
    run(["node", "src/figma-variables-sync.js", "pull"],
        cwd=TOKENS_DIR, env=env, stage_name="token-pull")

    # ── Auto-build Flutter constants after token pull ──────────────────────
    print("\n" + "=" * 60)
    print("  Stage 2b: Build Flutter Tokens (tokens.json → lib/gen/)")
    print("=" * 60)
    build_result = subprocess.run(
        ["node", "build-tokens.js", "flutter"],
        cwd=TOKENS_DIR, env=env,
    )
    if build_result.returncode != 0:
        print("⚠️  build-tokens.js flutter failed — constants may be stale")
        return {"stage": "token-pull", "build_tokens": "failed"}
    print("✅  Flutter constants regenerated in lib/gen/")
    return {"stage": "token-pull", "status": "ok", "build_tokens": "ok"}


def cmd_token_push() -> dict:
    """Push tokens.json → Figma Variables. Returns stage result dict."""
    print("\n" + "=" * 60)
    print("  Stage 2b: Token Push (tokens.json → Figma Variables)")
    print("=" * 60)
    token = _get_figma_token()
    if not token:
        msg = "FIGMA_ACCESS_TOKEN not set - skipping token push"
        print(f"⚠️  {msg}")
        return {"stage": "token-push", "skipped": True, "reason": msg}
    figma_key = _get_figma_file_key()
    env = dict(os.environ)
    env.update({
        "FIGMA_ACCESS_TOKEN": token,
        "FIGMA_FILE_KEY": figma_key,
    })
    run(["node", "src/figma-variables-sync.js", "push"],
        cwd=TOKENS_DIR, env=env, stage_name="token-push")
    return {"stage": "token-push", "status": "ok"}


def cmd_build_tokens(platforms: list[str] | None = None) -> dict:
    """Build Flutter/iOS/Android/Web constants from tokens.json. Returns stage result dict."""
    print("\n" + "=" * 60)
    print("  Build Tokens: Flutter/iOS/Android/Web constants from tokens.json")
    print("=" * 60)
    targets = platforms or ["flutter", "ios", "android", "web"]
    env = dict(os.environ)
    env.update({
        "FIGMA_ACCESS_TOKEN": _get_figma_token() or "",
        "FIGMA_FILE_KEY": _get_figma_file_key(),
    })
    result = subprocess.run(
        ["node", "build-tokens.js"] + targets,
        cwd=TOKENS_DIR, env=env,
    )
    status = "ok" if result.returncode == 0 else "failed"
    print("✅" if result.returncode == 0 else "❌", f"build-tokens.js {' '.join(targets)}")
    return {"stage": "build-tokens", "targets": targets, "status": status}


def cmd_benchmark() -> dict:
    """Run benchmark.py and return scores + diff vs last run. Returns stage result dict."""
    print("\n" + "=" * 60)
    print("  Benchmark: Score Agentic Design System Pipeline")
    print("=" * 60)

    # Import scoring functions from benchmark.py
    sys.path.insert(0, str(DESIGN_SYSTEM))
    try:
        from benchmark import (
            score_covregistry, score_tokenization,
            score_generative, score_qa_gate,
            score_cicd, score_documentation,
        )
    except ImportError:
        print("⚠️  benchmark.py not importable — skipping benchmark")
        return {"stage": "benchmark", "status": "skipped", "reason": "import error"}

    scorer_map = [
        ("coverage",      score_covregistry),
        ("tokenization",  score_tokenization),
        ("generative",    score_generative),
        ("qa_gate",       score_qa_gate),
        ("cicd",          score_cicd),
        ("documentation", score_documentation),
    ]

    results: dict = {}
    prev = _load_benchmark_baseline()
    prev_total = prev.get("total", 0.0) if prev else 0.0

    for name, scorer_fn in scorer_map:
        score_val, details = scorer_fn()
        results[name] = {"score": score_val, "details": details}
        bar = "█" * int(score_val * 4) + "░" * (8 - int(score_val * 4))
        print(f"  {bar}  {name:<16} {score_val:.2f}  {details}")

    total = round(sum(v["score"] for v in results.values()), 2)
    delta = round(total - prev_total, 2)
    delta_str = f"+{delta}" if delta >= 0 else str(delta)
    print(f"\n  TOTAL: {total:.2f}/10  (last: {prev_total:.2f}  Δ {delta_str})")

    output: dict = {
        "stage": "benchmark",
        "status": "ok",
        "total": total,
        "delta": delta,
        "scores": results,
    }
    if prev:
        output["baseline"] = prev

    # Save current as new baseline
    _save_benchmark_baseline({"total": total, "scores": {k: v["score"] for k, v in results.items()}})

    return output


# ── Benchmark baseline persistence ─────────────────────────────────────────

_BENCHMARK_FILE = ROOT / ".design-system" / "benchmark-baseline.json"


def _load_benchmark_baseline() -> dict | None:
    """Load last benchmark run from .design-system/benchmark-baseline.json."""
    path = _BENCHMARK_FILE
    if not path.exists():
        return None
    try:
        return json.loads(path.read_text())
    except Exception:
        return None


def _save_benchmark_baseline(data: dict) -> None:
    """Save current benchmark as new baseline."""
    path = _BENCHMARK_FILE
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(data, indent=2))
    print(f"  📄 Baseline saved → {path.relative_to(ROOT)}")


def cmd_categorize() -> dict:
    """Run CategorizeAgent. Returns stage result dict."""
    print("\n" + "=" * 60)
    print("  Stage 3: Categorization")
    print("=" * 60)
    cat_file = AGENTS_DIR / "CategorizeAgent" / "categorize.py"
    audit_out = AGENTS_DIR / "DesignAuditAgent" / "outputs" / "components.json"

    # Check for required input (components.json from DesignAudit)
    if not audit_out.exists():
        msg = f"DesignAudit output not found — run design-audit first"
        print(f"⚠️  {msg}")
        return {"stage": "categorize", "skipped": True, "reason": msg}
    if not cat_file.exists():
        msg = f"CategorizeAgent not yet implemented"
        print(f"⚠️  {msg}")
        return {"stage": "categorize", "skipped": True, "reason": msg}
    run(["python3", "categorize.py"],
        cwd=AGENTS_DIR / "CategorizeAgent", stage_name="categorize")
    return {"stage": "categorize", "status": "ok"}


def cmd_generate(component: str, provider: str = "github") -> dict:
    """Run GenerativeAgent + QA Gate. Returns stage result dict."""
    print("\n" + "=" * 60)
    print(f"  Stage 4: Generate Widget - {component}")
    print("=" * 60)

    # Check required files
    spec_dir = AUDIT_DIR / "outputs"
    spec_file = spec_dir / "components.json"

    run([
        "python3", "generative_agent.py",
        "--component", component,
        "--provider", provider,
        "--spec", str(spec_file),
    ], cwd=GEN_DIR, env=os.environ, stage_name="generate")

    # Run QA Gate after generation
    output_file = GEN_DIR / "outputs" / f"app_{component}.dart"
    if output_file.exists():
        print("\n" + "=" * 60)
        print("  Stage 5: QA Gate")
        print("=" * 60)
        run([
            "python3", "closed_loop_reviewer.py",
            "--widget", component,
        ], cwd=GEN_DIR, stage_name="qa-gate")
    else:
        print(f"⚠️  Output file not found: {output_file}")
        return {"stage": "generate", "status": "partial", "reason": f"no output: {output_file}"}
    return {"stage": "generate", "component": component, "status": "ok"}


def cmd_all(component: str, provider: str = "github") -> list[dict]:
    """Run full pipeline: design-audit → token-pull → categorize → generate."""
    results: list[dict] = []

    results.append(cmd_design_audit())
    results.append(cmd_token_pull())
    results.append(cmd_categorize())
    results.append(cmd_generate(component=component, provider=provider))

    return results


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
                                "build-tokens", "categorize", "generate",
                                "benchmark", "all"],
                        help="Pipeline stage to run (or 'all' for full pipeline)")
    parser.add_argument("--targets", default="flutter",
                        help="Comma-separated build targets for build-tokens mode (default: flutter)")
    parser.add_argument("--component", default="rating_stars",
                        help="Component name (for generate or all mode)")
    parser.add_argument("--provider", default="github",
                        help="LLM provider (github, openai, anthropic)")
    parser.add_argument("--json", action="store_true",
                        help="Emit structured JSON report to stdout (CI mode)")
    args = parser.parse_args()

    global _json_mode
    _json_mode = args.json

    pipeline_run: dict = {
        "pipeline": "agentic-design-system",
        "version": "1.0",
        "started_at": _stamp(),
        "mode": args.mode,
        "component": args.component,
        "provider": args.provider,
        "stages": [],
        "exit_code": 0,
    }

    try:
        if args.mode == "status":
            result = cmd_status()
            if result is not None:
                pipeline_run["stages"].append({"stage": "status", **result})

        elif args.mode == "design-audit":
            pipeline_run["stages"].append(cmd_design_audit())

        elif args.mode == "token-pull":
            pipeline_run["stages"].append(cmd_token_pull())

        elif args.mode == "token-push":
            pipeline_run["stages"].append(cmd_token_push())

        elif args.mode == "build-tokens":
            targets = [t.strip() for t in args.targets.split(",")]
            pipeline_run["stages"].append(cmd_build_tokens(platforms=targets))

        elif args.mode == "categorize":
            pipeline_run["stages"].append(cmd_categorize())

        elif args.mode == "generate":
            pipeline_run["stages"].append(cmd_generate(
                component=args.component, provider=args.provider))

        elif args.mode == "benchmark":
            pipeline_run["stages"].append(cmd_benchmark())

        elif args.mode == "all":
            results = cmd_all(component=args.component, provider=args.provider)
            pipeline_run["stages"] = results
            # Determine exit code from stage results
            for r in results:
                if r.get("status") not in ("ok", None) and not r.get("skipped"):
                    pipeline_run["exit_code"] = 1
                    break

    except SystemExit as exc:
        pipeline_run["exit_code"] = exc.code if exc.code is not None else 1

    pipeline_run["completed_at"] = _stamp()

    if args.json:
        print(json.dumps(pipeline_run, indent=2, default=str))

    sys.exit(pipeline_run["exit_code"])


if __name__ == "__main__":
    main()
