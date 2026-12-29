import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grab_driver/features/loans/data/models/vehicle.dart';
import 'package:grab_driver/features/loans/data/repository/mock_loan_repository.dart';
import 'package:grab_driver/features/switch_save/data/models/fuel_type.dart';
import 'package:grab_driver/features/switch_save/data/models/savings_estimate.dart';
import 'package:grab_driver/features/switch_save/data/repository/switch_save_repository.dart';
import 'package:grab_driver/features/switch_save/presentation/screens/my_savings_loader.dart';
import 'package:grab_driver/features/switch_save/presentation/screens/my_savings_screen.dart';
import 'package:grab_driver/features/switch_save/presentation/widgets/savings_calculation_sheet.dart';
import 'package:grab_driver/features/switch_save/presentation/widgets/switch_save_header.dart';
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

/// Fails the first savings estimate, as when the network drops.
class _FailsOnceRepository extends MockSwitchSaveRepository {
  int calls = 0;

  @override
  Future<SavingsEstimate> fetchSavingsEstimate() async {
    calls++;
    if (calls == 1) throw Exception('offline');
    return const MockSwitchSaveRepository().fetchSavingsEstimate();
  }
}

/// Has no estimate, as for a driver who already drives an EV.
class _NoEstimateRepository extends MockSwitchSaveRepository {
  const _NoEstimateRepository();

  @override
  Future<SavingsEstimate> fetchSavingsEstimate() =>
      Future.error(Exception('409'));
}

/// A diesel driver, to check the fuel text follows the data.
class _DieselRepository extends MockSwitchSaveRepository {
  const _DieselRepository();

  @override
  Future<SavingsEstimate> fetchSavingsEstimate() async => const SavingsEstimate(
    vehicleType: VehicleType.tukTuk,
    fuelType: FuelType.diesel,
    kmPerDay: 90,
    earnedPerDay: 22,
    fuelPerDay: 5,
    chargingPerDay: 1.5,
  );
}

/// Records the fuel spend the driver saves, and can fail it.
class _FuelSpendRepository extends MockSwitchSaveRepository {
  _FuelSpendRepository({this.fails = false});

  final bool fails;
  final saved = <double>[];

  @override
  Future<SavingsEstimate> updateFuelSpend(double fuelSpendPerDay) async {
    if (fails) throw Exception('offline');
    saved.add(fuelSpendPerDay);
    return super.updateFuelSpend(fuelSpendPerDay);
  }
}

MySavingsLoader _savingsWith(SwitchSaveRepository repository) =>
    MySavingsLoader(
      repository: repository,
      loanRepository: const MockLoanRepository(),
      vehicleRepository: const MockVehicleRepository(),
      testDriveRepository: const MockTestDriveRepository(),
    );

/// The header in a scrollable page, as on the vehicle list.
Widget _headerWith(SwitchSaveRepository repository) => Scaffold(
  body: SingleChildScrollView(
    padding: const EdgeInsets.all(16),
    child: SwitchSaveHeader(
      vehicleType: VehicleType.tukTuk,
      repository: repository,
      loanRepository: const MockLoanRepository(),
      vehicleRepository: const MockVehicleRepository(),
      testDriveRepository: const MockTestDriveRepository(),
    ),
  ),
);

