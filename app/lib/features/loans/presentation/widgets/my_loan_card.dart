import 'package:flutter/material.dart';

import 'package:grab_driver/core/theme/app_theme.dart' show AppTheme;
import 'package:grab_driver/shared/format/money_format.dart';
import 'package:grab_driver/shared/ui/app_card.dart';
import 'package:grab_driver/shared/ui/app_colors.dart';

import '../../../../l10n/app_localizations.dart';
import '../../data/models/my_loan.dart';

/// M.01L: the card on the home screen that sums up the driver's [loan].
class MyLoanCard extends StatelessWidget {
  const MyLoanCard({super.key, required this.loan, required this.onSeeDays});

  final MyLoan loan;
  final VoidCallback onSeeDays;

  /// The font, spacing and line height from the design.
  static const _textStyle = TextStyle(
    fontFamily: AppTheme.fontFamily,
    letterSpacing: 0,
    height: 1.5,
  );

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            offset: Offset(0, 2),
            blurRadius: 4,
          ),
        ],
      ),
      child: DefaultTextStyle.merge(
        style: _textStyle,
        child: _buildCard(AppLocalizations.of(context)),
      ),
    );
  }

  Widget _buildCard(AppLocalizations l10n) {
    final vehicle = loan.vehicle;

    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.myLoanCardTitle(
                    l10n.myLoanVehicle(vehicle.name, vehicle.type.name),
                  ),
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.mutedText,
                  ),
                ),
              ),
              if (loan.hasMissedDays) ...[
                const SizedBox(width: 8),
                _MissedTag(
                  label: l10n.myLoanDaysMissed(loan.missedDays.length),
                ),
              ],
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Image.asset(
                'assets/images/vehicles/ev_types.png',
                width: 56,
                height: 56,
                excludeFromSemantics: true,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      loan.hasMissedDays
                          ? l10n.myLoanCardCatchUp(
                              formatUsd(loan.amountToCatchUp),
                            )
                          : l10n.myLoanCardNoMissedDays,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        color: AppColors.text,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.myLoanCardDetails(
                        formatUsd(loan.amountPaid),
                        formatUsd(loan.amountLeft),
                        formatUsd(loan.dailyPayment),
                      ),
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.mutedText,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: onSeeDays,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.green,
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(48),
              visualDensity: VisualDensity.standard,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Text(
              l10n.myLoanCardSeeDays,
              textAlign: TextAlign.center,
              style: _textStyle.copyWith(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MissedTag extends StatelessWidget {
  const _MissedTag({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.missedBackground,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: AppColors.missedText,
        ),
      ),
    );
  }
}
