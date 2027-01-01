import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grab_driver/core/locale/locale_controller.dart';
import 'package:grab_driver/features/loans/data/models/loan_application.dart';
import 'package:grab_driver/features/loans/data/models/loan_approval.dart';
import 'package:grab_driver/features/loans/data/models/my_loan.dart';
import 'package:grab_driver/features/loans/data/models/loan_plan.dart';
import 'package:grab_driver/features/loans/data/models/vehicle.dart';
import 'package:grab_driver/features/loans/data/repository/loan_repository.dart';
import 'package:grab_driver/features/loans/data/repository/mock_loan_repository.dart';
import 'package:grab_driver/features/loans/data/repository/mock_my_loan_repository.dart';
import 'package:grab_driver/features/loans/data/repository/my_loan_repository.dart';
import 'package:grab_driver/features/loans/presentation/screens/application_answer_screen.dart';
import 'package:grab_driver/features/loans/presentation/screens/application_approved_screen.dart';
import 'package:grab_driver/features/loans/presentation/screens/application_sent_screen.dart';
import 'package:grab_driver/features/test_drive/data/repository/mock_test_drive_repository.dart';
import 'package:grab_driver/features/vehicles/presentation/screens/vehicle_list_screen.dart';
import 'package:grab_driver/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Answers with the next of [summaries] each time home asks.
class _Source implements LatestApplicationSource {
  _Source(this.summaries);

  final List<LoanApplicationSummary?> summaries;
  int calls = 0;

  @override
  Future<LoanApplicationSummary?> fetchLatestApplication() async {
    final summary = summaries[calls.clamp(0, summaries.length - 1)];
    calls++;
    return summary;
  }
}

/// Says the application was rejected.
class _RejectingRepository extends MockLoanRepository {
  const _RejectingRepository();

  @override
  Future<LoanApplicationResult> fetchApplicationResult({
    required Vehicle vehicle,
    required PaymentPlan plan,
  }) async => const ApplicationRejected(
    Rejection(reason: RejectionReason.paymentTooHigh),
  );
}

/// Has no loan until the driver collects the vehicle, after the first ask.
class _LoanAfterPickup extends MockMyLoanRepository {
  _LoanAfterPickup() : super(hasLoan: true);

  int calls = 0;

  @override
  Future<MyLoan?> fetchMyLoan() async =>
      calls++ == 0 ? null : super.fetchMyLoan();
}

LoanApplicationSummary _summary(
  LoanApplicationStatus status, [
  Rejection? rejection,
  LoanApproval? pickup,
]) => LoanApplicationSummary(
  vehicleId: 'wego',
  vehicleName: 'WEGO',
  status: status,
  appliedAt: DateTime(2027, 1, 1, 9),
  rejection: rejection,
  pickup: pickup,
);

