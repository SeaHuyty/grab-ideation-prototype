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
  final PaymentPlan plan;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (name, terms) = switch (plan) {
      LoanPlan(:final dailyPayment, :final termMonths) => (
        l10n.checkApplyPlanName(vehicleName),
        l10n.checkApplyPlanTerms(formatUsd(dailyPayment), termMonths),
      ),
      RentOffer(:final monthlyPayment, :final contractMonths) => (
        l10n.rentPlanName(vehicleName),
        '${l10n.rentPerMonth(formatUsd(monthlyPayment))} · '
            '${l10n.rentContractMonths(contractMonths)}',
      ),
    };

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
            name,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.text,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            terms,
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
