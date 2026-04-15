---
name: use-core-design-system
description: 'Use the core_design_system package for UI components, spacing, colors, typography, theme, responsive layout, buttons, text fields, cards, dialogs, snackbars, loading indicators, empty/error states, SVG icons, network images, Lottie animations. Use when: building UI, styling widgets, implementing responsive layouts, using design tokens.'
argument-hint: 'What UI component or design token you need (spacing, theme, button, dialog, responsive, etc.)'
user-invocable: true
---

# Core Design System Package (`package:core_design_system`)

UI components, design tokens, theme, and responsive utilities.

**Import:** `import 'package:core_design_system/core_design_system.dart';`

## When to Use

- Using spacing, radius, icon size, button height, or avatar size constants
- Applying light/dark theme
- Building responsive layouts (mobile/tablet/desktop)
- Using reusable widgets: buttons, text fields, cards, dialogs, snackbars, loading, empty/error states
- Displaying SVG icons, network images, or Lottie animations

## File Structure

```
core_design_system/lib/
├── core_design_system.dart       # Barrel export
├── constants/
│   ├── app_spacing.dart          # All spacing/sizing tokens
│   ├── app_colors.dart           # Color palette
│   └── app_typography.dart       # Font sizes, weights, line heights
├── theme/
│   └── app_theme.dart            # Material 3 light/dark themes
├── responsive/
│   ├── responsive.dart           # Breakpoints, screen detection, responsive values
│   └── responsive_builder.dart   # ResponsiveBuilder, ResponsiveLayout, Grid, Visibility, Constraints
├── widgets/
│   ├── buttons/app_button.dart
│   ├── inputs/app_text_field.dart
│   ├── cards/app_card.dart
│   ├── dialogs/app_dialog.dart
│   ├── snackbars/app_snackbar.dart
│   ├── loading/app_loading_indicator.dart
│   ├── empty_state/app_empty_state.dart
│   ├── error_state/app_error_state.dart
│   └── assets/app_asset_widgets.dart
└── gen/assets.gen.dart           # Generated asset references
```

## Design Tokens

### AppSpacing (all `double` constants)

| Category | Token | Value |
|----------|-------|-------|
| **Spacing** | `xxxs` | 2 |
| | `xxs` | 4 |
| | `xs` | 8 |
| | `sm` | 12 |
| | `md` | 16 |
| | `lg` | 24 |
| | `xl` | 32 |
| | `xxl` | 48 |
| | `xxxl` | 64 |
| **Radius** | `radiusXs` | 4 |
| | `radiusSm` | 8 |
| | `radiusMd` | 12 |
| | `radiusLg` | 16 |
| | `radiusXl` | 24 |
| | `radiusRound` | 999 |
| **Icon** | `iconXs` | 16 |
| | `iconSm` | 20 |
| | `iconMd` | 24 |
| | `iconLg` | 32 |
| | `iconXl` | 48 |
| **Button Height** | `buttonHeightSm` | 32 |
| | `buttonHeightMd` | 44 |
| | `buttonHeightLg` | 56 |
| **Avatar** | `avatarXs` | 24 |
| | `avatarSm` | 32 |
| | `avatarMd` | 48 |
| | `avatarLg` | 64 |
| | `avatarXl` | 96 |

```dart
// Usage
padding: const EdgeInsets.all(AppSpacing.md),              // 16
borderRadius: BorderRadius.circular(AppSpacing.radiusMd),  // 12
Icon(Icons.home, size: AppSpacing.iconMd),                 // 24
SizedBox(height: AppSpacing.buttonHeightMd),               // 44
```

### AppColors

```dart
// Primary
AppColors.primary       // #2196F3
AppColors.primaryDark   // #1976D2
AppColors.primaryLight  // #64B5F6

// Secondary
AppColors.secondary     // #FF9800

// Status
AppColors.success       // #4CAF50
AppColors.warning       // #FFC107
AppColors.error         // #F44336
AppColors.info          // #2196F3

// Neutral
AppColors.white, .black, .grey50 through .grey900

// Background/Surface
AppColors.background, .backgroundDark, .surface, .surfaceDark

// Text
AppColors.textPrimary, .textSecondary, .textDisabled
AppColors.textPrimaryDark, .textSecondaryDark
```

### AppTypography

```dart
AppTypography.fontFamily          // 'Roboto'
AppTypography.fontWeightLight     // 300
AppTypography.fontWeightRegular   // 400
AppTypography.fontWeightMedium    // 500
AppTypography.fontWeightSemiBold  // 600
AppTypography.fontWeightBold      // 700
AppTypography.fontSize10 through .fontSize48
AppTypography.lineHeight1_0, .lineHeight1_2, .lineHeight1_5, .lineHeight2_0
AppTypography.letterSpacingTight  // -0.5
AppTypography.letterSpacingNormal // 0
AppTypography.letterSpacingWide   // 0.5
```

## Theme

```dart
MaterialApp(
  theme: AppTheme.light,
  darkTheme: AppTheme.dark,
  // Material 3 with customized AppBar, Button, Input, Card, Divider themes
);
```

