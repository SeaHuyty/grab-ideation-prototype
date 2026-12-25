import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grab_driver/features/loans/data/models/daily_loan_offer.dart';
import 'package:grab_driver/features/loans/data/models/driver_profile.dart';
import 'package:grab_driver/features/loans/data/models/loan_application.dart';
import 'package:grab_driver/features/loans/data/models/loan_approval.dart';
import 'package:grab_driver/features/loans/data/models/loan_comparison.dart';
import 'package:grab_driver/features/loans/data/models/loan_partner.dart';
import 'package:grab_driver/features/loans/data/models/loan_plan.dart';
import 'package:grab_driver/features/loans/data/models/vehicle.dart';
import 'package:grab_driver/features/loans/data/repository/loan_repository.dart';
import 'package:grab_driver/features/loans/data/repository/mock_loan_repository.dart';
import 'package:grab_driver/features/loans/presentation/screens/check_and_apply_screen.dart';
import 'package:grab_driver/features/loans/presentation/screens/daily_auto_loan_loader.dart';
import 'package:grab_driver/features/loans/presentation/screens/daily_auto_loan_screen.dart';
import 'package:grab_driver/l10n/app_localizations.dart';
import 'package:grab_driver/main.dart';

Widget _app(Widget home, {String language = 'en', double textScale = 1}) {
  return MaterialApp(
    locale: Locale(language),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(
        context,
      ).copyWith(textScaler: TextScaler.linear(textScale)),
      child: child!,
    ),
    home: home,
  );
}

void _setPhoneSize(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

class _FailsOnceRepository implements LoanRepository {
  int calls = 0;

  @override
  Future<DailyLoanOffer> fetchDailyLoanOffer({
    required String vehicleId,
  }) async {
    calls++;
    if (calls == 1) throw Exception('offline');
    return const MockLoanRepository().fetchDailyLoanOffer(vehicleId: vehicleId);
  }

  @override
  Future<LoanComparison> fetchLoanComparison({required String vehicleId}) =>
      throw UnimplementedError();

  @override
  Future<DriverProfile> fetchDriverProfile() => throw UnimplementedError();

  @override
  Future<LoanApplication> sendApplication({
    required Vehicle vehicle,
    required LoanPlan plan,
  }) => throw UnimplementedError();

  @override
  Future<LoanApproval> fetchLoanApproval({required Vehicle vehicle}) =>
      throw UnimplementedError();

  @override
  Future<LoanPartner> fetchLoanPartner({required String name}) =>
      throw UnimplementedError();
}

void main() {
  const loader = DailyAutoLoanLoader(
    repository: MockLoanRepository(),
    vehicleId: 'wego',
  );

  testWidgets('the app opens on the daily auto-loan screen', (tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    expect(find.byType(DailyAutoLoanScreen), findsOneWidget);
  });

  testWidgets('shows the WEGO loan in English', (tester) async {
    _setPhoneSize(tester, const Size(375, 812));
    await tester.pumpWidget(_app(loader));
    await tester.pumpAndSettle();

    for (final text in [
      'Daily auto-loan',
      'WEGO can be yours',
      'Listen',
      'Price',
      r'$3,900',
      'Deposit 20%',
      'You pay today',
      r'Your daily earnings · $22',
      'Then pay every day',
      r'$3 / day',
      'Taken from Grab earnings · Grab pays WEGO monthly · 36 months',
      'Continue',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
    expect(find.text(r'$780'), findsNWidgets(2));
  });

  testWidgets('shows the WEGO loan in Khmer', (tester) async {
    _setPhoneSize(tester, const Size(375, 812));
    await tester.pumpWidget(_app(loader, language: 'km'));
    await tester.pumpAndSettle();

    for (final text in [
      'បង់រំលោះ ជាប្រចាំថ្ងៃ',
      'WEGO អាចជារបស់អ្នក',
      'ស្ដាប់',
      'តម្លៃ',
      r'$3,900',
      'ប្រាក់កក់ 20%',
      'អ្នកបង់ថ្ងៃនេះ',
      r'ចំណូលប្រចាំថ្ងៃរបស់អ្នក · $22',
      'បន្ទាប់មក បង់រាល់ថ្ងៃ',
      r'$3 / ថ្ងៃ',
      'កាត់ពីចំណូល Grab ដោយស្វ័យប្រវត្តិ · Grab បង់ឲ្យ WEGO ប្រចាំខែ · 36 ខែ',
      'បន្ត',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
  });

  testWidgets('shows any vehicle and plan it is given', (tester) async {
    await tester.pumpWidget(
      _app(
        const DailyAutoLoanScreen(
          repository: MockLoanRepository(),
          vehicle: Vehicle(
            id: 'volt',
            name: 'Volt',
            brand: 'Volt',
            type: VehicleType.tukTuk,
            price: 5000,
            imageAsset: 'assets/images/vehicles/missing.png',
          ),
          plan: LoanPlan(
            depositPercent: 10,
            dailyEarnings: 25,
            dailyPayment: 4.5,
            termMonths: 24,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Volt can be yours'), findsOneWidget);
    expect(find.text(r'$5,000'), findsOneWidget);
    expect(find.text('Deposit 10%'), findsOneWidget);
    expect(find.text(r'$500'), findsNWidgets(2));
    expect(find.text(r'$4.50 / day'), findsOneWidget);
    expect(find.textContaining('Grab pays Volt monthly'), findsOneWidget);
    expect(find.byIcon(Icons.electric_rickshaw), findsOneWidget);
  });

  testWidgets('Continue opens the check and apply screen', (tester) async {
    await tester.pumpWidget(_app(loader));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(find.byType(CheckAndApplyScreen), findsOneWidget);
    expect(find.text('WEGO · daily auto-loan'), findsOneWidget);
    expect(find.text(r'$22 / day'), findsOneWidget);
  });

  testWidgets('can retry after a failed load', (tester) async {
    await tester.pumpWidget(
      _app(
        DailyAutoLoanLoader(
          repository: _FailsOnceRepository(),
          vehicleId: 'wego',
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Could not load the loan'), findsOneWidget);

    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();

    expect(find.byType(DailyAutoLoanScreen), findsOneWidget);
  });

  for (final language in ['en', 'km']) {
    testWidgets('fits a small phone with large text ($language)', (
      tester,
    ) async {
      _setPhoneSize(tester, const Size(320, 568));
      await tester.pumpWidget(_app(loader, language: language, textScale: 1.3));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });
  }
}