void main() {
  final savings = _savingsWith(const MockSwitchSaveRepository());
  final header = _headerWith(const MockSwitchSaveRepository());

  group('SavingsEstimate', () {
    test('works out what the driver keeps and saves', () {
      const estimate = SavingsEstimate(
        vehicleType: VehicleType.tukTuk,
        fuelType: FuelType.petrol,
        kmPerDay: 90,
        earnedPerDay: 22,
        fuelPerDay: 6,
        chargingPerDay: 1.5,
      );

      expect(estimate.keepNow, 16);
      expect(estimate.keepWithEv, 20.5);
      expect(estimate.dailySaving, 4.5);
      expect(estimate.monthlySaving, 117);
    });
  });

  group('Switch & Save cards', () {
    testWidgets('show the daily saving and test drives in English', (
      tester,
    ) async {
      _setPhoneSize(tester, const Size(375, 812));
      await tester.pumpWidget(_app(header));
      await tester.pumpAndSettle();

      for (final text in [
        'You could save',
        r'$4.50',
        'every day',
        'See your savings',
        'Not sure yet?',
        'Try one first',
        'See test drives',
      ]) {
        expect(find.text(text), findsOneWidget, reason: text);
      }
      expect(find.byIcon(Icons.electric_rickshaw), findsOneWidget);
    });

    testWidgets('show the same in Khmer', (tester) async {
      _setPhoneSize(tester, const Size(375, 812));
      await tester.pumpWidget(_app(header, language: 'km'));
      await tester.pumpAndSettle();

      for (final text in [
        'អ្នកអាចសន្សំបាន',
        r'$4.50',
        'រាល់ថ្ងៃ',
        'មើលប្រាក់សន្សំ',
        'សាកបើកសិន',
        'មើលការសាកបើក',
      ]) {
        expect(find.text(text), findsOneWidget, reason: text);
      }
    });

    testWidgets('See your savings opens My savings', (tester) async {
      _setPhoneSize(tester, const Size(375, 812));
      await tester.pumpWidget(_app(header));
      await tester.pumpAndSettle();

      await tester.tap(find.text('See your savings'));
      await tester.pumpAndSettle();

      expect(find.byType(MySavingsScreen), findsOneWidget);
    });

    testWidgets('See test drives opens the events', (tester) async {
      _setPhoneSize(tester, const Size(375, 812));
      await tester.pumpWidget(_app(header));
      await tester.pumpAndSettle();

      await tester.tap(find.text('See test drives'));
      await tester.pumpAndSettle();

      expect(find.byType(TestDriveEventsScreen), findsOneWidget);
    });

    testWidgets('only the test drive card shows without an estimate', (
      tester,
    ) async {
      _setPhoneSize(tester, const Size(375, 812));
      await tester.pumpWidget(_app(_headerWith(const _NoEstimateRepository())));
      await tester.pumpAndSettle();

      expect(find.text('You could save'), findsNothing);
      expect(find.text('See test drives'), findsOneWidget);
    });
  });

  group('How we calculated this', () {
    testWidgets('shows the sums behind the saving', (tester) async {
      _setPhoneSize(tester, const Size(375, 812));
      await tester.pumpWidget(_app(savings));
      await tester.pumpAndSettle();

      await tester.tap(find.text('How we calculated this ›'));
      await tester.pumpAndSettle();

      for (final text in [
        'How we calculated this',
        'You drive about 90 km a day on Grab',
        r'90 km × about $0.067',
        r'$6.00',
        r'90 km × about $0.017',
        r'− $1.50',
        'You save each day',
        r'$4.50',
        'About \$117 a month (26 working days)\n'
            'Estimates. Your real costs may differ.',
      ]) {
        // The screen behind shows some of the same amounts.
        expect(
          find.descendant(
            of: find.byType(SavingsCalculationSheet),
            matching: find.text(text),
          ),
          findsOneWidget,
          reason: text,
        );
      }

      await tester.tap(find.text('Got it'));
      await tester.pumpAndSettle();
      expect(find.text('You save each day'), findsNothing);
    });

    testWidgets('shows the same in Khmer', (tester) async {
      _setPhoneSize(tester, const Size(375, 812));
      await tester.pumpWidget(_app(savings, language: 'km'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('របៀបដែលយើងគណនា ›'));
      await tester.pumpAndSettle();

      expect(
        find.text('អ្នកបើកប្រហែល 90 គ.ម ក្នុងមួយថ្ងៃ លើ Grab'),
        findsOneWidget,
      );
      expect(find.text(r'90 គ.ម × ប្រហែល $0.067'), findsOneWidget);
      expect(find.text('យល់ហើយ'), findsOneWidget);
    });
  });

  group('Daily fuel spend', () {
    Future<void> openSheet(
      WidgetTester tester,
      SwitchSaveRepository repository,
    ) async {
      _setPhoneSize(tester, const Size(375, 812));
      await tester.pumpWidget(_app(_savingsWith(repository)));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Not right? Enter your daily fuel spend ›'));
      await tester.pumpAndSettle();
    }

    testWidgets('saves the amount and updates every figure', (tester) async {
      final repository = _FuelSpendRepository();
      await openSheet(tester, repository);
      expect(find.text('Your daily fuel spend'), findsOneWidget);
      expect(
        find.text('How much do you spend on petrol on a usual working day?'),
        findsOneWidget,
      );

      await tester.enterText(find.byType(TextField), '8');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(repository.saved, [8.0]);
      expect(find.text('Your daily fuel spend'), findsNothing);
      // 8 − 1.50 a day, and 26 working days a month.
      expect(find.text(r'$6.50 / day'), findsOneWidget);
      expect(find.text(r'About $169 a month'), findsOneWidget);
      expect(find.text(r'− $8'), findsOneWidget);
      expect(find.text(r'$14'), findsOneWidget);

      await tester.tap(find.text('How we calculated this ›'));
      await tester.pumpAndSettle();
      expect(find.text(r'90 km × about $0.089'), findsOneWidget);
      expect(find.text(r'$8.00'), findsOneWidget);
    });

    testWidgets('refuses an amount out of range', (tester) async {
      final repository = _FuelSpendRepository();
      await openSheet(tester, repository);

      for (final text in ['0', '1500', '.']) {
        await tester.enterText(find.byType(TextField), text);
        await tester.tap(find.text('Save'));
        await tester.pumpAndSettle();
        expect(
          find.text(r'Enter an amount from $0.01 to $1,000'),
          findsOneWidget,
          reason: text,
        );
      }
      expect(repository.saved, isEmpty);
    });

    testWidgets('stays open and says so when saving fails', (tester) async {
      await openSheet(tester, _FuelSpendRepository(fails: true));

      await tester.enterText(find.byType(TextField), '7');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(find.text('Could not save. Try again.'), findsOneWidget);
      expect(find.text('Your daily fuel spend'), findsOneWidget);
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
        'Petrol',
        r'− $6',
        r'$16',
        'With an electric tuk-tuk',
        r'− $1.50',
        r'$20.50',
        'Just want a test drive? See events ›',
        'Not right? Enter your daily fuel spend ›',
        'How we calculated this ›',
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

    testWidgets('names the fuel the driver uses', (tester) async {
      _setPhoneSize(tester, const Size(375, 812));
      await tester.pumpWidget(_app(_savingsWith(const _DieselRepository())));
      await tester.pumpAndSettle();
      expect(find.text('Now · diesel tuk-tuk'), findsOneWidget);
      expect(find.text('Diesel'), findsOneWidget);

      await tester.pumpWidget(
        _app(_savingsWith(const _DieselRepository()), language: 'km'),
      );
      await tester.pumpAndSettle();
      expect(find.text('ឥឡូវ · រ៉ឺម៉កម៉ាស៊ូត'), findsOneWidget);
    });

    testWidgets('can retry after a failed load', (tester) async {
      await tester.pumpWidget(_app(_savingsWith(_FailsOnceRepository())));
      await tester.pumpAndSettle();
      expect(find.text('Could not load your savings'), findsOneWidget);

      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();

      expect(find.byType(MySavingsScreen), findsOneWidget);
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
    for (final (name, screen) in [('cards', header), ('savings', savings)]) {
      testWidgets('$name fit a small phone with large text ($language)', (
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