## Responsive

### Breakpoints

| Screen | Width |
|--------|-------|
| Mobile | < 600 |
| Tablet | 600 – 1024 |
| Desktop | 1024 – 1440 |
| Large Desktop | >= 1440 |

### Static Methods

```dart
Responsive.isMobile(context);
Responsive.isTablet(context);
Responsive.isDesktop(context);
Responsive.getScreenType(context);  // ScreenType enum
Responsive.width(context);
Responsive.height(context);

// Adaptive values
Responsive.valueWhen<int>(
  context: context,
  mobile: 1,
  tablet: 2,
  desktop: 3,
);
Responsive.columns(context);         // 1/2/3/4
Responsive.horizontalPadding(context); // 16/24/32/48
```

### BuildContext Extension

```dart
context.isMobile;
context.isTablet;
context.isDesktop;
context.screenType;
context.screenWidth;
context.valueWhen<T>(mobile: 1, tablet: 2, desktop: 3);
```

### Responsive Widgets

```dart
// Builder
ResponsiveBuilder(
  builder: (context, screenType) => ...,
  mobile: (context) => MobileLayout(),
  tablet: (context) => TabletLayout(),
);

// Layout switcher
ResponsiveLayout(
  mobile: MobileView(),
  tablet: TabletView(),
  desktop: DesktopView(),
);

// Conditional visibility
ResponsiveVisibility(
  hiddenOn: [ScreenType.mobile],
  child: SidePanel(),
);

// Max-width container
ResponsiveConstraints(child: Content());

// Adaptive grid
ResponsiveGrid(
  mobileColumns: 1,
  tabletColumns: 2,
  desktopColumns: 3,
  spacing: AppSpacing.md,
  children: items.map((i) => ItemCard(i)).toList(),
);
```

## Widgets

### AppButton

```dart
AppButton(
  label: 'Submit',
  onPressed: () => submit(),
  type: AppButtonType.elevated,   // elevated | outlined | text
  size: AppButtonSize.medium,     // small | medium | large
  icon: Icons.send,               // optional leading icon
  isLoading: isSubmitting,        // shows spinner
  isFullWidth: true,              // stretches to parent width
);
```

### AppTextField / AppPasswordField

```dart
AppTextField(
  controller: emailController,
  labelText: 'Email',
  hintText: 'Enter your email',
  prefixIcon: Icons.email,
  keyboardType: TextInputType.emailAddress,
  validator: Validators.email,
);

AppPasswordField(
  controller: passwordController,
  labelText: 'Password',
  validator: (v) => Validators.password(v, minLength: 8),
);
```

### AppCard / AppTitleCard

```dart
AppCard(
  onTap: () => navigateToDetail(),
  padding: const EdgeInsets.all(AppSpacing.md),
  child: Text('Card content'),
);

AppTitleCard(
  title: 'Recent Orders',
  subtitle: 'Last 7 days',
  actions: [IconButton(icon: Icon(Icons.more_vert), onPressed: () {})],
  child: OrderList(),
);
```

### AppDialog

```dart
await AppDialog.show(context, title: 'Title', message: 'Body text');
final bool? confirmed = await AppDialog.confirm(context, title: 'Delete?', message: 'This cannot be undone');
await AppDialog.error(context, message: 'Something went wrong');
await AppDialog.success(context, message: 'Saved successfully');
```

### AppSnackbar

```dart
AppSnackbar.success(context, 'Item saved');
AppSnackbar.error(context, 'Failed to save');
AppSnackbar.warning(context, 'Low storage');
AppSnackbar.info(context, 'New update available');
AppSnackbar.show(context, message: 'Custom', type: SnackbarType.info, actionLabel: 'Undo', onAction: () {});
```

### AppLoadingIndicator / AppLoadingOverlay

```dart
AppLoadingIndicator(size: LoadingIndicatorSize.medium);
AppLoadingOverlay(message: 'Loading...');
```

### AppEmptyState / AppErrorState

```dart
AppEmptyState(
  icon: Icons.inbox,
  title: 'No Items',
  message: 'Your list is empty',
  action: AppButton(label: 'Add Item', onPressed: () {}),
);

AppErrorState(
  title: 'Oops!',
  message: 'Failed to load data',
  onRetry: () => reload(),
);
```

### Asset Widgets

```dart
AppSvgIcon(assetPath: 'assets/icons/logo.svg', width: 24, color: AppColors.primary);
AppNetworkImage(imageUrl: 'https://...', width: 200, height: 200, fit: BoxFit.cover);
AppLottieAnimation(assetPath: 'assets/lottie/success.json', repeat: false);
AppImage(assetPath: 'assets/images/hero.png');
```

## Rules

- **ALWAYS** use `AppSpacing` tokens — never hardcode pixel values
- **ALWAYS** use `AppTheme.light` / `AppTheme.dark` — never create `ThemeData` from scratch
- **ALWAYS** use `AppColors` for colors — keep palette consistent
- **PREFER** responsive widgets over manual `MediaQuery` breakpoints
