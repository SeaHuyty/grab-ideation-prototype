import 'package:flutter/material.dart';

import 'package:grab_driver/l10n/app_localizations.dart';
import 'package:grab_driver/shared/ui/app_colors.dart';
import 'package:grab_driver/shared/ui/primary_button.dart';

import '../../data/models/savings_estimate.dart';

/// Opens "How we calculated this" for [estimate].
Future<void> showSavingsCalculation(
  BuildContext context,
  SavingsEstimate estimate,
) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: Colors.white,
    builder: (_) => SavingsCalculationSheet(estimate: estimate),
  );
}

/// Shows the sums behind the daily saving: distance × cost per km, for fuel
/// and for charging.
class SavingsCalculationSheet extends StatelessWidget {
  const SavingsCalculationSheet({super.key, required this.estimate});

  final SavingsEstimate estimate;

  /// Dollars with cents, such as $6.00, as in the design.
  static String _dollars(double amount) => '\$${amount.toStringAsFixed(2)}';

  /// A cost per km, such as $0.067.
  static String _perKm(double amount) => '\$${amount.toStringAsFixed(3)}';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final km = estimate.kmPerDay;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.savingsHowTitle,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppColors.text,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.savingsHowDistance(km),
              style: const TextStyle(fontSize: 14, color: AppColors.mutedText),
            ),
            const SizedBox(height: 16),
            _CostRow(
              label: l10n.savingsPetrol(estimate.fuelType.name),
              detail: l10n.savingsHowRate(km, _perKm(estimate.fuelPerKm)),
              value: _dollars(estimate.fuelPerDay),
            ),
            const SizedBox(height: 14),
            _CostRow(
              label: l10n.savingsCharging,
              detail: l10n.savingsHowRate(km, _perKm(estimate.chargingPerKm)),
              value: l10n.savingsCost(_dollars(estimate.chargingPerDay)),
            ),
            const Divider(height: 32, color: AppColors.border),
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.savingsHowSaveEachDay,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.text,
                    ),
                  ),
                ),
                Text(
                  _dollars(estimate.dailySaving),
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: AppColors.green,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              '${l10n.savingsHowMonthly('\$${estimate.monthlySaving.round()}', SavingsEstimate.workingDaysPerMonth)}\n'
              '${l10n.savingsHowDisclaimer}',
              style: const TextStyle(
                fontSize: 13,
                height: 1.4,
                color: AppColors.mutedText,
              ),
            ),
            const SizedBox(height: 16),
            PrimaryButton(
              label: l10n.savingsHowGotIt,
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }
}

class _CostRow extends StatelessWidget {
  const _CostRow({
    required this.label,
    required this.detail,
    required this.value,
  });

  final String label;
  final String detail;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(fontSize: 16, color: AppColors.text),
              ),
              const SizedBox(height: 2),
              Text(
                detail,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.mutedText,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppColors.text,
          ),
        ),
      ],
    );
  }
}
