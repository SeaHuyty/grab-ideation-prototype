import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/ui/app_card.dart';
import '../../../../shared/ui/app_colors.dart';

/// The [gift] a driver gets for paying in full.
class BuyGiftCard extends StatelessWidget {
  const BuyGiftCard({super.key, required this.gift});

  final String gift;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return AppCard(
      color: AppColors.card,
      child: Row(
        children: [
          const SizedBox(
            width: 40,
            child: Icon(Icons.ev_station, size: 36, color: AppColors.mint),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.buyGift,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.cardText,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  gift,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  l10n.buyGiftCollect,
                  style: const TextStyle(
                    fontSize: 12,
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
