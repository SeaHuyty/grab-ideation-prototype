import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grab_driver/features/loans/data/models/daily_loan_offer.dart';
import 'package:grab_driver/features/loans/data/models/driver_profile.dart';
import 'package:grab_driver/features/loans/data/models/loan_application.dart';
import 'package:grab_driver/features/loans/data/models/loan_approval.dart';
import 'package:grab_driver/features/loans/data/models/loan_comparison.dart';
import 'package:grab_driver/features/loans/data/models/loan_partner.dart';
import 'package:grab_driver/features/loans/data/models/loan_plan.dart';
import 'package:grab_driver/features/loans/data/models/vehicle.dart';
import 'package:grab_driver/features/loans/data/repository/loan_repository.dart';
import 'package:grab_driver/features/loans/data/repository/mock_loan_repository.dart';
import 'package:grab_driver/features/loans/presentation/screens/application_approved_screen.dart';
import 'package:grab_driver/features/loans/presentation/screens/application_sent_screen.dart';
import 'package:grab_driver/features/loans/presentation/screens/check_and_apply_loader.dart';
import 'package:grab_driver/features/loans/presentation/screens/check_and_apply_screen.dart';
import 'package:grab_driver/features/loans/presentation/screens/daily_auto_loan_loader.dart';
import 'package:grab_driver/features/loans/presentation/screens/daily_auto_loan_screen.dart';
import 'package:grab_driver/features/loans/presentation/widgets/application_step_row.dart';
import 'package:grab_driver/shared/ui/consent_checkbox.dart';
import 'package:grab_driver/shared/ui/listen_button.dart';
import 'package:grab_driver/l10n/app_localizations.dart';
import 'package:grab_driver/shared/ui/back_button.dart';

const _vehicle = Vehicle(
  id: 'volt',
  name: 'Volt',
  brand: 'Volt',
  type: VehicleType.motorbike,
  price: 5000,
  imageAsset: 'missing',
);

const _plan = LoanPlan(
  depositPercent: 10,
  dailyEarnings: 25,
  dailyPayment: 4.5,
  termMonths: 24,
);

const _sendError = 'Could not send your application. Try again.';

LoanApplication _application({
  LoanApplicationStep step = LoanApplicationStep.grabCheck,
  int hour = 10,
  int minute = 12,
}) {
  return LoanApplication(
    appliedAt: DateTime(2026, 1, 15, hour, minute),
    currentStep: step,
  );
}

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

Widget _screen([LoanApplication? application]) {
  return ApplicationSentScreen(
    repository: const MockLoanRepository(),
    application: application ?? _application(),
    vehicle: _vehicle,
    plan: _plan,
  );
}

