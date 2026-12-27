import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grab_driver/features/loans/data/models/vehicle.dart';
import 'package:grab_driver/features/loans/data/repository/mock_loan_repository.dart';
import 'package:grab_driver/features/switch_save/data/models/grab_account_info.dart';
import 'package:grab_driver/features/switch_save/data/models/savings_estimate.dart';
import 'package:grab_driver/features/switch_save/data/repository/switch_save_repository.dart';
import 'package:grab_driver/features/switch_save/presentation/screens/grab_consent_loader.dart';
import 'package:grab_driver/features/switch_save/presentation/screens/my_savings_loader.dart';
import 'package:grab_driver/features/switch_save/presentation/screens/my_savings_screen.dart';
import 'package:grab_driver/features/test_drive/data/repository/mock_test_drive_repository.dart';
import 'package:grab_driver/features/test_drive/presentation/screens/test_drive_events_screen.dart';
import 'package:grab_driver/features/vehicles/data/repository/mock_vehicle_repository.dart';
import 'package:grab_driver/features/vehicles/presentation/screens/vehicle_list_screen.dart';
import 'package:grab_driver/l10n/app_localizations.dart';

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

class _FailsOnceRepository implements SwitchSaveRepository {
  int calls = 0;

  @override
  Future<GrabAccountInfo> fetchGrabAccountInfo() async {
    calls++;
    if (calls == 1) throw Exception('offline');
    return const MockSwitchSaveRepository().fetchGrabAccountInfo();
  }

  @override
  Future<SavingsEstimate> fetchSavingsEstimate() =>
      const MockSwitchSaveRepository().fetchSavingsEstimate();
}

