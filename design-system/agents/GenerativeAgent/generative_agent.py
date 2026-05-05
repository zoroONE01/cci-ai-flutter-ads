#!/usr/bin/env python3
"""
generative_agent.py - GenerativeAgent
Generate Flutter widget code từ mô tả sử dụng LLM + DS Context Bundle.

Supported LLM Providers:
  1. MiniMax (default) - MiniMax-M2.7 via api.minimax.io
  2. GitHub Models - openai/gpt-4o via Composio GitHub inference (FREE)
  3. GitHub Copilot - claude-sonnet-4.5 via api.githubcopilot.com (account nwctury)

Usage:
  python3 generative_agent.py --component rating_stars
  python3 generative_agent.py --component rating_stars --provider github
  python3 generative_agent.py --list
"""

import argparse
import json
import os
import re
import sys
from dataclasses import dataclass, field
from datetime import date
from pathlib import Path
from typing import Optional

# ─────────────────────────────────────────────────────────────────
# PATHS
# ─────────────────────────────────────────────────────────────────

AGENTS_DIR = Path(__file__).parent
PROMPTS_DIR = AGENTS_DIR.parent / "prompts"
OUTPUTS_DIR = AGENTS_DIR / "outputs"
OUTPUTS_DIR.mkdir(exist_ok=True)

DS_ROOT = Path("/Users/tuthanhnguyen/CONCUNG/cci.ai.flutter/src/packages/core_design_system/lib/constants")

# ─────────────────────────────────────────────────────────────────
# API CONFIG
# ─────────────────────────────────────────────────────────────────

# IMPORTANT: Use OpenAI-compatible endpoint. MiniMax has TWO paths:
#   - OpenAI SDK path: base_url = "https://api.minimax.io/v1"
#       → SDK appends /chat/completions → POST https://api.minimax.io/v1/chat/completions ✅
#   - Anthropic SDK path: base_url = "https://api.minimax.io/anthropic"
#       → SDK appends /v1/messages → POST https://api.minimax.io/anthropic/v1/messages
# We use OpenAI SDK, so base_url must be "https://api.minimax.io/v1"
MINIMAX_BASE_URL = "https://api.minimax.io/v1"
MINIMAX_MODEL = "MiniMax-M2.7"

# GitHub Models inference - using MCP endpoint (models.inference.ai.mcp.github.com)
# NOTE: models.inference.ai.azure.com is WRONG - Azure-hosted, not GitHub's MCP endpoint
GITHUB_MODEL = "gpt-4o"  # GitHub Models expects the native model slug
GITHUB_MODELS_BASE_URL = "https://models.inference.ai.mcp.github.com"

# GitHub Copilot - Claude Sonnet 4.5 (account nwctury)
COPILOT_BASE_URL = "https://api.githubcopilot.com"
COPILOT_MODEL = "claude-sonnet-4.5"  # 144K context, Anthropic model via Copilot

# Lấy key từ auth.json (Hermes credential pool)
def _get_api_key() -> str:
    auth_path = Path.home() / ".hermes/auth.json"
    try:
        with open(auth_path) as f:
            data = json.load(f)
        cp = data.get("credential_pool", {})
        for cred in cp.get("minimax", []):
            token = cred.get("access_token", "")
            if token:
                return token
    except Exception:
        pass
    return os.environ.get("OPENAI_API_KEY", "")


