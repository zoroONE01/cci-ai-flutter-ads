import 'package:flutter/material.dart';
import '../../constants/constants.dart';
import '../buttons/app_button.dart';
import '../filters/app_filter_chip.dart';
import '../molecules/app_text_field_gen.dart';

/// Filter section widget
class AppFilterSection extends StatelessWidget {
  const AppFilterSection({
    super.key,
    this.title,
    this.filters = const [],
    this.onFilterChanged,
    this.onApply,
    this.onReset,
  });

  final String? title;
  final List<AppFilterItem> filters;
  final ValueChanged<Map<String, dynamic>>? onFilterChanged;
  final VoidCallback? onApply;
  final VoidCallback? onReset;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null) ...[
            Text(
              title!,
              style: TextStyle(
                fontSize: AppTypography.fontSize16,
                fontWeight: AppTypography.semiBold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          // Filter chips
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: filters.map((filter) {
              return AppFilterChip(
                label: filter.label,
                isSelected: filter.isSelected,
                onTap: () {
                  if (filter.type == AppFilterType.checkbox) {
                    onFilterChanged?.call({
                      filter.key: !filter.isSelected,
                    });
                  } else {
                    onFilterChanged?.call({
                      filter.key: filter.value,
                    });
                  }
                },
              );
            }).toList(),
          ),
          // Action buttons
          if (onApply != null || onReset != null) ...[
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                if (onReset != null)
                  Expanded(
                    child: AppButton(
                      onPressed: onReset,
                      label: 'Đặt lại',
                      type: AppButtonType.outlined,
                      size: AppButtonSize.small,
                    ),
                  ),
                if (onReset != null && onApply != null)
                  const SizedBox(width: AppSpacing.sm),
                if (onApply != null)
                  Expanded(
                    child: AppButton(
                      onPressed: onApply,
                      label: 'Áp dụng',
                      size: AppButtonSize.small,
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Filter item model
class AppFilterItem {
  final String key;
  final String label;
  final dynamic value;
  final bool isSelected;
  final AppFilterType type;

  const AppFilterItem({
    required this.key,
    required this.label,
    this.value,
    this.isSelected = false,
    this.type = AppFilterType.chip,
  });
}

/// Filter type enum
enum AppFilterType {
  chip,
  checkbox,
  radio,
  range,
}

/// Price range filter
class AppPriceFilter extends StatelessWidget {
  const AppPriceFilter({
    super.key,
    this.minPrice,
    this.maxPrice,
    this.onPriceChanged,
    this.currencySymbol = 'đ',
  });

  final double? minPrice;
  final double? maxPrice;
  final Function(double min, double max)? onPriceChanged;
  final String currencySymbol;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: AppColors.grey200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Khoảng giá',
            style: TextStyle(
              fontSize: AppTypography.fontSize14,
              fontWeight: AppTypography.semiBold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: AppTextField(
                  labelText: 'Từ',
                  keyboardType: TextInputType.number,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Container(
                width: 20,
                height: 1,
                color: AppColors.grey300,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: AppTextField(
                  labelText: 'Đến',
                  keyboardType: TextInputType.number,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Filter button widget
class AppFilterButton extends StatelessWidget {
  const AppFilterButton({
    super.key,
    required this.label,
    this.isActive = false,
    this.badge,
    this.onTap,
  });

  final String label;
  final bool isActive;
  final String? badge;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: isActive ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
          border: Border.all(
            color: isActive ? AppColors.primary : AppColors.grey300,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                color: isActive ? Colors.white : AppColors.textPrimary,
                fontSize: AppTypography.fontSize14,
                fontWeight: AppTypography.medium,
              ),
            ),
            if (badge != null) ...[
              const SizedBox(width: AppSpacing.xxs),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: isActive ? Colors.white : AppColors.primary,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  badge!,
                  style: TextStyle(
                    color: isActive ? AppColors.primary : Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
            const SizedBox(width: AppSpacing.xxs),
            Icon(
              Icons.keyboard_arrow_down,
              size: AppSpacing.iconXs,
              color: isActive ? Colors.white : AppColors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}

/// Logo filter circular widget
class AppLogoFilter extends StatelessWidget {
  const AppLogoFilter({
    super.key,
    required this.logos,
    this.selectedIndex,
    this.onLogoSelected,
  });

  final List<AppLogoItem> logos;
  final int? selectedIndex;
  final ValueChanged<int>? onLogoSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 80,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: logos.length,
        itemBuilder: (context, index) {
          final logo = logos[index];
          final isSelected = selectedIndex == index;

          return GestureDetector(
            onTap: () => onLogoSelected?.call(index),
            child: Container(
              width: 60,
              margin: const EdgeInsets.only(right: AppSpacing.sm),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primary : AppColors.surface,
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                border: Border.all(
                  color: isSelected ? AppColors.primary : AppColors.grey200,
                ),
              ),
              child: Center(
                child: Text(
                  logo.label,
                  style: TextStyle(
                    color: isSelected ? Colors.white : AppColors.textSecondary,
                    fontSize: AppTypography.fontSize12,
                    fontWeight: AppTypography.semiBold,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Logo item model
class AppLogoItem {
  final String label;
  final String? imageUrl;
  final dynamic value;

  const AppLogoItem({
    required this.label,
    this.imageUrl,
    this.value,
  });
}
