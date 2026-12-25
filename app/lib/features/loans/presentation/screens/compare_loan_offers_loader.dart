import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';
import '../../data/models/loan_comparison.dart';
import '../../data/repository/loan_repository.dart';
import 'compare_loan_offers_screen.dart';

/// Loads the offers from [repository] and opens [CompareLoanOffersScreen].
class CompareLoanOffersLoader extends StatefulWidget {
  const CompareLoanOffersLoader({super.key, required this.repository});

  final LoanRepository repository;

  @override
  State<CompareLoanOffersLoader> createState() =>
      _CompareLoanOffersLoaderState();
}

class _CompareLoanOffersLoaderState extends State<CompareLoanOffersLoader> {
  late Future<LoanComparison> _comparison = widget.repository
      .fetchLoanComparison();

  void _retry() {
    setState(() {
      _comparison = widget.repository.fetchLoanComparison();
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

        return CompareLoanOffersScreen(comparison: comparison);
      },
    );
  }
}
