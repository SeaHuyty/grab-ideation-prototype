import 'package:flutter/material.dart';

import 'app_colors.dart';

/// A white rounded card. Set [outlined] for a thin border instead of a plain
/// white surface on a grey background.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.color = Colors.white,
    this.outlined = false,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color color;
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
        border: outlined ? Border.all(color: AppColors.border) : null,
      ),
      child: child,
    );
  }
}
