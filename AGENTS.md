# CCI.AI — Agent Manifest

This file defines how AI agents operate within the CCI.AI Flutter workspace. It supplements CLAUDE.md (NTTCorp company context) with workspace-specific conventions.

---

## 1. Agent Roles

| Role | Responsibility | Entry Point |
|------|---------------|-------------|
| **Design Auditor** | Inspects Figma files → extracts component specs, tokens, metadata | `design-system/agents/DesignAuditAgent/` |
| **Token Syndicator** | Syncs Figma variables → W3C DTCG token JSON | `design-system/tokens/tokens.json` |
| **Categorizer** | Organizes Figma components into atoms/molecules/organisms | `design-system/agents/CategorizeAgent/` |
| **Generative Agent** | Produces Flutter/Dart widget code from component specs | `design-system/agents/GenerativeAgent/` |
| **QA Gate (Reviewer)** | Validates generated code against design specs | `design-system/agents/GenerativeAgent/closed_loop_reviewer.py` |

All roles run via orchestrator in `design-system/agents/run_pipeline.py`.

---

## 2. Pipeline Stages (in order)

```
Figma File Change
       │
       ▼
┌──────────────────┐
│  1. DesignAudit   │ → Component specs + design tokens
└────────┬─────────┘
         ▼
┌──────────────────┐
│  2. TokenSync     │ → tokens.json (W3C DTCG format)
└────────┬─────────┘
         ▼
┌──────────────────┐
│  3. Categorize    │ → atoms / molecules / organisms taxonomy
└────────┬─────────┘
         ▼
┌──────────────────────────┐
│  4. GenerativeAgent      │ → Generated widget code (outputs/)
└────────┬─────────────────┘
         ▼
┌──────────────────┐
│  5. QA Gate      │ → Reviewer: token parity, hardcoded values
└────────┬─────────┘
         ▼
    Pull Request
```

---

## 3. Directory Structure

