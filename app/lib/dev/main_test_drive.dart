import 'package:flutter/material.dart';

import '../core/locale/locale_controller.dart';
import '../features/test_drive/data/repository/mock_test_drive_repository.dart';
import '../l10n/l10n.dart';
import 'dev_home_screen.dart';

/// Opens the test drive screens on their own, without changing main.dart:
/// flutter run -t lib/dev/main_test_drive.dart
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final localeController = LocaleController();
  await localeController.load();
  runApp(TestDriveApp(localeController: localeController));
}

class TestDriveApp extends StatelessWidget {
  const TestDriveApp({super.key, required this.localeController});

  final LocaleController localeController;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Locale>(
      valueListenable: localeController,
      builder: (context, locale, _) => MaterialApp(
        debugShowCheckedModeBanner: false,
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        // Respect the phone's text size, up to a point where cards still fit.
        builder: (context, child) => MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.3,
          child: child!,
        ),
        home: DevHomeScreen(
          localeController: localeController,
          repository: const MockTestDriveRepository(),
        ),
      ),
    );
  }
}
