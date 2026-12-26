import 'package:device_preview/device_preview.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'core/locale_controller.dart';
import 'features/home/data/repository/home_repository.dart';
import 'features/home/presentation/screens/home_loader.dart';
import 'features/home/presentation/widgets/map_background.dart';
import 'features/loans/data/repository/mock_loan_repository.dart';
import 'features/switch_save/data/repository/switch_save_repository.dart';
import 'l10n/app_localizations.dart';

void main() {
  runApp(
    DevicePreview(
      enabled: kIsWeb && !kReleaseMode,
      builder: (context) => MyApp(),
    ),
  );
}

class MyApp extends StatefulWidget {
  const MyApp({super.key, this.map = const MapBackground()});

  /// The home screen's map. Tests replace it so they need no network.
  final Widget map;

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final _locale = LocaleController();

  @override
  void dispose() {
    _locale.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LocaleScope(
      controller: _locale,
      child: ValueListenableBuilder<Locale>(
        valueListenable: _locale,
        builder: (context, locale, _) => MaterialApp(
          title: 'Grab Driver',
          locale: locale,
          debugShowCheckedModeBanner: false,
          builder: DevicePreview.appBuilder,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: ThemeData(
            colorScheme: .fromSeed(seedColor: Colors.deepPurple),
          ),
          home: HomeLoader(
            repository: const MockHomeRepository(),
            switchSaveRepository: const MockSwitchSaveRepository(),
            loanRepository: const MockLoanRepository(),
            map: widget.map,
          ),
        ),
      ),
    );
  }
}