# ─────────────────────────────────────────────────────────────────
# FIGMA MCP INTEGRATION (figma-mcp-go)
# ─────────────────────────────────────────────────────────────────
# Figma MCP tools available via Hermes Agent:
#   - mcp_figma_mcp_go_get_local_components  → list Figma components
#   - mcp_figma_mcp_go_get_design_context    → component tree + metadata
#   - mcp_figma_mcp_go_get_styles            → paint/text/effect styles
#   - mcp_figma_mcp_go_get_fonts             → typography info
#   - mcp_figma_mcp_go_get_variable_defs     → design tokens from Figma
#
# Usage in pipeline (via Hermes subprocess):
#   hermes-tools figma-mcp-go get-local-components --file-key=XXX
# Or directly via MCP tools in Hermes chat.
#
# Example: fetch real component spec from Figma
def fetch_figma_component_spec(file_key: str, node_id: str) -> dict:
    """
    Fetch component spec from Figma via figma-mcp-go MCP tools.
    Returns component tree with visual properties for widget generation.
    Requires: figma-mcp-go MCP server running in Hermes.
    """
    # Integration point - call MCP tool via subprocess:
    #   hermes tools call mcp_figma_mcp_go_get_node \
    #     '{"nodeId": "<node_id>"}'
    #
    # For full component with children:
    #   hermes tools call mcp_figma_mcp_go_get_design_context \
    #     '{"depth": 4, "detail": "full"}'
    return {
        "note": "Call figma-mcp-go MCP tools via Hermes Agent tools interface",
        "file_key": file_key,
        "node_id": node_id,
    }


# ─────────────────────────────────────────────────────────────────
# PROMPT BUILDER
# ─────────────────────────────────────────────────────────────────

def load_ds_context() -> str:
    """Load DS context bundle bằng cách gọi ds_context_bundle.py."""
    bundle_script = PROMPTS_DIR / "ds_context_bundle.py"
    if bundle_script.exists():
        import subprocess
        result = subprocess.run(
            [sys.executable, str(bundle_script)],
            capture_output=True, text=True, timeout=30
        )
        if result.returncode == 0:
            return result.stdout
    return ""


def build_generate_prompt(component_name: str, atomic_tier: str, description: str) -> str:
    """Build prompt cho LLM generate widget."""
    ds_context = load_ds_context()
    today = date.today().isoformat()

    return f"""You are a Flutter widget generator for the CCI.AI e-commerce app (Vietnamese market).

## Task
Generate a complete, production-ready Flutter Dart file for: `{component_name}`

## Design System Context
{ds_context}

## Component Spec
- Name: {component_name}
- Atomic tier: {atomic_tier}
- Description: {description}
- Date: {today}

## Output Requirements

### File Header (REQUIRED)
```dart
// Generated by DesignSystemPipeline
// Source: GenerativeAgent • {today}
// GEN_MARKER: Generated by CodeGeneratorAgent
```

### GEN_MARKER (REQUIRED)
Every generated file MUST start with these markers:
```dart
// Generated by DesignSystemPipeline
// Source: GenerativeAgent • {today}
// GEN_MARKER: Generated by CodeGeneratorAgent
```

### Code Requirements
1. Use package imports ONLY:
   - `import 'package:core_design_system/core_design_system.dart';`
   - OR specific: `import 'package:core_design_system/constants/app_colors.dart';`
   - DO NOT use relative imports like `../constants/`

2. STRICTLY FORBIDDEN - hardcoded values:
   - Colors: NEVER write `Color(0xFFF21E78)`, `Color(0xFFFF810A)`, etc.
   - Spacing: NEVER write `16.0`, `8.0`, etc. inline
   - Typography: NEVER write `fontSize: 14` without AppTypography
   - MUST use: `AppColors.primary`, `AppSpacing.spacing4`, `AppTypography.fontSizeSm`, etc.

3. Proper Dart structure:
   - Use `const` constructor where possible
   - Include proper null safety
   - StatelessWidget for pure UI, StatefulWidget only when needed
   - Include `const` for any BoxShadow, EdgeInsets, TextStyle that can be const

4. Naming conventions:
   - File name: `app_{{component_name}}.dart`
   - Class name: `App{{ComponentName}}` (PascalCase)

## Few-Shot Examples

### ✅ GOOD - Uses Design Tokens (CORRECT)
```dart
// Generated by DesignSystemPipeline
// Source: GenerativeAgent • {today}
// GEN_MARKER: Generated by CodeGeneratorAgent

import 'package:core_design_system/core_design_system.dart';
import 'package:flutter/material.dart';

class AppBadge extends StatelessWidget {{
  final String label;
  final Color? backgroundColor;

  const AppBadge({{
    super.key,
    required this.label,
    this.backgroundColor,
  }});

  @override
  Widget build(BuildContext context) {{
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: backgroundColor ?? AppColors.primary,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      ),
      child: Text(
        label,
        style: AppTypography.bodyXs.copyWith(
          color: AppColors.textOnPrimary,
        ),
      ),
    );
  }}
}}
```

### ❌ BAD - Hardcoded Values (WRONG - DO NOT COPY)
```dart
// WRONG - hardcoded values:
Container(
  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
  decoration: BoxDecoration(
    color: Color(0xFFF21E78),  // ← hardcoded primary
    borderRadius: BorderRadius.circular(6),
  ),
  child: Text('Badge', style: TextStyle(fontSize: 12, color: Colors.white)),
)
```

### Common Patterns

**Star Rating:**
```dart
Icon(Icons.star_rounded, size: size, color: AppColors.primary)
EdgeInsets.only(right: AppSpacing.xs)
```

**Cards:**
```dart
decoration: BoxDecoration(
  color: AppColors.surface,
  borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
  boxShadow: [BoxShadow(color: AppColors.shadow, blurRadius: 8, offset: Offset(0, 2))],
)
```

**Text:**
```dart
Text('Title', style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary))
```

## Generate the widget NOW. Return ONLY the Dart code in a markdown code block.
```dart
// Generated by DesignSystemPipeline
// Source: GenerativeAgent • {today}
// GEN_MARKER: Generated by CodeGeneratorAgent
[YOUR DART CODE HERE]
```
"""


