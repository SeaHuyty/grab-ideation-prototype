import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/ui/back_button.dart';
import '../../data/models/loan_plan.dart';
import '../../data/models/vehicle.dart';
import '../../data/repository/loan_repository.dart';
import '../widgets/daily_payment_card.dart';
import '../widgets/listen_button.dart';
import '../widgets/loan_colors.dart';
import '../widgets/pay_today_card.dart';
import '../widgets/vehicle_summary.dart';
import 'check_and_apply_loader.dart';

/// M.06: shows what a driver pays today and every day for [vehicle].
class DailyAutoLoanScreen extends StatelessWidget {
  const DailyAutoLoanScreen({
    super.key,
    required this.repository,
    required this.vehicle,
    required this.plan,
  });

  /// Passed on to the next step, which loads the driver's details.
  final LoanRepository repository;

  final Vehicle vehicle;
  final LoanPlan plan;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        foregroundColor: LoanColors.text,
        centerTitle: true,
        toolbarHeight: 44,
        leading: const AppBackButton(),
        title: Text(
          l10n.dailyLoanTitle,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            l10n.dailyLoanHeadline(vehicle.name),
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              color: LoanColors.text,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        const ListenButton(),
                      ],
                    ),
                    const SizedBox(height: 4),
                    VehicleSummary(vehicle: vehicle),
                    const SizedBox(height: 14),
                    PayTodayCard(
                      depositPercent: plan.depositPercent,
                      depositAmount: plan.depositFor(vehicle.price),
                    ),
                    const SizedBox(height: 10),
                    DailyPaymentCard(vehicleName: vehicle.name, plan: plan),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 22),
              child: FilledButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => CheckAndApplyLoader(
                      repository: repository,
                      vehicle: vehicle,
                      plan: plan,
                    ),
                  ),
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: LoanColors.button,
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(
                  l10n.dailyLoanContinue,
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
