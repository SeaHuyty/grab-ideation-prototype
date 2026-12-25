import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';
import 'loan_colors.dart';

class ListenButton extends StatelessWidget {
  const ListenButton({super.key});

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      // Audio is not available yet.
      onPressed: () {},
      style: TextButton.styleFrom(
        backgroundColor: LoanColors.mint,
        foregroundColor: LoanColors.darkGreen,
        shape: const StadiumBorder(),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        minimumSize: const Size(0, 28),
        visualDensity: VisualDensity.standard,
      ),
      icon: const Icon(Icons.play_arrow_rounded, size: 16),
      label: Text(
        AppLocalizations.of(context).dailyLoanListen,
        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
      ),
    );
  }
}
