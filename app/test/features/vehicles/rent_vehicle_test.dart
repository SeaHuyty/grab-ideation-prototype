import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grab_driver/features/loans/data/repository/mock_loan_repository.dart';
import 'package:grab_driver/features/vehicles/data/repository/mock_vehicle_repository.dart';
import 'package:grab_driver/features/vehicles/presentation/screens/rent_vehicle_screen.dart';
import 'package:grab_driver/features/vehicles/presentation/screens/vehicle_details_loader.dart';
import 'package:grab_driver/features/vehicles/presentation/screens/vehicle_details_screen.dart';
import 'package:grab_driver/features/vehicles/presentation/screens/vehicle_option_next_screen.dart';
import 'package:grab_driver/features/vehicles/presentation/widgets/purchase_option_card.dart';
import 'package:grab_driver/l10n/app_localizations.dart';

/// Opens the WEGO and taps its rent option.
Future<void> _openRent(
  WidgetTester tester, {
  String language = 'en',
  double textScale = 1,
  Size size = const Size(375, 812),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    MaterialApp(
      locale: Locale(language),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      home: const VehicleDetailsLoader(
        repository: MockVehicleRepository(),
        loanRepository: MockLoanRepository(),
        vehicleId: 'wego',
      ),
    ),
  );
  await tester.pumpAndSettle();

  final card = find.widgetWithText(
    PurchaseOptionCard,
    language == 'en' ? 'Rent' : 'ជួល',
  );
  await tester.ensureVisible(card);
  await tester.pumpAndSettle();
  await tester.tap(card);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('shows the WEGO rent as in the design', (tester) async {
    await _openRent(tester);

    expect(find.byType(RentVehicleScreen), findsOneWidget);
    for (final text in [
      'Rent',
      'Rent the WEGO',
      'Listen',
      'Price',
      r'$3,900',
      'Deposit (refundable)',
      'Pay before you get it',
      r'Your daily earnings · $20',
      'Then pay every month',
      r'$70 / month',
      "You don't own it · give it back when the contract ends",
      'Rent terms',
      'Contract',
      '12 months',
      'Service',
      'Included',
      'At the end',
      'Give it back',
      'Continue',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
    // The deposit, and the total before getting the vehicle.
    expect(find.text(r'$150'), findsNWidgets(2));
  });

  testWidgets('back returns to the vehicle', (tester) async {
    await _openRent(tester);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();

    expect(find.byType(VehicleDetailsScreen), findsOneWidget);
  });

  testWidgets('Continue opens a placeholder', (tester) async {
    await _openRent(tester);
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(find.byType(VehicleOptionNextScreen), findsOneWidget);
  });

  for (final language in ['en', 'km']) {
    for (final textScale in [1.0, 1.3, 2.0]) {
      testWidgets('fits a small phone at ${textScale}x ($language)', (
        tester,
      ) async {
        await _openRent(
          tester,
          language: language,
          textScale: textScale,
          size: const Size(320, 568),
        );

        expect(tester.takeException(), isNull);
        expect(find.byType(RentVehicleScreen), findsOneWidget);
      });
    }
  }
}
