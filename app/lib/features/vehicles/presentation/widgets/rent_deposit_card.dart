import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/format/money_format.dart';
import '../../../../shared/ui/app_card.dart';
import '../../../../shared/ui/app_colors.dart';

/// The refundable deposit and the total due before getting the vehicle.
class RentDepositCard extends StatelessWidget {
  const RentDepositCard({super.key, required this.deposit});

  final double deposit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final amount = formatUsd(deposit);

    return AppCard(
      outlined: true,
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.rentDeposit,
                  style: const TextStyle(fontSize: 14, color: AppColors.text),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                amount,
                style: const TextStyle(
                  fontSize: 14,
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
                  l10n.rentPayBefore,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.text,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                amount,
                style: const TextStyle(
                  fontSize: 28,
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
