import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';

/// Placeholder for M.09, the step after the application is sent.
class ApplicationSentNextScreen extends StatelessWidget {
  const ApplicationSentNextScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(backgroundColor: Colors.white),
      body: Center(
        child: Text(
          AppLocalizations.of(context).applicationSentNextPlaceholder,
        ),
      ),
    );
  }
}
