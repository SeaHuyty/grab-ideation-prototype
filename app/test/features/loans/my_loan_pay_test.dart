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

    test('reads the plan agreed with staff and the last reminder', () async {
      final loan = await _api({
        'GET /drivers/me/loan': (
          200,
          {
            ..._loanJson(),
            'plan': {
              'type': 'pause',
              'endsOn': '2027-01-12',
              'reason': 'repair',
            },
            'lastReminderOn': '2027-01-09',
          },
        ),
      }).fetchMyLoan();

      expect(loan!.plan!.kind, LoanPlanKind.pause);
      expect(loan.plan!.endsOn, DateTime(2027, 1, 12));
      expect(loan.plan!.reason, PauseReasonKind.repair);
      expect(loan.lastReminderOn, DateTime(2027, 1, 9));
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

  group('What Grab agreed', () {
    MyLoan loanWith({LoanPlanNotice? plan, DateTime? lastReminderOn}) => MyLoan(
      vehicle: const Vehicle(
        id: 'wego',
        name: 'WEGO',
        brand: 'WEGO',
        type: VehicleType.tukTuk,
        price: 3900,
        imageAsset: 'missing',
      ),
      dailyPayment: 3,
      totalAmount: 3240,
      today: DateTime(2027, 1, 10),
      paidDays: [DateTime(2027, 1, 5)],
      missedDays: [DateTime(2027, 1, 8), DateTime(2027, 1, 9)],
      plan: plan,
      lastReminderOn: lastReminderOn,
    );

    Future<void> open(
      WidgetTester tester,
      MyLoan loan, {
      String language = 'en',
    }) async {
      tester.view.physicalSize = const Size(375, 812);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        _app(MyLoanScreen(loan: loan), language: language),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('shows a pause', (tester) async {
      await open(
        tester,
        loanWith(
          plan: LoanPlanNotice(
            kind: LoanPlanKind.pause,
            endsOn: DateTime(2027, 1, 12),
            reason: PauseReasonKind.repair,
          ),
        ),
      );
      expect(
        find.text(
          'Payments paused until 12 Jan (repair). Nothing is due until then.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('shows a catch-up at twice the daily payment', (tester) async {
      await open(
        tester,
        loanWith(
          plan: LoanPlanNotice(
            kind: LoanPlanKind.catchUp,
            endsOn: DateTime(2027, 1, 12),
          ),
        ),
      );
      expect(
        find.text(r'Catch-up agreed with Grab: $6 a day until 12 Jan.'),
        findsOneWidget,
      );
    });

    testWidgets('shows the last reminder while days are missed', (
      tester,
    ) async {
      await open(tester, loanWith(lastReminderOn: DateTime(2027, 1, 9)));
      expect(
        find.text('Grab reminded you about missed days on 9 Jan.'),
        findsOneWidget,
      );
    });

    testWidgets('shows the pause in Khmer', (tester) async {
      await open(
        tester,
        loanWith(
          plan: LoanPlanNotice(
            kind: LoanPlanKind.pause,
            endsOn: DateTime(2027, 1, 12),
            reason: PauseReasonKind.illness,
          ),
        ),
        language: 'km',
      );
      expect(find.textContaining('ការបង់ត្រូវផ្អាក'), findsOneWidget);
      expect(find.textContaining('(ឈឺ)'), findsOneWidget);
    });

    testWidgets('shows nothing without a plan or reminder', (tester) async {
      await open(tester, loanWith());
      expect(find.textContaining('paused until'), findsNothing);
      expect(find.textContaining('reminded you'), findsNothing);
    });
  });
}
