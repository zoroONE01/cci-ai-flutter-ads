// ============================================================================
// Widgetbook Stories for New Design System Components
// Phase 4: Widgetbook Documentation Setup
// ============================================================================
//
// This file adds Widgetbook stories for the NEW components created in:
//   - design-system/components/atoms/
//   - design-system/components/molecules/
//   - design-system/components/organisms/
//
// To use these stories:
// 1. The design-system/ folder needs to be integrated into core_design_system
//    OR these components need to be copied into lib/widgets/
// 2. Update widgetbook_imports.dart to include the new component exports
// 3. Run: dart run build_runner build --delete-conflicting-outputs
//
// Note: Components here use the NEW design tokens from:
//   - design-system/tokens/app_colors.dart
//   - design-system/tokens/app_spacing.dart
//   - design-system/tokens/app_typography.dart
// ============================================================================

import 'package:flutter/material.dart';
import 'package:widgetbook/widgetbook.dart';

// ============================================================================
// NEW DESIGN SYSTEM COMPONENTS (from design-system/ folder)
// ============================================================================
//
// These stories are templates for the new atomic design components.
// Uncomment and adapt when components are integrated into core_design_system.
//
// Usage pattern:
//   1. Copy components from design-system/components/ into lib/widgets/
//   2. Update imports to use package:core_design_system/ paths
//   3. Uncomment corresponding story below
// ============================================================================

// ============================================================================
// ATOM STORIES
// ============================================================================

// --------------- AppIconButton Story ---------------
WidgetbookComponent createAppIconButtonComponent() {
  return WidgetbookComponent(
    name: 'AppIconButton',
    useCases: [
      WidgetbookUseCase(
        name: 'Variant: Primary',
        builder: (context) {
          return Container(
            padding: const EdgeInsets.all(24),
            color: Colors.grey[100],
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // AppIconButton(
                //   icon: Icons.favorite,
                //   variant: AppIconButtonVariant.primary,
                //   onPressed: () {},
                // ),
                const Text('AppIconButton (Primary)'),
              ],
            ),
          );
        },
      ),
      WidgetbookUseCase(
        name: 'Variant: Ghost',
        builder: (context) {
          return Container(
            padding: const EdgeInsets.all(24),
            color: Colors.grey[100],
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // AppIconButton(
                //   icon: Icons.search,
                //   variant: AppIconButtonVariant.ghost,
                //   onPressed: () {},
                // ),
                const Text('AppIconButton (Ghost)'),
              ],
            ),
          );
        },
      ),
      WidgetbookUseCase(
        name: 'All Variants',
        builder: (context) {
          return Container(
            padding: const EdgeInsets.all(24),
            color: Colors.grey[100],
            child: Wrap(
              spacing: 16,
              runSpacing: 16,
              children: [
                // AppIconButton(icon: Icons.home, variant: AppIconButtonVariant.primary),
                // AppIconButton(icon: Icons.search, variant: AppIconButtonVariant.secondary),
                // AppIconButton(icon: Icons.favorite, variant: AppIconButtonVariant.ghost),
                // AppIconButton(icon: Icons.settings, variant: AppIconButtonVariant.outline),
                const Text('All AppIconButton variants'),
              ],
            ),
          );
        },
      ),
    ],
  );
}

// --------------- AppRatingStars Story ---------------
WidgetbookComponent createAppRatingStarsComponent() {
  return WidgetbookComponent(
    name: 'AppRatingStars',
    useCases: [
      WidgetbookUseCase(
        name: 'Rating: 5 Stars',
        builder: (context) {
          return Container(
            padding: const EdgeInsets.all(24),
            color: Colors.grey[100],
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // AppRatingStars(rating: 5.0, size: 24),
                const Text('★★★★★ (5.0)'),
                const SizedBox(height: 16),
                // AppRatingStars(rating: 4.5, size: 24),
                const Text('★★★★☆ (4.5)'),
                const SizedBox(height: 16),
                // AppRatingStars(rating: 3.0, size: 24),
                const Text('★★★☆☆ (3.0)'),
              ],
            ),
          );
        },
      ),
      WidgetbookUseCase(
        name: 'With Label',
        builder: (context) {
          const rating = 4.5;
          return Container(
            padding: const EdgeInsets.all(24),
            color: Colors.grey[100],
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // AppRatingStars(
                //   rating: rating,
                //   size: 24,
                //   showLabel: true,
                // ),
                Text('Rating: $rating'),
              ],
            ),
          );
        },
      ),
    ],
  );
}

