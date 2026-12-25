import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';
import 'loan_colors.dart';
import 'money_format.dart';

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
        border: Border.all(color: LoanColors.border),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.dailyLoanDeposit(depositPercent),
                  style: const TextStyle(fontSize: 15, color: LoanColors.text),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                amount,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: LoanColors.text,
                ),
              ),
            ],
          ),
          const Divider(height: 18, thickness: 1, color: LoanColors.border),
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.dailyLoanPayToday,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: LoanColors.text,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                amount,
                style: const TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w700,
                  color: LoanColors.darkGreen,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
