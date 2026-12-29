import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../l10n/app_localizations.dart';
import 'package:grab_driver/shared/ui/app_colors.dart';
import 'package:grab_driver/shared/format/money_format.dart';
import '../../data/models/vehicle_details.dart';

/// The price, battery, charging time and range, two on each row.
class VehicleSpecs extends StatelessWidget {
  const VehicleSpecs({super.key, required this.details});

  final VehicleDetails details;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final battery = details.batteryKwh;
    final charging = switch ((
      details.fastChargeMinutes,
      details.homeChargeHours,
    )) {
      (final minutes?, final hours?) => l10n.vehicleDetailsChargingValue(
        minutes,
        hours,
      ),
      (final minutes?, null) => l10n.vehicleDetailsChargingFast(minutes),
      (null, final hours?) => l10n.vehicleDetailsChargingHome(hours),
      (null, null) => null,
    };

    final specs = [
      _Spec(
        label: l10n.vehicleDetailsFullPrice,
        value: formatUsd(details.vehicle.price),
      ),
      if (battery != null)
        _Spec(
          label: l10n.vehicleDetailsBattery,
          value: l10n.vehicleDetailsBatteryValue(
            NumberFormat('0.#', 'en_US').format(battery),
          ),
        ),
      if (charging != null)
        _Spec(label: l10n.vehicleDetailsCharging, value: charging),
      _Spec(
        label: l10n.vehicleDetailsRange,
        value: l10n.vehicleDetailsRangeValue(details.rangeKm),
      ),
    ];

    return Column(
      children: [
        for (var i = 0; i < specs.length; i += 2) ...[
          if (i > 0) const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Wider, because the charging time is the longest value.
              Expanded(flex: 3, child: specs[i]),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: i + 1 < specs.length ? specs[i + 1] : const SizedBox(),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _Spec extends StatelessWidget {
  const _Spec({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 13, color: AppColors.mutedText),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: AppColors.green,
          ),
        ),
      ],
    );
  }
}
