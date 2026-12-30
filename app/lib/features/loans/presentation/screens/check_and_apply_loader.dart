import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';
import '../../data/models/driver_profile.dart';
import '../../data/models/loan_plan.dart';
import '../../data/models/vehicle.dart';
import '../../data/repository/loan_repository.dart';
import 'check_and_apply_screen.dart';

/// Loads the driver from [repository] and opens [CheckAndApplyScreen].
class CheckAndApplyLoader extends StatefulWidget {
  const CheckAndApplyLoader({
    super.key,
    required this.repository,
    required this.vehicle,
    required this.plan,
  });

  final LoanRepository repository;
  final Vehicle vehicle;
  final PaymentPlan plan;

  @override
  State<CheckAndApplyLoader> createState() => _CheckAndApplyLoaderState();
}

class _CheckAndApplyLoaderState extends State<CheckAndApplyLoader> {
  late Future<DriverProfile> _profile = widget.repository.fetchDriverProfile();

  void _retry() {
    setState(() {
      _profile = widget.repository.fetchDriverProfile();
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<DriverProfile>(
      future: _profile,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return Scaffold(
            backgroundColor: Colors.white,
            appBar: AppBar(backgroundColor: Colors.white),
            body: const Center(child: CircularProgressIndicator()),
          );
        }

        final profile = snapshot.data;
        if (profile == null) {
          final l10n = AppLocalizations.of(context);
          return Scaffold(
            backgroundColor: Colors.white,
            appBar: AppBar(backgroundColor: Colors.white),
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(switch (widget.plan) {
                    LoanPlan() => l10n.checkApplyLoadError,
                    RentOffer() => l10n.whatToBringLoadError,
                  }),
                  TextButton(
                    onPressed: _retry,
                    child: Text(l10n.checkApplyRetry),
                  ),
                ],
              ),
            ),
          );
        }

        return CheckAndApplyScreen(
          repository: widget.repository,
          profile: profile,
          vehicle: widget.vehicle,
          plan: widget.plan,
        );
      },
    );
  }
}
