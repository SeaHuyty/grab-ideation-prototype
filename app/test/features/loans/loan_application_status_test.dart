import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grab_driver/core/driver_api.dart';
import 'package:grab_driver/features/loans/data/models/driver_profile.dart';
import 'package:grab_driver/features/loans/data/models/loan_application.dart';
import 'package:grab_driver/features/loans/data/models/loan_plan.dart';
import 'package:grab_driver/features/loans/data/models/vehicle.dart';
import 'package:grab_driver/features/loans/data/repository/api_loan_repository.dart';
import 'package:grab_driver/features/loans/data/repository/mock_loan_repository.dart';
import 'package:grab_driver/features/loans/presentation/screens/application_answer_screen.dart';
import 'package:grab_driver/features/loans/presentation/screens/application_approved_loader.dart';
import 'package:grab_driver/features/loans/presentation/screens/application_approved_screen.dart';
import 'package:grab_driver/features/loans/presentation/screens/check_and_apply_screen.dart';
import 'package:grab_driver/l10n/app_localizations.dart';
import 'package:grab_driver/shared/ui/consent_checkbox.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

const _wego = Vehicle(
  id: 'wego',
  name: 'WEGO',
  brand: 'WEGO',
  type: VehicleType.tukTuk,
  price: 3900,
  imageAsset: 'missing',
);

const _dailyLoan = LoanPlan(
  depositPercent: 20,
  dailyEarnings: 22,
  dailyPayment: 3,
  termMonths: 36,
);

const _rent = RentOffer(
  deposit: 150,
  monthlyPayment: 70,
  contractMonths: 12,
  dailyEarnings: 22,
);

Widget _app(Widget home, {String language = 'en'}) => MaterialApp(
  locale: Locale(language),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: home,
);

