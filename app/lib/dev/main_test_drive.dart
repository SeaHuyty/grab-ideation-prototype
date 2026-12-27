import 'package:flutter/material.dart';

import '../core/locale/locale_controller.dart';
import '../features/test_drive/data/repository/api_test_drive_repository.dart';
import '../features/test_drive/data/repository/test_drive_repository.dart';
import '../l10n/l10n.dart';
import 'dev_home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final localeController = LocaleController();
  await localeController.load();
  runApp(
    TestDriveApp(
      localeController: localeController,
      repository: ApiTestDriveRepository(),
    ),
  );
}

class TestDriveApp extends StatelessWidget {
  const TestDriveApp({
    super.key,
    required this.localeController,
    required this.repository,
  });

  final LocaleController localeController;
  final TestDriveRepository repository;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Locale>(
      valueListenable: localeController,
      builder: (context, locale, _) => MaterialApp(
        debugShowCheckedModeBanner: false,
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,

        builder: (context, child) => MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.3,
          child: child!,
        ),
        home: DevHomeScreen(
          localeController: localeController,
          repository: repository,
        ),
      ),
    );
  }
}
