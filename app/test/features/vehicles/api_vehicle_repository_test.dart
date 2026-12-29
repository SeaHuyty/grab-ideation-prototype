import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grab_driver/features/loans/data/models/vehicle.dart';
import 'package:grab_driver/features/loans/data/repository/loan_repository.dart';
import 'package:grab_driver/features/loans/data/repository/mock_loan_repository.dart';
import 'package:grab_driver/features/loans/presentation/screens/compare_loan_offers_screen.dart';
import 'package:grab_driver/features/vehicles/data/repository/api_vehicle_repository.dart';
import 'package:grab_driver/features/vehicles/data/repository/vehicle_content.dart';
import 'package:grab_driver/features/vehicles/presentation/screens/vehicle_details_loader.dart';
import 'package:grab_driver/features/vehicles/presentation/screens/vehicle_details_screen.dart';
import 'package:grab_driver/features/vehicles/presentation/screens/vehicle_list_loader.dart';
import 'package:grab_driver/features/vehicles/presentation/widgets/purchase_option_card.dart';
import 'package:grab_driver/features/vehicles/presentation/widgets/vehicle_card.dart';
import 'package:grab_driver/l10n/app_localizations.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

Map<String, Object?> _json(
  String code,
  String name, {
  String company = 'BYD',
  String type = 'car',
  num price = 32900,
  num? battery,
  int? homeHours,
  int? fastMinutes,
}) => {
  'code': code,
  'name': name,
  'companyName': company,
  'type': type,
  'priceUsd': price,
  'rangeKm': 530,
  'batteryKwh': battery,
  'homeChargeHours': homeHours,
  'fastChargeMinutes': fastMinutes,
};

/// Sorted by name, as the backend sends them.
final _vehicles = [
  _json('atto_3', 'Atto 3'),
  _json(
    'byd_m6',
    'BYD M6 Pro',
    company: 'BYD Auto',
    price: 30000.5,
    battery: 72,
    homeHours: 10,
    fastMinutes: 35,
  ),
  _json('chetak', 'Chetak', company: 'Chetak', type: 'motorbike'),
  _json('vehicle', 'រ៉ឺម៉កថ្មី', company: 'ថ្មី', type: 'tukTuk'),
  _json('wego', 'WEGO', company: 'WEGO', type: 'tukTuk', homeHours: 5),
];

ApiVehicleRepository _repository({
  List<Map<String, Object?>>? vehicles,
  int Function()? status,
}) {
  return ApiVehicleRepository(
    baseUrl: 'http://api.test',
    client: MockClient((request) async {
      expect(request.url.toString(), 'http://api.test/drivers/vehicles');
      return http.Response.bytes(
        utf8.encode(
          jsonEncode({'success': true, 'data': vehicles ?? _vehicles}),
        ),
        status?.call() ?? 200,
      );
    }),
  );
}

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

Widget _list(ApiVehicleRepository repository, {VehicleType? type}) =>
    VehicleListLoader(
      repository: repository,
      loanRepository: const MockLoanRepository(),
      initialType: type ?? VehicleType.tukTuk,
    );

Widget _details(ApiVehicleRepository repository, String vehicleId) =>
    VehicleDetailsLoader(
      repository: repository,
      loanRepository: const MockLoanRepository(),
      vehicleId: vehicleId,
    );

List<String> _options(WidgetTester tester) => [
  for (final card in tester.widgetList<PurchaseOptionCard>(
    find.byType(PurchaseOptionCard),
  ))
    card.title,
];

