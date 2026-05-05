import 'package:flutter/material.dart';

/// Molecule widget: product-detail-information
class ProductDetailInformation extends StatelessWidget {
  final String? title;
  final Color? backgroundColor;
  final VoidCallback? onTap;

  const ProductDetailInformation({
    super.key,
    this.title,
    this.backgroundColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: backgroundColor ?? Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.info_outline, size: 20),
            const SizedBox(width: 8),
            Text(title ?? 'ProductDetailInformation', style: Theme.of(context).textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}