// ============================================================================
// MOLECULE STORIES
// ============================================================================

// --------------- AppSearchBar Story ---------------
WidgetbookComponent createAppSearchBarComponent() {
  return WidgetbookComponent(
    name: 'AppSearchBar',
    useCases: [
      WidgetbookUseCase(
        name: 'Default',
        builder: (context) {
          return Container(
            padding: const EdgeInsets.all(24),
            color: Colors.grey[100],
            child: Column(
              children: [
                // AppSearchBar(
                //   hintText: context.knobs.string(
                //     label: 'Hint Text',
                //     initialValue: 'Tìm kiếm sản phẩm...',
                //   ),
                //   onChanged: (value) {},
                // ),
                const Text('AppSearchBar (default)'),
              ],
            ),
          );
        },
      ),
      WidgetbookUseCase(
        name: 'With Filter',
        builder: (context) {
          return Container(
            padding: const EdgeInsets.all(24),
            color: Colors.grey[100],
            child: Column(
              children: [
                // AppSearchBar(
                //   hintText: 'Tìm kiếm...',
                //   leadingIcon: Icons.camera_alt,
                //   trailingIcon: const Icon(Icons.tune),
                //   onChanged: (value) {},
                // ),
                const Text('AppSearchBar (with filter)'),
              ],
            ),
          );
        },
      ),
    ],
  );
}