void _setPhoneSize(WidgetTester tester) {
  tester.view.physicalSize = const Size(375, 812);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

/// Answers each status request with the next of [results].
class _StatusRepository extends MockLoanRepository {
  _StatusRepository(this.results, {this.conflict = false});

  final List<LoanApplicationResult> results;
  final bool conflict;
  int statusCalls = 0;

  @override
  Future<LoanApplication> sendApplication({
    required Vehicle vehicle,
    required PaymentPlan plan,
  }) async {
    if (conflict) throw const ApplicationConflictException();
    return super.sendApplication(vehicle: vehicle, plan: plan);
  }

  @override
  Future<LoanApplicationResult> fetchApplicationResult({
    required Vehicle vehicle,
    required PaymentPlan plan,
  }) async {
    final result = results[statusCalls.clamp(0, results.length - 1)];
    statusCalls++;
    return result;
  }
}

/// A fake backend that answers [routes] ("METHOD /path") and records requests.
({MockClient client, List<http.Request> requests}) _backend(
  Map<String, (int, Object)> routes,
) {
  final requests = <http.Request>[];
  final client = MockClient((request) async {
    requests.add(request);
    final route = routes['${request.method} ${request.url.path}'];
    if (route == null) return http.Response('{}', 404);
    final (status, data) = route;
    return http.Response.bytes(
      utf8.encode(jsonEncode({'success': true, 'message': '', 'data': data})),
      status,
    );
  });
  return (client: client, requests: requests);
}

ApiLoanRepository _api(http.Client client) => ApiLoanRepository(
  api: DriverApi(client: client, baseUrl: 'http://api.test', driverId: 'x'),
);

Map<String, Object?> _latest(String status, [Object? rejection]) => {
  'id': 'a',
  'status': status,
  'appliedAt': '2027-01-01T01:00:00.000Z',
  'reviewedAt': null,
  'vehicle': {'id': 'wego', 'name': 'WEGO'},
  'deposit': 780,
  'dailyPayment': 3,
  'termMonths': 36,
  'rejection': rejection,
};

void main() {
  group('ApiLoanRepository', () {
    test('sends a daily auto-loan application for the vehicle', () async {
      final backend = _backend({
        'POST /drivers/me/loan-applications': (201, _latest('pending')),
      });

      final application = await _api(
        backend.client,
      ).sendApplication(vehicle: _wego, plan: _dailyLoan);

      final request = backend.requests.single;
      expect(jsonDecode(request.body), {'vehicleId': 'wego'});
      expect(application.currentStep, LoanApplicationStep.grabCheck);
      expect(application.appliedAt.toUtc(), DateTime.utc(2027, 1, 1, 1));
    });

    test('keeps rent applications out of the backend', () async {
      final backend = _backend({});

      await _api(backend.client).sendApplication(vehicle: _wego, plan: _rent);
      final result = await _api(
        backend.client,
      ).fetchApplicationResult(vehicle: _wego, plan: _rent);

      expect(backend.requests, isEmpty);
      expect(result, isA<ApplicationApproved>());
    });

    test('has no latest application before the driver applies', () async {
      final backend = _backend({});
      expect(await _api(backend.client).fetchLatestApplication(), isNull);
    });

    test('reads the latest application for home', () async {
      final backend = _backend({
        'GET /drivers/me/loan-applications/latest': (
          200,
          _latest('rejected', {
            'reason': 'paymentTooHigh',
            'document': null,
            'note': null,
          }),
        ),
      });

      final summary = await _api(backend.client).fetchLatestApplication();

      expect(summary?.vehicleId, 'wego');
      expect(summary?.vehicleName, 'WEGO');
      expect(summary?.status, LoanApplicationStatus.rejected);
      expect(summary?.rejection?.reason, RejectionReason.paymentTooHigh);
    });

    test('says when the driver already applied', () async {
      final backend = _backend({
        'POST /drivers/me/loan-applications': (409, {}),
      });

      expect(
        _api(backend.client).sendApplication(vehicle: _wego, plan: _dailyLoan),
        throwsA(isA<ApplicationConflictException>()),
      );
    });

    test('reads each status', () async {
      Future<LoanApplicationResult> read(Map<String, Object?> latest) => _api(
        _backend({
          'GET /drivers/me/loan-applications/latest': (200, latest),
        }).client,
      ).fetchApplicationResult(vehicle: _wego, plan: _dailyLoan);

      expect(await read(_latest('pending')), isA<ApplicationPending>());
      expect(await read(_latest('approved')), isA<ApplicationApproved>());

      final rejected = await read(
        _latest('rejected', {
          'reason': 'documentExpired',
          'document': 'drivingLicence',
          'note': 'It expired on 31 Oct 2026.',
        }),
      );
      expect(rejected, isA<ApplicationRejected>());
      final rejection = (rejected as ApplicationRejected).rejection;
      expect(rejection.reason, RejectionReason.documentExpired);
      expect(rejection.document, DriverDocumentKind.drivingLicence);
      expect(rejection.note, 'It expired on 31 Oct 2026.');
    });

    final pickup = {
      'on': '2027-01-04',
      'showroom': {
        'id': 's',
        'name': 'WEGO shop, Toul Kork',
        'address': 'St. 289, Phnom Penh',
      },
    };

    test('shows the pickup staff arranged on approval', () async {
      final result = await _api(
        _backend({
          'GET /drivers/me/loan-applications/latest': (
            200,
            {..._latest('approved'), 'pickup': pickup, 'pickedUpOn': null},
          ),
        }).client,
      ).fetchApplicationResult(vehicle: _wego, plan: _dailyLoan);

      final approval = (result as ApplicationApproved).approval;
      expect(approval.pickupDate, DateTime(2027, 1, 4));
      expect(approval.pickupPlaceFor('en'), 'WEGO shop, Toul Kork');
      expect(approval.pickupPlaceFor('km'), 'WEGO shop, Toul Kork');
    });

    test('reads the pickup and the day it happened for home', () async {
      final summary = await _api(
        _backend({
          'GET /drivers/me/loan-applications/latest': (
            200,
            {
              ..._latest('approved'),
              'pickup': pickup,
              'pickedUpOn': '2027-01-04',
            },
          ),
        }).client,
      ).fetchLatestApplication();

      expect(summary!.pickup!.pickupDate, DateTime(2027, 1, 4));
      expect(summary.pickedUpOn, DateTime(2027, 1, 4));
      expect(
        LoanApplicationSummary.fromJson(_latest('pending')).pickup,
        isNull,
      );
    });
  });

  testWidgets('Check and apply says when the driver already applied', (
    tester,
  ) async {
    _setPhoneSize(tester);
    await tester.pumpWidget(
      _app(
        CheckAndApplyScreen(
          repository: _StatusRepository(const [], conflict: true),
          profile: const DriverProfile(
            name: 'Sok Dara',
            khmerName: 'សុខ ដារ៉ា',
            phone: '012 345 678',
            yearsDriving: 2,
            monthsDriving: 4,
            rating: 4.9,
          ),
          vehicle: _wego,
          plan: _dailyLoan,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byType(ConsentCheckbox));
    await tester.tap(find.byType(ConsentCheckbox));
    await tester.pump();
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();

    expect(
      find.text(
        "You already applied for a daily auto-loan, so you can't apply again for now.",
      ),
      findsOneWidget,
    );
  });

  group('After sending', () {
    Widget loader(_StatusRepository repository, {String language = 'en'}) =>
        _app(
          ApplicationApprovedLoader(
            repository: repository,
            vehicle: _wego,
            plan: _dailyLoan,
          ),
          language: language,
        );

    testWidgets('says Grab is still checking, with no button to poll', (
      tester,
    ) async {
      _setPhoneSize(tester);
      await tester.pumpWidget(
        loader(_StatusRepository(const [ApplicationPending()])),
      );
      await tester.pumpAndSettle();

      expect(find.text('Grab is still checking'), findsOneWidget);
      expect(
        find.text("We'll send you a message when there's an answer."),
        findsOneWidget,
      );
      expect(find.text('Back to home'), findsOneWidget);
      expect(find.text('Check again'), findsNothing);
    });

    testWidgets('shows the approval once approved', (tester) async {
      _setPhoneSize(tester);
      final approval = await const MockLoanRepository().fetchLoanApproval(
        vehicle: _wego,
      );
      await tester.pumpWidget(
        loader(_StatusRepository([ApplicationApproved(approval)])),
      );
      await tester.pumpAndSettle();

      expect(find.byType(ApplicationApprovedScreen), findsOneWidget);
    });

    testWidgets('says why it was rejected, with the note', (tester) async {
      _setPhoneSize(tester);
      await tester.pumpWidget(
        loader(
          _StatusRepository(const [
            ApplicationRejected(
              Rejection(
                reason: RejectionReason.documentExpired,
                document: DriverDocumentKind.drivingLicence,
                note: 'It expired on 31 Oct 2026.',
              ),
            ),
          ]),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text("Your application wasn't approved"), findsOneWidget);
      expect(
        find.text(
          'Your driving licence has expired. Renew it in the Grab app, then apply again.',
        ),
        findsOneWidget,
      );
      expect(find.text('It expired on 31 Oct 2026.'), findsOneWidget);
      expect(find.text('Back to home'), findsOneWidget);
    });

    testWidgets('says why in Khmer', (tester) async {
      _setPhoneSize(tester);
      await tester.pumpWidget(
        loader(
          _StatusRepository(const [
            ApplicationRejected(
              Rejection(reason: RejectionReason.paymentTooHigh),
            ),
          ]),
          language: 'km',
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('ពាក្យសុំរបស់អ្នកមិនត្រូវបានអនុម័តទេ'), findsOneWidget);
      expect(
        find.text(
          'ការបង់ប្រចាំថ្ងៃខ្ពស់ពេកសម្រាប់ចំណូលរបស់អ្នក។ សាកល្បងយានយន្តថោកជាង ឬការជួល។',
        ),
        findsOneWidget,
      );
    });

    testWidgets('shows only the note for another reason', (tester) async {
      _setPhoneSize(tester);
      await tester.pumpWidget(
        loader(
          _StatusRepository(const [
            ApplicationRejected(
              Rejection(
                reason: RejectionReason.other,
                note: 'Please visit the Grab office first.',
              ),
            ),
          ]),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Please visit the Grab office first.'), findsOneWidget);
      expect(find.byType(ApplicationAnswerScreen), findsOneWidget);
    });
  });
}
