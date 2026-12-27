import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grab_driver/core/locale/locale_controller.dart';
import 'package:grab_driver/features/home/presentation/screens/home_screen.dart';
import 'package:grab_driver/features/switch_save/presentation/screens/grab_consent_screen.dart';
import 'package:grab_driver/features/test_drive/data/repository/mock_test_drive_repository.dart';
import 'package:grab_driver/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Stands in for the network map so tests run offline.
const _map = ColoredBox(color: Colors.grey);

Widget _app() => MyApp(
  localeController: LocaleController(),
  testDriveRepository: const MockTestDriveRepository(),
  map: _map,
);

void _setPhoneSize(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Future<void> _openApp(WidgetTester tester) async {
  _setPhoneSize(tester, const Size(375, 812));
  await tester.pumpWidget(_app());
  await tester.pumpAndSettle();
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('the app opens on the home screen in English', (tester) async {
    await _openApp(tester);

    expect(find.byType(HomeScreen), findsOneWidget);
    for (final text in [
      'Earnings',
      'Go Online',
      "You're offline.",
      'Auto Accept',
      'Service types',
      'Working Capital',
      'My Destination',
      'More',
      'Switch & Save',
      'Car · Moto · Tuk-tuk',
      'Save every day with an EV',
      'Choose an EV · Pay daily from earnings',
      'Get started',
      '4.85',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
  });

  testWidgets('the language toggle switches the app to Khmer and back', (
    tester,
  ) async {
    await _openApp(tester);

    await tester.tap(find.text('ខ្មែរ'));
    await tester.pumpAndSettle();

    for (final text in [
      'ចំណូល',
      'បើកទទួលការងារ',
      'អ្នកកំពុងបិទ មិនទទួលការងារ',
      'ទទួលស្វ័យប្រវត្តិ',
      'ប្រភេទសេវា',
      'ទុនបង្វិល',
      'គោលដៅរបស់ខ្ញុំ',
      'ច្រើនទៀត',
      'ប្តូរ & សន្សំ',
      'EV សន្សំប្រាក់បានរាល់ថ្ងៃ',
      'ចាប់ផ្ដើម',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }

    await tester.tap(find.text('EN'));
    await tester.pumpAndSettle();
    expect(find.text('Go Online'), findsOneWidget);
  });

  testWidgets('Go Online switches the status', (tester) async {
    await _openApp(tester);

    await tester.tap(find.text('Go Online'));
    await tester.pump();

    expect(find.text("You're online."), findsOneWidget);
    expect(find.text('Go Offline'), findsOneWidget);
  });

  testWidgets('Get started opens Switch & Save', (tester) async {
    await _openApp(tester);

    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();

    expect(find.byType(GrabConsentScreen), findsOneWidget);
  });

  testWidgets('quick actions say they are coming soon', (tester) async {
    await _openApp(tester);

    await tester.tap(find.text('Auto Accept'));
    await tester.pump();

    expect(find.text('Coming soon'), findsOneWidget);
  });

  for (final language in ['EN', 'ខ្មែរ']) {
    testWidgets('fits a small phone with large text ($language)', (
      tester,
    ) async {
      _setPhoneSize(tester, const Size(320, 568));
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpWidget(_app());
      await tester.pumpAndSettle();
      await tester.tap(find.text(language));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });
  }
}
