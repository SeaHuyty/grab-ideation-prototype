import 'package:flutter/material.dart';

import 'package:grab_driver/core/theme/app_theme.dart' show AppTheme;
import 'package:grab_driver/shared/format/money_format.dart';
import 'package:grab_driver/shared/ui/app_colors.dart';
import 'package:grab_driver/shared/ui/primary_button.dart';
import 'package:grab_driver/shared/ui/simple_app_bar.dart';

import '../../../../l10n/app_localizations.dart';
import '../../data/models/my_loan.dart';
import '../../data/repository/my_loan_repository.dart';
import '../widgets/payment_calendar.dart';
import '../widgets/payment_date_format.dart';
import 'missed_payments_screen.dart';

/// M.12: what the driver has paid, and which days were missed. The driver
/// pays here (simulated, from earnings).
class MyLoanScreen extends StatefulWidget {
  const MyLoanScreen({
    super.key,
    required this.loan,
    this.repository,
    this.onPaid,
  });

  final MyLoan loan;

  /// Pays the loan. Without it, the screen only shows the loan.
  final MyLoanRepository? repository;

  /// Told the loan after each payment, so home can show it too.
  final ValueChanged<MyLoan>? onPaid;

  @override
  State<MyLoanScreen> createState() => _MyLoanScreenState();
}

class _MyLoanScreenState extends State<MyLoanScreen> {
  late MyLoan _loan = widget.loan;
  bool _paying = false;

  void _openMissedPayments() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MissedPaymentsScreen(loan: _loan),
      ),
    );
  }

  void _say(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _pay(MyLoanRepository repository) async {
    final l10n = AppLocalizations.of(context);
    final amount = formatUsd(_loan.payNowAmount);
    setState(() => _paying = true);
    try {
      final loan = await repository.pay();
      if (!mounted) return;
      setState(() {
        _loan = loan;
        _paying = false;
      });
      widget.onPaid?.call(loan);
      _say(l10n.myLoanPaidMessage(amount));
    } on NothingToPayException {
      if (!mounted) return;
      setState(() => _paying = false);
      _say(l10n.myLoanNothingToPay);
    } on Exception {
      if (!mounted) return;
      setState(() => _paying = false);
      _say(l10n.myLoanPayError);
    }
  }

  Future<void> _setAutoPay(MyLoanRepository repository, bool on) async {
    final l10n = AppLocalizations.of(context);
    setState(() => _paying = true);
    try {
      final loan = await repository.setAutoPay(on);
      if (!mounted) return;
      setState(() {
        _loan = loan;
        _paying = false;
      });
      widget.onPaid?.call(loan);
    } on Exception {
      if (!mounted) return;
      setState(() => _paying = false);
      _say(l10n.myLoanAutoPayError);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final loan = _loan;
    final repository = widget.repository;
    final canPay = repository != null && loan.payNowAmount > 0;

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
              if (_PlanNotice.hasNotice(loan)) ...[
                const SizedBox(height: 10),
                _PlanNotice(loan: loan),
              ],
              if (repository != null) ...[
                const SizedBox(height: 10),
                _AutoPayCard(
                  loan: loan,
                  busy: _paying,
                  onChanged: (on) => _setAutoPay(repository, on),
                ),
              ],
              const SizedBox(height: 10),
              PaymentCalendar(loan: loan),
              if (loan.hasMissedDays) ...[
                const SizedBox(height: 10),
                _MissedNotice(loan: loan, onTap: _openMissedPayments),
              ],
              const SizedBox(height: 10),
              _HowItWorks(dailyPayment: formatUsd(loan.dailyPayment)),
            ],
          ),
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (canPay) ...[
                  Text(
                    l10n.myLoanPayNote,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.mutedText,
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
                PrimaryButton(
                  label: canPay
                      ? l10n.myLoanPayNow(formatUsd(loan.payNowAmount))
                      : l10n.myLoanDone,
                  onPressed: _paying
                      ? null
                      : canPay
                      ? () => _pay(repository)
                      : () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// What Grab staff agreed with the driver, or their latest reminder.
class _PlanNotice extends StatelessWidget {
  const _PlanNotice({required this.loan});

  final MyLoan loan;

  /// A plan, or a reminder about days still missed.
  static bool hasNotice(MyLoan loan) =>
      loan.plan != null || (loan.hasMissedDays && loan.lastReminderOn != null);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final languageCode = Localizations.localeOf(context).languageCode;
    String day(DateTime date) => formatPaymentDay(date, languageCode);
    final plan = loan.plan;

    final (icon, color, background, text) = switch (plan) {
      LoanPlanNotice(kind: LoanPlanKind.pause) => (
        Icons.pause_circle_outline_rounded,
        AppColors.darkGreen,
        AppColors.tagBackground,
        l10n.myLoanPlanPause(day(plan.endsOn), plan.reason?.name ?? ''),
      ),
      LoanPlanNotice(kind: LoanPlanKind.catchUp) => (
        Icons.trending_up_rounded,
        AppColors.darkGreen,
        AppColors.tagBackground,
        l10n.myLoanPlanCatchUp(
          formatUsd(loan.maxDailyPayment),
          day(plan.endsOn),
        ),
      ),
      null => (
        Icons.notifications_none_rounded,
        AppColors.orange,
        AppColors.offerNotice,
        l10n.myLoanReminder(day(loan.lastReminderOn!)),
      ),
    };

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 14, color: AppColors.text),
            ),
          ),
        ],
      ),
    );
  }
}

/// Switches between auto-pay from earnings and paying in the app.
class _AutoPayCard extends StatelessWidget {
  const _AutoPayCard({
    required this.loan,
    required this.busy,
    required this.onChanged,
  });

  final MyLoan loan;
  final bool busy;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: SwitchListTile(
        value: loan.autoPay,
        onChanged: busy ? null : onChanged,
        activeThumbColor: Colors.white,
        activeTrackColor: AppColors.green,
        title: Text(
          l10n.myLoanAutoPay,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: AppColors.text,
          ),
        ),
        subtitle: Text(
          loan.autoPay
              ? l10n.myLoanAutoPayOn(formatUsd(loan.dailyPayment))
              : l10n.myLoanAutoPayOff,
          style: const TextStyle(fontSize: 13, color: AppColors.mutedText),
        ),
      ),
    );
  }
}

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
