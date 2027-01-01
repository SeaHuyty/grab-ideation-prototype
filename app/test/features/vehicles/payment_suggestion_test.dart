import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grab_driver/core/driver_api.dart';
import 'package:grab_driver/features/loans/data/repository/mock_loan_repository.dart';
import 'package:grab_driver/features/loans/presentation/screens/daily_auto_loan_screen.dart';
import 'package:grab_driver/features/vehicles/data/models/payment_options.dart';
import 'package:grab_driver/features/vehicles/data/repository/api_payment_options_repository.dart';
import 'package:grab_driver/features/vehicles/data/repository/mock_vehicle_repository.dart';
import 'package:grab_driver/features/vehicles/data/repository/payment_options_repository.dart';
import 'package:grab_driver/features/vehicles/presentation/screens/rent_vehicle_screen.dart';
import 'package:grab_driver/features/vehicles/presentation/screens/vehicle_details_loader.dart';
import 'package:grab_driver/features/vehicles/presentation/widgets/purchase_option_card.dart';
import 'package:grab_driver/features/vehicles/presentation/widgets/suggested_option_card.dart';
import 'package:grab_driver/l10n/app_localizations.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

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

/// Answers with [suggested], or fails when [fails] is set.
class _FakeRepository implements PaymentOptionsRepository {
  const _FakeRepository({this.suggested, this.fails = false});

  final PaymentOption? suggested;
  final bool fails;

  @override
  Future<PaymentOptions> fetchPaymentOptions({
    required String vehicleId,
  }) async {
    if (fails) throw Exception('offline');
    return PaymentOptions(earningsPerDay: 22, suggested: suggested);
  }
}

const _rent = PaymentOption(
  kind: PaymentKind.rent,
  lender: 'WEGO',
  deposit: 150,
  payment: 70,
  paymentPeriod: PaymentPeriod.month,
  dailyCost: 2.33,
  sharePercent: 11,
  keepPerDay: 19.67,
);

Widget _wego(PaymentOptionsRepository repository, {String language = 'en'}) =>
    _app(
      VehicleDetailsLoader(
        repository: const MockVehicleRepository(),
        loanRepository: const MockLoanRepository(),
        vehicleId: 'wego',
        paymentOptionsRepository: repository,
      ),
      language: language,
    );

List<String> _otherWays(WidgetTester tester) => [
  for (final card in tester.widgetList<PurchaseOptionCard>(
    find.byType(PurchaseOptionCard),
  ))
    card.title,
];

