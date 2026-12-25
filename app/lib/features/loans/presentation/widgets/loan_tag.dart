import 'package:flutter/material.dart';

import 'loan_colors.dart';

/// A small green tag at the top right of a card.
class LoanTag extends StatelessWidget {
  const LoanTag({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      // Leaves room for the title when the text is large.
      constraints: const BoxConstraints(maxWidth: 140),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: LoanColors.tagBackground,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: LoanColors.green,
        ),
      ),
    );
  }
}
