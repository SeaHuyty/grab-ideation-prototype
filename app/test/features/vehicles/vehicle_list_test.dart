import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grab_driver/features/loans/data/repository/mock_loan_repository.dart';
import 'package:grab_driver/features/vehicles/data/models/vehicle_details.dart';
import 'package:grab_driver/features/vehicles/data/repository/mock_vehicle_repository.dart';
import 'package:grab_driver/features/vehicles/data/repository/vehicle_repository.dart';
import 'package:grab_driver/features/vehicles/presentation/screens/vehicle_details_screen.dart';
import 'package:grab_driver/features/vehicles/presentation/screens/vehicle_list_loader.dart';
import 'package:grab_driver/features/vehicles/presentation/screens/vehicle_list_screen.dart';
import 'package:grab_driver/features/vehicles/presentation/widgets/brand_filter.dart';
import 'package:grab_driver/features/vehicles/presentation/widgets/vehicle_card.dart';
import 'package:grab_driver/features/vehicles/presentation/widgets/vehicle_type_toggle.dart';
import 'package:grab_driver/l10n/app_localizations.dart';

Widget _app({
  VehicleRepository repository = const MockVehicleRepository(),
  String language = 'en',
  double textScale = 1,
}) {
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
    home: VehicleListLoader(
      repository: repository,
      loanRepository: const MockLoanRepository(),
    ),
  );
}

