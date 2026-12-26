import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../loans/presentation/widgets/loan_colors.dart';
import '../../../loans/presentation/widgets/money_format.dart';
import '../../data/models/vehicle_details.dart';
import 'vehicle_photo.dart';

/// One vehicle in the list. The whole card can be tapped.
class VehicleCard extends StatelessWidget {
  const VehicleCard({super.key, required this.details, required this.onTap});

  final VehicleDetails details;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final vehicle = details.vehicle;
    final isKhmer = Localizations.localeOf(context).languageCode == 'km';

    return Material(
      color: Colors.white,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: LoanColors.border),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              VehiclePhoto(vehicle: vehicle, width: 92, height: 72),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      vehicle.name,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        color: LoanColors.text,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      isKhmer ? details.khmerDescription : details.description,
                      style: const TextStyle(
                        fontSize: 13,
                        color: LoanColors.mutedText,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        _Tag(
                          label: formatUsd(vehicle.price),
                          background: LoanColors.mint,
                          foreground: LoanColors.darkGreen,
                        ),
                        _Tag(
                          label: AppLocalizations.of(
                            context,
                          ).vehicleListRange(details.rangeKm),
                          background: const Color(0xFFFFF1D6),
                          foreground: const Color(0xFF7A5200),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({
    required this.label,
    required this.background,
    required this.foreground,
  });

  final String label;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: foreground,
        ),
      ),
    );
  }
}
