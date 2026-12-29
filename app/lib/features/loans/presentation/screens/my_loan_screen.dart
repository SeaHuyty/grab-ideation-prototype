import 'package:flutter/material.dart';

import 'package:grab_driver/core/theme/app_theme.dart' show AppTheme;
import 'package:grab_driver/shared/format/money_format.dart';
import 'package:grab_driver/shared/ui/app_colors.dart';
import 'package:grab_driver/shared/ui/primary_button.dart';
import 'package:grab_driver/shared/ui/simple_app_bar.dart';

import '../../../../l10n/app_localizations.dart';
import '../../data/models/my_loan.dart';
import '../widgets/payment_calendar.dart';
import '../widgets/payment_date_format.dart';
import 'missed_payments_screen.dart';

/// M.12: what the driver has paid, and which days were missed.
class MyLoanScreen extends StatelessWidget {
  const MyLoanScreen({super.key, required this.loan});

  final MyLoan loan;

  void _openMissedPayments(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => MissedPaymentsScreen(loan: loan)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Theme(
      data: AppTheme.light(),
      child: Scaffold(
        appBar: SimpleAppBar(title: l10n.myLoanTitle),
        body: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _SummaryCard(loan: loan),
              const SizedBox(height: 10),
              PaymentCalendar(loan: loan),
              if (loan.hasMissedDays) ...[
                const SizedBox(height: 10),
                _MissedNotice(
                  loan: loan,
                  onTap: () => _openMissedPayments(context),
                ),
              ],
              const SizedBox(height: 10),
              _HowItWorks(dailyPayment: formatUsd(loan.dailyPayment)),
            ],
          ),
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 22),
            child: PrimaryButton(
              label: l10n.myLoanDone,
              onPressed: () => Navigator.of(context).pop(),
            ),
          ),
        ),
      ),
    );
  }
}

/// The dark green card with the amount paid so far.
class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.loan});

  final MyLoan loan;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    const smallText = TextStyle(fontSize: 13, color: AppColors.mint);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.loanCard,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.myLoanPerDay(
              l10n.myLoanVehicle(loan.vehicle.name, loan.vehicle.type.name),
              formatUsd(loan.dailyPayment),
            ),
            style: smallText,
          ),
          const SizedBox(height: 2),
          Text(
            l10n.myLoanPaid(formatUsd(loan.amountPaid)),
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            l10n.myLoanProgress(
              loan.paidDays.length,
              formatUsd(loan.amountLeft),
              loan.monthsLeft,
            ),
            style: smallText,
          ),
        ],
      ),
    );
  }
}

/// The red box that opens M.13.
class _MissedNotice extends StatelessWidget {
  const _MissedNotice({required this.loan, required this.onTap});

  final MyLoan loan;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final borderRadius = BorderRadius.circular(12);

    return Material(
      color: AppColors.missedBackground,
      borderRadius: borderRadius,
      child: InkWell(
        onTap: onTap,
        borderRadius: borderRadius,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.myLoanYouMissed(
                  loan.missedDays.length,
                  formatPaymentRange(loan.missedDays, l10n),
                ),
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.missedText,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                l10n.myLoanSeeCatchUp(formatUsd(loan.amountToCatchUp)),
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.missedText,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HowItWorks extends StatelessWidget {
  const _HowItWorks({required this.dailyPayment});

  final String dailyPayment;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.myLoanHowTitle,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.text,
          ),
        ),
        for (final line in [
          l10n.myLoanHowDaily(dailyPayment),
          l10n.myLoanHowGrey,
          l10n.myLoanHowMissed(dailyPayment),
        ])
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              '• $line',
              style: const TextStyle(fontSize: 12, color: AppColors.mutedText),
            ),
          ),
      ],
    );
  }
}
