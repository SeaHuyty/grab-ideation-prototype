import 'package:flutter/material.dart';

import 'package:grab_driver/features/loans/data/repository/loan_repository.dart';
import 'package:grab_driver/features/test_drive/data/repository/test_drive_repository.dart';
import 'package:grab_driver/features/vehicles/data/repository/vehicle_repository.dart';
import 'package:grab_driver/shared/ui/async_loader.dart';

import '../../data/models/grab_account_info.dart';
import '../../data/repository/switch_save_repository.dart';
import 'grab_consent_screen.dart';

/// Loads the driver's Grab info and opens [GrabConsentScreen].
class GrabConsentLoader extends StatelessWidget {
  const GrabConsentLoader({
    super.key,
    required this.repository,
    required this.loanRepository,
    required this.vehicleRepository,
    required this.testDriveRepository,
  });

  final SwitchSaveRepository repository;
  final LoanRepository loanRepository;
  final VehicleRepository vehicleRepository;
  final TestDriveRepository testDriveRepository;

  @override
  Widget build(BuildContext context) {
    return AsyncLoader<GrabAccountInfo>(
      load: repository.fetchGrabAccountInfo,
      errorText: (l10n) => l10n.consentLoadError,
      builder: (context, account) => GrabConsentScreen(
        account: account,
        repository: repository,
        loanRepository: loanRepository,
        vehicleRepository: vehicleRepository,
        testDriveRepository: testDriveRepository,
      ),
    );
  }
}
