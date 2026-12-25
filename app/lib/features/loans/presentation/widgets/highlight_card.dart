import 'package:flutter/material.dart';

import 'loan_colors.dart';

/// A dark green card with one large [value] between two short texts.
class HighlightCard extends StatelessWidget {
  const HighlightCard({
    super.key,
    required this.label,
    required this.value,
    required this.note,
  });

  final String label;
  final String value;
  final String note;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      decoration: BoxDecoration(
        color: LoanColors.card,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 14, color: LoanColors.mint),
          ),
          const SizedBox(height: 3),
          // Shrinks instead of being cut off when the text size is large.
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 40,
                height: 1.4,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            note,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 13, color: LoanColors.mint),
          ),
        ],
      ),
    );
  }
}