// --------------- AppProductCard Story ---------------
WidgetbookComponent createAppProductCardComponent() {
  return WidgetbookComponent(
    name: 'AppProductCard',
    useCases: [
      WidgetbookUseCase(
        name: 'Default',
        builder: (context) {
          return Container(
            padding: const EdgeInsets.all(24),
            color: Colors.grey[100],
            child: Center(
              child: SizedBox(
                width: 180,
                // child: AppProductCard(
                //   imageUrl: 'https://picsum.photos/200',
                //   productName: 'Máy hút sữa Medela',
                //   price: '2.500.000đ',
                //   originalPrice: '3.000.000đ',
                //   discountPercent: 17,
                //   rating: 4.5,
                //   reviewCount: 120,
                //   badge: 'HOT',
                //   badgeVariant: AppBadgeVariant.hot,
                //   onTap: () {},
                // ),
                child: const Text('AppProductCard (placeholder)'),
              ),
            ),
          );
        },
      ),
      WidgetbookUseCase(
        name: 'No Discount',
        builder: (context) {
          return Container(
            padding: const EdgeInsets.all(24),
            color: Colors.grey[100],
            child: Center(
              child: SizedBox(
                width: 180,
                // child: AppProductCard(
                //   imageUrl: 'https://picsum.photos/200',
                //   productName: 'Bình sữa Pigeon',
                //   price: '350.000đ',
                //   rating: 4.0,
                //   reviewCount: 45,
                //   onTap: () {},
                // ),
                child: const Text('AppProductCard (no discount)'),
              ),
            ),
          );
        },
      ),
      WidgetbookUseCase(
        name: 'Interactive Knobs',
        builder: (context) {
          final name = context.knobs.string(
            label: 'Product Name',
            initialValue: 'Máy hút sữa Medela',
          );
          final price = context.knobs.string(
            label: 'Price',
            initialValue: '2.500.000đ',
          );
          return Container(
            padding: const EdgeInsets.all(24),
            color: Colors.grey[100],
            child: Center(
              child: SizedBox(
                width: 180,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Name: $name'),
                    Text('Price: $price'),
                    const SizedBox(height: 8),
                    const Text('(Connect to real AppProductCard widget)'),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    ],
  );
}

// ============================================================================
// ORGANISM STORIES
// ============================================================================

// --------------- AppBottomNavigation Story ---------------
WidgetbookComponent createAppBottomNavigationComponent() {
  return WidgetbookComponent(
    name: 'AppBottomNavigation',
    useCases: [
      WidgetbookUseCase(
        name: 'Default',
        builder: (context) {
          return Container(
            padding: const EdgeInsets.all(24),
            color: Colors.grey[100],
            child: Column(
              children: [
                const Spacer(),
                // AppBottomNavigation(
                //   items: const [
                //     BottomNavItem(icon: Icons.home, label: 'Trang chủ'),
                //     BottomNavItem(icon: Icons.category, label: 'Danh mục'),
                //     BottomNavItem(icon: Icons.shopping_cart, label: 'Giỏ hàng'),
                //     BottomNavItem(icon: Icons.person, label: 'Tài khoản'),
                //   ],
                //   currentIndex: 0,
                //   onTap: (index) {},
                // ),
                const Text('AppBottomNavigation (4 items)'),
              ],
            ),
          );
        },
      ),
      WidgetbookUseCase(
        name: 'With Badge',
        builder: (context) {
          return Container(
            padding: const EdgeInsets.all(24),
            color: Colors.grey[100],
            child: Column(
              children: [
                const Spacer(),
                // AppBottomNavigation(
                //   items: const [
                //     BottomNavItem(icon: Icons.home, label: 'Trang chủ'),
                //     BottomNavItem(icon: Icons.category, label: 'Danh mục'),
                //     BottomNavItem(icon: Icons.shopping_cart, label: 'Giỏ hàng', badge: '3'),
                //     BottomNavItem(icon: Icons.notifications, label: 'Thông báo', badge: '99+'),
                //     BottomNavItem(icon: Icons.person, label: 'Tài khoản'),
                //   ],
                //   currentIndex: 2,
                //   onTap: (index) {},
                // ),
                const Text('AppBottomNavigation (with badges)'),
              ],
            ),
          );
        },
      ),
    ],
  );
}

// --------------- AppHeader Story ---------------
WidgetbookComponent createAppHeaderComponent() {
  return WidgetbookComponent(
    name: 'AppHeader',
    useCases: [
      WidgetbookUseCase(
        name: 'Simple Header',
        builder: (context) {
          return Container(
            color: Colors.grey[100],
            child: Column(
              children: [
                // AppHeader(
                //   title: context.knobs.string(
                //     label: 'Title',
                //     initialValue: 'Con Cung',
                //   ),
                //   automaticallyImplyLeading: true,
                // ),
                const Text('AppHeader (simple)'),
              ],
            ),
          );
        },
      ),
      WidgetbookUseCase(
        name: 'Search Header',
        builder: (context) {
          return Container(
            color: Colors.grey[100],
            child: Column(
              children: [
                // AppSearchHeader(
                //   title: 'Tìm kiếm',
                //   searchHint: 'Tìm kiếm sản phẩm...',
                //   onSearchChanged: (value) {},
                //   onBack: () {},
                // ),
                const Text('AppSearchHeader'),
              ],
            ),
          );
        },
      ),
    ],
  );
}

// ============================================================================
// INTEGRATION GUIDE
// ============================================================================
//
// To enable these stories in Widgetbook:
//
// 1. COPY COMPONENTS into core_design_system:
//    cp design-system/components/atoms/*.dart lib/widgets/atoms/
//    cp design-system/components/molecules/*.dart lib/widgets/molecules/
//    cp design-system/components/organisms/*.dart lib/widgets/organisms/
//
// 2. UPDATE widgetbook_imports.dart:
//    export 'package:core_design_system/widgets/atoms/app_icon_button.dart';
//    export 'package:core_design_system/widgets/molecules/app_search_bar.dart';
//    export 'package:core_design_system/widgets/molecules/app_product_card.dart';
//    export 'package:core_design_system/widgets/organisms/app_bottom_navigation.dart';
//
// 3. UPDATE widgetbook.directories.g.dart:
//    Add these to the directories list:
//
//    WidgetbookCategory(
//      name: 'New Atoms',
//      children: [
//        createAppIconButtonComponent(),
//        createAppRatingStarsComponent(),
//      ],
//    ),
//    WidgetbookCategory(
//      name: 'New Molecules',
//      children: [
//        createAppSearchBarComponent(),
//        createAppProductCardComponent(),
//      ],
//    ),
//    WidgetbookCategory(
//      name: 'New Organisms',
//      children: [
//        createAppBottomNavigationComponent(),
//        createAppHeaderComponent(),
//      ],
//    ),
//
// 4. REGENERATE:
//    cd src/packages/core_design_system
//    dart run build_runner build --delete-conflicting-outputs
//
// 5. RUN:
//    flutter run -d chrome widgetbook/main.dart
//
// ============================================================================
