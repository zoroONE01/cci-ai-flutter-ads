---
name: ds-audit
description: Thực hiện Audit toàn diện giữa Figma Design System và Codebase
---

# DS Audit Skill

**Mục tiêu**: So sánh 100% giữa Figma (qua figma-console) và code.

**Bước bắt buộc:**

1. Dùng figma-console để extract: variables, components, variants, styles của file DS
2. Query memory collection ds_governance + component_patterns
3. So sánh từng component (Button, Card, Input...)
4. Kiểm tra: tokens, border-radius, spacing, accessibility (contrast, touch target), anti-patterns
5. Output dạng bảng Markdown: Component | Violation | Severity | Suggested Fix

Luôn kết thúc bằng: "Ghi audit log vào memory?"
