import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../l10n/app_localizations.dart';
import '../../data/models/loan_partner.dart';
import 'package:grab_driver/shared/ui/app_colors.dart';

/// A map with the address of [partner] below it.
class PartnerPlaceCard extends StatelessWidget {
  const PartnerPlaceCard({
    super.key,
    required this.partner,
    required this.onOpenMap,
  });

  final LoanPartner partner;
  final VoidCallback onOpenMap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final languageCode = Localizations.localeOf(context).languageCode;
    final address = partner.address.of(languageCode);
    final distanceKm = partner.distanceKm;

    return Material(
      color: Colors.white,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: AppColors.offerBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Image.asset(
            partner.mapAsset,
            height: 96,
            fit: BoxFit.cover,
            excludeFromSemantics: true,
            errorBuilder: (_, _, _) => const SizedBox(
              height: 96,
              child: ColoredBox(
                color: AppColors.tagBackground,
                child: Icon(Icons.place_outlined, color: AppColors.mutedText),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
            child: Text(
              partner.placeName.of(languageCode),
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppColors.text,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Text(
              distanceKm == null
                  ? address
                  : l10n.whatToBringAddress(
                      address,
                      NumberFormat('0.#', 'en_US').format(distanceKm),
                    ),
              style: const TextStyle(fontSize: 13, color: AppColors.mutedText),
            ),
          ),
          Semantics(
            button: true,
            child: InkWell(
              onTap: onOpenMap,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 2, 14, 12),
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
