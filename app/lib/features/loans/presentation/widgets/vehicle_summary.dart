import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';
import '../../data/models/vehicle.dart';
import 'package:grab_driver/shared/ui/app_colors.dart';
import 'package:grab_driver/shared/format/money_format.dart';

/// The vehicle photo with its price beside it.
class VehicleSummary extends StatelessWidget {
  const VehicleSummary({super.key, required this.vehicle});

  final Vehicle vehicle;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Image.asset(
          vehicle.imageAsset,
          width: 90,
          height: 64,
          fit: BoxFit.contain,
          semanticLabel: vehicle.name,
          errorBuilder: (_, _, _) => SizedBox(
            width: 90,
            height: 64,
            child: Icon(
              switch (vehicle.type) {
                VehicleType.tukTuk => Icons.electric_rickshaw,
                VehicleType.motorbike => Icons.two_wheeler,
                VehicleType.car => Icons.directions_car,
              },
              size: 60,
              color: AppColors.darkGreen,
              semanticLabel: vehicle.name,
            ),
          ),
        ),
        const SizedBox(width: 20),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppLocalizations.of(context).dailyLoanPrice,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.mutedText,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                formatUsd(vehicle.price),
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: AppColors.text,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
