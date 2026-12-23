// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Khmer Central Khmer (`km`).
class AppLocalizationsKm extends AppLocalizations {
  AppLocalizationsKm([String locale = 'km']) : super(locale);

  @override
  String get dailyLoanTitle => 'បង់រំលោះ ជាប្រចាំថ្ងៃ';

  @override
  String dailyLoanHeadline(String vehicle) {
    return '$vehicle អាចជារបស់អ្នក';
  }

  @override
  String get dailyLoanListen => 'ស្ដាប់';

  @override
  String get dailyLoanPrice => 'តម្លៃ';

  @override
  String dailyLoanDeposit(int percent) {
    return 'ប្រាក់កក់ $percent%';
  }

  @override
  String get dailyLoanPayToday => 'អ្នកបង់ថ្ងៃនេះ';

  @override
  String dailyLoanEarnings(String amount) {
    return 'ចំណូលប្រចាំថ្ងៃរបស់អ្នក · $amount';
  }

  @override
  String get dailyLoanThenPay => 'បន្ទាប់មក បង់រាល់ថ្ងៃ';

  @override
  String dailyLoanPerDay(String amount) {
    return '$amount / ថ្ងៃ';
  }

  @override
  String dailyLoanTerms(String vehicle, int months) {
    return 'កាត់ពីចំណូល Grab ដោយស្វ័យប្រវត្តិ · Grab បង់ឲ្យ $vehicle ប្រចាំខែ · $months ខែ';
  }

  @override
  String get dailyLoanContinue => 'បន្ត';

  @override
  String get dailyLoanLoadError => 'មិនអាចផ្ទុកព័ត៌មានកម្ចីបានទេ';

  @override
  String get dailyLoanRetry => 'ព្យាយាមម្តងទៀត';

  @override
  String get dailyLoanNextPlaceholder => 'នឹងមកដល់ឆាប់ៗ';
}
