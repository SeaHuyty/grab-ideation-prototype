import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// White card with a thin grey border.
class OutlinedCard extends StatelessWidget {
  const OutlinedCard({super.key, required this.padding, required this.child});

  final EdgeInsets padding;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(12),
      ),
      child: child,
    );
  }
}
