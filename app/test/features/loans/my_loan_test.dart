import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grab_driver/core/locale/locale_controller.dart';
import 'package:grab_driver/features/home/data/repository/home_repository.dart';
import 'package:grab_driver/features/home/presentation/screens/home_loader.dart';
import 'package:grab_driver/features/home/presentation/screens/home_screen.dart';
import 'package:grab_driver/features/home/presentation/widgets/switch_and_save_card.dart';
import 'package:grab_driver/features/loans/data/models/my_loan.dart';
import 'package:grab_driver/features/loans/data/repository/mock_loan_repository.dart';
import 'package:grab_driver/features/loans/data/repository/mock_my_loan_repository.dart';
import 'package:grab_driver/features/loans/presentation/screens/missed_payments_screen.dart';
import 'package:grab_driver/features/loans/presentation/screens/my_loan_screen.dart';
import 'package:grab_driver/features/loans/presentation/widgets/my_loan_card.dart';
import 'package:grab_driver/features/loans/presentation/widgets/payment_date_format.dart';
import 'package:grab_driver/features/switch_save/data/repository/switch_save_repository.dart';
import 'package:grab_driver/features/test_drive/data/repository/mock_test_drive_repository.dart';
import 'package:grab_driver/features/vehicles/data/repository/mock_vehicle_repository.dart';
import 'package:grab_driver/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<MyLoan> _sampleLoan() async =>
    (await const MockMyLoanRepository(hasLoan: true).fetchMyLoan())!;

/// The sample loan with other missed days.
Future<MyLoan> _loanWithMissedDays(List<DateTime> missedDays) async {
  final loan = await _sampleLoan();
  return MyLoan(
    vehicle: loan.vehicle,
    dailyPayment: loan.dailyPayment,
    totalAmount: loan.totalAmount,
    today: loan.today,
    paidDays: loan.paidDays,
    missedDays: missedDays,
  );
}

Widget _app(Widget home) {
  final localeController = LocaleController();
  return LocaleScope(
    controller: localeController,
    child: ValueListenableBuilder<Locale>(
      valueListenable: localeController,
      builder: (context, locale, _) => MaterialApp(
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: home,
      ),
    ),
  );
}

Widget _home({required bool hasLoan}) => HomeLoader(
  repository: const MockHomeRepository(),
  switchSaveRepository: const MockSwitchSaveRepository(),
  loanRepository: const MockLoanRepository(),
  vehicleRepository: const MockVehicleRepository(),
  testDriveRepository: const MockTestDriveRepository(),
  myLoanRepository: MockMyLoanRepository(hasLoan: hasLoan),
  map: const ColoredBox(color: Colors.grey),
);

