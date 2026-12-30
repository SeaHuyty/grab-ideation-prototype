import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/ui/back_button.dart';
import '../../data/models/loan_application.dart';
import '../../data/models/loan_plan.dart';
import '../../data/models/vehicle.dart';
import '../../data/repository/loan_repository.dart';
import '../widgets/answer_time_card.dart';
import '../widgets/application_steps_card.dart';
import 'package:grab_driver/shared/ui/app_colors.dart';
import 'application_approved_loader.dart';

/// M.08: confirms that [application] was sent and shows how far it is.
class ApplicationSentScreen extends StatelessWidget {
  const ApplicationSentScreen({
    super.key,
    required this.repository,
    required this.application,
    required this.vehicle,
    required this.plan,
  });

  /// Loads the approval for the next step, M.09.
  final LoanRepository repository;

  final LoanApplication application;

  /// What the driver applied for. Passed on to M.09.
  final Vehicle vehicle;
  final PaymentPlan plan;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final canGoBack = ModalRoute.canPopOf(context) ?? false;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        foregroundColor: AppColors.text,
        centerTitle: true,
        toolbarHeight: 44,
        leading: canGoBack ? const AppBackButton() : null,
        title: Text(switch (plan) {
          LoanPlan() => l10n.applicationSentTitle,
          RentOffer() => l10n.vehicleDetailsRent,
        }, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 28, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Center(
                      child: CircleAvatar(
                        radius: 36,
                        backgroundColor: AppColors.orange,
                        child: Icon(
                          Icons.access_time_rounded,
                          size: 43,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      l10n.applicationSentHeadline,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w700,
                        color: AppColors.text,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.applicationSentSubtitle,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.mutedText,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const AnswerTimeCard(),
                    const SizedBox(height: 8),
                    ApplicationStepsCard(application: application),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 22),
              child: FilledButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => ApplicationApprovedLoader(
                      repository: repository,
                      vehicle: vehicle,
                      plan: plan,
                    ),
                  ),
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.button,
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(
                  l10n.applicationSentOk,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