# ─────────────────────────────────────────────────────────────────
# LLM CALL
# ─────────────────────────────────────────────────────────────────

def call_minimax_llm(prompt: str, model: str = MINIMAX_MODEL) -> str:
    """Gọi MiniMax LLM via OpenAI-compatible API."""
    try:
        from openai import OpenAI
    except ImportError:
        print("ERROR: openai package not installed. Run: pip install openai", file=sys.stderr)
        sys.exit(1)

    api_key = _get_api_key()
    if not api_key:
        print("ERROR: No MiniMax API key found in auth.json or OPENAI_API_KEY env", file=sys.stderr)
        sys.exit(1)

    client = OpenAI(base_url=MINIMAX_BASE_URL, api_key=api_key)

    response = client.chat.completions.create(
        model=model,
        messages=[
            {"role": "system", "content": "You are a Flutter expert. Return only Dart code in a markdown code block."},
            {"role": "user", "content": prompt},
        ],
        temperature=0.3,
        max_tokens=4096,
    )

    return response.choices[0].message.content


def call_github_llm(prompt: str, model: str = GITHUB_MODEL) -> str:
    """Gọi GitHub Models inference via REST API (không cần Composio)."""
    import urllib.request
    import urllib.error

    token = os.environ.get("GITHUB_TOKEN", "")
    if not token:
        # Try to get from gh CLI
        import subprocess
        try:
            result = subprocess.run(
                ["gh", "auth", "token"], capture_output=True, text=True, timeout=10
            )
            if result.returncode == 0:
                token = result.stdout.strip()
        except Exception:
            pass
    if not token:
        print("ERROR: GITHUB_TOKEN env not set. Set it or use --provider minimax.", file=sys.stderr)
        sys.exit(1)

    url = f"{GITHUB_MODELS_BASE_URL}/chat/completions"
    headers = {
        "Authorization": f"Bearer {token}",
        "Content-Type": "application/json",
    }
    body = {
        "model": model,
        "messages": [
            {"role": "system", "content": "You are a Flutter expert. Return only Dart code in a markdown code block."},
            {"role": "user", "content": prompt},
        ],
        "temperature": 0.3,
        "max_tokens": 4096,
    }

    req = urllib.request.Request(
        url, data=json.dumps(body).encode(), headers=headers, method="POST"
    )
    try:
        with urllib.request.urlopen(req, timeout=60) as resp:
            data = json.loads(resp.read())
            return data["choices"][0]["message"]["content"]
    except urllib.error.HTTPError as e:
        error_body = e.read().decode()
        print(f"ERROR: GitHub Models HTTP {e.code}: {error_body[:500]}", file=sys.stderr)
        sys.exit(1)


