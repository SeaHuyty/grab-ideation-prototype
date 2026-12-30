import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/ui/app_colors.dart';
import '../../../../shared/ui/feedback.dart';
import '../../data/models/buy_offer.dart';

/// Where the driver buys the vehicle, with a link to the map.
class BuyShopCard extends StatelessWidget {
  const BuyShopCard({super.key, required this.offer});

  final BuyOffer offer;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    // A Material, so that the tap effect of the link shows.
    return Material(
      color: Colors.white,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.buyWhere,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.mutedText,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  offer.shopName.of(context),
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.text,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  offer.shopArea.of(context),
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.mutedText,
                  ),
                ),
              ],
            ),
          ),
          Semantics(
            button: true,
            child: InkWell(
              onTap: () => openExternal(context, offer.mapUri),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 4, 14, 12),
                child: Text(
                  l10n.whatToBringOpenMap,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.green,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