```
cci.ai.flutter/
├── AGENTS.md              ← This file
├── CLAUDE.md              ← NTTCorp company context
├── design-system/
│   ├── agents/
│   │   ├── run_pipeline.py           ← Orchestrator (all 5 stages)
│   │   ├── DesignAuditAgent/
│   │   │   ├── audit.py              ← Stage 1: Design Audit
│   │   │   └── outputs/
│   │   │       ├── components.json   ← 1,234 Figma components
│   │   │       ├── design_tokens.json
│   │   │       └── AUDIT_REPORT.md
│   │   ├── CategorizeAgent/
│   │   │   ├── categorize.py         ← Stage 3: Taxonomy
│   │   │   └── outputs/
│   │   │       └── taxonomy.json     ← atoms/molecules/organisms
│   │   └── GenerativeAgent/
│   │       ├── generative_agent.py   ← Stage 4: Widget generation
│   │       ├── closed_loop_reviewer.py ← Stage 5: QA gate
│   │       └── outputs/              ← Generated .dart widgets
│   ├── tokens/
│   │   ├── tokens.json               ← Source of truth (W3C DTCG)
│   │   ├── figma-extracted.json
│   │   ├── src/
│   │   │   └── figma-variables-sync.js ← Stage 2: Token pull/push
│   │   ├── build-tokens.js           ← Multi-platform build
│   │   └── style-dictionary.config.js
│   ├── output/                       ← Cross-platform tokens
│   │   ├── ios/                      ← CCIColors.swift, CCISpacing.swift
│   │   ├── android/                  ← cci_colors.xml, cci_dimens.xml
│   │   └── web/                      ← tokens.css
│   └── categorization/               ← (legacy, replaced by CategorizeAgent)
├── src/
│   └── packages/
│       └── core_design_system/       ← Generated Flutter DS
│           └── lib/
│               ├── gen/              ← AppColors, AppSpacing, AppRadius
│               ├── atoms/            ← Atomic widgets
│               ├── molecules/         ← Molecular widgets
│               └── organisms/        ← Organism widgets
└── .github/workflows/
    ├── ci.yml
    ├── design-system-ci.yml          ← Pipeline trigger
    └── figma-publish.yml


---

## 4. Token Format & Accessors

**Source:** `design-system/tokens/tokens.json` (W3C DTCG)

```json
{
  "color": {
    "primary": { "value": "#F21E78", "type": "color" }
  },
  "spacing": {
    "sm": { "value": "8", "type": "dimension" }
  }
}
```

**Generated accessors:**

| Platform | Output | Usage |
|----------|--------|-------|
| Flutter | `AppColors.primary` | `src/packages/core_design_system/lib/gen/app_colors.dart` |
| Flutter | `AppSpacing.sm` | `src/packages/core_design_system/lib/gen/app_spacing.dart` |
| Flutter | `AppRadius.lg` | `src/packages/core_design_system/lib/gen/app_radius.dart` |
| iOS Swift | `CCIColors.primary` | `design-system/output/ios/CCIColors.swift` |
| Android | `@color/cci_primary` | `design-system/output/android/cci_colors.xml` |
| Web CSS | `--color-primary` | `design-system/output/web/tokens.css` |

**Build command:**
```bash
cd design-system/tokens && node build-tokens.js all
```

---

## 5. Design Token Color Taxonomy

**Brand tokens** → MUST use design token (`AppColors.primary`):
- primary (#F21E78)
- secondary (#9747FF)
- ctaOrange (#FF810A)

**Semantic tokens** → MUST use design token (`AppColors.surface`):
- surface, background, textPrimary, textSecondary

**Utility colors** → SKIP token enforcement:
- `transparent`, `black`, `white`
- Material color variants (red-50, blue-100, grey-A200, amber-300)

Reviewer skips utility colors when flagging "hardcoded values" or "color drift".

---

## 6. Generative Agent Conventions

### Few-Shot Examples (GOOD vs BAD)

**GOOD:**
```
Token-aware: Container(
  color: AppColors.primary,
  padding: EdgeInsets.all(AppSpacing.md),
  child: Text('Hello', style: AppTypography.titleXL),
)
```

**BAD:**
```
Hardcoded: Container(
  color: Color(0xFFF21E78),  // ❌ Use AppColors.primary
  padding: EdgeInsets.all(16),  // ❌ Use AppSpacing.md
  child: Text('Hello'),  // ❌ Use AppTypography.titleXL
)
```

### Component Naming

- File name: `app_button.dart` → Widget: `AppButton`
- Atom: `AppIcon`, `AppText`, `AppAvatar`
- Molecule: `AppBadge`, `AppCard`, `AppListItem`
- Organism: `AppNavBar`, `AppProductCard`, `AppCheckoutForm`

---

## 7. Code Style

- **Language:** Dart (Flutter), Swift (iOS), Kotlin/XML (Android), CSS (Web)
- **Formatting:** `dart format` for Flutter, `swiftformat` for iOS
- **Linting:** `flutter analyze` must pass with 0 errors before commit
- **Commits:** Conventional Commits — `feat:`, `fix:`, `chore:`, `docs:`, `refactor:`
- **Comments:** Vietnamese + English for tricky logic

---

## 8. CI/CD

| Workflow | Trigger | Action |
|----------|---------|--------|
| `ci.yml` | push/PR | `flutter analyze`, unit tests |
| `design-system-ci.yml` | Figma webhook | Run full pipeline (audit → sync → generate → review) |
| `figma-publish.yml` | manual | Publish design tokens to npm |

---

## 9. MCP Tools

Use these MCP tools for Figma integration:

| Tool | Purpose | Transport |
|------|---------|-----------|
| `figma-console` | Read/write Figma files, variables, components | Desktop Bridge (Figma Desktop plugin) |
| `figma-context` | Get Figma file data, components, styles | REST API |

> **Note:** `figma-mcp-go` (OpenClaw) is NOT Hermes-compatible. Do NOT configure it.

---

## 10. Component Inventory

**Source:** `design-system/components/COMPONENTS.md` (legacy, merged here)
**Figma file:** `1O6qQncl8HXD1ZhmVNhQXI` (App 5.0)
**Benchmark score:** 10.0/10 | **Last updated:** 2026-05-05

### Generated Widgets (14)

||| Level | Count | Examples ||
|-------|-------|---------|---------|
| Atom | 8 | AppAvatar, AppBadge, AppCheckbox, AppDivider, AppSlider, AppToggle, AppDropdown, AppTabBar ||
| Molecule | 5 | AppDrawer, AppFormField, AppModal, AppRatingStars, AppSearchBar, AppSkeleton ||
| Organism | 1 | AppProductCard ||

> ⚠️ **10 widgets pending generation:** AppButton, AppChip, AppFilterChip, AppHeader, AppIcon, AppIconBtn, AppBottomNav, AppDividerGen, AppSearchBarGen, AppTextField, AppHeaderGen

### Component Taxonomy

```
AppProductCard (Organism)
  ├── AppBadge (Atom)
  └── AppRatingStars (Molecule)

AppDrawer (Molecule)
  └── AppBadge (Atom)

AppHeader (Organism)
  └── AppIconButton (Atom)

AppSearchBar (Molecule)
  └── AppIconButton (Atom)
```

### Taxonomy Classification (DesignAudit output)

Based on `design-system/agents/CategorizeAgent/outputs/taxonomy.json`:

||| Level | Count | Top Examples ||
|-------|-------|---------|---------|
| Organism | 9 | Header, Header Profile, Product Cart & Checkout, Check Out ||
| Molecule | 46 | Address, Cart, CTA Button, Comment Form, Coupon, Rating, Search Bar ||
| Atom | 1179 | Icons, Buttons, Badges, Labels, Price text, etc. ||


---

## 11. Evaluation Criteria

Benchmark: `design-system/benchmark.py` — target 8.0/10

| Criterion | Weight | Description |
|-----------|--------|-------------|
| Design Token Coverage | 2.0 | tokens.json + multi-platform build |
| Tokenization | 2.0 | W3C DTCG format, design token accessors |
| Generative Agent | 2.0 | Few-shot examples, component naming conventions |
| QA Gate | 1.5 | Reviewer logic, utility color handling |
| CI/CD | 1.5 | GitHub Actions pipeline |
| Documentation | 1.0 | AGENTS.md + CLAUDE.md + Component Inventory |
