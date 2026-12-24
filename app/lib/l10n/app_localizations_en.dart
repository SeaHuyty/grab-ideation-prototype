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

  @override
  String get compareLoanTitle => 'Auto-loan';

  @override
  String get compareLoanHeadline => 'What you need to pay';

  @override
  String compareLoanVehicle(String vehicle, String price) {
    return '$vehicle · $price';
  }

  @override
  String compareLoanBrandTitle(String brand) {
    return '$brand offer';
  }

  @override
  String get compareLoanBrandTag => 'Brand';

  @override
  String compareLoanBankTitle(String bank) {
    return '$bank Bank';
  }

  @override
  String get compareLoanLowestTag => 'Lowest bank rate';

  @override
  String get compareLoanPayUpfront => 'Pay upfront';

  @override
  String get compareLoanAutoLoan => 'Auto-loan';

  @override
  String get compareLoanBank => 'Bank';

  @override
  String get compareLoanInterest => 'Interest';

  @override
  String compareLoanInterestPerYear(String percent) {
    return '$percent% / year';
  }

  @override
  String get compareLoanMonthly => 'Monthly';

  @override
  String compareLoanMonthlyTerms(String amount, int years) {
    String _temp0 = intl.Intl.pluralLogic(
      years,
      locale: localeName,
      other: '$years years',
      one: '1 year',
    );
    return '$amount / month · $_temp0';
  }

  @override
  String get compareLoanBadCbc => 'Bad CBC';

  @override
  String get compareLoanAccepted => 'Accepted';

  @override
  String get compareLoanNotAccepted => 'Not accepted';

  @override
  String compareLoanApply(String name) {
    return 'Apply · $name';
  }

  @override
  String get compareLoanLoadError => 'Could not load the loan offers';

  @override
  String get compareLoanRetry => 'Try again';

  @override
  String get compareLoanNextPlaceholder => 'Coming soon';
}
