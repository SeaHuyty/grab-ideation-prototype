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
import 'package:grab_driver/features/loans/presentation/screens/application_approved_loader.dart';
import 'package:grab_driver/features/loans/presentation/screens/application_approved_screen.dart';
import 'package:grab_driver/features/loans/presentation/screens/application_sent_screen.dart';
import 'package:grab_driver/features/loans/presentation/screens/check_and_apply_loader.dart';
import 'package:grab_driver/features/loans/presentation/screens/check_and_apply_screen.dart';
import 'package:grab_driver/features/loans/presentation/screens/daily_auto_loan_loader.dart';
import 'package:grab_driver/features/loans/presentation/screens/daily_auto_loan_screen.dart';
import 'package:grab_driver/features/loans/presentation/screens/what_to_bring_screen.dart';
import 'package:grab_driver/shared/ui/consent_checkbox.dart';
import 'package:grab_driver/shared/ui/listen_button.dart';
import 'package:grab_driver/features/loans/presentation/widgets/pickup_card.dart';
import 'package:grab_driver/features/loans/presentation/widgets/pickup_date_format.dart';
import 'package:grab_driver/l10n/app_localizations.dart';
import 'package:grab_driver/shared/ui/back_button.dart';

const _plan = LoanPlan(
  depositPercent: 20,
  dailyEarnings: 22,
  dailyPayment: 3,
  termMonths: 36,
);

Vehicle _vehicle({
  String name = 'WEGO',
  VehicleType type = VehicleType.tukTuk,
}) {
  return Vehicle(
    id: 'test',
    name: name,
    brand: name,
    type: type,
    price: 3900,
    imageAsset: 'missing',
  );
}

/// A mock whose pickup date is Thu 31 Dec 2026.
final _repository = MockLoanRepository(now: () => DateTime(2026, 12, 28, 9));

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

