import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';
import '../../data/models/loan_approval.dart';
import '../../data/models/loan_plan.dart';
import '../../data/models/vehicle.dart';
import '../../data/repository/loan_repository.dart';
import 'application_approved_screen.dart';

/// Loads the approval from [repository] and opens [ApplicationApprovedScreen].
class ApplicationApprovedLoader extends StatefulWidget {
  const ApplicationApprovedLoader({
    super.key,
    required this.repository,
    required this.vehicle,
    required this.plan,
  });

  final LoanRepository repository;
  final Vehicle vehicle;
  final PaymentPlan plan;

  @override
  State<ApplicationApprovedLoader> createState() =>
      _ApplicationApprovedLoaderState();
}

class _ApplicationApprovedLoaderState extends State<ApplicationApprovedLoader> {
  late Future<LoanApproval> _approval = _fetch();

  Future<LoanApproval> _fetch() =>
      widget.repository.fetchLoanApproval(vehicle: widget.vehicle);

  void _retry() {
    setState(() {
      _approval = _fetch();
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<LoanApproval>(
      future: _approval,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return Scaffold(
            backgroundColor: Colors.white,
            appBar: AppBar(backgroundColor: Colors.white),
            body: const Center(child: CircularProgressIndicator()),
          );
        }

        final approval = snapshot.data;
        if (approval == null) {
          final l10n = AppLocalizations.of(context);
          return Scaffold(
            backgroundColor: Colors.white,
            appBar: AppBar(backgroundColor: Colors.white),
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(switch (widget.plan) {
                    LoanPlan() => l10n.applicationApprovedLoadError,
                    RentOffer() => l10n.whatToBringLoadError,
                  }),
                  TextButton(
                    onPressed: _retry,
                    child: Text(l10n.applicationApprovedRetry),
                  ),
                ],
              ),
            ),
          );
        }

        return ApplicationApprovedScreen(
          repository: widget.repository,
          approval: approval,
          vehicle: widget.vehicle,
          plan: widget.plan,
        );
      },
    );
  }
}
