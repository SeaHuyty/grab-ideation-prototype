import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';
import 'loan_colors.dart';

/// When the driver can expect an answer.
class AnswerTimeCard extends StatelessWidget {
  const AnswerTimeCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      decoration: BoxDecoration(
        color: LoanColors.card,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            l10n.applicationSentAnswerIn,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 14, color: LoanColors.mint),
          ),
          const SizedBox(height: 3),
          // Shrinks instead of being cut off when the text size is large.
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              l10n.applicationSentToday,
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
            l10n.applicationSentMessage,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 13, color: LoanColors.mint),
          ),
        ],
      ),
    );
  }
}
