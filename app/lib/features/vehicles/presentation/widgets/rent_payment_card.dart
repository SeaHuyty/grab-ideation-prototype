import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/format/money_format.dart';
import '../../../../shared/ui/app_card.dart';
import '../../../../shared/ui/app_colors.dart';
import '../../../loans/data/models/loan_plan.dart';

/// The monthly rent, next to what the driver earns a day.
class RentPaymentCard extends StatelessWidget {
  const RentPaymentCard({super.key, required this.offer});

  final RentOffer offer;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return AppCard(
      color: AppColors.card,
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
                  l10n.dailyLoanEarnings(formatUsd(offer.dailyEarnings)),
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.cardAccent,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  l10n.rentThenPay,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.cardText,
                  ),
                ),
                Text(
                  l10n.rentPerMonth(formatUsd(offer.monthlyPayment)),
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  l10n.rentNotOwned,
                  style: const TextStyle(
                    fontSize: 12,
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
