import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';

/// Placeholder for O.05V, what to bring when collecting the vehicle.
class ApplicationApprovedNextScreen extends StatelessWidget {
  const ApplicationApprovedNextScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(backgroundColor: Colors.white),
      body: Center(
        child: Text(
          AppLocalizations.of(context).applicationApprovedNextPlaceholder,
        ),
      ),
    );
  }
}
