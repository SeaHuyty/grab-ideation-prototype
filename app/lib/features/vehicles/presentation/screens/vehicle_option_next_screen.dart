import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';

/// Placeholder for O.04B (buy in full), and for vehicles without a rent offer.
class VehicleOptionNextScreen extends StatelessWidget {
  const VehicleOptionNextScreen({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(backgroundColor: Colors.white, title: Text(title)),
      body: Center(
        child: Text(AppLocalizations.of(context).vehicleDetailsNextPlaceholder),
      ),
    );
  }
}
