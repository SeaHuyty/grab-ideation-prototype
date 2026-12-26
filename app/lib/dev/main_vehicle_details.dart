import 'package:device_preview/device_preview.dart';
import 'package:flutter/material.dart';

import '../features/loans/data/repository/mock_loan_repository.dart';
import '../features/vehicles/data/repository/mock_vehicle_repository.dart';
import '../features/vehicles/presentation/screens/vehicle_details_loader.dart';
import '../l10n/app_localizations.dart';

/// Opens the vehicle details (O.03V) directly, until the vehicle list links to
/// them. Run with `flutter run -d chrome -t lib/dev/main_vehicle_details.dart`.
void main() {
  runApp(DevicePreview(builder: (context) => const VehicleDetailsPreview()));
}

/// A widget of its own, because DevicePreview does not accept a [MaterialApp]
/// directly.
class VehicleDetailsPreview extends StatelessWidget {
  const VehicleDetailsPreview({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      locale: DevicePreview.locale(context),
      debugShowCheckedModeBanner: false,
      builder: DevicePreview.appBuilder,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const VehicleDetailsLoader(
        repository: MockVehicleRepository(),
        loanRepository: MockLoanRepository(),
        // Or wego, chetak, changan_eado or gac_aion_y_plus.
        vehicleId: 'byd_m6',
      ),
    );
  }
}
