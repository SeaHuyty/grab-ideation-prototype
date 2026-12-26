import 'package:flutter/material.dart';

import 'package:grab_driver/l10n/app_localizations.dart';
import 'package:grab_driver/shared/ui/app_colors.dart';

class ListenButton extends StatelessWidget {
  const ListenButton({super.key});

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      // Audio is not available yet.
      onPressed: () {},
      style: TextButton.styleFrom(
        backgroundColor: AppColors.mint,
        foregroundColor: AppColors.darkGreen,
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
