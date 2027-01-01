import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grab_driver/features/loans/data/models/daily_loan_offer.dart';
import 'package:grab_driver/features/loans/data/models/driver_profile.dart';
import 'package:grab_driver/features/loans/data/models/loan_application.dart';
import 'package:grab_driver/features/loans/data/models/loan_approval.dart';
import 'package:grab_driver/features/loans/data/models/loan_comparison.dart';
import 'package:grab_driver/features/loans/data/models/loan_offer.dart';
import 'package:grab_driver/features/loans/data/models/loan_partner.dart';
import 'package:grab_driver/features/loans/data/models/loan_plan.dart';
import 'package:grab_driver/features/loans/data/models/vehicle.dart';
import 'package:grab_driver/features/loans/data/repository/loan_repository.dart';
import 'package:grab_driver/features/loans/data/repository/mock_loan_repository.dart';
import 'package:grab_driver/features/loans/presentation/screens/compare_loan_offers_loader.dart';
import 'package:grab_driver/features/loans/presentation/screens/compare_loan_offers_screen.dart';
import 'package:grab_driver/features/loans/presentation/screens/what_to_bring_screen.dart';
import 'package:grab_driver/shared/ui/app_colors.dart';
import 'package:grab_driver/features/loans/presentation/widgets/loan_offer_card.dart';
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

void _expectInCard(int card, List<String> texts) {
  for (final text in texts) {
    expect(
      find.descendant(
        of: find.byType(LoanOfferCard).at(card),
        matching: find.text(text),
      ),
      findsOneWidget,
      reason: text,
    );
  }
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
  Future<LoanComparison> fetchLoanComparison({
    required String vehicleId,
  }) async {
    calls++;
    if (calls == 1) throw Exception('offline');
    return const MockLoanRepository().fetchLoanComparison(vehicleId: vehicleId);
  }

  @override
  Future<DriverProfile> fetchDriverProfile() => throw UnimplementedError();

  @override
  Future<LoanApplication> sendApplication({
    required Vehicle vehicle,
    required PaymentPlan plan,
  }) => throw UnimplementedError();

  @override
  Future<LoanApproval> fetchLoanApproval({required Vehicle vehicle}) =>
      throw UnimplementedError();

  @override
  Future<LoanPartner> fetchLoanPartner({required String name}) =>
      throw UnimplementedError();
}

