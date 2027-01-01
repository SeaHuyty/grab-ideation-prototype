import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';
import '../../data/models/loan_application.dart';
import '../../data/models/loan_plan.dart';
import '../../data/models/vehicle.dart';
import '../../data/repository/loan_repository.dart';
import 'application_answer_screen.dart';
import 'application_approved_screen.dart';

/// Asks [repository] where the application stands, then opens
/// [ApplicationApprovedScreen], or says Grab is still checking, or why it was
/// rejected.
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
  late Future<LoanApplicationResult> _result = _fetch();

  Future<LoanApplicationResult> _fetch() => widget.repository
      .fetchApplicationResult(vehicle: widget.vehicle, plan: widget.plan);

  void _retry() {
    setState(() {
      _result = _fetch();
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<LoanApplicationResult>(
      future: _result,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return Scaffold(
            backgroundColor: Colors.white,
            appBar: AppBar(backgroundColor: Colors.white),
            body: const Center(child: CircularProgressIndicator()),
          );
        }

        final result = snapshot.data;
        if (result == null) {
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

        return switch (result) {
          ApplicationApproved(:final approval) => ApplicationApprovedScreen(
            repository: widget.repository,
            approval: approval,
            vehicle: widget.vehicle,
            plan: widget.plan,
          ),
          ApplicationPending() => const ApplicationAnswerScreen.pending(),
          ApplicationRejected(:final rejection) =>
            ApplicationAnswerScreen.rejected(rejection: rejection),
        };
      },
    );
  }
}
