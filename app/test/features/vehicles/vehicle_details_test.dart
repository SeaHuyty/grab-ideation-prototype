import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grab_driver/features/loans/data/models/vehicle.dart';
import 'package:grab_driver/features/loans/data/repository/mock_loan_repository.dart';
import 'package:grab_driver/features/loans/presentation/screens/compare_loan_offers_screen.dart';
import 'package:grab_driver/features/loans/presentation/screens/daily_auto_loan_screen.dart';
import 'package:grab_driver/features/vehicles/data/models/vehicle_details.dart';
import 'package:grab_driver/features/vehicles/data/repository/mock_vehicle_repository.dart';
import 'package:grab_driver/features/vehicles/data/repository/vehicle_repository.dart';
import 'package:grab_driver/features/vehicles/presentation/screens/vehicle_details_loader.dart';
import 'package:grab_driver/features/vehicles/presentation/screens/vehicle_details_screen.dart';
import 'package:grab_driver/features/vehicles/presentation/screens/vehicle_option_next_screen.dart';
import 'package:grab_driver/features/vehicles/presentation/widgets/purchase_option_card.dart';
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

Widget _loader(
  String vehicleId, {
  VehicleRepository repository = const MockVehicleRepository(),
}) {
  return VehicleDetailsLoader(
    repository: repository,
    loanRepository: const MockLoanRepository(),
    vehicleId: vehicleId,
  );
}