def call_copilot_llm(prompt: str, model: str = COPILOT_MODEL) -> str:
    """Gọi GitHub Copilot LLM via Claude Sonnet 4.5."""
    import urllib.request
    import urllib.error

    token = os.environ.get("GITHUB_TOKEN", "")
    if not token:
        import subprocess
        try:
            result = subprocess.run(
                ["gh", "auth", "token"], capture_output=True, text=True, timeout=10
            )
            if result.returncode == 0:
                token = result.stdout.strip()
        except Exception:
            pass
    if not token:
        print("ERROR: GITHUB_TOKEN env not set. Set it or use --provider minimax.", file=sys.stderr)
        sys.exit(1)

    url = f"{COPILOT_BASE_URL}/chat/completions"
    headers = {
        "Authorization": f"Bearer {token}",
        "Content-Type": "application/json",
        "Editor-Version": "vscode/1.85.0",
    }
    body = {
        "model": model,
        "messages": [
            {"role": "system", "content": "You are a Flutter expert. Return only Dart code in a markdown code block."},
            {"role": "user", "content": prompt},
        ],
        "temperature": 0.3,
        "max_tokens": 4096,
    }

    req = urllib.request.Request(
        url, data=json.dumps(body).encode(), headers=headers, method="POST"
    )
    try:
        with urllib.request.urlopen(req, timeout=60) as resp:
            data = json.loads(resp.read())
            return data["choices"][0]["message"]["content"]
    except urllib.error.HTTPError as e:
        error_body = e.read().decode()
        print(f"ERROR: GitHub Copilot HTTP {e.code}: {error_body[:500]}", file=sys.stderr)
        sys.exit(1)


def extract_dart_code(content: str) -> str:
    """Extract Dart code từ markdown code block."""
    # Try triple backtick first
    match = re.search(r"```(?:dart)?\n(.*?)```", content, re.DOTALL)
    if match:
        return match.group(1).strip()
    # Fallback: return as-is if no code block found
    return content.strip()


# ─────────────────────────────────────────────────────────────────
# VALIDATION
# ─────────────────────────────────────────────────────────────────

@dataclass
class ValidationResult:
    has_gen_marker: bool = False
    has_correct_imports: bool = False
    has_hardcoded_colors: list = field(default_factory=list)
    has_hardcoded_spacing: list = field(default_factory=list)
    uses_app_colors: bool = False
    uses_app_spacing: bool = False
    uses_app_typography: bool = False
    uses_app_shadows: bool = False
    issues: list = field(default_factory=list)

    @property
    def passed(self) -> bool:
        return (
            self.has_gen_marker
            and self.has_correct_imports
            and len(self.has_hardcoded_colors) == 0
            and len(self.has_hardcoded_spacing) == 0
            and len(self.issues) == 0
        )


FORBIDDEN_COLORS = [
    (0xFFF21E78, "primary"),
    (0xFFFF810A, "ctaOrange"),
    (0xFF9747FF, "secondary"),
    (0xFFF5F7FD, "surface"),
    (0xFF202020, "textPrimary"),
    (0xFF636363, "textSecondary"),
]

FORBIDDEN_HEX_COLORS = [
    "#F21E78", "#FF810A", "#9747FF", "#F5F7FD", "#202020", "#636363",
    "f21e78", "ff810a", "9747ff", "f5f7fd", "202020", "636363",
    "##F21E78", "##FF810A",  # double-hash bug
]

SPACING_VALUES = {"4.0", "8.0", "12.0", "16.0", "20.0", "24.0", "32.0", "48.0", "64.0"}
RADIUS_VALUES = {"4.0", "8.0", "12.0", "16.0", "24.0"}


