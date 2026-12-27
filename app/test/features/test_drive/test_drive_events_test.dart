import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grab_driver/core/locale/locale_controller.dart';
import 'package:grab_driver/features/test_drive/data/repository/mock_test_drive_repository.dart';
import 'package:grab_driver/features/test_drive/presentation/screens/test_drive_events_screen.dart';
import 'package:grab_driver/l10n/app_localizations.dart';

void main() {
  /// Opens the test drive events screen at the Figma frame size.
  Future<void> openEvents(
    WidgetTester tester,
    Locale locale, {
    VoidCallback? onOpenEvsForYou,
  }) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: TestDriveEventsScreen(
          repository: const MockTestDriveRepository(),
          onOpenEvsForYou: onOpenEvsForYou ?? () {},
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('tapping a poster opens its details', (tester) async {
    await openEvents(tester, LocaleController.english);
    expect(find.text('Test drive events'), findsOneWidget);

    await tester.tap(find.text('Until 4 Dec 2026'));
    await tester.pumpAndSettle();

    expect(find.text('Until 4 Dec 2026 · 8:00–17:00'), findsOneWidget);
    expect(find.text('Not needed · just come'), findsOneWidget);
    expect(find.text('Open in Google Maps ›'), findsOneWidget);
  });

  testWidgets('shows Khmer text and dates', (tester) async {
    await openEvents(tester, LocaleController.khmer);
    expect(find.text('កម្មវិធីសាកល្បងបើក'), findsOneWidget);
    expect(find.text('ដល់ថ្ងៃទី 4 ធ្នូ 2026'), findsOneWidget);
  });

  testWidgets('EVs for you can be opened', (tester) async {
    var opened = 0;
    await openEvents(
      tester,
      LocaleController.english,
      onOpenEvsForYou: () => opened++,
    );
    await tester.tap(find.text('EVs for you'));
    expect(opened, 1);
  });
}
