// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get dailyLoanTitle => 'Daily auto-loan';

  @override
  String dailyLoanHeadline(String vehicle) {
    return '$vehicle can be yours';
  }

  @override
  String get dailyLoanListen => 'Listen';

  @override
  String get dailyLoanPrice => 'Price';

  @override
  String dailyLoanDeposit(int percent) {
    return 'Deposit $percent%';
  }

  @override
  String get dailyLoanPayToday => 'You pay today';

  @override
  String dailyLoanEarnings(String amount) {
    return 'Your daily earnings · $amount';
  }

  @override
  String get dailyLoanThenPay => 'Then pay every day';

  @override
  String dailyLoanPerDay(String amount) {
    return '$amount / day';
  }

  @override
  String dailyLoanTerms(String vehicle, int months) {
    return 'Taken from Grab earnings · Grab pays $vehicle monthly · $months months';
  }

  @override
  String get dailyLoanContinue => 'Continue';

  @override
  String get dailyLoanLoadError => 'Could not load the loan';

  @override
  String get dailyLoanRetry => 'Try again';

  @override
  String get dailyLoanNextPlaceholder => 'Coming soon';
}
