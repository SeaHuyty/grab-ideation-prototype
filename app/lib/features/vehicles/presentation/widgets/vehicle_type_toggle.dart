import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../loans/data/models/vehicle.dart';
import '../../../loans/presentation/widgets/loan_colors.dart';

/// Switches between tuk-tuks, scooters and cars.
class VehicleTypeToggle extends StatelessWidget {
  const VehicleTypeToggle({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final VehicleType selected;
  final ValueChanged<VehicleType> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Material(
      color: LoanColors.tagBackground,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Row(
          children: [
            for (final type in VehicleType.values)
              Expanded(
                child: Semantics(
                  button: true,
                  selected: type == selected,
                  child: Material(
                    color: type == selected ? Colors.white : Colors.transparent,
                    borderRadius: BorderRadius.circular(9),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => onChanged(type),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 10,
                        ),
                        // Shrinks instead of being cut off when the text size
                        // is large.
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            switch (type) {
                              VehicleType.tukTuk => l10n.vehicleListTukTuk,
                              VehicleType.motorbike => l10n.vehicleListScooter,
                              VehicleType.car => l10n.vehicleListCar,
                            },
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: type == selected
                                  ? LoanColors.darkGreen
                                  : LoanColors.mutedText,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
