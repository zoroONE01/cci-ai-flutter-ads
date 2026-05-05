# Widgetbook Documentation Setup

## Phase 4: Agentic Design System Implementation

### Overview
Widgetbook is configured for documenting and previewing Flutter UI components in `core_design_system`.

## Directory Structure

```
core_design_system/
├── widgetbook/
│   ├── main.dart                         # Widgetbook entry point
│   ├── widgetbook_imports.dart           # Re-exports for widgets
│   ├── widgetbook.directories.g.dart     # Generated stories (528 lines)
│   └── new_design_system_stories.dart    # Stories for new components
│
├── lib/
│   ├── widgets/
│   │   ├── atoms/         (38 files)     # Badge, Button, Icon...
│   │   ├── molecules/     (93 files)     # Cards, Forms...
│   │   ├── organisms/     (26 files)     # Headers, Footers...
│   │   └── ...
│   └── constants/
│       └── app_colors.dart               # Design tokens (212 lines)
```

## Running Widgetbook

```bash
cd src/packages/core_design_system

# Run on Chrome
flutter run -d chrome widgetbook/main.dart

# Or build for web
flutter build web
```

## Existing Stories

The `widgetbook.directories.g.dart` (528 lines) contains stories for:
- **AppBadge**: Solid, Outlined, Gradient, VIP variants
- **AppButton**: Elevated, Outlined, Text variants × 3 sizes
- **AppLoadingIndicator**
- **AppEmptyState**
- **AppErrorState**

## New Components (Phase 3)

Components generated in `design-system/` need to be integrated:

| Component | File | Status |
|-----------|------|--------|
| AppIconButton | atoms/ | Template ready |
| AppBadge | atoms/ | Already exists in lib/widgets/badges/ |
| AppButton | atoms/ | Already exists in lib/widgets/buttons/ |
| AppRatingStars | atoms/ | Template ready |
| AppSearchBar | molecules/ | Template ready |
| AppProductCard | molecules/ | Template ready |
| AppBottomNavigation | organisms/ | Template ready |
| AppHeader | organisms/ | Template ready |

## Integration Steps

### 1. Copy New Components

```bash
# Copy from design-system to core_design_system
cp design-system/components/atoms/app_icon_button.dart lib/widgets/atoms/
cp design-system/components/atoms/app_rating_stars.dart lib/widgets/atoms/
cp design-system/components/molecules/app_search_bar.dart lib/widgets/molecules/
cp design-system/components/molecules/app_product_card.dart lib/widgets/molecules/
cp design-system/components/organisms/app_bottom_navigation.dart lib/widgets/organisms/
cp design-system/components/organisms/app_header.dart lib/widgets/organisms/
```

### 2. Update Exports

Add to `widgetbook_imports.dart`:
```dart
export 'package:core_design_system/widgets/atoms/app_icon_button.dart';
export 'package:core_design_system/widgets/molecules/app_search_bar.dart';
// etc.
```

### 3. Regenerate Stories

```bash
dart run build_runner build --delete-conflicting-outputs
```

## ⚠️ Known Blocker

**inspector package incompatibility with Flutter 3.24.5**

Widgetbook 3.x depends on `inspector` which uses Flutter 3.27+ APIs:
- `Column.spacing` parameter
- `Color.toARGB32()` method
- `Color.withValues()` method

**Symptoms:**
```
Error: No named parameter with the name 'spacing'.
```

**Solutions:**
1. Upgrade Flutter SDK to 3.27+
2. Use Widgetbook Cloud instead of local build
3. Wait for widgetbook to resolve dependency issue

## Resources

- [Widgetbook Docs](https://docs.widgetbook.io/)
- [Widgetbook GitHub](https://github.com/widgetbook/widgetbook)
- [Design System Tokens](../design-system/tokens/)
