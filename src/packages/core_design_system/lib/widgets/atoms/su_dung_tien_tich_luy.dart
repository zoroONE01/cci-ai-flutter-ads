import 'package:flutter/material.dart';
import 'package:core_design_system/constants/constants.dart';

/// Atom widget: Sử dụng tiền tích lũy (Use accumulated points)
/// Figma: Sử dụng tiền tích lũy (toggle switch with label)
class SuDungTienTichLuy extends StatelessWidget {
  final String label;
  final bool isOn;
  final Color? activeColor;
  final Color? inactiveColor;
  final VoidCallback? onToggle;

  const SuDungTienTichLuy({
    super.key,
    this.label = 'Tiền tích lũy',
    this.isOn = false,
    this.activeColor,
    this.inactiveColor,
    this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onToggle,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.spacing4,
          vertical: AppSpacing.spacing3,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: AppTypography.fontSizeSm,
                fontWeight: AppTypography.medium,
                color: AppColors.grey900,
              ),
            ),
            _ToggleSwitch(isOn: isOn, activeColor: activeColor, inactiveColor: inactiveColor),
          ],
        ),
      ),
    );
  }
}

class _ToggleSwitch extends StatelessWidget {
  final bool isOn;
  final Color? activeColor;
  final Color? inactiveColor;

  const _ToggleSwitch({
    required this.isOn,
    this.activeColor,
    this.inactiveColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 26,
      decoration: BoxDecoration(
        color: isOn
            ? (activeColor ?? AppColors.primary)
            : (inactiveColor ?? AppColors.grey500),
        borderRadius: BorderRadius.circular(AppSpacing.radiusRound),
      ),
      child: AnimatedAlign(
        alignment: isOn ? Alignment.centerRight : Alignment.centerLeft,
        duration: const Duration(milliseconds: 200),
        child: Container(
          width: 22,
          height: 22,
          margin: const EdgeInsets.symmetric(horizontal: 2),
          decoration: const BoxDecoration(
            color: AppColors.white,
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }
}