void _setPhoneSize(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Future<void> _tapOption(WidgetTester tester, String title) async {
  final card = find.widgetWithText(PurchaseOptionCard, title);
  await tester.ensureVisible(card);
  await tester.pumpAndSettle();
  await tester.tap(card);
  await tester.pumpAndSettle();
}

class _FailsOnceRepository implements VehicleRepository {
  int calls = 0;

  @override
  Future<List<VehicleDetails>> fetchVehicles() => throw UnimplementedError();

  @override
  Future<VehicleDetails> fetchVehicleDetails({
    required String vehicleId,
  }) async {
    calls++;
    if (calls == 1) throw Exception('offline');
    return const MockVehicleRepository().fetchVehicleDetails(
      vehicleId: vehicleId,
    );
  }
}

void main() {
  testWidgets('shows the BYD M6 as in the design', (tester) async {
    _setPhoneSize(tester, const Size(375, 812));
    await tester.pumpWidget(_app(_loader('byd_m6')));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.pumpAndSettle();

    // In the app bar and above the photo.
    expect(find.text('BYD M6'), findsNWidgets(2));
    for (final text in [
      '7-seat car · 100% electric',
      'Full price',
      r'$32,900',
      'Battery',
      '71.8 kWh',
      'Charging time',
      'Fast 35 min · home 10 h',
      'Range on full charge',
      '530 km',
      'How do you want to get it?',
      'Pay a deposit',
      'Pay in full',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
    expect(find.text('Pay with a deposit'), findsNWidgets(2));
    expect(
      tester
          .widgetList<PurchaseOptionCard>(find.byType(PurchaseOptionCard))
          .map((card) => card.title),
      ['Auto-loan', 'Daily auto-loan', 'Rent', 'Buy'],
    );
  });

  testWidgets('shows the BYD M6 in Khmer', (tester) async {
    await tester.pumpWidget(_app(_loader('byd_m6'), language: 'km'));
    await tester.pumpAndSettle();

    for (final text in [
      'រថយន្ត 7 កៅអី · អគ្គិសនី 100%',
      'តម្លៃពេញ',
      'លឿន 35 នាទី · នៅផ្ទះ 10 ម៉ោង',
      '530 គ.ម.',
      'បង់រំលោះ',
      'បង់រំលោះ ជាប្រចាំថ្ងៃ',
      'ជួល',
      'ទិញ',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
  });

  for (final (id, name, description, price, range) in [
    ('wego', 'WEGO', 'Electric tuk-tuk · 6 seats', r'$3,900', '120 km'),
    ('chetak', 'Chetak', 'Electric moto', r'$1,600', '113 km'),
    (
      'changan_eado',
      'Changan EADO EV',
      'Sedan · 100% electric',
      r'$16,900',
      '410 km',
    ),
    (
      'gac_aion_y_plus',
      'GAC Aion Y Plus',
      'SUV · 100% electric',
      r'$26,000',
      '490 km',
    ),
  ]) {
    testWidgets('shows $name without the specs we do not know', (tester) async {
      await tester.pumpWidget(_app(_loader(id)));
      await tester.pumpAndSettle();

      expect(find.text(name), findsNWidgets(2));
      for (final text in [description, price, range]) {
        expect(find.text(text), findsOneWidget, reason: text);
      }
      expect(find.text('Battery'), findsNothing);
      expect(find.text('Charging time'), findsNothing);
      expect(find.byType(PurchaseOptionCard), findsNWidgets(4));
    });
  }

  for (final (id, name, price, range, battery) in [
    ('tvs_king_ev_max', 'TVS King EV MAX', r'$3,170', '179 km', '9.2 kWh'),
    ('mahindra_treo', 'Mahindra Treo', r'$3,480', '139 km', '7.4 kWh'),
    (
      'mahindra_treo_plus',
      'Mahindra Treo Plus',
      r'$4,060',
      '167 km',
      '10.2 kWh',
    ),
    ('tvs_iqube', 'TVS iQube 3.5 kWh', r'$1,600', '145 km', '3.5 kWh'),
    ('vinfast_evo', 'VinFast Evo', r'$1,380', '150 km', '3 kWh'),
    ('vinfast_feliz_ii', 'VinFast Feliz II', r'$1,410', '145 km', '3 kWh'),
  ]) {
    testWidgets('shows the battery of $name, but no charging time', (
      tester,
    ) async {
      await tester.pumpWidget(_app(_loader(id)));
      await tester.pumpAndSettle();

      expect(find.text(name), findsNWidgets(2));
      for (final text in [price, range, battery]) {
        expect(find.text(text), findsOneWidget, reason: text);
      }
      expect(find.text('Charging time'), findsNothing);
    });
  }

  testWidgets('Auto-loan compares the offers for this vehicle', (tester) async {
    await tester.pumpWidget(_app(_loader('byd_m6')));
    await tester.pumpAndSettle();
    await _tapOption(tester, 'Auto-loan');

    final screen = tester.widget<CompareLoanOffersScreen>(
      find.byType(CompareLoanOffersScreen),
    );
    expect(screen.comparison.vehicle.id, 'byd_m6');
  });

  testWidgets('Daily auto-loan opens the plan for this vehicle, and back '
      'returns', (tester) async {
    await tester.pumpWidget(_app(_loader('byd_m6')));
    await tester.pumpAndSettle();
    await _tapOption(tester, 'Daily auto-loan');

    final screen = tester.widget<DailyAutoLoanScreen>(
      find.byType(DailyAutoLoanScreen),
    );
    expect(screen.vehicle.id, 'byd_m6');

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.byType(VehicleDetailsScreen), findsOneWidget);
  });

  for (final option in ['Rent', 'Buy']) {
    testWidgets('$option opens a placeholder', (tester) async {
      await tester.pumpWidget(_app(_loader('byd_m6')));
      await tester.pumpAndSettle();
      await _tapOption(tester, option);

      expect(find.byType(VehicleOptionNextScreen), findsOneWidget);
      expect(find.text(option), findsOneWidget);
      expect(find.text('Coming soon'), findsOneWidget);
    });
  }

  testWidgets('shows an icon if the photo is missing', (tester) async {
    await tester.pumpWidget(
      _app(
        const VehicleDetailsScreen(
          loanRepository: MockLoanRepository(),
          details: VehicleDetails(
            vehicle: Vehicle(
              id: 'volt',
              name: 'Volt',
              brand: 'Volt',
              type: VehicleType.motorbike,
              price: 5000,
              imageAsset: 'assets/images/vehicles/missing.png',
            ),
            description: 'Electric moto',
            khmerDescription: 'ម៉ូតូអគ្គិសនី',
            rangeKm: 100,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.two_wheeler), findsOneWidget);
  });

  testWidgets('can retry after a failed load', (tester) async {
    await tester.pumpWidget(
      _app(_loader('byd_m6', repository: _FailsOnceRepository())),
    );
    await tester.pumpAndSettle();
    expect(find.text('Could not load the vehicle'), findsOneWidget);

    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.byType(VehicleDetailsScreen), findsOneWidget);
  });

  testWidgets('does not offer a retry for an unknown vehicle', (tester) async {
    await tester.pumpWidget(_app(_loader('nope')));
    await tester.pumpAndSettle();

    expect(find.text('We could not find this vehicle'), findsOneWidget);
    expect(find.text('Try again'), findsNothing);
  });

  for (final language in ['en', 'km']) {
    for (final textScale in [1.0, 1.3, 2.0]) {
      testWidgets('fits a small phone at ${textScale}x ($language)', (
        tester,
      ) async {
        _setPhoneSize(tester, const Size(320, 568));
        await tester.pumpWidget(
          _app(_loader('byd_m6'), language: language, textScale: textScale),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        await _tapOption(tester, language == 'en' ? 'Buy' : 'ទិញ');
        expect(find.byType(VehicleOptionNextScreen), findsOneWidget);
      });
    }
  }
}
