import 'package:flutter/material.dart';

import 'package:grab_driver/features/loans/data/models/my_loan.dart';
import 'package:grab_driver/features/loans/data/repository/loan_repository.dart';
import 'package:grab_driver/features/loans/data/repository/my_loan_repository.dart';
import 'package:grab_driver/features/switch_save/data/repository/switch_save_repository.dart';
import 'package:grab_driver/features/test_drive/data/repository/test_drive_repository.dart';
import 'package:grab_driver/features/vehicles/data/repository/payment_options_repository.dart';
import 'package:grab_driver/features/vehicles/data/repository/vehicle_repository.dart';
import 'package:grab_driver/shared/ui/async_loader.dart';

import '../../data/models/driver_home_summary.dart';
import '../../data/repository/home_repository.dart';
import '../widgets/map_background.dart';
import 'home_screen.dart';

typedef _HomeData = ({DriverHomeSummary summary, MyLoan? loan});

/// Loads the driver's summary and loan, and opens [HomeScreen].
class HomeLoader extends StatelessWidget {
  const HomeLoader({
    super.key,
    required this.repository,
    required this.switchSaveRepository,
    required this.loanRepository,
    required this.vehicleRepository,
    required this.testDriveRepository,
    required this.myLoanRepository,
    this.paymentOptionsRepository,
    this.applicationSource,
    this.map = const MapBackground(),
  });

  final HomeRepository repository;
  final SwitchSaveRepository switchSaveRepository;
  final LoanRepository loanRepository;
  final VehicleRepository vehicleRepository;
  final TestDriveRepository testDriveRepository;
  final MyLoanRepository myLoanRepository;

  /// Suggests a way to pay on vehicle details. Null suggests nothing.
  final PaymentOptionsRepository? paymentOptionsRepository;

  /// Passed on to [HomeScreen.applicationSource].
  final LatestApplicationSource? applicationSource;
  final Widget map;

  Future<_HomeData> _load() async => (
    summary: await repository.fetchHomeSummary(),
    loan: await myLoanRepository.fetchMyLoan(),
  );

  @override
  Widget build(BuildContext context) {
    return AsyncLoader<_HomeData>(
      load: _load,
      errorText: (l10n) => l10n.homeLoadError,
      builder: (context, data) => HomeScreen(
        summary: data.summary,
        homeRepository: repository,
        switchSaveRepository: switchSaveRepository,
        loanRepository: loanRepository,
        vehicleRepository: vehicleRepository,
        testDriveRepository: testDriveRepository,
        loan: data.loan,
        myLoanRepository: myLoanRepository,
        paymentOptionsRepository: paymentOptionsRepository,
        applicationSource: applicationSource,
        map: map,
      ),
    );
  }
}
