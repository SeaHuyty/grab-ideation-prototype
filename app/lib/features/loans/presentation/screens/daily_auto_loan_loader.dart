import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';
import '../../data/models/daily_loan_offer.dart';
import '../../data/repository/loan_repository.dart';
import 'daily_auto_loan_screen.dart';
import 'unknown_vehicle_screen.dart';

/// Loads an offer from [repository] and opens [DailyAutoLoanScreen] with it.
class DailyAutoLoanLoader extends StatefulWidget {
  const DailyAutoLoanLoader({
    super.key,
    required this.repository,
    required this.vehicleId,
  });

  final LoanRepository repository;
  final String vehicleId;

  @override
  State<DailyAutoLoanLoader> createState() => _DailyAutoLoanLoaderState();
}

class _DailyAutoLoanLoaderState extends State<DailyAutoLoanLoader> {
  late Future<DailyLoanOffer> _offer = _fetch();

  Future<DailyLoanOffer> _fetch() =>
      widget.repository.fetchDailyLoanOffer(vehicleId: widget.vehicleId);

  @override
  void didUpdateWidget(DailyAutoLoanLoader oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.vehicleId != widget.vehicleId) _offer = _fetch();
  }

  void _retry() {
    setState(() {
      _offer = _fetch();
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<DailyLoanOffer>(
      future: _offer,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(
            backgroundColor: Colors.white,
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.error is UnknownVehicleException) {
          return const UnknownVehicleScreen();
        }

        final offer = snapshot.data;
        if (offer == null) {
          final l10n = AppLocalizations.of(context);
          return Scaffold(
            backgroundColor: Colors.white,
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(l10n.dailyLoanLoadError),
                  TextButton(
                    onPressed: _retry,
                    child: Text(l10n.dailyLoanRetry),
                  ),
                ],
              ),
            ),
          );
        }

        return DailyAutoLoanScreen(
          repository: widget.repository,
          vehicle: offer.vehicle,
          plan: offer.plan,
        );
      },
    );
  }
}
