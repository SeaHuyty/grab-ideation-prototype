import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grab_driver/core/locale/locale_controller.dart';
import 'package:grab_driver/features/home/presentation/screens/home_screen.dart';
import 'package:grab_driver/features/loans/presentation/screens/application_approved_screen.dart';
import 'package:grab_driver/features/loans/presentation/screens/application_sent_screen.dart';
import 'package:grab_driver/features/loans/presentation/screens/check_and_apply_screen.dart';
import 'package:grab_driver/features/loans/presentation/screens/compare_loan_offers_screen.dart';
import 'package:grab_driver/features/loans/presentation/screens/daily_auto_loan_screen.dart';
import 'package:grab_driver/features/loans/presentation/screens/what_to_bring_screen.dart';
import 'package:grab_driver/features/loans/presentation/widgets/loan_offer_card.dart';
import 'package:grab_driver/features/switch_save/presentation/screens/my_savings_screen.dart';
import 'package:grab_driver/features/test_drive/data/repository/mock_test_drive_repository.dart';
import 'package:grab_driver/features/test_drive/presentation/screens/test_drive_details_screen.dart';
import 'package:grab_driver/features/test_drive/presentation/screens/test_drive_events_screen.dart';
import 'package:grab_driver/features/vehicles/presentation/screens/rent_vehicle_screen.dart';
import 'package:grab_driver/features/vehicles/presentation/screens/vehicle_details_screen.dart';
import 'package:grab_driver/features/vehicles/presentation/screens/vehicle_list_screen.dart';
import 'package:grab_driver/main.dart';
import 'package:grab_driver/shared/ui/consent_checkbox.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Walks through the whole app by tapping, as a driver would.
void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> goBack(WidgetTester tester) =>
      tap(tester, find.byTooltip('Back').last);

  Future<void> openVehicles(WidgetTester tester) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MyApp(
        localeController: LocaleController(),
        testDriveRepository: const MockTestDriveRepository(),
        map: const ColoredBox(color: Colors.grey),
      ),
    );
    await tester.pumpAndSettle();
    await tap(tester, find.text('Get started'));
    expect(find.byType(VehicleListScreen), findsOneWidget);
  }

  Future<void> openSavings(WidgetTester tester) async {
    await openVehicles(tester);
    await tap(tester, find.text('See your savings'));
    expect(find.byType(MySavingsScreen), findsOneWidget);
  }

  Future<void> openWego(WidgetTester tester) async {
    await openVehicles(tester);
    await tap(tester, find.text('WEGO').last);
    expect(find.byType(VehicleDetailsScreen), findsOneWidget);
  }

  testWidgets('daily auto-loan, from home and back to home', (tester) async {
    await openWego(tester);
    // WEGO's daily auto-loan fits $22 a day, so it's the suggestion.
    await tap(tester, find.text(r'Daily auto-loan · $3 / day'));
    expect(find.byType(DailyAutoLoanScreen), findsOneWidget);
    await tap(tester, find.byType(FilledButton));
    expect(find.byType(CheckAndApplyScreen), findsOneWidget);
    await tap(tester, find.byType(ConsentCheckbox));
    await tap(tester, find.byType(FilledButton));
    expect(find.byType(ApplicationSentScreen), findsOneWidget);
    await tap(tester, find.byType(FilledButton));
    expect(find.byType(ApplicationApprovedScreen), findsOneWidget);
    await tap(tester, find.byType(FilledButton));
    expect(find.byType(WhatToBringScreen), findsOneWidget);
    await tap(tester, find.byType(FilledButton).last);
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('comparing loans, renting, and back to home', (tester) async {
    await openWego(tester);
    await tap(tester, find.text('Auto-loan'));
    expect(find.byType(CompareLoanOffersScreen), findsOneWidget);
    expect(find.byType(LoanOfferCard), findsWidgets);
    await goBack(tester);

    await tap(tester, find.text('Rent'));
    expect(find.byType(RentVehicleScreen), findsOneWidget);
    await goBack(tester);
    expect(find.byType(VehicleDetailsScreen), findsOneWidget);
    await goBack(tester);
    expect(find.byType(VehicleListScreen), findsOneWidget);
    await goBack(tester);
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('the vehicle list cards open the savings and test drives', (
    tester,
  ) async {
    await openVehicles(tester);
    expect(find.text(r'$4.50'), findsOneWidget);

    await tap(tester, find.text('See test drives'));
    expect(find.byType(TestDriveEventsScreen), findsOneWidget);
    await tap(tester, find.text('EVs for you'));
    expect(find.byType(VehicleListScreen), findsOneWidget);

    await tap(tester, find.text('See your savings'));
    expect(find.byType(MySavingsScreen), findsOneWidget);
    await goBack(tester);
    expect(find.byType(VehicleListScreen), findsOneWidget);
  });

  testWidgets('test drives lead to the EVs and back', (tester) async {
    await openSavings(tester);
    await tap(tester, find.text('Just want a test drive? See events ›'));
    expect(find.byType(TestDriveEventsScreen), findsOneWidget);

    await tap(tester, find.text('Until 4 Dec 2026'));
    expect(find.byType(TestDriveDetailsScreen), findsOneWidget);
    await goBack(tester);

    // Back on the same vehicle list, not a new one on top.
    await tap(tester, find.text('EVs for you'));
    expect(find.byType(VehicleListScreen), findsOneWidget);
    expect(find.byType(TestDriveEventsScreen), findsNothing);
    expect(find.byType(MySavingsScreen), findsNothing);
    await goBack(tester);
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('See EVs goes back to the vehicle list it came from', (
    tester,
  ) async {
    await openVehicles(tester);
    await tap(tester, find.text('TVS'));
    await tap(tester, find.text('See your savings'));
    await tap(tester, find.text('See EVs for your tuk-tuk'));

    expect(find.byType(MySavingsScreen), findsNothing);
    expect(find.byType(VehicleListScreen), findsOneWidget);
    // The brand chosen before is still chosen.
    expect(find.text('TVS King EV MAX'), findsOneWidget);
    expect(find.text('Mahindra Treo'), findsNothing);
    await goBack(tester);
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('a chosen language is remembered after a restart', (
    tester,
  ) async {
    await LocaleController().change(LocaleController.khmer);
    final restarted = LocaleController();
    await restarted.load();
    expect(restarted.value, LocaleController.khmer);
  });
}
