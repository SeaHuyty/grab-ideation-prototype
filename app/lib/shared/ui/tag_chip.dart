import 'package:flutter/material.dart';

import 'package:grab_driver/shared/ui/app_colors.dart';

/// A small green chip, such as a tag at the top right of a card.
/// Set [filled] for white text on solid green.
class TagChip extends StatelessWidget {
  const TagChip({super.key, required this.label, this.filled = false});

  final String label;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return Container(
      // Leaves room for the title when the text is large.
      constraints: const BoxConstraints(maxWidth: 160),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: filled ? AppColors.green : AppColors.tagBackground,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: filled ? Colors.white : AppColors.green,
        ),
      ),
    );
  }
}