void main() {
  testWidgets('suggests the daily auto-loan as in the design', (tester) async {
    _setPhoneSize(tester, const Size(375, 812));
    await tester.pumpWidget(_wego(const MockPaymentOptionsRepository()));
    await tester.pumpAndSettle();

    for (final text in [
      'Suggested for you',
      r'Daily auto-loan · $3 / day',
      '14% of your \$22 a day · you still keep \$19.\n'
          'Low deposit, fits your earnings.',
      'Other ways',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
    // The suggested way isn't listed again.
    expect(_otherWays(tester), ['Auto-loan', 'Rent', 'Buy']);
  });

  testWidgets('shows the same in Khmer', (tester) async {
    _setPhoneSize(tester, const Size(375, 812));
    await tester.pumpWidget(
      _wego(const MockPaymentOptionsRepository(), language: 'km'),
    );
    await tester.pumpAndSettle();

    expect(find.text('ណែនាំសម្រាប់អ្នក'), findsOneWidget);
    expect(find.text(r'បង់រំលោះ ជាប្រចាំថ្ងៃ · $3 / ថ្ងៃ'), findsOneWidget);
    expect(find.text('វិធីផ្សេងទៀត'), findsOneWidget);
    expect(
      find.textContaining(r'14% នៃចំណូល $22 ក្នុងមួយថ្ងៃ'),
      findsOneWidget,
    );
  });

  testWidgets('tapping the suggestion opens the daily auto-loan', (
    tester,
  ) async {
    _setPhoneSize(tester, const Size(375, 812));
    await tester.pumpWidget(_wego(const MockPaymentOptionsRepository()));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byType(SuggestedOptionCard));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(SuggestedOptionCard));
    await tester.pumpAndSettle();

    expect(find.byType(DailyAutoLoanScreen), findsOneWidget);
  });

  testWidgets('labels rent as a way to start', (tester) async {
    _setPhoneSize(tester, const Size(375, 812));
    await tester.pumpWidget(_wego(const _FakeRepository(suggested: _rent)));
    await tester.pumpAndSettle();

    expect(find.text('Start by renting'), findsOneWidget);
    expect(find.text(r'Rent · $70 / month'), findsOneWidget);
    // A monthly payment also says what it comes to a day.
    expect(
      find.textContaining(r'About $2.33 a day · 11% of your $22 a day'),
      findsOneWidget,
    );
    // $150 is under 20% of the $3,900 price.
    expect(find.textContaining('Low deposit'), findsOneWidget);
    expect(_otherWays(tester), ['Auto-loan', 'Daily auto-loan', 'Buy']);

    await tester.ensureVisible(find.byType(SuggestedOptionCard));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(SuggestedOptionCard));
    await tester.pumpAndSettle();
    expect(find.byType(RentVehicleScreen), findsOneWidget);
  });

  testWidgets('does not claim a low deposit it does not know', (tester) async {
    _setPhoneSize(tester, const Size(375, 812));
    const unknownDeposit = PaymentOption(
      kind: PaymentKind.autoLoan,
      lender: 'Woori Bank',
      deposit: null,
      payment: 125,
      paymentPeriod: PaymentPeriod.month,
      dailyCost: 4.17,
      sharePercent: 19,
      keepPerDay: 17.83,
    );
    await tester.pumpWidget(
      _wego(const _FakeRepository(suggested: unknownDeposit)),
    );
    await tester.pumpAndSettle();

    expect(find.text(r'Auto-loan · $125 / month'), findsOneWidget);
    expect(find.textContaining('Fits your earnings.'), findsOneWidget);
    expect(find.textContaining('Low deposit'), findsNothing);
  });

  for (final (name, repository) in [
    ('nothing fits', const _FakeRepository()),
    ('the suggestion cannot load', const _FakeRepository(fails: true)),
  ]) {
    testWidgets('lists every way when $name', (tester) async {
      _setPhoneSize(tester, const Size(375, 812));
      await tester.pumpWidget(_wego(repository));
      await tester.pumpAndSettle();

      expect(find.byType(SuggestedOptionCard), findsNothing);
      expect(find.text('Other ways'), findsNothing);
      expect(_otherWays(tester), [
        'Auto-loan',
        'Daily auto-loan',
        'Rent',
        'Buy',
      ]);
    });
  }

  for (final language in ['en', 'km']) {
    testWidgets('fits a small phone with large text ($language)', (
      tester,
    ) async {
      _setPhoneSize(tester, const Size(320, 568));
      await tester.pumpWidget(
        _app(
          const VehicleDetailsLoader(
            repository: MockVehicleRepository(),
            loanRepository: MockLoanRepository(),
            vehicleId: 'wego',
            paymentOptionsRepository: MockPaymentOptionsRepository(),
          ),
          language: language,
          textScale: 1.3,
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });
  }

  test('ApiPaymentOptionsRepository reads the suggestion', () async {
    late http.Request sent;
    final client = MockClient((request) async {
      sent = request;
      return http.Response.bytes(
        utf8.encode(
          jsonEncode({
            'success': true,
            'message': '',
            'data': {
              'earningsPerDay': 22,
              'affordableSharePercent': 25,
              'suggested': {
                'id': 'x',
                'type': 'dailyAutoLoan',
                'lender': 'Grab',
                'deposit': 780,
                'payment': 3,
                'paymentPeriod': 'day',
                'termMonths': 36,
                'dailyCost': 3,
                'sharePercent': 14,
                'keepPerDay': 19,
                'affordable': true,
              },
              'options': [],
            },
          }),
        ),
        200,
      );
    });
    final repository = ApiPaymentOptionsRepository(
      api: DriverApi(
        client: client,
        baseUrl: 'http://api.test',
        driverId: '0b6a3f5e-8c1d-4f2a-9b3e-5d7c1a2e4f60',
      ),
    );

    final options = await repository.fetchPaymentOptions(vehicleId: 'wego');

    expect(sent.url.path, '/drivers/me/vehicles/wego/payment-options');
    expect(options.earningsPerDay, 22);
    expect(options.suggested?.kind, PaymentKind.dailyAutoLoan);
    expect(options.suggested?.keepPerDay, 19);
  });
}
