import 'package:flutter/material.dart';

import 'package:grab_driver/shared/ui/app_card.dart';
import 'package:grab_driver/shared/ui/app_colors.dart';

import '../../../../l10n/app_localizations.dart';
import '../../data/models/my_loan.dart';
import 'payment_date_format.dart';

/// This month's calendar, with the paid and missed days of [loan] in color.
class PaymentCalendar extends StatelessWidget {
  const PaymentCalendar({super.key, required this.loan});

  final MyLoan loan;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final today = loan.today;
    final firstDay = DateTime(today.year, today.month);
    // Day 0 of the next month is the last day of this month.
    final daysInMonth = DateTime(today.year, today.month + 1, 0).day;
    // Weeks start on Sunday, which is weekday 7.
    final emptyDays = firstDay.weekday % 7;

    return AppCard(
      outlined: true,
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            formatPaymentMonth(today, l10n.localeName),
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: AppColors.text,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              for (final weekday in l10n.myLoanWeekdays.split(','))
                Expanded(
                  child: Text(
                    weekday,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.mutedText,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          GridView(
            shrinkWrap: true,
            padding: EdgeInsets.zero,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisExtent: 38,
            ),
            children: [
              for (var i = 0; i < emptyDays; i++) const SizedBox.shrink(),
              for (var day = 1; day <= daysInMonth; day++)
                _Day(
                  day: day,
                  status: loan.statusOf(DateTime(today.year, today.month, day)),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 14,
            runSpacing: 4,
            children: [
              _LegendItem(PaymentDayStatus.paid, l10n.myLoanLegendPaid),
              _LegendItem(PaymentDayStatus.missed, l10n.myLoanLegendMissed),
              _LegendItem(PaymentDayStatus.today, l10n.myLoanLegendToday),
            ],
          ),
        ],
      ),
    );
  }
}

class _Day extends StatelessWidget {
  const _Day({required this.day, required this.status});

  final int day;
  final PaymentDayStatus status;

  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      PaymentDayStatus.paid => AppColors.paidText,
      PaymentDayStatus.missed => AppColors.missedText,
      PaymentDayStatus.today => AppColors.text,
      PaymentDayStatus.none => AppColors.calendarDay,
    };

    return Center(
      child: Container(
        width: 30,
        height: 30,
        alignment: Alignment.center,
        decoration: _circle(status),
        child: Text(
          '$day',
          style: TextStyle(
            fontSize: 13,
            fontWeight: status == PaymentDayStatus.none
                ? FontWeight.w400
                : FontWeight.w600,
            color: color,
          ),
        ),
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem(this.status, this.label);

  final PaymentDayStatus status;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 12, height: 12, decoration: _circle(status)),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: AppColors.mutedText),
        ),
      ],
    );
  }
}

/// The circle behind a day, also used in the legend.
BoxDecoration _circle(PaymentDayStatus status) => BoxDecoration(
  shape: BoxShape.circle,
  color: switch (status) {
    PaymentDayStatus.paid => AppColors.tagBackground,
    PaymentDayStatus.missed => AppColors.missedBackground,
    PaymentDayStatus.today || PaymentDayStatus.none => null,
  },
  border: status == PaymentDayStatus.today
      ? Border.all(color: AppColors.green, width: 2)
      : null,
);
