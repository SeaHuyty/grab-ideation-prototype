import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grab_driver/features/loans/data/repository/mock_loan_repository.dart';
import 'package:grab_driver/features/vehicles/data/repository/buy_offers.dart';
import 'package:grab_driver/features/vehicles/data/repository/mock_vehicle_repository.dart';
import 'package:grab_driver/features/vehicles/presentation/screens/buy_vehicle_screen.dart';
import 'package:grab_driver/features/vehicles/presentation/screens/vehicle_details_loader.dart';
import 'package:grab_driver/features/vehicles/presentation/screens/vehicle_details_screen.dart';
import 'package:grab_driver/features/vehicles/presentation/screens/vehicle_option_next_screen.dart';
import 'package:grab_driver/features/vehicles/presentation/widgets/purchase_option_card.dart';
import 'package:grab_driver/l10n/app_localizations.dart';

/// Opens the WEGO and taps its buy option.
Future<void> _openBuy(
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
    language == 'en' ? 'Buy' : 'ទិញ',
  );
  await tester.ensureVisible(card);
  await tester.pumpAndSettle();
  await tester.tap(card);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('shows the WEGO offer as in the design', (tester) async {
    await _openBuy(tester);

    expect(find.byType(BuyVehicleScreen), findsOneWidget);
    for (final text in [
      'Buy',
      'Buy the WEGO',
      'Listen',
      'Pay-in-full discount',
      r'− $200',
      'You pay',
      r'$3,700',
      'Your gift',
      'Free phone holder & helmet',
      'Collect it when you pick up',
      'Where to buy',
      'WEGO Shop',
      'Toul Kork · Phnom Penh',
      'Open in Google Maps ›',
      'Offer ends 31 Dec 2026 · discount and gift set by WEGO',
      'Continue',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
    // Beside the photo, and in the price card.
    expect(find.text('Price'), findsNWidgets(2));
    expect(find.text(r'$3,900'), findsNWidgets(2));
  });

  test('the map link searches for the shop', () {
    final uri = buyOfferFor('wego')!.mapUri;

    expect(uri.host, 'www.google.com');
    expect(uri.queryParameters['query'], 'WEGO Shop, Toul Kork, Phnom Penh');
  });

  testWidgets('back returns to the vehicle', (tester) async {
    await _openBuy(tester);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();

    expect(find.byType(VehicleDetailsScreen), findsOneWidget);
  });

  testWidgets('Continue opens a placeholder', (tester) async {
    await _openBuy(tester);
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(find.byType(VehicleOptionNextScreen), findsOneWidget);
  });

  for (final language in ['en', 'km']) {
    for (final textScale in [1.0, 1.3, 2.0]) {
      testWidgets('fits a small phone at ${textScale}x ($language)', (
        tester,
      ) async {
        await _openBuy(
          tester,
          language: language,
          textScale: textScale,
          size: const Size(320, 568),
        );

        expect(tester.takeException(), isNull);
        expect(find.byType(BuyVehicleScreen), findsOneWidget);
      });
    }
  }
}
