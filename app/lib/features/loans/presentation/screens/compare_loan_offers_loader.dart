import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';
import '../../data/models/loan_comparison.dart';
import '../../data/repository/loan_repository.dart';
import 'compare_loan_offers_screen.dart';
import 'unknown_vehicle_screen.dart';

/// Loads the offers from [repository] and opens [CompareLoanOffersScreen].
class CompareLoanOffersLoader extends StatefulWidget {
  const CompareLoanOffersLoader({
    super.key,
    required this.repository,
    required this.vehicleId,
  });

  final LoanRepository repository;
  final String vehicleId;

  @override
  State<CompareLoanOffersLoader> createState() =>
      _CompareLoanOffersLoaderState();
}

class _CompareLoanOffersLoaderState extends State<CompareLoanOffersLoader> {
  late Future<LoanComparison> _comparison = _fetch();

  Future<LoanComparison> _fetch() =>
      widget.repository.fetchLoanComparison(vehicleId: widget.vehicleId);

  @override
  void didUpdateWidget(CompareLoanOffersLoader oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.vehicleId != widget.vehicleId) _comparison = _fetch();
  }

  void _retry() {
    setState(() {
      _comparison = _fetch();
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<LoanComparison>(
      future: _comparison,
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

        final comparison = snapshot.data;
        if (comparison == null) {
          final l10n = AppLocalizations.of(context);
          return Scaffold(
            backgroundColor: Colors.white,
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(l10n.compareLoanLoadError),
                  TextButton(
                    onPressed: _retry,
                    child: Text(l10n.compareLoanRetry),
                  ),
                ],
              ),
            ),
          );
        }

        return CompareLoanOffersScreen(
          repository: widget.repository,
          comparison: comparison,
        );
      },
    );
  }
}
