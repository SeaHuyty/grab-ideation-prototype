import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';
import '../../data/models/loan_plan.dart';
import 'package:grab_driver/shared/ui/app_colors.dart';
import 'package:grab_driver/shared/format/money_format.dart';

/// The daily repayment and how it is collected.
class DailyPaymentCard extends StatelessWidget {
  const DailyPaymentCard({super.key, required this.brand, required this.plan});

  /// Who Grab pays every month.
  final String brand;

  final LoanPlan plan;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 24,
            backgroundColor: AppColors.mint,
            child: Icon(Icons.payments, size: 28, color: AppColors.darkGreen),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.dailyLoanEarnings(formatUsd(plan.dailyEarnings)),
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.cardAccent,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  l10n.dailyLoanThenPay,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.cardText,
                  ),
                ),
                Text(
                  l10n.dailyLoanPerDay(formatUsd(plan.dailyPayment)),
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  l10n.dailyLoanTerms(brand, plan.termMonths),
                  style: const TextStyle(
                    fontSize: 13,
                    height: 1.45,
                    color: AppColors.cardText,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
