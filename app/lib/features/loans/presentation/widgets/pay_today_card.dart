import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';
import 'package:grab_driver/shared/ui/app_colors.dart';
import 'package:grab_driver/shared/format/money_format.dart';

/// The deposit and the total due today.
class PayTodayCard extends StatelessWidget {
  const PayTodayCard({
    super.key,
    required this.depositPercent,
    required this.depositAmount,
  });

  final int depositPercent;
  final double depositAmount;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final amount = formatUsd(depositAmount);

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.dailyLoanDeposit(depositPercent),
                  style: const TextStyle(fontSize: 15, color: AppColors.text),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                amount,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: AppColors.text,
                ),
              ),
            ],
          ),
          const Divider(height: 18, thickness: 1, color: AppColors.border),
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.dailyLoanPayToday,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: AppColors.text,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                amount,
                style: const TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w700,
                  color: AppColors.darkGreen,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