void main() {
  test('reads a vehicle, and adds what the app knows about it', () async {
    final details = await _repository().fetchVehicleDetails(
      vehicleId: 'byd_m6',
    );
    expect(details.vehicle.name, 'BYD M6 Pro');
    expect(details.vehicle.brand, 'BYD Auto');
    expect(details.vehicle.type, VehicleType.car);
    expect(details.vehicle.price, 30000.5);
    expect(details.rangeKm, 530);
    expect(details.batteryKwh, 72);
    expect(details.homeChargeHours, 10);
    expect(details.fastChargeMinutes, 35);

    expect(details.vehicle.imageAsset, 'assets/images/vehicles/byd_m6.png');
    expect(details.description, '7-seat car · 100% electric');
    expect(details.khmerDescription, 'រថយន្ត 7 កៅអី · អគ្គិសនី 100%');
    expect(details.rentOffer, isNull);
    expect(details.buyOnly, isFalse);

    final wego = await _repository().fetchVehicleDetails(vehicleId: 'wego');
    expect(wego.rentOffer?.deposit, 150);
  });

  test('describes a new vehicle by its type', () async {
    for (final (type, en, km) in [
      ('tukTuk', 'Electric tuk-tuk', 'រ៉ឺម៉កអគ្គិសនី'),
      ('motorbike', 'Electric moto', 'ម៉ូតូអគ្គិសនី'),
      ('car', 'Electric car', 'រថយន្តអគ្គិសនី'),
    ]) {
      final repository = _repository(
        vehicles: [_json('new', 'New', type: type)],
      );
      final details = (await repository.fetchVehicles()).single;
      expect(details.description, en);
      expect(details.khmerDescription, km);
      expect(details.vehicle.imageAsset, isEmpty);
      expect(details.batteryKwh, isNull);
      expect(details.homeChargeHours, isNull);
      expect(details.fastChargeMinutes, isNull);
      expect(details.rentOffer, isNull);
      expect(details.buyOnly, isTrue);
    }
  });

  test('keeps the order of the app, with new vehicles last by name', () async {
    final vehicles = await _repository().fetchVehicles();
    expect(vehicles.map((v) => v.vehicle.id), [
      'wego',
      'chetak',
      'byd_m6',
      'atto_3',
      'vehicle',
    ]);
    expect(vehicles.last.vehicle.name, 'រ៉ឺម៉កថ្មី');
  });

  test('fails for an unknown vehicle, and when the server does', () {
    expect(
      _repository().fetchVehicleDetails(vehicleId: 'nope'),
      throwsA(isA<UnknownVehicleException>()),
    );
    expect(
      _repository(status: () => 500).fetchVehicles(),
      throwsA(isA<http.ClientException>()),
    );
  });

  test(
    'the loans know every vehicle in the app, with the same photo',
    () async {
      for (final MapEntry(key: id, value: content)
          in vehicleContentById.entries) {
        final offer = await const MockLoanRepository().fetchDailyLoanOffer(
          vehicleId: id,
        );
        expect(offer.vehicle.imageAsset, content.imageAsset);
      }
    },
  );

  for (final (fast, home, en, km) in [
    (35, null, 'Fast 35 min', 'លឿន 35 នាទី'),
    (null, 5, 'Home 5 h', 'នៅផ្ទះ 5 ម៉ោង'),
    (35, 5, 'Fast 35 min · home 5 h', 'លឿន 35 នាទី · នៅផ្ទះ 5 ម៉ោង'),
  ]) {
    for (final (language, text) in [('en', en), ('km', km)]) {
      testWidgets('shows the charging time "$text"', (tester) async {
        final repository = _repository(
          vehicles: [_json('wego', 'WEGO', homeHours: home, fastMinutes: fast)],
        );
        await tester.pumpWidget(
          _app(_details(repository, 'wego'), language: language),
        );
        await tester.pumpAndSettle();
        expect(find.text(text), findsOneWidget);
      });
    }
  }

  testWidgets('a known vehicle still opens its loans', (tester) async {
    await tester.pumpWidget(_app(_details(_repository(), 'byd_m6')));
    await tester.pumpAndSettle();
    expect(find.text('BYD M6 Pro'), findsNWidgets(2));
    expect(find.text(r'$30,000.50'), findsOneWidget);
    expect(_options(tester), ['Auto-loan', 'Daily auto-loan', 'Rent', 'Buy']);

    await tester.ensureVisible(find.text('Auto-loan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Auto-loan'));
    await tester.pumpAndSettle();
    expect(find.byType(CompareLoanOffersScreen), findsOneWidget);
  });

  for (final (language, textScale) in [
    ('en', 1.0),
    ('en', 2.0),
    ('km', 1.0),
    ('km', 2.0),
  ]) {
    testWidgets('a new vehicle opens from the list and can only be bought, '
        'at ${textScale}x ($language)', (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      // The longest name and company staff can save.
      final name = 'Long name ' * 10;
      final repository = _repository(
        vehicles: [_json('long', name.trim(), company: 'C' * 100)],
      );
      await tester.pumpWidget(
        _app(
          _list(repository, type: VehicleType.car),
          language: language,
          textScale: textScale,
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byIcon(Icons.directions_car), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(VehicleCard),
          matching: find.text(
            language == 'en' ? 'Electric car' : 'រថយន្តអគ្គិសនី',
          ),
        ),
        findsOneWidget,
      );

      await tester.ensureVisible(find.byType(VehicleCard));
      await tester.pumpAndSettle();
      // Near the top, because the card can be taller than the screen.
      await tester.tapAt(
        tester.getTopLeft(find.byType(VehicleCard)) + const Offset(20, 20),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byType(VehicleDetailsScreen), findsOneWidget);
      expect(find.byIcon(Icons.directions_car), findsOneWidget);
      expect(_options(tester), [language == 'en' ? 'Buy' : 'ទិញ']);
    });
  }

  testWidgets('the list can be tried again after the server fails', (
    tester,
  ) async {
    var calls = 0;
    final repository = _repository(status: () => ++calls == 1 ? 500 : 200);
    await tester.pumpWidget(_app(_list(repository)));
    await tester.pumpAndSettle();
    expect(find.text('Could not load the vehicles'), findsOneWidget);

    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.byType(VehicleCard), findsNWidgets(2));
  });
}
