import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';
import '../../data/models/loan_approval.dart';
import '../../data/models/vehicle.dart';
import 'loan_colors.dart';
import 'pickup_date_format.dart';

/// When and where the driver collects the vehicle.
class PickupCard extends StatelessWidget {
  const PickupCard({
    super.key,
    required this.vehicleType,
    required this.approval,
  });

  final VehicleType vehicleType;
  final LoanApproval approval;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final languageCode = Localizations.localeOf(context).languageCode;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: LoanColors.tagBackground,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.applicationApprovedPickup(vehicleType.name),
            style: const TextStyle(fontSize: 13, color: LoanColors.darkGreen),
          ),
          const SizedBox(height: 4),
          Text(
            l10n.applicationApprovedPickupDetails(
              formatPickupDate(approval.pickupDate, languageCode),
              approval.pickupPlaceFor(languageCode),
            ),
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: LoanColors.text,
            ),
          ),
        ],
      ),
    );
  }
}
