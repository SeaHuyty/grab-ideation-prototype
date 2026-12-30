import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grab_driver/features/loans/data/repository/mock_loan_repository.dart';
import 'package:grab_driver/features/loans/presentation/screens/application_approved_screen.dart';
import 'package:grab_driver/features/loans/presentation/screens/application_sent_screen.dart';
import 'package:grab_driver/features/loans/presentation/screens/check_and_apply_screen.dart';
import 'package:grab_driver/features/loans/presentation/screens/what_to_bring_screen.dart';
import 'package:grab_driver/features/vehicles/data/repository/mock_vehicle_repository.dart';
import 'package:grab_driver/features/vehicles/presentation/screens/rent_vehicle_screen.dart';
import 'package:grab_driver/features/vehicles/presentation/screens/vehicle_details_loader.dart';
import 'package:grab_driver/features/vehicles/presentation/screens/vehicle_details_screen.dart';
import 'package:grab_driver/features/vehicles/presentation/widgets/purchase_option_card.dart';
import 'package:grab_driver/l10n/app_localizations.dart';
import 'package:grab_driver/shared/ui/consent_checkbox.dart';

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

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void _expectTexts(List<String> texts) {
  for (final text in texts) {
    expect(find.text(text), findsOneWidget, reason: text);
  }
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

  testWidgets('applies for the rent and shows what to bring', (tester) async {
    await _openRent(tester);

    await _tap(tester, find.text('Continue'));
    expect(find.byType(CheckAndApplyScreen), findsOneWidget);
    _expectTexts([
      'Rent',
      'Sok Dara',
      r'$20 / day',
      'WEGO · rent',
      r'$70 / month · 12 months',
    ]);

    // Nothing is sent until the driver agrees.
    await _tap(tester, find.text('Apply'));
    expect(find.byType(CheckAndApplyScreen), findsOneWidget);
    await _tap(tester, find.byType(ConsentCheckbox));
    await _tap(tester, find.text('Apply'));

    expect(find.byType(ApplicationSentScreen), findsOneWidget);
    _expectTexts(['Rent', 'Application sent']);

    await _tap(tester, find.text('OK'));
    expect(find.byType(ApplicationApprovedScreen), findsOneWidget);
    _expectTexts([
      'Rent',
      'WEGO electric tuk-tuk · rent',
      'You pay every month',
      r'$70',
      "You don't own it · give it back when the contract ends",
    ]);
    expect(find.textContaining('loan'), findsNothing);

    await _tap(tester, find.text('What to bring'));
    expect(find.byType(WhatToBringScreen), findsOneWidget);
    _expectTexts(['Visit WEGO to finish', r'Upfront payment · $150']);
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

        await _tap(tester, find.byType(FilledButton));
        expect(find.byType(CheckAndApplyScreen), findsOneWidget);
        expect(tester.takeException(), isNull);
        await _tap(tester, find.byType(ConsentCheckbox));
        await _tap(tester, find.byType(FilledButton));
        expect(find.byType(ApplicationSentScreen), findsOneWidget);
        expect(tester.takeException(), isNull);
        await _tap(tester, find.byType(FilledButton));
        expect(find.byType(ApplicationApprovedScreen), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }
}
