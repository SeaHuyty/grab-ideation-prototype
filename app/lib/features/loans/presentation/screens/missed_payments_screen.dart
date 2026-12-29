import 'package:flutter/material.dart';

import 'package:grab_driver/core/theme/app_theme.dart' show AppTheme;
import 'package:grab_driver/shared/format/money_format.dart';
import 'package:grab_driver/shared/ui/app_card.dart';
import 'package:grab_driver/shared/ui/app_colors.dart';
import 'package:grab_driver/shared/ui/feedback.dart';
import 'package:grab_driver/shared/ui/info_rows_card.dart';
import 'package:grab_driver/shared/ui/link_text.dart';
import 'package:grab_driver/shared/ui/primary_button.dart';
import 'package:grab_driver/shared/ui/simple_app_bar.dart';

import '../../../../l10n/app_localizations.dart';
import '../../data/models/my_loan.dart';
import '../widgets/payment_date_format.dart';

/// M.13: how the driver catches up on the missed days of [loan].
class MissedPaymentsScreen extends StatelessWidget {
  const MissedPaymentsScreen({super.key, required this.loan});

  /// Must have at least one missed day.
  final MyLoan loan;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // TODO: Open Grab's real chat and phone number.
    void showComingSoon() => showMessage(context, l10n.commonComingSoon);

    return Theme(
      data: AppTheme.light(),
      child: Scaffold(
        appBar: SimpleAppBar(title: l10n.missedPaymentsTitle),
        body: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _MissedSummary(loan: loan),
              const SizedBox(height: 12),
              _CatchUpCard(loan: loan),
              const SizedBox(height: 12),
              Text(
                l10n.missedPaymentsThreeDaysTitle,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.text,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                l10n.missedPaymentsThreeDaysBody(loan.vehicle.type.name),
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.mutedText,
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                LinkText(label: l10n.missedPaymentsChat, onTap: showComingSoon),
                const SizedBox(height: 8),
                PrimaryButton(
                  label: l10n.missedPaymentsCall,
                  onPressed: showComingSoon,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The red card with the number of missed days.
class _MissedSummary extends StatelessWidget {
  const _MissedSummary({required this.loan});

  final MyLoan loan;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.missedBackground,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.myLoanDaysMissed(loan.missedDays.length),
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: AppColors.missedText,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            l10n.missedPaymentsSummary(
              formatUsd(loan.amountToCatchUp),
              formatPaymentDays(loan.missedDays, l10n),
            ),
            style: const TextStyle(fontSize: 14, color: AppColors.missedText),
          ),
        ],
      ),
    );
  }
}

/// One row for each day of double payment, then the day it is back to normal.
class _CatchUpCard extends StatelessWidget {
  const _CatchUpCard({required this.loan});

  final MyLoan loan;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final today = loan.today;
    final daily = formatUsd(loan.dailyPayment);
    final doublePayment = formatUsd(loan.maxDailyPayment);
    final daysToCatchUp = loan.missedDays.length;

    String dayLabel(int daysFromToday) {
      final day = DateTime(today.year, today.month, today.day + daysFromToday);
      final date = formatPaymentDay(day, l10n.localeName);
      return daysFromToday == 0 ? l10n.missedPaymentsToday(date) : date;
    }

    return AppCard(
      outlined: true,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.missedPaymentsHowTitle,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: AppColors.text,
            ),
          ),
          const SizedBox(height: 8),
          for (var i = 0; i < daysToCatchUp; i++) ...[
            InfoRow(
              label: dayLabel(i),
              value: l10n.missedPaymentsCatchUpDay(daily, doublePayment),
            ),
            const SizedBox(height: 8),
          ],
          InfoRow(
            label: dayLabel(daysToCatchUp),
            value: l10n.missedPaymentsBackOnTrack(daily),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.missedPaymentsNoFine(doublePayment),
            style: const TextStyle(fontSize: 12, color: AppColors.paidText),
          ),
        ],
      ),
    );
  }
}
