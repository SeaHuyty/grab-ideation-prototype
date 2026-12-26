import 'package:device_preview/device_preview.dart';
import 'package:flutter/material.dart';

import '../features/loans/data/repository/mock_loan_repository.dart';
import '../features/vehicles/data/repository/mock_vehicle_repository.dart';
import '../features/vehicles/presentation/screens/vehicle_list_loader.dart';
import '../l10n/app_localizations.dart';

/// Opens the vehicle list (O.02C) directly, until the home screen links to it.
/// Run with `flutter run -d chrome -t lib/dev/main_vehicle_list.dart`.
void main() {
  runApp(DevicePreview(builder: (context) => const VehicleListPreview()));
}

/// A widget of its own, because DevicePreview does not accept a [MaterialApp]
/// directly.
class VehicleListPreview extends StatelessWidget {
  const VehicleListPreview({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      locale: DevicePreview.locale(context),
      debugShowCheckedModeBanner: false,
      builder: DevicePreview.appBuilder,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const VehicleListLoader(
        repository: MockVehicleRepository(),
        loanRepository: MockLoanRepository(),
      ),
    );
  }
}