void main() {
  const loader = CompareLoanOffersLoader(
    repository: MockLoanRepository(),
    vehicleId: 'wego',
  );

  testWidgets('shows both offers in English', (tester) async {
    _setPhoneSize(tester, const Size(375, 812));
    await tester.pumpWidget(_app(loader));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.pumpAndSettle();

    expect(find.text('What you need to pay'), findsOneWidget);
    expect(find.text('Listen'), findsNothing);
    expect(find.text(r'WEGO · $3,900'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.text('Auto-loan'),
      ),
      findsOneWidget,
    );
    expect(find.byType(LoanOfferCard), findsNWidgets(2));
    _expectInCard(0, [
      'WEGO offer',
      'Brand',
      'Pay upfront',
      r'$300',
      'Auto-loan',
      r'$100 / month · 3 years',
      'Bad CBC',
      'Accepted',
      'Apply · WEGO',
    ]);
    _expectInCard(1, [
      'WOORI Bank',
      'Lowest bank rate',
      'Bank',
      'Woori Bank',
      'Interest',
      '9.5% / year',
      'Monthly',
      r'$125 / month · 3 years',
      'Bad CBC',
      'Not accepted',
      'Apply · Woori Bank',
    ]);
  });

  testWidgets('shows both offers in Khmer', (tester) async {
    _setPhoneSize(tester, const Size(375, 812));
    await tester.pumpWidget(_app(loader, language: 'km'));
    await tester.pumpAndSettle();

    for (final text in ['បង់រំលោះ', 'ត្រូវបង់ប៉ុន្មាន?', r'WEGO · $3,900']) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
    _expectInCard(0, [
      'ការផ្ដល់ជូនពី WEGO',
      'ម៉ាក',
      'បង់មុន',
      r'$300',
      'កម្ចីស្វ័យប្រវត្តិ',
      r'$100 / ខែ · 3 ឆ្នាំ',
      'CBC មិនល្អ',
      'ទទួលយក',
      'ដាក់ពាក្យ · WEGO',
    ]);
    _expectInCard(1, [
      'ធនាគារ WOORI',
      'ការប្រាក់ទាបបំផុត',
      'ធនាគារ',
      'Woori Bank',
      'ការប្រាក់',
      '9.5% / ឆ្នាំ',
      'បង់ប្រចាំខែ',
      r'$125 / ខែ · 3 ឆ្នាំ',
      'CBC មិនល្អ',
      'មិនទទួលយក',
      'ដាក់ពាក្យ · Woori Bank',
    ]);
  });

  testWidgets('shows bad CBC in green or red', (tester) async {
    await tester.pumpWidget(_app(loader));
    await tester.pumpAndSettle();

    Color? colorOf(String text) =>
        tester.widget<Text>(find.text(text)).style?.color;
    expect(colorOf('Accepted'), AppColors.green);
    expect(colorOf('Not accepted'), AppColors.red);
  });

  for (final name in ['WEGO', 'Woori Bank']) {
    testWidgets('the whole Apply row for $name opens the next step', (
      tester,
    ) async {
      _setPhoneSize(tester, const Size(375, 812));
      await tester.pumpWidget(_app(loader));
      await tester.pumpAndSettle();

      // Taps the empty middle of the row, away from the text and the arrow.
      final row = find.ancestor(
        of: find.text('Apply · $name'),
        matching: find.byType(InkWell),
      );
      expect(tester.getSize(row).width, greaterThan(335));
      await tester.tapAt(tester.getCenter(row) + const Offset(110, 0));
      await tester.pumpAndSettle();

      expect(find.byType(WhatToBringScreen), findsOneWidget);
    });
  }

  testWidgets('shows any vehicle and offers it is given', (tester) async {
    BankLoanOffer bank(String shortName, double interest) => BankLoanOffer(
      name: '$shortName Bank',
      shortName: shortName,
      logoAsset: 'assets/images/partners/missing.png',
      yearlyInterestPercent: interest,
      monthlyPayment: 90.5,
      termYears: 1,
      acceptsBadCbc: true,
    );
    _setPhoneSize(tester, const Size(375, 812));
    await tester.pumpWidget(
      _app(
        CompareLoanOffersScreen(
          repository: const MockLoanRepository(),
          comparison: LoanComparison(
            vehicle: const Vehicle(
              id: 'volt',
              name: 'Volt',
              brand: 'Volt',
              type: VehicleType.tukTuk,
              price: 5000,
              imageAsset: 'assets/images/vehicles/missing.png',
            ),
            offers: [bank('First', 12), bank('Second', 8)],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(r'Volt · $5,000'), findsOneWidget);
    _expectInCard(0, ['12% / year', r'$90.50 / month · 1 year']);
    _expectInCard(1, ['8% / year', 'Lowest bank rate']);
    expect(find.text('Lowest bank rate'), findsOneWidget);
    expect(find.byIcon(Icons.business_outlined), findsNWidgets(2));
  });

  testWidgets('can retry after a failed load', (tester) async {
    await tester.pumpWidget(
      _app(
        CompareLoanOffersLoader(
          repository: _FailsOnceRepository(),
          vehicleId: 'wego',
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Could not load the loan offers'), findsOneWidget);

    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();

    expect(find.byType(CompareLoanOffersScreen), findsOneWidget);
  });

  for (final language in ['en', 'km']) {
    for (final textScale in [1.3, 2.0]) {
      testWidgets('scrolls on a small phone at ${textScale}x ($language)', (
        tester,
      ) async {
        _setPhoneSize(tester, const Size(320, 568));
        await tester.pumpWidget(
          _app(loader, language: language, textScale: textScale),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        final apply = find.textContaining('· Woori Bank');
        await tester.ensureVisible(apply);
        await tester.pumpAndSettle();
        await tester.tap(apply);
        await tester.pumpAndSettle();
        expect(find.byType(WhatToBringScreen), findsOneWidget);
      });
    }
  }
}
