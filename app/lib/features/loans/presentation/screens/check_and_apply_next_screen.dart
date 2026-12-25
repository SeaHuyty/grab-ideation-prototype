import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';

/// Placeholder for M.08, the step after a driver applies.
class CheckAndApplyNextScreen extends StatelessWidget {
  const CheckAndApplyNextScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(backgroundColor: Colors.white),
      body: Center(
        child: Text(AppLocalizations.of(context).checkApplyNextPlaceholder),
      ),
    );
  }
}