Future<void> _open(
  WidgetTester tester,
  LatestApplicationSource source, {
  LoanRepository loanRepository = const MockLoanRepository(),
  MyLoanRepository myLoanRepository = const MockMyLoanRepository(),
}) async {
  tester.view.physicalSize = const Size(375, 812);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MyApp(
      localeController: LocaleController(),
      testDriveRepository: const MockTestDriveRepository(),
      loanRepository: loanRepository,
      applicationSource: source,
      myLoanRepository: myLoanRepository,
      map: const ColoredBox(color: Colors.grey),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, String text) async {
  await tester.ensureVisible(find.text(text));
  await tester.pumpAndSettle();
  await tester.tap(find.text(text));
  await tester.pumpAndSettle();
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('invites the driver to start when they have not applied', (
    tester,
  ) async {
    await _open(tester, _Source([null]));

    expect(find.text('Get started'), findsOneWidget);
    expect(find.textContaining('Application sent'), findsNothing);
  });

  testWidgets('shows a waiting application and opens it', (tester) async {
    await _open(tester, _Source([_summary(LoanApplicationStatus.pending)]));

    expect(find.text('Application sent · WEGO'), findsOneWidget);
    expect(
      find.text('Grab is checking your daily auto-loan application.'),
      findsOneWidget,
    );
    expect(find.text('Get started'), findsNothing);

    await _tap(tester, 'View application');
    expect(find.byType(ApplicationSentScreen), findsOneWidget);
  });

  testWidgets('shows an approved application and its details', (tester) async {
    await _open(tester, _Source([_summary(LoanApplicationStatus.approved)]));

    expect(find.text('Approved · WEGO'), findsOneWidget);
    await _tap(tester, 'See details');
    expect(find.byType(ApplicationApprovedScreen), findsOneWidget);
  });

  testWidgets('says when and where to collect the vehicle', (tester) async {
    await _open(
      tester,
      _Source([
        _summary(
          LoanApplicationStatus.approved,
          null,
          LoanApproval(
            pickupDate: DateTime(2027, 1, 4),
            pickupPlace: 'WEGO shop, Toul Kork',
            khmerPickupPlace: 'WEGO shop, Toul Kork',
          ),
        ),
      ]),
    );

    expect(
      find.text(
        'Collect it on Mon 4 Jan at WEGO shop, Toul Kork. Payments start the day after.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('shows My loan once the vehicle is picked up', (tester) async {
    final myLoans = _LoanAfterPickup();
    await _open(
      tester,
      _Source([_summary(LoanApplicationStatus.approved)]),
      myLoanRepository: myLoans,
    );
    expect(find.text('Approved · WEGO'), findsOneWidget);

    await _tap(tester, 'See details');
    await tester.tap(find.byTooltip('Back').last);
    await tester.pumpAndSettle();

    expect(myLoans.calls, 2);
    expect(find.text('Approved · WEGO'), findsNothing);
    expect(find.text('See payment days'), findsOneWidget);
  });

  testWidgets('shows a rejected application, why, and a way to start again', (
    tester,
  ) async {
    await _open(
      tester,
      _Source([_summary(LoanApplicationStatus.rejected)]),
      loanRepository: const _RejectingRepository(),
    );

    expect(find.text('Not approved · WEGO'), findsOneWidget);
    await _tap(tester, 'See why');
    expect(find.byType(ApplicationAnswerScreen), findsOneWidget);
    expect(
      find.text(
        'The daily payment is too high for your earnings. Try a cheaper vehicle, or renting.',
      ),
      findsOneWidget,
    );

    await _tap(tester, 'Back to home');
    await _tap(tester, 'Choose a vehicle again');
    expect(find.byType(VehicleListScreen), findsOneWidget);
  });

  testWidgets('loads the application again when the driver comes back', (
    tester,
  ) async {
    final source = _Source([
      _summary(LoanApplicationStatus.pending),
      _summary(LoanApplicationStatus.approved),
    ]);
    await _open(tester, source);
    expect(find.text('Application sent · WEGO'), findsOneWidget);

    await _tap(tester, 'View application');
    await tester.tap(find.byTooltip('Back').last);
    await tester.pumpAndSettle();

    expect(source.calls, 2);
    expect(find.text('Approved · WEGO'), findsOneWidget);
  });

  testWidgets('the waiting screen sends the driver home', (tester) async {
    await _open(tester, _Source([_summary(LoanApplicationStatus.pending)]));

    // What OK on Application sent opens while Grab is still checking.
    final navigator = tester.state<NavigatorState>(
      find.byType(Navigator).first,
    );
    navigator.push(
      MaterialPageRoute<void>(
        builder: (_) => const ApplicationAnswerScreen.pending(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Grab is still checking'), findsOneWidget);
    expect(find.text('Check again'), findsNothing);

    await _tap(tester, 'Back to home');
    expect(find.byType(ApplicationAnswerScreen), findsNothing);
    expect(find.text('Application sent · WEGO'), findsOneWidget);
  });
}
