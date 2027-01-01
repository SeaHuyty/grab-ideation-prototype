import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grab_driver/core/driver_api.dart';
import 'package:grab_driver/features/loans/data/models/my_loan.dart';
import 'package:grab_driver/features/loans/data/models/vehicle.dart';
import 'package:grab_driver/features/loans/data/repository/api_my_loan_repository.dart';
import 'package:grab_driver/features/loans/data/repository/mock_my_loan_repository.dart';
import 'package:grab_driver/features/loans/data/repository/my_loan_repository.dart';
import 'package:grab_driver/features/loans/presentation/screens/my_loan_screen.dart';
import 'package:grab_driver/l10n/app_localizations.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

Map<String, Object?> _loanJson({double payNow = 6}) => {
  'id': 'l',
  'vehicle': {
    'id': 'wego',
    'name': 'WEGO',
    'brand': 'WEGO',
    'type': 'tukTuk',
    'price': 3900,
  },
  'dailyPayment': 3,
  'totalAmount': 3240,
  'startsOn': '2027-01-05',
  'today': '2027-01-10',
  'paidDays': ['2027-01-05', '2027-01-06', '2027-01-07'],
  'missedDays': ['2027-01-08', '2027-01-09'],
  'pausedDays': <String>[],
  'payNowAmount': payNow,
  'paidOff': false,
  'autoPay': false,
};

ApiMyLoanRepository _api(Map<String, (int, Object)> routes) =>
    ApiMyLoanRepository(
      api: DriverApi(
        client: MockClient((request) async {
          final route = routes['${request.method} ${request.url.path}'];
          if (route == null) return http.Response('{}', 404);
          final (status, data) = route;
          return http.Response.bytes(
            utf8.encode(jsonEncode({'success': true, 'data': data})),
            status,
          );
        }),
        baseUrl: 'http://api.test',
        driverId: 'x',
      ),
    );

/// Records payments, and can have nothing to pay.
class _PayRepository extends MockMyLoanRepository {
  _PayRepository({this.nothingToPay = false}) : super(hasLoan: true);

  final bool nothingToPay;
  int payments = 0;
  final autoPayChanges = <bool>[];

  @override
  Future<MyLoan> setAutoPay(bool on) {
    autoPayChanges.add(on);
    return super.setAutoPay(on);
  }

  @override
  Future<MyLoan> pay() {
    payments++;
    if (nothingToPay) throw const NothingToPayException();
    return super.pay();
  }
}

Widget _app(Widget home, {String language = 'en'}) => MaterialApp(
  locale: Locale(language),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: home,
);

void main() {
  group('ApiMyLoanRepository', () {
    test('reads the loan, with the days as plain dates', () async {
      final loan = await _api({
        'GET /drivers/me/loan': (200, _loanJson()),
      }).fetchMyLoan();

      expect(loan!.vehicle.type, VehicleType.tukTuk);
      expect(loan.vehicle.imageAsset, 'assets/images/vehicles/wego.png');
      expect(loan.today, DateTime(2027, 1, 10));
      expect(loan.missedDays, [DateTime(2027, 1, 8), DateTime(2027, 1, 9)]);
      expect(loan.totalAmount, 3240);
      expect(loan.payNowAmount, 6);
    });

    test('turns auto-pay on', () async {
      final loan = await _api({
        'PATCH /drivers/me/loan/auto-pay': (
          200,
          {..._loanJson(payNow: 3), 'autoPay': true},
        ),
      }).setAutoPay(true);

      expect(loan.autoPay, isTrue);
      expect(loan.payNowAmount, 3);
    });

    test('has no loan before one is approved', () async {
      expect(await _api({}).fetchMyLoan(), isNull);
    });

    test('pays, and says when there is nothing to pay', () async {
      final paid = await _api({
        'POST /drivers/me/loan/payments': (200, _loanJson(payNow: 0)),
      }).pay();
      expect(paid.payNowAmount, 0);

      expect(
        _api({'POST /drivers/me/loan/payments': (409, {})}).pay(),
        throwsA(isA<NothingToPayException>()),
      );
    });
  });

  group('My loan', () {
    Future<MyLoan> sampleLoan() async =>
        (await const MockMyLoanRepository(hasLoan: true).fetchMyLoan())!;

    testWidgets('pays today and one missed day, then says so', (tester) async {
      tester.view.physicalSize = const Size(375, 812);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final repository = _PayRepository();
      MyLoan? paidLoan;
      await tester.pumpWidget(
        _app(
          MyLoanScreen(
            loan: await sampleLoan(),
            repository: repository,
            onPaid: (loan) => paidLoan = loan,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text(r'Pay $6'), findsOneWidget);
      await tester.tap(find.text(r'Pay $6'));
      await tester.pumpAndSettle();

      expect(repository.payments, 1);
      expect(find.text(r'Paid $6 from your Grab earnings.'), findsOneWidget);
      expect(paidLoan!.missedDays, hasLength(1));
      // Today is paid; one missed day can still be paid.
      expect(find.text(r'Pay $3'), findsOneWidget);
    });

    testWidgets('lets the driver choose auto-pay or paying by hand', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(375, 812);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final repository = _PayRepository();
      MyLoan? changed;
      await tester.pumpWidget(
        _app(
          MyLoanScreen(
            loan: await sampleLoan(),
            repository: repository,
            onPaid: (loan) => changed = loan,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Auto-pay from my Grab earnings'), findsOneWidget);
      expect(
        find.text('Tap Pay each day. A day you forget is missed.'),
        findsOneWidget,
      );

      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();

      expect(repository.autoPayChanges, [true]);
      expect(changed!.autoPay, isTrue);
      expect(
        find.text(r'$3 is taken each day. Pay missed days yourself.'),
        findsOneWidget,
      );
    });

    testWidgets('says when there is nothing to pay', (tester) async {
      tester.view.physicalSize = const Size(375, 812);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        _app(
          MyLoanScreen(
            loan: await sampleLoan(),
            repository: _PayRepository(nothingToPay: true),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text(r'Pay $6'));
      await tester.pumpAndSettle();
      expect(find.text('Nothing to pay right now.'), findsOneWidget);
    });

    testWidgets('only shows the loan without a way to pay', (tester) async {
      tester.view.physicalSize = const Size(375, 812);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(_app(MyLoanScreen(loan: await sampleLoan())));
      await tester.pumpAndSettle();

      expect(find.text('Done'), findsOneWidget);
      expect(find.textContaining('Pay '), findsNothing);
      expect(find.byType(Switch), findsNothing);
    });
  });
}