void _setPhoneSize(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

/// Answers each application when the test completes [sends].
class _ManualRepository implements LoanRepository {
  @override
  Future<LoanApplicationResult> fetchApplicationResult({
    required Vehicle vehicle,
    required PaymentPlan plan,
  }) async => ApplicationApproved(await fetchLoanApproval(vehicle: vehicle));

  final sends = <Completer<LoanApplication>>[];

  @override
  Future<DailyLoanOffer> fetchDailyLoanOffer({required String vehicleId}) =>
      const MockLoanRepository().fetchDailyLoanOffer(vehicleId: vehicleId);

  @override
  Future<LoanComparison> fetchLoanComparison({required String vehicleId}) =>
      throw UnimplementedError();

  @override
  Future<DriverProfile> fetchDriverProfile() =>
      const MockLoanRepository().fetchDriverProfile();

  @override
  Future<LoanApplication> sendApplication({
    required Vehicle vehicle,
    required PaymentPlan plan,
  }) {
    final send = Completer<LoanApplication>();
    sends.add(send);
    return send.future;
  }

  @override
  Future<LoanApproval> fetchLoanApproval({required Vehicle vehicle}) =>
      const MockLoanRepository().fetchLoanApproval(vehicle: vehicle);

  @override
  Future<LoanPartner> fetchLoanPartner({required String name}) =>
      throw UnimplementedError();
}

/// Opens M.07 and ticks the consent.
Future<void> _openCheckAndApply(
  WidgetTester tester,
  LoanRepository repository, {
  String language = 'en',
  double textScale = 1,
}) async {
  await tester.pumpWidget(
    _app(
      CheckAndApplyLoader(
        repository: repository,
        vehicle: _vehicle,
        plan: _plan,
      ),
      language: language,
      textScale: textScale,
    ),
  );
  await tester.pumpAndSettle();
  await tester.ensureVisible(find.byType(ConsentCheckbox));
  await tester.pumpAndSettle();
  await tester.tap(find.byType(ConsentCheckbox));
  await tester.pumpAndSettle();
}

/// Goes from M.06 to M.08.
Future<void> _applyFromDailyLoan(
  WidgetTester tester,
  _ManualRepository repository,
) async {
  await tester.tap(find.text('Continue'));
  await tester.pumpAndSettle();
  await tester.tap(find.byType(ConsentCheckbox));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Apply'));
  await tester.pump();
  repository.sends.single.complete(_application());
  await tester.pumpAndSettle();
  expect(find.byType(ApplicationSentScreen), findsOneWidget);
}

bool _canApply(WidgetTester tester) =>
    tester.widget<FilledButton>(find.byType(FilledButton)).enabled;

void main() {
  const texts = {
    'en': [
      'Auto-loan',
      'Application sent',
      'Grab is checking your application',
      'Answer in',
      'We will message you · no need to keep checking',
      'Applied',
      'Today 10:12',
      'Grab check',
      'In progress',
      'Answer + what to bring',
      'OK',
    ],
    'km': [
      'បង់រំលោះ',
      'បានផ្ញើពាក្យ',
      'Grab កំពុងពិនិត្យពាក្យរបស់អ្នក',
      'ចម្លើយក្នុង',
      'យើងនឹងផ្ញើសារទៅអ្នក · មិនបាច់បើកកម្មវិធីរាល់ម៉ោងទេ',
      'បានដាក់ពាក្យ',
      'ថ្ងៃនេះ 10:12',
      'Grab ពិនិត្យ',
      'កំពុងធ្វើ',
      'ចម្លើយ និងឯកសារត្រូវយកមក',
      'យល់ហើយ',
    ],
  };
  const today = {'en': 'Today', 'km': 'ថ្ងៃនេះ'};

  for (final language in ['en', 'km']) {
    testWidgets('shows the application ($language)', (tester) async {
      _setPhoneSize(tester, const Size(375, 812));
      await tester.pumpWidget(_app(_screen(), language: language));
      await tester.pumpAndSettle();

      for (final text in texts[language]!) {
        expect(find.text(text), findsOneWidget, reason: text);
      }
      // On the green card and on the last step.
      expect(find.text(today[language]!), findsNWidgets(2));
      expect(find.byType(ListenButton), findsNothing);
    });
  }

  testWidgets('shows the applied time in 24 hours', (tester) async {
    await tester.pumpWidget(_app(_screen(_application(hour: 15, minute: 5))));
    await tester.pumpAndSettle();

    expect(find.text('Today 15:05'), findsOneWidget);
  });

  const done = ApplicationStepStatus.done;
  const inProgress = ApplicationStepStatus.inProgress;
  const notStarted = ApplicationStepStatus.notStarted;
  for (final (step, statuses) in [
    (LoanApplicationStep.applied, [done, notStarted, notStarted]),
    (LoanApplicationStep.grabCheck, [done, inProgress, notStarted]),
    (LoanApplicationStep.answer, [done, done, inProgress]),
  ]) {
    testWidgets('draws the steps when at ${step.name}', (tester) async {
      await tester.pumpWidget(_app(_screen(_application(step: step))));
      await tester.pumpAndSettle();

      final rows = tester.widgetList<ApplicationStepRow>(
        find.byType(ApplicationStepRow),
      );
      expect(rows.map((row) => row.status), statuses);
      expect(
        find.text('In progress'),
        step == LoanApplicationStep.grabCheck ? findsOneWidget : findsNothing,
      );
    });
  }

  test('the mock application is at the Grab check, sent now', () async {
    final before = DateTime.now();
    final application = await const MockLoanRepository().sendApplication(
      vehicle: _vehicle,
      plan: _plan,
    );

    expect(application.currentStep, LoanApplicationStep.grabCheck);
    expect(application.appliedAt.isBefore(before), isFalse);
    expect(application.appliedAt.isAfter(DateTime.now()), isFalse);
  });

  testWidgets('Apply sends once and opens M.08', (tester) async {
    final repository = _ManualRepository();
    await _openCheckAndApply(tester, repository);

    // The second tap comes before the button is redrawn.
    await tester.tap(find.text('Apply'));
    await tester.tap(find.text('Apply'));
    await tester.pump();
    expect(repository.sends, hasLength(1));
    expect(_canApply(tester), isFalse);
    expect(find.byType(ApplicationSentScreen), findsNothing);

    // Tapping the disabled button does nothing either.
    await tester.tap(find.text('Apply'));
    await tester.pump();
    expect(repository.sends, hasLength(1));

    repository.sends.single.complete(_application());
    await tester.pumpAndSettle();

    final screen = tester.widget<ApplicationSentScreen>(
      find.byType(ApplicationSentScreen),
    );
    expect(screen.vehicle, same(_vehicle));
    expect(screen.plan, same(_plan));
    expect(find.text('Today 10:12'), findsOneWidget);
  });

  final waysBack = <String, Future<void> Function(WidgetTester)>{
    'back arrow': (tester) => tester.tap(find.byType(AppBackButton)),
    'phone back': (tester) => tester.binding.handlePopRoute(),
  };
  for (final MapEntry(key: name, value: goBack) in waysBack.entries) {
    testWidgets('$name on M.08 skips M.07 and M.06', (tester) async {
      final repository = _ManualRepository();
      await tester.pumpWidget(
        _app(
          Builder(
            builder: (context) => TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => DailyAutoLoanLoader(
                    repository: repository,
                    vehicleId: 'wego',
                  ),
                ),
              ),
              child: const Text('Home'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Home'));
      await tester.pumpAndSettle();
      await _applyFromDailyLoan(tester, repository);

      await goBack(tester);
      await tester.pumpAndSettle();

      expect(find.text('Home'), findsOneWidget);
      for (final type in [
        ApplicationSentScreen,
        CheckAndApplyScreen,
        DailyAutoLoanScreen,
      ]) {
        expect(find.byType(type, skipOffstage: false), findsNothing);
      }
      expect(repository.sends, hasLength(1));
    });

    testWidgets('$name on M.08 opens M.06 when the app starts there', (
      tester,
    ) async {
      final repository = _ManualRepository();
      await tester.pumpWidget(
        _app(DailyAutoLoanLoader(repository: repository, vehicleId: 'wego')),
      );
      await tester.pumpAndSettle();
      await _applyFromDailyLoan(tester, repository);

      await goBack(tester);
      await tester.pumpAndSettle();

      expect(find.byType(DailyAutoLoanScreen), findsOneWidget);
      expect(
        find.byType(CheckAndApplyScreen, skipOffstage: false),
        findsNothing,
      );
      expect(repository.sends, hasLength(1));
    });
  }

  testWidgets('M.08 has no back arrow when nothing is behind it', (
    tester,
  ) async {
    final repository = _ManualRepository();
    await _openCheckAndApply(tester, repository);
    await tester.tap(find.text('Apply'));
    await tester.pump();
    repository.sends.single.complete(_application());
    await tester.pumpAndSettle();

    expect(find.byType(ApplicationSentScreen), findsOneWidget);
    expect(find.byType(AppBackButton), findsNothing);
    expect(find.byType(CheckAndApplyScreen, skipOffstage: false), findsNothing);
  });

  testWidgets('a failed send stays on M.07 and can be retried', (tester) async {
    final repository = _ManualRepository();
    await _openCheckAndApply(tester, repository);

    await tester.tap(find.text('Apply'));
    await tester.pump();
    repository.sends.single.completeError(Exception('offline'));
    await tester.pumpAndSettle();

    expect(find.byType(CheckAndApplyScreen), findsOneWidget);
    expect(find.byType(ApplicationSentScreen), findsNothing);
    expect(find.text(_sendError), findsOneWidget);
    expect(_canApply(tester), isTrue);

    await tester.tap(find.text('Apply'));
    await tester.pump();
    expect(find.text(_sendError), findsNothing);
    repository.sends.last.complete(_application());
    await tester.pumpAndSettle();
    expect(find.byType(ApplicationSentScreen), findsOneWidget);
  });

  testWidgets('OK opens M.09 with the same vehicle and plan', (tester) async {
    await tester.pumpWidget(_app(_screen()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    final screen = tester.widget<ApplicationApprovedScreen>(
      find.byType(ApplicationApprovedScreen),
    );
    expect(screen.vehicle, same(_vehicle));
    expect(screen.plan, same(_plan));
  });

  for (final language in ['en', 'km']) {
    for (final textScale in [1.3, 2.0]) {
      testWidgets('fits a small phone at ${textScale}x ($language)', (
        tester,
      ) async {
        _setPhoneSize(tester, const Size(320, 568));
        await tester.pumpWidget(
          _app(_screen(), language: language, textScale: textScale),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        // The last step can still be reached by scrolling.
        final lastStep = find.byType(ApplicationStepRow).last;
        await tester.ensureVisible(lastStep);
        await tester.pumpAndSettle();
        expect(lastStep.hitTestable(), findsOneWidget);
      });

      testWidgets('the error fits a small phone at ${textScale}x ($language)', (
        tester,
      ) async {
        _setPhoneSize(tester, const Size(320, 568));
        final repository = _ManualRepository();
        await _openCheckAndApply(
          tester,
          repository,
          language: language,
          textScale: textScale,
        );
        await tester.tap(find.byType(FilledButton));
        await tester.pump();
        repository.sends.single.completeError(Exception('offline'));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.byType(FilledButton).hitTestable(), findsOneWidget);
      });
    }
  }
}