def validate_code(code: str) -> ValidationResult:
    """Validate generated code against design token rules."""
    result = ValidationResult()

    # Check GEN_MARKER
    gen_markers = [
        "Generated by DesignSystemPipeline",
        "Generated by CodeGeneratorAgent",
        "Source: GenerativeAgent",
    ]
    result.has_gen_marker = all(m in code for m in gen_markers)

    # Check imports
    has_package_import = re.search(r"import 'package:core_design_system", code)
    has_relative_import = re.search(r"import '\.\./", code)
    result.has_correct_imports = bool(has_package_import) and not bool(has_relative_import)

    # Check for hardcoded colors (Color(0xFF...))
    for hex_val, name in FORBIDDEN_COLORS:
        # Match both uppercase and lowercase
        patterns = [
            f"Color(0x{hex_val:08X})",
            f"Color(0x{hex_val:08x})",
        ]
        for p in patterns:
            if p in code:
                result.has_hardcoded_colors.append(f"{p} ({name})")

    # Check for hardcoded hex strings (e.g. "#F21E78")
    for hex_c in FORBIDDEN_HEX_COLORS:
        if hex_c.lower() in code.lower():
            result.has_hardcoded_colors.append(f"hex: {hex_c}")

    # Check for hardcoded spacing values (but allow 0.0 and 1.0)
    lines = code.split("\n")
    for line in lines:
        # Skip comments and strings
        if "//" in line:
            line = line[:line.index("//")]
        if '"' in line or "'" in line:
            continue
        for val in SPACING_VALUES:
            # Match EdgeInsets.only(l: val, r: val) or padding: EdgeInsets.all(val)
            if re.search(rf"(?:l|r|t|b|horizontal|vertical|left|right|top|bottom)[:\s]*:?\s*{val}", line):
                if val not in ("0.0", "1.0"):  # These are often OK
                    result.has_hardcoded_spacing.append(f"spacing: {val} in line: {line.strip()[:60]}")

    # Check design token usage
    result.uses_app_colors = "AppColors." in code
    result.uses_app_spacing = "AppSpacing." in code
    result.uses_app_typography = "AppTypography." in code
    result.uses_app_shadows = "AppShadows." in code

    # Collect issues
    if not result.has_gen_marker:
        result.issues.append("Missing GEN_MARKER comments")
    if not result.has_correct_imports:
        result.issues.append("Missing or incorrect package imports")
    if result.has_hardcoded_colors:
        result.issues.append(f"Hardcoded colors found: {result.has_hardcoded_colors}")
    if result.has_hardcoded_spacing:
        result.issues.append(f"Hardcoded spacing found (may be OK for EdgeInsets constants): {len(result.has_hardcoded_spacing)} occurrences")

    return result


# ─────────────────────────────────────────────────────────────────
# MAIN GENERATION LOGIC
# ─────────────────────────────────────────────────────────────────

