import 'package:flutter/material.dart';

import 'package:grab_driver/features/loans/data/repository/loan_repository.dart';
import 'package:grab_driver/features/switch_save/data/repository/switch_save_repository.dart';
import 'package:grab_driver/shared/ui/async_loader.dart';

import '../../data/models/driver_home_summary.dart';
import '../../data/repository/home_repository.dart';
import '../widgets/map_background.dart';
import 'home_screen.dart';

/// Loads the driver's summary from [repository] and opens [HomeScreen].
class HomeLoader extends StatelessWidget {
  const HomeLoader({
    super.key,
    required this.repository,
    required this.switchSaveRepository,
    required this.loanRepository,
    this.map = const MapBackground(),
  });

  final HomeRepository repository;
  final SwitchSaveRepository switchSaveRepository;
  final LoanRepository loanRepository;
  final Widget map;

  @override
  Widget build(BuildContext context) {
    return AsyncLoader<DriverHomeSummary>(
      load: repository.fetchHomeSummary,
      errorText: (l10n) => l10n.homeLoadError,
      builder: (context, summary) => HomeScreen(
        summary: summary,
        switchSaveRepository: switchSaveRepository,
        loanRepository: loanRepository,
        map: map,
      ),
    );
  }
}