void _setPhoneSize(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Future<void> _tapIn(WidgetTester tester, Type parent, String text) async {
  await tester.tap(
    find.descendant(of: find.byType(parent), matching: find.text(text)),
  );
  await tester.pumpAndSettle();
}

List<String> _shownVehicles(WidgetTester tester) => [
  for (final card in tester.widgetList<VehicleCard>(find.byType(VehicleCard)))
    card.details.vehicle.name,
];

List<String> _brandButtons(WidgetTester tester) => [
  for (final chip in tester.widgetList<ChoiceChip>(find.byType(ChoiceChip)))
    (chip.label as Text).data!,
];

class _FailsOnceRepository implements VehicleRepository {
  int calls = 0;

  @override
  Future<List<VehicleDetails>> fetchVehicles() async {
    calls++;
    if (calls == 1) throw Exception('offline');
    return const MockVehicleRepository().fetchVehicles();
  }

  @override
  Future<VehicleDetails> fetchVehicleDetails({required String vehicleId}) =>
      throw UnimplementedError();
}

void main() {
  testWidgets('starts with the tuk-tuks', (tester) async {
    await tester.pumpWidget(_app());
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.pumpAndSettle();

    for (final text in [
      'Electric tuk-tuk',
      'Choose a vehicle',
      'From Grab partners',
      'Electric tuk-tuk · 6 seats',
      r'$3,900',
      '120 km / full charge',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
    expect(find.text('Listen'), findsNothing);
    expect(_shownVehicles(tester), [
      'WEGO',
      'TVS King EV MAX',
      'Mahindra Treo',
      'Mahindra Treo Plus',
    ]);
    expect(_brandButtons(tester), ['All', 'WEGO', 'TVS', 'Mahindra']);
  });

  testWidgets('switches to scooters and cars', (tester) async {
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    await _tapIn(tester, VehicleTypeToggle, 'Scooter');
    expect(find.text('Electric scooter'), findsOneWidget);
    expect(_shownVehicles(tester), [
      'Chetak',
      'TVS iQube 3.5 kWh',
      'VinFast Evo',
      'VinFast Feliz II',
    ]);
    expect(_brandButtons(tester), ['All', 'Chetak', 'TVS', 'VinFast']);

    await _tapIn(tester, VehicleTypeToggle, 'Car');
    expect(find.text('Electric car'), findsOneWidget);
    expect(_shownVehicles(tester), [
      'BYD M6',
      'Changan EADO EV',
      'GAC Aion Y Plus',
    ]);
    expect(_brandButtons(tester), ['All', 'BYD', 'Changan', 'GAC Aion']);
    for (final text in [
      r'$32,900',
      '530 km / full charge',
      r'$16,900',
      '410 km / full charge',
      r'$26,000',
      '490 km / full charge',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
  });

  testWidgets('filters by brand, and All shows every brand again', (
    tester,
  ) async {
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();
    await _tapIn(tester, VehicleTypeToggle, 'Car');

    await _tapIn(tester, BrandFilter, 'Changan');
    expect(_shownVehicles(tester), ['Changan EADO EV']);

    await _tapIn(tester, BrandFilter, 'All');
    expect(_shownVehicles(tester), hasLength(3));
  });

  testWidgets('a brand shows only its vehicles of the chosen type', (
    tester,
  ) async {
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();
    await _tapIn(tester, BrandFilter, 'TVS');
    expect(_shownVehicles(tester), ['TVS King EV MAX']);
    await _tapIn(tester, BrandFilter, 'Mahindra');
    expect(_shownVehicles(tester), ['Mahindra Treo', 'Mahindra Treo Plus']);

    await _tapIn(tester, VehicleTypeToggle, 'Scooter');
    await _tapIn(tester, BrandFilter, 'TVS');
    expect(_shownVehicles(tester), ['TVS iQube 3.5 kWh']);
  });

  testWidgets('forgets the brand when the type changes', (tester) async {
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();
    await _tapIn(tester, VehicleTypeToggle, 'Car');
    await _tapIn(tester, BrandFilter, 'BYD');

    await _tapIn(tester, VehicleTypeToggle, 'Tuk-tuk');
    expect(_shownVehicles(tester), [
      'WEGO',
      'TVS King EV MAX',
      'Mahindra Treo',
      'Mahindra Treo Plus',
    ]);
    await _tapIn(tester, VehicleTypeToggle, 'Car');
    expect(_shownVehicles(tester), hasLength(3));
  });

  testWidgets('a vehicle opens its details, and back keeps the filter', (
    tester,
  ) async {
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();
    await _tapIn(tester, VehicleTypeToggle, 'Car');
    await _tapIn(tester, BrandFilter, 'BYD');
    await tester.tap(find.byType(VehicleCard));
    await tester.pumpAndSettle();

    final screen = tester.widget<VehicleDetailsScreen>(
      find.byType(VehicleDetailsScreen),
    );
    expect(screen.details.vehicle.id, 'byd_m6');

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(_shownVehicles(tester), ['BYD M6']);
  });

  testWidgets('shows the list in Khmer', (tester) async {
    await tester.pumpWidget(_app(language: 'km'));
    await tester.pumpAndSettle();

    for (final text in [
      'ជ្រើសរើសយានយន្ត',
      'ពីដៃគូរបស់ Grab',
      'ទាំងអស់',
      'រ៉ឺម៉កអគ្គិសនី · 6 កៅអី',
      '120 គ.ម. / សាកពេញ',
    ]) {
      expect(find.text(text), findsWidgets, reason: text);
    }
  });

  testWidgets('can retry after a failed load', (tester) async {
    await tester.pumpWidget(_app(repository: _FailsOnceRepository()));
    await tester.pumpAndSettle();
    expect(find.text('Could not load the vehicles'), findsOneWidget);

    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.byType(VehicleListScreen), findsOneWidget);
  });

  for (final language in ['en', 'km']) {
    for (final textScale in [1.0, 1.3, 2.0]) {
      testWidgets('fits a small phone at ${textScale}x ($language)', (
        tester,
      ) async {
        _setPhoneSize(tester, const Size(320, 568));
        await tester.pumpWidget(_app(language: language, textScale: textScale));
        await tester.pumpAndSettle();
        await _tapIn(
          tester,
          VehicleTypeToggle,
          language == 'en' ? 'Car' : 'រថយន្ត',
        );
        expect(tester.takeException(), isNull);

        final last = find.byType(VehicleCard).last;
        await tester.ensureVisible(last);
        await tester.pumpAndSettle();
        await tester.tap(last);
        await tester.pumpAndSettle();
        expect(find.byType(VehicleDetailsScreen), findsOneWidget);
      });
    }
  }
}