# Available components để generate
AVAILABLE_COMPONENTS = {
    # --- ATOMS (11) ---
    "button": {
        "tier": "atom",
        "description": "Button - nút CTA chính (primary: filled purple, text trắng), secondary (outline purple), disabled (gray). Input: String label, ButtonVariant enum, VoidCallback? onPressed, bool isLoading."
    },
    "icon_button": {
        "tier": "atom",
        "description": "Icon button - nút tròn chỉ chứa icon. Input: iconData, onTap, size, color."
    },
    "chip_badge": {
        "tier": "atom",
        "description": "Chip badge - nhãn nhỏ hiển thị trạng thái (New, Hot, Sale...). Input: label, color, textColor."
    },
    "badge": {
        "tier": "atom",
        "description": "Badge - nhãn nhỏ hiển thị trạng thái/khuyến mãi (Giảm 20%, Free Ship, New). Input: label, backgroundColor, textColor."
    },
    "tab_bar": {
        "tier": "atom",
        "description": "Tab bar - thanh tab điều hướng (Trang chủ, Sản phẩm, Khuyến mãi). Input: List<String> tabs, selectedIndex, onTabSelected."
    },
    "dropdown": {
        "tier": "atom",
        "description": "Dropdown - dropdown select hiển thị giá trị được chọn với mũi tên. Input: value, items, onChanged, label."
    },
    "divider": {
        "tier": "atom",
        "description": "Divider - đường kẻ phân cách ngang. Input: color, thickness, indent."
    },
    "texts": {
        "tier": "atom",
        "description": "Texts - pre-defined text styles: heading, body, caption, price. Input: String text, TextStyleType enum."
    },
    "wishlist_button": {
        "tier": "atom",
        "description": "Wishlist button - nút trái tim yêu thích sản phẩm với animation. Input: isWishlisted, onTap."
    },
    "share_button": {
        "tier": "atom",
        "description": "Share button - nút chia sẻ sản phẩm. Input: onTap."
    },
    "notification_badge": {
        "tier": "atom",
        "description": "Notification badge - badge số thông báo trên icon. Input: count, maxCount."
    },
    # --- MOLECULES (12) ---
    "rating_stars": {
        "tier": "atom",
        "description": "Rating stars widget - hiển thị điểm đánh giá bằng sao (1-5 sao). Input: rating double (0-5), starSize, color."
    },
    "quantity_selector": {
        "tier": "molecule",
        "description": "Quantity selector - ô chọn số lượng với nút +/-. Input: quantity, min, max, onChanged."
    },
    "sort_dropdown": {
        "tier": "molecule",
        "description": "Sort dropdown - dropdown chọn cách sắp xếp (Giá thấp→Cao, Cao→Thấp, Mới nhất)."
    },
    "filter_chip_group": {
        "tier": "molecule",
        "description": "Filter chip group - nhóm chip lọc (Thương hiệu, Giá, Size...). Input: List<Map<String, String>> filters, selected, onChange."
    },
    "step_indicator": {
        "tier": "molecule",
        "description": "Step indicator - hiển thị tiến trình giao hàng (Đặt hàng → Đang giao → Đã giao). Input: currentStep."
    },
    "flash_sale_banner": {
        "tier": "molecule",
        "description": "Flash sale banner - banner khuyến mãi với countdown timer. Input: endTime, discountPercent."
    },
    "search_bar": {
        "tier": "molecule",
        "description": "Search bar - thanh tìm kiếm với icon search, placeholder, clear button. Input: TextEditingController, onSubmitted, hintText."
    },
    "countdown_timer": {
        "tier": "molecule",
        "description": "Countdown timer - đếm ngược thời gian (giờ:phút:giây). Input: endTime, onComplete."
    },
    "size_selector": {
        "tier": "molecule",
        "description": "Size selector - chọn size sản phẩm (S, M, L, XL). Input: List<String> sizes, selectedSize, onSizeSelected."
    },
    "color_selector": {
        "tier": "molecule",
        "description": "Color selector - chọn màu sản phẩm với hình tròn. Input: List<Color> colors, selectedColor, onColorSelected."
    },
    "sort_options": {
        "tier": "molecule",
        "description": "Sort options - danh sách tùy chọn sắp xếp (Giá, Mới nhất, Bán chạy). Input: currentSort, onSortChanged."
    },
    "filter_panel": {
        "tier": "molecule",
        "description": "Filter panel - panel lọc sản phẩm theo giá, thương hiệu, size, màu sắc. Input: filters, onApply, onReset."
    },
    # --- ORGANISMS (9) ---
    "address_card": {
        "tier": "organism",
        "description": "Address card - card hiển thị địa chỉ giao hàng với icon, tên, SĐT, địa chỉ, nút sửa/xóa."
    },
    "payment_method_card": {
        "tier": "organism",
        "description": "Payment method card - card chọn phương thức thanh toán (COD, MoMo, ZaloPay, Visa)."
    },
    "brand_info_block": {
        "tier": "organism",
        "description": "Brand info block - block thông tin thương hiệu: logo, tên, số sản phẩm, rating."
    },
    "cart_item": {
        "tier": "organism",
        "description": "Cart item - item sản phẩm trong giỏ hàng: hình ảnh, tên, giá, số lượng, nút xóa."
    },
    "product_card": {
        "tier": "organism",
        "description": "Product card - card sản phẩm: hình ảnh, tên, giá, rating, badge khuyến mãi, nút yêu thích."
    },
    "promo_banner": {
        "tier": "organism",
        "description": "Promo banner - banner khuyến mãi trượt ngang. Input: List<PromoItem> promos."
    },
    "image_carousel": {
        "tier": "organism",
        "description": "Image carousel - carousel ảnh sản phẩm với dots indicator. Input: List<String> images, height."
    },
    "promo_code_input": {
        "tier": "organism",
        "description": "Promo code input - form nhập mã khuyến mãi với nút áp dụng. Input: onApply."
    },
    "order_summary": {
        "tier": "organism",
        "description": "Order summary - tổng kết đơn hàng: tạm tính, giảm giá, phí ship, tổng cộng."
    },
    # --- TEMPLATES ---
    "bottom_nav": {
        "tier": "organism",
        "description": "Bottom navigation - thanh điều hướng dưới cùng (Trang chủ, Khuyến mãi, Giỏ hàng, Tài khoản)."
    },
    "top_app_bar": {
        "tier": "organism",
        "description": "Top app bar - app bar trên cùng với back button, title, actions. Input: title, showBackButton, List<Widget> actions."
    },
    "address_form": {
        "tier": "organism",
        "description": "Address form - form nhập địa chỉ giao hàng đầy đủ (tên, SĐT, địa chỉ, tỉnh/thành, quận/phường)."
    },
    "payment_form": {
        "tier": "organism",
        "description": "Payment form - form thanh toán với các trường thẻ (số thẻ, ngày hết hạn, CVV)."
    },
    "profile_avatar": {
        "tier": "atom",
        "description": "Profile avatar - avatar người dùng với hình tròn, icon camera, online indicator. Input: imageUrl, onTap, isOnline."
    },
}