void main() {
  const consent = GrabConsentLoader(
    repository: MockSwitchSaveRepository(),
    loanRepository: MockLoanRepository(),
    vehicleRepository: MockVehicleRepository(),
    testDriveRepository: MockTestDriveRepository(),
  );
  const savings = MySavingsLoader(
    repository: MockSwitchSaveRepository(),
    loanRepository: MockLoanRepository(),
    vehicleRepository: MockVehicleRepository(),
    testDriveRepository: MockTestDriveRepository(),
  );

  group('SavingsEstimate', () {
    test('works out what the driver keeps and saves', () {
      const estimate = SavingsEstimate(
        vehicleType: VehicleType.tukTuk,
        kmPerDay: 90,
        earnedPerDay: 22,
        petrolPerDay: 6,
        chargingPerDay: 1.5,
      );

      expect(estimate.keepWithPetrol, 16);
      expect(estimate.keepWithEv, 20.5);
      expect(estimate.dailySaving, 4.5);
      expect(estimate.monthlySaving, 117);
    });
  });

  group('Sign in with Grab', () {
    testWidgets('shows the Grab info in English', (tester) async {
      _setPhoneSize(tester, const Size(375, 812));
      await tester.pumpWidget(_app(consent));
      await tester.pumpAndSettle();

      for (final text in [
        'Switch & Save',
        'Sign in with Grab',
        'Listen',
        'Allow Switch & Save to use your Grab info',
        'From your Grab account',
        'From Grab',
        'Sok Dara',
        'Bajaj RE · petrol tuk-tuk',
        '90 km / day',
        r'$6 / day',
        r'$22 / day',
        'We use this to',
        'Work out your savings',
        'Show EVs and loans for your tuk-tuk',
        'I allow Switch & Save to use my Grab info',
        'Allow',
      ]) {
        expect(find.text(text), findsOneWidget, reason: text);
      }
    });

    testWidgets('shows the Grab info in Khmer', (tester) async {
      _setPhoneSize(tester, const Size(375, 812));
      await tester.pumpWidget(_app(consent, language: 'km'));
      await tester.pumpAndSettle();

      for (final text in [
        'ចូលជាមួយ Grab',
        'សុខ ដារ៉ា',
        'Bajaj RE · រ៉ឺម៉កសាំង',
        '90 គ.ម / ថ្ងៃ',
        r'$6 / ថ្ងៃ',
        'អនុញ្ញាត',
      ]) {
        expect(find.text(text), findsOneWidget, reason: text);
      }
    });

    testWidgets('Allow works only after the box is checked', (tester) async {
      await tester.pumpWidget(_app(consent));
      await tester.pumpAndSettle();

      final allow = find.widgetWithText(FilledButton, 'Allow');
      expect(tester.widget<FilledButton>(allow).onPressed, isNull);

      await tester.tap(find.text('I allow Switch & Save to use my Grab info'));
      await tester.pump();
      expect(tester.widget<FilledButton>(allow).onPressed, isNotNull);

      await tester.tap(allow);
      await tester.pumpAndSettle();
      expect(find.byType(MySavingsScreen), findsOneWidget);
    });

    testWidgets('can retry after a failed load', (tester) async {
      await tester.pumpWidget(
        _app(
          GrabConsentLoader(
            repository: _FailsOnceRepository(),
            loanRepository: const MockLoanRepository(),
            vehicleRepository: const MockVehicleRepository(),
            testDriveRepository: const MockTestDriveRepository(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Could not load your Grab info'), findsOneWidget);

      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();

      expect(find.text('Sign in with Grab'), findsOneWidget);
    });
  });

  group('My savings', () {
    testWidgets('shows the savings in English', (tester) async {
      _setPhoneSize(tester, const Size(375, 812));
      await tester.pumpWidget(_app(savings));
      await tester.pumpAndSettle();

      for (final text in [
        'My savings',
        'Switch and save',
        'Your tuk-tuk · 90 km a day on Grab trips',
        'You save every day',
        r'$4.50 / day',
        r'About $117 a month',
        'Now · petrol tuk-tuk',
        r'− $6',
        r'$16',
        'With an electric tuk-tuk',
        r'− $1.50',
        r'$20.50',
        'Just want a test drive? See events ›',
        'Not right? Enter your weekly fuel spend ›',
        'See EVs for your tuk-tuk',
      ]) {
        expect(find.text(text), findsOneWidget, reason: text);
      }
      expect(find.text(r'$22'), findsNWidgets(2));
      expect(find.text('You keep'), findsNWidgets(2));
    });

    testWidgets('shows the savings in Khmer', (tester) async {
      _setPhoneSize(tester, const Size(375, 812));
      await tester.pumpWidget(_app(savings, language: 'km'));
      await tester.pumpAndSettle();

      for (final text in [
        'ប្រាក់សន្សំរបស់ខ្ញុំ',
        r'$4.50 / ថ្ងៃ',
        r'ប្រហែល $117 ក្នុងមួយខែ',
        'ឥឡូវ · រ៉ឺម៉កសាំង',
        'ជាមួយរ៉ឺម៉កអគ្គិសនី',
        'មើល EV សម្រាប់រ៉ឺម៉ករបស់អ្នក',
      ]) {
        expect(find.text(text), findsOneWidget, reason: text);
      }
    });

    testWidgets('See EVs opens the vehicle list', (tester) async {
      _setPhoneSize(tester, const Size(375, 812));
      await tester.pumpWidget(_app(savings));
      await tester.pumpAndSettle();

      await tester.tap(find.text('See EVs for your tuk-tuk'));
      await tester.pumpAndSettle();

      expect(find.byType(VehicleListScreen), findsOneWidget);
    });

    testWidgets('the test drive link opens the events', (tester) async {
      _setPhoneSize(tester, const Size(375, 812));
      await tester.pumpWidget(_app(savings));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Just want a test drive? See events ›'));
      await tester.pumpAndSettle();

      expect(find.byType(TestDriveEventsScreen), findsOneWidget);
    });
  });

  for (final language in ['en', 'km']) {
    for (final (name, screen) in [('consent', consent), ('savings', savings)]) {
      testWidgets('$name fits a small phone with large text ($language)', (
        tester,
      ) async {
        _setPhoneSize(tester, const Size(320, 568));
        await tester.pumpWidget(
          _app(screen, language: language, textScale: 1.3),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
      });
    }
  }
}
