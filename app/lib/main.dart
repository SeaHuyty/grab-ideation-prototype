import 'package:device_preview/device_preview.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'core/locale/locale_controller.dart';
import 'features/home/data/repository/home_repository.dart';
import 'features/home/presentation/screens/home_loader.dart';
import 'features/home/presentation/widgets/map_background.dart';
import 'features/loans/data/repository/mock_loan_repository.dart';
import 'features/switch_save/data/repository/switch_save_repository.dart';
import 'features/test_drive/data/repository/api_test_drive_repository.dart';
import 'features/test_drive/data/repository/test_drive_repository.dart';
import 'features/vehicles/data/repository/mock_vehicle_repository.dart';
import 'l10n/app_localizations.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final localeController = LocaleController();
  await localeController.load();
  final testDriveRepository = ApiTestDriveRepository();
  runApp(
    DevicePreview(
      enabled: kIsWeb && !kReleaseMode,
      builder: (context) => MyApp(
        localeController: localeController,
        testDriveRepository: testDriveRepository,
      ),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({
    super.key,
    required this.localeController,
    required this.testDriveRepository,
    this.map = const MapBackground(),
  });

  final LocaleController localeController;
  final TestDriveRepository testDriveRepository;

  /// The home screen's map. Tests replace it so they need no network.
  final Widget map;

  @override
  Widget build(BuildContext context) {
    return LocaleScope(
      controller: localeController,
      child: ValueListenableBuilder<Locale>(
        valueListenable: localeController,
        builder: (context, locale, _) => MaterialApp(
          title: 'Grab Driver',
          locale: locale,
          debugShowCheckedModeBanner: false,
          builder: (context, child) => DevicePreview.appBuilder(
            context,
            MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1.3,
              child: child!,
            ),
          ),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: ThemeData(
            colorScheme: .fromSeed(seedColor: Colors.deepPurple),
          ),
          home: HomeLoader(
            repository: const MockHomeRepository(),
            switchSaveRepository: const MockSwitchSaveRepository(),
            loanRepository: const MockLoanRepository(),
            vehicleRepository: const MockVehicleRepository(),
            testDriveRepository: testDriveRepository,
            map: map,
          ),
        ),
      ),
    );
  }
}