def _load_spec_components(spec_path: Optional[str]) -> dict:
    """Load components from spec file if provided, else return empty dict."""
    if not spec_path:
        return {}
    try:
        with open(spec_path, "r", encoding="utf-8") as f:
            data = json.load(f)
        # components.json is a dict of component_name -> spec
        if isinstance(data, dict):
            return data
        return {}
    except Exception as e:
        print(f"WARNING: Could not load spec file {spec_path}: {e}", file=sys.stderr)
        return {}


def generate_component(
    component_key: str,
    output_dir: Path = OUTPUTS_DIR,
    save: bool = True,
    provider: str = "github",
    spec_file: Optional[str] = None,
) -> tuple[str, ValidationResult]:
    """Generate a widget component using LLM (MiniMax or GitHub Models)."""
    # Load spec components if provided
    spec_components = _load_spec_components(spec_file)

    # Look up in spec file first, fall back to hardcoded AVAILABLE_COMPONENTS
    spec = None
    if spec_file and component_key in spec_components:
        spec = spec_components[component_key]
        print(f"[GenerativeAgent] Found '{component_key}' in spec file: {spec_file}")
    elif component_key in AVAILABLE_COMPONENTS:
        spec = AVAILABLE_COMPONENTS[component_key]
        print(f"[GenerativeAgent] Using hardcoded spec for '{component_key}'")
    else:
        print(f"ERROR: Unknown component '{component_key}'", file=sys.stderr)
        print("Available components:", file=sys.stderr)
        for k, v in AVAILABLE_COMPONENTS.items():
            print(f"  {k} ({v['tier']}): {v['description'][:60]}...", file=sys.stderr)
        if spec_components:
            print("Components from spec file:", file=sys.stderr)
            for k in spec_components:
                print(f"  {k}", file=sys.stderr)
        sys.exit(1)
    print(f"[GenerativeAgent] Generating: {component_key} ({spec['tier']})")
    print(f"  Description: {spec['description']}")
    print(f"  Provider: {provider}")

    # Build prompt
    prompt = build_generate_prompt(
        component_name=component_key,
        atomic_tier=spec["tier"],
        description=spec["description"],
    )

    # Call LLM
    if provider == "github":
        print(f"[GenerativeAgent] Calling GitHub Models ({GITHUB_MODEL})...")
        raw_response = call_github_llm(prompt)
    elif provider == "copilot":
        print(f"[GenerativeAgent] Calling GitHub Copilot ({COPILOT_MODEL})...")
        raw_response = call_copilot_llm(prompt)
    else:
        print(f"[GenerativeAgent] Calling MiniMax ({MINIMAX_MODEL})...")
        raw_response = call_minimax_llm(prompt)
    dart_code = extract_dart_code(raw_response)

    # Validate
    validation = validate_code(dart_code)

    # Save
    if save:
        filename = f"app_{component_key}.dart"
        output_path = output_dir / filename
        output_path.write_text(dart_code)
        print(f"[GenerativeAgent] Saved: {output_path}")

    return dart_code, validation