Widget _loader({
  LoanRepository? repository,
  Vehicle? vehicle,
  LoanPlan plan = _plan,
}) {
  return ApplicationApprovedLoader(
    repository: repository ?? _repository,
    vehicle: vehicle ?? _vehicle(),
    plan: plan,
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
  Future<DriverProfile> fetchDriverProfile() => throw UnimplementedError();

  @override
  Future<LoanApplication> sendApplication({
    required Vehicle vehicle,
    required PaymentPlan plan,
  }) => throw UnimplementedError();

  @override
  Future<LoanApproval> fetchLoanApproval({required Vehicle vehicle}) async {
    calls++;
    if (calls == 1) throw Exception('offline');
    return _repository.fetchLoanApproval(vehicle: vehicle);
  }

  @override
  Future<LoanPartner> fetchLoanPartner({required String name}) =>
      throw UnimplementedError();
}

/// Goes from M.07 to M.09.
Future<void> _applyAndOpenApproval(WidgetTester tester) async {
  await tester.tap(find.byType(ConsentCheckbox));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Apply'));
  await tester.pumpAndSettle();
  expect(find.byType(ApplicationSentScreen), findsOneWidget);
  await tester.tap(find.text('OK'));
  await tester.pumpAndSettle();
  expect(find.byType(ApplicationApprovedScreen), findsOneWidget);
}

void _expectNoForm() {
  for (final type in [CheckAndApplyLoader, CheckAndApplyScreen]) {
    expect(find.byType(type, skipOffstage: false), findsNothing);
  }
}

void main() {
  const texts = {
    'en': [
      'Auto-loan',
      'Approved!',
      'WEGO electric tuk-tuk · daily auto-loan',
      'You pay every day',
      r'$3',
      'Auto-pay from Grab earnings, or pay in the app',
      'Pick up your tuk-tuk',
      'Thu 31 Dec · WEGO shop, Toul Kork',
      'What to bring',
    ],
    'km': [
      'បង់រំលោះ',
      'បានអនុម័ត!',
      'WEGO រ៉ឺម៉កអគ្គិសនី · បង់រំលោះប្រចាំថ្ងៃ',
      'បង់រាល់ថ្ងៃ',
      r'$3',
      'បង់ស្វ័យប្រវត្តិពីចំណូល Grab ឬបង់ក្នុងកម្មវិធី',
      'ទទួលរ៉ឺម៉ករបស់អ្នក',
      'ថ្ងៃព្រហស្បតិ៍ 31 ធ្នូ · ហាង WEGO ទួលគោក',
      'ឯកសារត្រូវយកមក',
    ],
  };
  for (final MapEntry(key: language, value: expected) in texts.entries) {
    testWidgets('shows the approval ($language)', (tester) async {
      _setPhoneSize(tester, const Size(375, 812));
      await tester.pumpWidget(_app(_loader(), language: language));
      await tester.pumpAndSettle();

      for (final text in expected) {
        expect(find.text(text), findsOneWidget, reason: text);
      }
      expect(find.byType(ListenButton), findsNothing);
    });
  }

  for (final (language, type, subtitle, pickup) in [
    (
      'en',
      VehicleType.motorbike,
      'Volt electric motorbike · daily auto-loan',
      'Pick up your motorbike',
    ),
    (
      'en',
      VehicleType.car,
      'Volt electric car · daily auto-loan',
      'Pick up your car',
    ),
    (
      'km',
      VehicleType.motorbike,
      'Volt ម៉ូតូអគ្គិសនី · បង់រំលោះប្រចាំថ្ងៃ',
      'ទទួលម៉ូតូរបស់អ្នក',
    ),
    (
      'km',
      VehicleType.car,
      'Volt រថយន្តអគ្គិសនី · បង់រំលោះប្រចាំថ្ងៃ',
      'ទទួលរថយន្តរបស់អ្នក',
    ),
  ]) {
    testWidgets('shows a ${type.name} and its plan ($language)', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          _loader(
            vehicle: _vehicle(name: 'Volt', type: type),
            plan: const LoanPlan(
              depositPercent: 10,
              dailyEarnings: 25,
              dailyPayment: 4.5,
              termMonths: 24,
            ),
          ),
          language: language,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text(subtitle), findsOneWidget);
      expect(find.text(pickup), findsOneWidget);
      expect(find.text(r'$4.50'), findsOneWidget);
      expect(find.textContaining('WEGO'), findsNothing);
    });
  }

  test(
    'the mock pickup is in 3 days, or on Monday if that is a Sunday',
    () async {
      var mondaysInstead = 0;
      for (var day = 0; day < 366; day++) {
        final today = DateTime(2026, 12, 1 + day, 23, 59);
        final approval = await MockLoanRepository(
          now: () => today,
        ).fetchLoanApproval(vehicle: _vehicle());

        final inThreeDays = DateTime(today.year, today.month, today.day + 3);
        final isSunday = inThreeDays.weekday == DateTime.sunday;
        expect(approval.pickupDate.weekday, isNot(DateTime.sunday));
        expect(
          approval.pickupDate,
          isSunday
              ? DateTime(today.year, today.month, today.day + 4)
              : inThreeDays,
        );
        if (isSunday) mondaysInstead++;
      }
      expect(mondaysInstead, greaterThan(50));
    },
  );

  testWidgets('shows a Monday pickup in Khmer', (tester) async {
    // Three days after this Thursday is a Sunday, so the pickup is on Monday.
    final repository = MockLoanRepository(now: () => DateTime(2026, 12, 24));
    await tester.pumpWidget(
      _app(_loader(repository: repository), language: 'km'),
    );
    await tester.pumpAndSettle();

    expect(find.text('ថ្ងៃចន្ទ 28 ធ្នូ · ហាង WEGO ទួលគោក'), findsOneWidget);
  });

  testWidgets('spells every day of the week in Khmer', (tester) async {
    // Loads the Khmer day and month names.
    await tester.pumpWidget(_app(const SizedBox(), language: 'km'));
    await tester.pumpAndSettle();

    expect(
      [
        for (var day = 21; day <= 27; day++)
          formatPickupDate(DateTime(2026, 12, day), 'km'),
      ],
      [
        'ចន្ទ 21 ធ្នូ',
        'អង្គារ 22 ធ្នូ',
        'ពុធ 23 ធ្នូ',
        'ព្រហស្បតិ៍ 24 ធ្នូ',
        'សុក្រ 25 ធ្នូ',
        'សៅរ៍ 26 ធ្នូ',
        'អាទិត្យ 27 ធ្នូ',
      ],
    );
  });

  testWidgets('shows a loader, then an error that can be retried', (
    tester,
  ) async {
    final repository = _FailsOnceRepository();
    await tester.pumpWidget(_app(_loader(repository: repository)));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pumpAndSettle();
    expect(find.text('Could not load the loan'), findsOneWidget);
    expect(find.byType(ApplicationApprovedScreen), findsNothing);

    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(repository.calls, 2);
    expect(find.byType(ApplicationApprovedScreen), findsOneWidget);
  });

  final waysBack = <String, Future<void> Function(WidgetTester)>{
    'back arrow': (tester) => tester.tap(find.byType(AppBackButton)),
    'phone back': (tester) => tester.binding.handlePopRoute(),
  };
  for (final MapEntry(key: name, value: goBack) in waysBack.entries) {
    testWidgets('$name on M.09 never shows M.07', (tester) async {
      _setPhoneSize(tester, const Size(375, 812));
      await tester.pumpWidget(
        _app(DailyAutoLoanLoader(repository: _repository, vehicleId: 'wego')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      await _applyAndOpenApproval(tester);
      _expectNoForm();

      await goBack(tester);
      await tester.pumpAndSettle();
      expect(find.byType(ApplicationSentScreen), findsOneWidget);
      _expectNoForm();

      await goBack(tester);
      await tester.pumpAndSettle();
      expect(find.byType(DailyAutoLoanScreen), findsOneWidget);
      _expectNoForm();
    });

    testWidgets('$name on M.09 never shows M.07 when the app starts there', (
      tester,
    ) async {
      _setPhoneSize(tester, const Size(375, 812));
      await tester.pumpWidget(
        _app(
          CheckAndApplyLoader(
            repository: _repository,
            vehicle: _vehicle(),
            plan: _plan,
          ),
        ),
      );
      await tester.pumpAndSettle();
      await _applyAndOpenApproval(tester);

      await goBack(tester);
      await tester.pumpAndSettle();
      expect(find.byType(ApplicationSentScreen), findsOneWidget);
      _expectNoForm();
    });
  }

  testWidgets('What to bring opens O.05V', (tester) async {
    await tester.pumpWidget(_app(_loader()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('What to bring'));
    await tester.pumpAndSettle();

    expect(find.byType(WhatToBringScreen), findsOneWidget);
  });

  for (final language in ['en', 'km']) {
    for (final textScale in [1.3, 2.0]) {
      testWidgets('fits a small phone at ${textScale}x ($language)', (
        tester,
      ) async {
        _setPhoneSize(tester, const Size(320, 568));
        await tester.pumpWidget(
          _app(_loader(), language: language, textScale: textScale),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.byType(FilledButton).hitTestable(), findsOneWidget);

        // The pickup card can still be reached by scrolling.
        await tester.ensureVisible(find.byType(PickupCard));
        await tester.pumpAndSettle();
        expect(find.byType(PickupCard).hitTestable(), findsOneWidget);
      });
    }
  }
}
