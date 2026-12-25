import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';

/// Shown instead of a loan screen when the vehicle is not known.
class UnknownVehicleScreen extends StatelessWidget {
  const UnknownVehicleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(backgroundColor: Colors.white),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            AppLocalizations.of(context).loanUnknownVehicle,
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
