import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../l10n/app_localizations.dart';
import '../../data/models/loan_application.dart';
import 'application_step_row.dart';
import 'package:grab_driver/shared/ui/app_colors.dart';

/// How far [application] has come.
class ApplicationStepsCard extends StatelessWidget {
  const ApplicationStepsCard({super.key, required this.application});

  final LoanApplication application;

  ApplicationStepStatus _statusOf(LoanApplicationStep step) {
    // An application only exists once the driver has applied.
    if (step == LoanApplicationStep.applied) return ApplicationStepStatus.done;

    final current = application.currentStep;
    if (step.index < current.index) return ApplicationStepStatus.done;
    if (step == current) return ApplicationStepStatus.inProgress;
    return ApplicationStepStatus.notStarted;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final time = DateFormat('HH:mm', 'en_US').format(application.appliedAt);
    final grabCheck = _statusOf(LoanApplicationStep.grabCheck);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.offerBorder),
      ),
      child: Column(
        children: [
          ApplicationStepRow(
            status: _statusOf(LoanApplicationStep.applied),
            title: l10n.applicationSentApplied,
            detail: l10n.applicationSentAppliedTime(time),
          ),
          const SizedBox(height: 8),
          ApplicationStepRow(
            status: grabCheck,
            title: l10n.applicationSentGrabCheck,
            detail: grabCheck == ApplicationStepStatus.inProgress
                ? l10n.applicationSentInProgress
                : null,
          ),
          const SizedBox(height: 8),
          ApplicationStepRow(
            status: _statusOf(LoanApplicationStep.answer),
            title: l10n.applicationSentAnswer,
            detail: l10n.applicationSentToday,
          ),
        ],
      ),
    );
  }
}
