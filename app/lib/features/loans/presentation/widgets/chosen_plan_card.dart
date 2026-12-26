import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';
import '../../data/models/loan_plan.dart';
import 'package:grab_driver/shared/ui/app_colors.dart';
import 'package:grab_driver/shared/format/money_format.dart';

/// A short summary of the plan the driver is applying for.
class ChosenPlanCard extends StatelessWidget {
  const ChosenPlanCard({
    super.key,
    required this.vehicleName,
    required this.plan,
  });

  final String vehicleName;
  final LoanPlan plan;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.tagBackground,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.checkApplyPlan,
            style: const TextStyle(fontSize: 13, color: AppColors.darkGreen),
          ),
          const SizedBox(height: 4),
          Text(
            l10n.checkApplyPlanName(vehicleName),
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.text,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            l10n.checkApplyPlanTerms(
              formatUsd(plan.dailyPayment),
              plan.termMonths,
            ),
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: AppColors.text,
            ),
          ),
        ],
      ),
    );
  }
}
