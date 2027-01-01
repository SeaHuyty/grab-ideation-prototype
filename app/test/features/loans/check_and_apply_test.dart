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
import 'package:grab_driver/features/loans/presentation/screens/application_sent_screen.dart';
import 'package:grab_driver/features/loans/presentation/screens/check_and_apply_loader.dart';
import 'package:grab_driver/features/loans/presentation/screens/check_and_apply_screen.dart';
import 'package:grab_driver/shared/ui/consent_checkbox.dart';
import 'package:grab_driver/l10n/app_localizations.dart';

const _wego = Vehicle(
  id: 'wego',
  name: 'WEGO',
  brand: 'WEGO',
  type: VehicleType.tukTuk,
  price: 3900,
  imageAsset: 'assets/images/vehicles/wego.png',
);

const _plan = LoanPlan(
  depositPercent: 20,
  dailyEarnings: 22,
  dailyPayment: 3,
  termMonths: 36,
);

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
  @override
  Future<LoanApplicationResult> fetchApplicationResult({
    required Vehicle vehicle,
    required PaymentPlan plan,
  }) async => ApplicationApproved(await fetchLoanApproval(vehicle: vehicle));

  int calls = 0;

  @override
  Future<DailyLoanOffer> fetchDailyLoanOffer({required String vehicleId}) =>
      throw UnimplementedError();

  @override
  Future<LoanComparison> fetchLoanComparison({required String vehicleId}) =>
      throw UnimplementedError();

  @override
  Future<DriverProfile> fetchDriverProfile() async {
    calls++;
    if (calls == 1) throw Exception('offline');
    return const MockLoanRepository().fetchDriverProfile();
  }

  @override
  Future<LoanApplication> sendApplication({
    required Vehicle vehicle,
    required PaymentPlan plan,
  }) => throw UnimplementedError();

  @override
  Future<LoanApproval> fetchLoanApproval({required Vehicle vehicle}) =>
      throw UnimplementedError();

  @override
  Future<LoanPartner> fetchLoanPartner({required String name}) =>
      throw UnimplementedError();
}

void main() {
  const loader = CheckAndApplyLoader(
    repository: MockLoanRepository(),
    vehicle: _wego,
    plan: _plan,
  );

  testWidgets('shows the details and plan in English', (tester) async {
    _setPhoneSize(tester, const Size(375, 812));
    await tester.pumpWidget(_app(loader));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.pumpAndSettle();

    for (final text in [
      'Auto-loan',
      'Check and apply',
      'Already filled in from your Grab record',
      'Your details',
      'From Grab',
      'Name',
      'Sok Dara',
      'Phone',
      '012 345 678',
      'Driving with Grab',
      '2 yrs 4 mo',
      'Rating',
      '4.9 / 5',
      'Avg. earnings',
      r'$22 / day',
      'Your plan',
      'WEGO · daily auto-loan',
      r'$3 / day · from Grab earnings · 36 months',
      'I agree that Grab can send these details to WEGO',
      'Apply',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
  });

  testWidgets('shows the details and plan in Khmer', (tester) async {
    _setPhoneSize(tester, const Size(375, 812));
    await tester.pumpWidget(_app(loader, language: 'km'));
    await tester.pumpAndSettle();

    for (final text in [
      'បង់រំលោះ',
      'ពិនិត្យ ហើយដាក់ពាក្យ',
      'យើងបំពេញឲ្យរួចហើយ ពីប្រវត្តិ Grab របស់អ្នក',
      'ព័ត៌មានរបស់អ្នក',
      'ពី Grab',
      'ឈ្មោះ',
      'សុខ ដារ៉ា',
      'លេខទូរស័ព្ទ',
      '012 345 678',
      'បើកជាមួយ Grab',
      '2 ឆ្នាំ 4 ខែ',
      'ពិន្ទុ',
      '4.9 / 5',
      'ចំណូលជាមធ្យម',
      r'$22 / ថ្ងៃ',
      'ជម្រើសរបស់អ្នក',
      'WEGO · បង់រំលោះប្រចាំថ្ងៃ',
      r'$3 / ថ្ងៃ · កាត់ពីចំណូល Grab · 36 ខែ',
      'ខ្ញុំយល់ព្រមឲ្យ Grab ផ្ញើព័ត៌មាននេះទៅ WEGO',
      'ដាក់ពាក្យ',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
  });

  testWidgets('shows any driver, vehicle and plan it is given', (tester) async {
    await tester.pumpWidget(
      _app(
        const CheckAndApplyScreen(
          repository: MockLoanRepository(),
          profile: DriverProfile(
            name: 'Chan Lina',
            khmerName: 'ចាន់ លីណា',
            phone: '098 765 432',
            yearsDriving: 1,
            monthsDriving: 0,
            rating: 5,
          ),
          vehicle: Vehicle(
            id: 'volt',
            name: 'Volt',
            brand: 'Volt',
            type: VehicleType.tukTuk,
            price: 5000,
            imageAsset: 'missing',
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

    for (final text in [
      'Chan Lina',
      '1 yr 0 mo',
      '5.0 / 5',
      r'$25 / day',
      'Volt · daily auto-loan',
      r'$4.50 / day · from Grab earnings · 24 months',
      'I agree that Grab can send these details to Volt',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
  });

  testWidgets('Apply is disabled until the consent is ticked', (tester) async {
    _setPhoneSize(tester, const Size(375, 812));
    await tester.pumpWidget(_app(loader));
    await tester.pumpAndSettle();

    bool canApply() =>
        tester.widget<FilledButton>(find.byType(FilledButton)).enabled;
    expect(canApply(), isFalse);
    expect(find.byIcon(Icons.check_rounded), findsNothing);

    await tester.tap(find.text('Apply'));
    await tester.pumpAndSettle();
    expect(find.byType(ApplicationSentScreen), findsNothing);

    // Tapping the text ticks it.
    await tester.tap(find.textContaining('I agree'));
    await tester.pumpAndSettle();
    expect(canApply(), isTrue);

    // Tapping the box unticks it again.
    await tester.tap(find.byIcon(Icons.check_rounded));
    await tester.pumpAndSettle();
    expect(canApply(), isFalse);
  });

  testWidgets('Apply opens the next step', (tester) async {
    await tester.pumpWidget(_app(loader));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(ConsentCheckbox));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Apply'));
    await tester.pumpAndSettle();

    expect(find.byType(ApplicationSentScreen), findsOneWidget);
  });

  testWidgets('can retry after a failed load', (tester) async {
    await tester.pumpWidget(
      _app(
        CheckAndApplyLoader(
          repository: _FailsOnceRepository(),
          vehicle: _wego,
          plan: _plan,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Could not load the loan'), findsOneWidget);

    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();

    expect(find.byType(CheckAndApplyScreen), findsOneWidget);
  });

  for (final language in ['en', 'km']) {
    for (final textScale in [1.3, 2.0]) {
      testWidgets('fits a small phone at ${textScale}x ($language)', (
        tester,
      ) async {
        _setPhoneSize(tester, const Size(320, 568));
        await tester.pumpWidget(
          _app(loader, language: language, textScale: textScale),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        // The consent can still be reached by scrolling.
        final consent = find.byType(ConsentCheckbox);
        await tester.ensureVisible(consent);
        await tester.pumpAndSettle();
        await tester.tap(consent);
        await tester.pumpAndSettle();
        expect(find.byIcon(Icons.check_rounded), findsOneWidget);
      });
    }
  }
}
