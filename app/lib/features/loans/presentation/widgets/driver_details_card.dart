import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../l10n/app_localizations.dart';
import '../../data/models/driver_profile.dart';
import 'package:grab_driver/shared/ui/app_colors.dart';
import 'loan_offer_row.dart';
import 'package:grab_driver/shared/ui/tag_chip.dart';
import 'package:grab_driver/shared/format/money_format.dart';

/// The driver details that Grab fills in for the application.
class DriverDetailsCard extends StatelessWidget {
  const DriverDetailsCard({
    super.key,
    required this.profile,
    required this.dailyEarnings,
  });

  final DriverProfile profile;
  final double dailyEarnings;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final languageCode = Localizations.localeOf(context).languageCode;

    return Container(
      padding: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.offerBorder),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 4),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.checkApplyDetails,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.text,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                TagChip(label: l10n.checkApplyFromGrab),
              ],
            ),
          ),
          LoanOfferRow(
            label: l10n.checkApplyName,
            value: profile.nameFor(languageCode),
          ),
          LoanOfferRow(label: l10n.checkApplyPhone, value: profile.phone),
          LoanOfferRow(
            label: l10n.checkApplyDriving,
            value: l10n.checkApplyDrivingTime(
              profile.yearsDriving,
              profile.monthsDriving,
            ),
          ),
          LoanOfferRow(
            label: l10n.checkApplyRating,
            value: l10n.checkApplyRatingValue(
              NumberFormat('0.0', 'en_US').format(profile.rating),
              DriverProfile.maxRating,
            ),
          ),
          LoanOfferRow(
            label: l10n.checkApplyEarnings,
            value: l10n.checkApplyPerDay(formatUsd(dailyEarnings)),
          ),
        ],
      ),
    );
  }
}