Future<void> _open(
  WidgetTester tester,
  Widget home, {
  Size size = const Size(375, 812),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(_app(home));
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void _expectTexts(List<String> texts) {
  for (final text in texts) {
    expect(find.text(text), findsWidgets, reason: text);
  }
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('the amounts come from the paid and missed days', () async {
    final loan = await _sampleLoan();

    expect(loan.amountPaid, 27);
    expect(loan.amountLeft, 3258);
    expect(loan.amountToCatchUp, 6);
    expect(loan.monthsLeft, 35);
  });

  testWidgets('without a loan, home still shows Switch & Save', (tester) async {
    await _open(tester, _home(hasLoan: false));

    expect(find.byType(SwitchAndSaveCard), findsOneWidget);
    expect(find.byType(MyLoanCard), findsNothing);
  });

  testWidgets('from home to the missed payments and back', (tester) async {
    await _open(tester, _home(hasLoan: true));
    expect(find.byType(SwitchAndSaveCard), findsNothing);
    _expectTexts([
      'My loan · WEGO tuk-tuk',
      '2 days missed',
      r'$6 to catch up · no fine',
      r'Paid $27 · $3,258 left · $3 a day from earnings',
    ]);

    await _tap(tester, find.text('See payment days'));
    _expectTexts([
      r'WEGO tuk-tuk · $3 a day',
      r'Paid $27',
      r'9 days paid · $3,258 left · about 35 months',
      'December 2026',
      'You missed 2 days (27–28 Dec)',
    ]);

    await _tap(tester, find.textContaining('See how it works'));
    _expectTexts([
      '2 days missed',
      r'$6 to catch up · 27 and 28 Dec',
      'Today · 29 Dec',
      '30 Dec',
      r'$3 + $3 catch-up = $6',
      '31 Dec',
      r'$3 · back on track',
      r'No fine. We never take more than $6 a day.',
    ]);

    await _tap(tester, find.text('Call Grab support'));
    expect(find.text('Coming soon'), findsOneWidget);

    await _tap(tester, find.byTooltip('Back'));
    // With a day to pay, My loan offers Pay instead of Done.
    expect(find.text(r'Pay $6'), findsOneWidget);
    await _tap(tester, find.byTooltip('Back'));
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('switching to Khmer translates all three screens', (
    tester,
  ) async {
    await _open(tester, _home(hasLoan: true));
    await _tap(tester, find.text('ខ្មែរ'));
    _expectTexts([
      'កម្ចីរបស់ខ្ញុំ · រ៉ឺម៉ក WEGO',
      'ខកខាន 2 ថ្ងៃ',
      r'ត្រូវបង់ $6 · គ្មានពិន័យ',
      r'បានបង់ $27 · នៅសល់ $3,258 · $3 ក្នុងមួយថ្ងៃ',
    ]);

    await _tap(tester, find.text('មើលថ្ងៃបង់'));
    _expectTexts([
      r'រ៉ឺម៉ក WEGO · $3 ក្នុងមួយថ្ងៃ',
      r'បានបង់ 9 ថ្ងៃ · នៅសល់ $3,258 · ប្រហែល 35 ខែ',
      'ធ្នូ 2026',
      'អ្នកខកខាន 2 ថ្ងៃ (27–28 ធ្នូ)',
      r'បង់ $6',
    ]);

    await _tap(tester, find.textContaining('មើលរបៀប'));
    _expectTexts([
      r'ត្រូវបង់ $6 · ថ្ងៃ 27 និង 28 ធ្នូ',
      'ថ្ងៃនេះ · 29 ធ្នូ',
      r'$3 + $3 បង់បន្ថែម = $6',
      r'$3 · ត្រឡប់មកធម្មតាវិញ',
      'ទូរស័ព្ទទៅ Grab',
    ]);
  });

  testWidgets('no red box when no day is missed', (tester) async {
    await _open(tester, MyLoanScreen(loan: await _loanWithMissedDays([])));

    expect(find.textContaining('You missed'), findsNothing);
    expect(find.text('How daily payments work'), findsOneWidget);
  });

  testWidgets('missed days read well across months and with gaps', (
    tester,
  ) async {
    await _open(tester, const SizedBox());
    final l10n = AppLocalizations.of(tester.element(find.byType(SizedBox)));
    final newYear = [DateTime(2026, 12, 31), DateTime(2027)];
    final withGap = [
      DateTime(2026, 12, 20),
      DateTime(2026, 12, 22),
      DateTime(2026, 12, 28),
    ];

    expect(formatPaymentRange(newYear, l10n), '31 Dec – 1 Jan');
    expect(formatPaymentDays(newYear, l10n), '31 Dec and 1 Jan');
    expect(formatPaymentRange(withGap, l10n), '20, 22 and 28 Dec');
    expect(formatPaymentRange([DateTime(2026, 12, 28)], l10n), '28 Dec');
  });

  testWidgets('all screens fit a small phone with large text', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final loan = await _sampleLoan();

    for (final screen in [
      _home(hasLoan: true),
      MyLoanScreen(loan: loan),
      MissedPaymentsScreen(loan: loan),
    ]) {
      await _open(tester, screen, size: const Size(320, 568));
      expect(tester.takeException(), isNull);
    }
  });
}
