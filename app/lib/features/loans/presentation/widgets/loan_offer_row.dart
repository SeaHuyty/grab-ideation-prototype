import 'package:flutter/material.dart';

import 'loan_colors.dart';

/// One detail of a loan offer: a label with its value on the right.
class LoanOfferRow extends StatelessWidget {
  const LoanOfferRow({
    super.key,
    required this.label,
    required this.value,
    this.valueColor = LoanColors.text,
  });

  final String label;
  final String value;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: const TextStyle(fontSize: 14, color: LoanColors.mutedText),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 3,
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: valueColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