def list_components():
    """List available components."""
    print("Available components for generation:")
    print()
    for k, v in AVAILABLE_COMPONENTS.items():
        print(f"  {k}")
        print(f"    Tier: {v['tier']}")
        print(f"    {v['description']}")
        print()


# ─────────────────────────────────────────────────────────────────
# CLI
# ─────────────────────────────────────────────────────────────────

def main():
    parser = argparse.ArgumentParser(description="GenerativeAgent - Generate Flutter widgets with LLM")
    parser.add_argument("--component", type=str, help="Component key to generate")
    parser.add_argument("--list", action="store_true", help="List available components")
    parser.add_argument("--output", type=str, help="Output directory", default=str(OUTPUTS_DIR))
    parser.add_argument("--dry-run", action="store_true", help="Don't save to disk, just print")
    parser.add_argument(
        "--provider",
        type=str,
        choices=["minimax", "github", "copilot"],
        default="github",
        help="LLM provider (default: github - free via Composio)",
    )
    parser.add_argument(
        "--spec",
        type=str,
        default=None,
        help="Path to components.json spec file (DesignAudit output)",
    )
    args = parser.parse_args()

    if args.list:
        list_components()
        return

    if not args.component:
        print("ERROR: --component required (or use --list to see available)", file=sys.stderr)
        parser.print_help()
        sys.exit(1)

    output_dir = Path(args.output)
    dart_code, validation = generate_component(
        args.component,
        output_dir=output_dir,
        save=not args.dry_run,
        provider=args.provider,
        spec_file=args.spec,
    )

    # Print results
    print()
    print("=" * 60)
    print("GENERATION RESULT")
    print("=" * 60)
    print(f"Component: {args.component}")
    print(f"Validation: {'✅ PASSED' if validation.passed else '❌ FAILED'}")
    print(f"  GEN_MARKER: {'✅' if validation.has_gen_marker else '❌'}")
    print(f"  Package imports: {'✅' if validation.has_correct_imports else '❌'}")
    print(f"  Hardcoded colors: {'❌ ' + str(validation.has_hardcoded_colors) if validation.has_hardcoded_colors else '✅ none'}")
    print(f"  Hardcoded spacing: {'⚠️ see above' if validation.has_hardcoded_spacing else '✅ none found'}")
    print(f"  Uses AppColors: {'✅' if validation.uses_app_colors else '❌'}")
    print(f"  Uses AppSpacing: {'✅' if validation.uses_app_spacing else '❌'}")
    print(f"  Uses AppTypography: {'✅' if validation.uses_app_typography else '❌'}")
    print(f"  Uses AppShadows: {'✅' if validation.uses_app_shadows else '⚠️ N/A'}")
    if validation.issues:
        print(f"  Issues: {validation.issues}")
    print()

    if not args.dry_run:
        print(f"File saved: {output_dir / f'app_{args.component}.dart'}")
    else:
        print("--- Generated Code (first 50 lines) ---")
        lines = dart_code.split("\n")
        for line in lines[:50]:
            print(line)
        if len(lines) > 50:
            print(f"... ({len(lines) - 50} more lines)")


if __name__ == "__main__":
    main()
