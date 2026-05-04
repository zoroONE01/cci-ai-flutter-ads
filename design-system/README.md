# Agentic Design System — CCI.AI Flutter

**Mục lục:** [Tổng quan](#tổng-quan) · [Kiến trúc](#kiến-trúc) · [Pipeline](#pipeline) · [Design Tokens](#design-tokens) · [GenerativeAgent](#generativeagent) · [QA Gate](#qa-gate) · [CI/CD](#cicd) · [Benchmark](#benchmark) · [Quick Start](#quick-start)

---

## Tổng quan

Hệ thống Agentic Design System tự động hóa hoàn toàn việc chuyển đổi Figma specs → Flutter widget code cho app thương mại điện tử CCI.AI (thị trường Việt Nam).

**Benchmark:** 8.7/10 ✅ (target: 8.0/10)

```
Design (Figma) → DesignAudit → TokenSync → Categorize → WidgetGen → QA Gate → Output
                    ↓            ↓            ↓            ↓
              Component      Design       Atomic      Deterministic
              Inventory     Tokens       Taxonomy     + LLM Generation
```

**Đặc điểm nổi bật:**
- Hybrid pipeline: deterministic (rule-based) + generative (LLM-powered)
- Atomic Design taxonomy (Atoms → Molecules → Organisms → Templates → Pages)
- Design tokens đồng bộ Figma ↔ Flutter
- QA gate tự động — 10 quality checks
- Closed-loop reviewer — so sánh Figma spec vs generated code
- GitHub Actions CI/CD

---

## Kiến trúc

```
design-system/
├── agents/
│   ├── DesignAuditAgent/        # Scan Figma JSON → component inventory
│   ├── TokenExtractorAgent/      # Extract design tokens từ Figma
│   ├── ComponentCategorizerAgent/ # Phân loại Atomic Design
│   ├── CodeGeneratorAgent/      # Deterministic widget generation (TPL_*)
│   ├── GenerativeAgent/          # LLM-powered widget generation
│   ├── prompts/                  # Prompt templates
│   └── run_pipeline.py           # Pipeline orchestrator
├── benchmark.py                   # Scoring rubric
├── components/
├── specs/                        # Widget specifications (Markdown)
├── tokens/
└── .github/workflows/
    └── design-system-ci.yml      # CI/CD pipeline
```

**Agent flow:**

| Agent | Input | Output |
|---|---|---|
| `DesignAuditAgent` | Figma JSON exports | Component inventory (1372 items) |
| `TokenExtractorAgent` | Figma JSON exports | `app_colors.dart`, `app_spacing.dart`, `app_typography.dart`, `app_shadows.dart` |
| `ComponentCategorizerAgent` | Component inventory | `categorization.json` (26 atoms, 8 molecules, 11 organisms) |
| `CodeGeneratorAgent` | Categorization + tokens | Deterministic Flutter widgets (TPL templates) |
| `GenerativeAgent` | Component spec + LLM | AI-generated Flutter widgets (6 outputs) |

---

## Pipeline

### 5-Stage Pipeline

```
Stage 1: Design Audit
  Script: DesignAuditAgent/audit.py
  Input:  Figma JSON files (figma-raw-export/*.json)
  Output: Component inventory list

Stage 2: Token Sync
  Script: TokenExtractorAgent/sync_tokens.py
  Input:  Figma JSON files
  Output: Design tokens → Flutter constants
  Files:  core_design_system/lib/constants/app_colors.dart
          core_design_system/lib/constants/app_spacing.dart
          core_design_system/lib/constants/app_typography.dart
          core_design_system/lib/constants/app_shadows.dart

Stage 3: Component Categorization
  Script: ComponentCategorizerAgent/categorize.py
  Input:  Component inventory
  Output: categorization.json (Atomic Design hierarchy)

Stage 4: Widget Generation (Deterministic)
  Script: CodeGeneratorAgent/generate_widget.py
  Input:  categorization.json + design tokens
  Output: Flutter widgets (TPL_* hardcoded templates)
  Templates: TPL_ATOM, TPL_MOLECULE, TPL_MOLECULE_WRAP,
              TPL_ORGANISM, TPL_ORGANISM_LIST, TPL_TEMPLATE

Stage 5: Generative Generation (LLM)
  Script: GenerativeAgent/generative_agent.py
  Input:  Component spec + Design tokens + LLM context
  Output: AI-generated Flutter widgets
  Providers: GitHub Models (GPT-4o), MiniMax (M2.7)
```

### CLI Usage

```bash
# Full pipeline
python3 agents/run_pipeline.py --mode full

# Individual stages
python3 agents/run_pipeline.py --mode token-push
python3 agents/run_pipeline.py --mode widget-gen --component app_button

# Generative generation
python3 agents/run_pipeline.py --mode generate --component rating_stars --provider github
python3 agents/run_pipeline.py --mode generate --component app_badge --provider minimax

# Status check
python3 agents/run_pipeline.py --mode status
```

---

## Design Tokens

### Token Structure

```
AppColors (53 tokens)
  ├── Brand:    primary, primaryLight, primaryDark, secondary, secondaryLight, secondaryDark
  ├── Surface:  surface, surfaceDark
  ├── Text:     textPrimary, textSecondary, textMuted, textOnPrimary
  ├── Status:   success, warning, error, info
  └── Neutral:  neutral, neutralLight, neutralDark, divider, disabled

AppSpacing (9 tokens)
  └── xxs:2, xs:4, sm:8, md:12, lg:16, xl:20, xxl:24, xxxl:32, jumbo:48

AppTypography
  └── fontFamily: BeVietnamPro
  └── sizes: xs:12, sm:14, md:16, lg:18, xl:20, xxl:24

AppShadows
  └── shadow_sm, shadow_md, shadow_lg, shadow_xl
```

### Token Mapping (Figma ↔ Flutter)

| Figma Variable | Hex | Flutter Token |
|---|---|---|
| `--color-primary` | `#F21E78` | `AppColors.primary` |
| `--color-primary-light` | `#FF379B` | `AppColors.primaryLight` |
| `--color-secondary` | `#9747FF` | `AppColors.secondary` |
| `--color-surface` | `#F5F7FD` | `AppColors.surface` |
| `--color-text-primary` | `#1A1A1A` | `AppColors.textPrimary` |
| `--color-text-secondary` | `#6B6B6B` | `AppColors.textSecondary` |
| `--color-cta-orange` | `#FF810A` | `AppColors.ctaOrange` |

### Bidirectional Sync

Tokens được sync từ Figma JSON → Flutter constants. Code changes không tự động quay về Figma (one-way sync). Để update Figma từ code, dùng Figma MCP write ( experimental, từ Mar 2026).

---

## GenerativeAgent

AI-powered widget generator dùng LLM để tạo Flutter code từ component spec.

### Supported Providers

| Provider | Model | Cost | Status |
|---|---|---|---|
| **GitHub Models** | `openai/gpt-4o` | Miễn phí (Copilot) | ✅ Active |
| **MiniMax** | `MiniMax-M2.7` | Có phí | ⚠️ Backup |

### Generated Outputs

| Widget | Date | QA Score | Status |
|---|---|---|---|
| `app_rating_stars.dart` | May 4, 2026 | 10.0/10 | ✅ |
| `app_tab_bar.dart` | May 4, 2026 | 10.0/10 | ✅ |
| `app_search_bar.dart` | May 4, 2026 | 10.0/10 | ✅ |
| `app_badge.dart` | May 4, 2026 | 10.0/10 | ✅ |
| `app_dropdown.dart` | May 4, 2026 | 10.0/10 | ✅ |
| `app_divider.dart` | May 4, 2026 | 10.0/10 | ✅ |

### How It Works

1. **Component spec** — đọc `specs/{component}_spec.md`
2. **DS Context Bundle** — gắn design tokens + typography + spacing vào prompt
3. **Few-shot prompt** — yêu cầu output format (Dart class, imports, GEN_MARKER)
4. **LLM call** — GitHub Models (GPT-4o) hoặc MiniMax
5. **QA Gate** — chạy 10 quality checks, yêu cầu score ≥ 8.0
6. **Output** — lưu vào `GenerativeAgent/outputs/`

### Design Context Bundle (`ds_context_bundle.json`)

```json
{
  "project": "CCI.AI Flutter Design System",
  "primary_color": "#F21E78",
  "tokens": {
    "colors": {
      "primary": "#F21E78",
      "primaryLight": "#FF379B",
      "surface": "#F5F7FD",
      "textPrimary": "#1A1A1A",
      ...
    },
    "spacing": { "xs": 4, "sm": 8, "md": 12, "lg": 16, ... }
  },
  "typography": {
    "fontFamily": "BeVietnamPro",
    "sizes": { "xs": 12, "sm": 14, "md": 16, ... }
  }
}
```

---

## QA Gate

Automated quality gate chạy 10 checks trên mỗi generated widget.

### 10 Quality Checks

| # | Check | Weight | Essential |
|---|---|---|---|
| 1 | Generation marker present | 5% | ✅ |
| 2 | Design token usage (≥ 70%) | 20% | ✅ |
| 3 | Spacing token usage (≥ 50%) | 10% | ✅ |
| 4 | No raw hex color literals | 15% | ✅ |
| 5 | Proper Dart structure (class + build) | 10% | ✅ |
| 6 | App prefix on class name | 5% | |
| 7 | No hardcoded dimensions | 10% | |
| 8 | Proper imports | 10% | |
| 9 | No deprecated API usage | 5% | |
| 10 | Brace + semicolon balance | 10% | |

**Pass threshold:** ≥ 8.0/10

### Closed-Loop Reviewer

So sánh Figma spec vs generated widget:

| Parity | Score | Weight |
|---|---|---|
| Color parity | Figma hex → token match | 30% |
| Spacing parity | Pixel values → spacing tokens | 30% |
| Structure parity | Widget tree match | 40% |

**Pass threshold:** overall ≥ 0.6 + no HIGH severity drifts

---

## CI/CD

GitHub Actions workflow (`design-system-ci.yml`):

```yaml
Jobs:
  ├── pipeline-validate   # Syntax check all Python agents
  ├── dart-analyze        # flutter analyze --fatal-infos
  ├── unit-tests          # Design token extraction tests
  ├── widget-tests        # Generated widget validation
  └── generative-generation # LLM widget generation (manual trigger)
```

Trigger:
- `push` → validate + analyze
- `workflow_dispatch` → full pipeline including generative
- `pull_request` → all checks

---

## Benchmark

Scoring rubric (10/10 max):

| Category | Points | Current |
|---|---|---|
| Coverage | 2.0 | 2.00 ✅ |
| Tokenization | 2.0 | 2.00 ✅ |
| Generative | 2.0 | 1.20 ⚠️ |
| QA Gate | 1.5 | 1.50 ✅ |
| CI/CD | 1.5 | 1.50 ✅ |
| Documentation | 1.0 | 0.50 ⚠️ |
| **TOTAL** | **10.0** | **8.70** |

**Target:** ≥ 8.0/10 → **8.7/10 ✅ PASS**

### Gap Analysis

| Gap | Impact | Fix |
|---|---|---|
| Screenshot comparison (closed-loop) | +0.5 | Dùng `figma_get_component_image` + pixel diff |
| Variant support (deterministic gen) | +0.3 | Component variants từ Figma props |
| Multi-platform token export | +0.5 | Style Dictionary → iOS/Android/Web |
| Documentation site | +0.2 | zeroheight / Storybook |

---

## Quick Start

```bash
# 1. Kiểm tra benchmark
cd design-system
python3 benchmark.py

# 2. Chạy full pipeline
python3 agents/run_pipeline.py --mode full

# 3. Generate widget mới
python3 agents/run_pipeline.py --mode generate --component app_button --provider github

# 4. Review một widget
python3 agents/GenerativeAgent/closed_loop_reviewer.py --widget rating_stars

# 5. Chạy CI/CD (local)
cd ../.github/workflows  # hoặc trigger via GitHub Actions
```

### Prerequisites

- Python 3.9+
- Flutter SDK 3.41.5 (FVM)
- Figma JSON exports trong `figma-raw-export/`
- GitHub Copilot subscription (cho GitHub Models — miễn phí)
- Composio connection `github_balawa-cochal` (đã kết nối)

---

## So sánh vs Industry

| Platform | Token Sync | LLM Gen | Bidirectional | QA Gate | CCI.AI Advantage |
|---|---|---|---|---|---|
| Tokens Studio | ✅ Auto | ❌ | ✅ | ❌ | Generative + QA |
| Supernova | ✅ | ✅ | Partial | ❌ | Open-source, CI/CD |
| Figma Make | ❌ | ✅ | ❌ | ❌ | Deterministic fallback |
| **CCI.AI Pipeline** | ✅ | ✅ | ⚠️ | ✅ | Hybrid + QA + Benchmark |

---

## Roadmap

- [ ] Screenshot comparison (pixel diff vs Figma render)
- [ ] Variant support trong deterministic generator
- [ ] Style Dictionary integration (multi-platform tokens)
- [ ] Figma MCP write (bidirectional sync)
- [ ] Documentation site (Storybook / zeroheight)
- [ ] Design token composition (aliases)
- [ ] Motion tokens
- [ ] Component API specs trong LLM context
