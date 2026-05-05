import 'package:flutter/material.dart';

/// Organism widget: product-and-label-cart-ta-sua
class ProductAndLabelCartTaSua extends StatelessWidget {
  final String? title;
  final List<Widget>? children;
  final Color? backgroundColor;

  const ProductAndLabelCartTaSua({
    super.key,
    this.title,
    this.children,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: backgroundColor ?? Theme.of(context).scaffoldBackgroundColor,
        border: Border(bottom: BorderSide(color: Colors.grey.shade300)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (title != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                title!,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
          if (children != null) ...children!,
        ],
      ),
    );
  }
}
