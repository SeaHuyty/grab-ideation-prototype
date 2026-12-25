import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';

/// Placeholder for M.07, the step after the daily auto-loan screen.
class DailyAutoLoanNextScreen extends StatelessWidget {
  const DailyAutoLoanNextScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(backgroundColor: Colors.white),
      body: Center(
        child: Text(AppLocalizations.of(context).dailyLoanNextPlaceholder),
      ),
    );
  }
}
