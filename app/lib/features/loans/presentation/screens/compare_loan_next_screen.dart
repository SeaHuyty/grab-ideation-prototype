import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';

/// Placeholder for the step after a driver applies for a loan offer.
class CompareLoanNextScreen extends StatelessWidget {
  const CompareLoanNextScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(backgroundColor: Colors.white),
      body: Center(
        child: Text(AppLocalizations.of(context).compareLoanNextPlaceholder),
      ),
    );
  }
}
