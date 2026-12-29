import 'package:flutter/material.dart';

import 'package:grab_driver/features/loans/data/repository/loan_repository.dart';
import 'package:grab_driver/features/test_drive/data/repository/test_drive_repository.dart';
import 'package:grab_driver/features/test_drive/presentation/screens/test_drive_events_screen.dart';
import 'package:grab_driver/features/vehicles/data/repository/vehicle_repository.dart';
import 'package:grab_driver/features/vehicles/presentation/screens/vehicle_list_loader.dart';
import 'package:grab_driver/l10n/app_localizations.dart';
import 'package:grab_driver/shared/format/money_format.dart';
import 'package:grab_driver/shared/ui/app_colors.dart';
import 'package:grab_driver/shared/ui/highlight_card.dart';
import 'package:grab_driver/shared/ui/info_rows_card.dart';
import 'package:grab_driver/shared/ui/link_text.dart';
import 'package:grab_driver/shared/ui/primary_button.dart';
import 'package:grab_driver/shared/ui/simple_app_bar.dart';

import '../../data/models/savings_estimate.dart';
import '../../data/repository/switch_save_repository.dart';
import '../widgets/fuel_spend_sheet.dart';
import '../widgets/savings_calculation_sheet.dart';

/// Shows how much more the driver keeps each day with an EV.
class MySavingsScreen extends StatefulWidget {
  const MySavingsScreen({
    super.key,
    required this.estimate,
    required this.repository,
    required this.loanRepository,
    required this.vehicleRepository,
    required this.testDriveRepository,
    this.onSeeEvs,
  });

  final SavingsEstimate estimate;

  /// Saves the driver's corrected fuel spend.
  final SwitchSaveRepository repository;
  final LoanRepository loanRepository;
  final VehicleRepository vehicleRepository;
  final TestDriveRepository testDriveRepository;

  /// What "See EVs" does. When this screen was opened from the vehicle list,
  /// pass a callback that goes back to it. Null opens a new vehicle list.
  final VoidCallback? onSeeEvs;

  @override
  State<MySavingsScreen> createState() => _MySavingsScreenState();
}

class _MySavingsScreenState extends State<MySavingsScreen> {
  /// Replaced when the driver corrects their fuel spend.
  late SavingsEstimate _estimate = widget.estimate;

  void _seeEvs() {
    if (widget.onSeeEvs case final onSeeEvs?) {
      onSeeEvs();
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => VehicleListLoader(
          repository: widget.vehicleRepository,
          loanRepository: widget.loanRepository,
          initialType: _estimate.vehicleType,
        ),
      ),
    );
  }

  void _openTestDrives() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (eventsContext) => TestDriveEventsScreen(
          repository: widget.testDriveRepository,
          onOpenEvsForYou: () {
            // Closes the events first, so the EVs don't open on top of them.
            Navigator.of(eventsContext).pop();
            _seeEvs();
          },
        ),
      ),
    );
  }

  Future<void> _editFuelSpend() async {
    final estimate = await showFuelSpendSheet(
      context,
      estimate: _estimate,
      repository: widget.repository,
    );
    if (estimate != null && mounted) setState(() => _estimate = estimate);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final estimate = _estimate;
    final vehicle = l10n.vehicleTypeName(estimate.vehicleType.name);
    String cost(double amount) => l10n.savingsCost(formatUsd(amount));

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: SimpleAppBar(title: l10n.savingsTitle),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      l10n.savingsHeadline,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: AppColors.text,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      l10n.savingsSubtitle(vehicle, estimate.kmPerDay),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.mutedText,
                      ),
                    ),
                    const SizedBox(height: 14),
                    HighlightCard(
                      label: l10n.savingsYouSave,
                      value: l10n.savingsPerDay(
                        formatUsd(estimate.dailySaving),
                      ),
                      note: l10n.savingsMonthly(
                        formatUsd(estimate.monthlySaving.roundToDouble()),
                      ),
                    ),
                    LinkText(
                      label: l10n.savingsHowLink,
                      onTap: () => showSavingsCalculation(context, estimate),
                    ),
                    InfoRowsCard(
                      title: l10n.savingsNowPetrol(
                        l10n.fuelTypeName(estimate.fuelType.name),
                        vehicle,
                      ),
                      titleIsSmall: true,
                      rows: [
                        InfoRow(
                          label: l10n.savingsEarned,
                          value: formatUsd(estimate.earnedPerDay),
                        ),
                        InfoRow(
                          label: l10n.savingsPetrol(estimate.fuelType.name),
                          value: cost(estimate.fuelPerDay),
                          valueColor: AppColors.red,
                        ),
                      ],
                      totalRow: InfoRow(
                        label: l10n.savingsYouKeep,
                        value: formatUsd(estimate.keepNow),
                        emphasized: true,
                      ),
                    ),
                    const SizedBox(height: 10),
                    InfoRowsCard(
                      title: l10n.savingsWithEv(vehicle),
                      titleIsSmall: true,
                      rows: [
                        InfoRow(
                          label: l10n.savingsEarned,
                          value: formatUsd(estimate.earnedPerDay),
                        ),
                        InfoRow(
                          label: l10n.savingsCharging,
                          value: cost(estimate.chargingPerDay),
                          valueColor: AppColors.red,
                        ),
                      ],
                      totalRow: InfoRow(
                        label: l10n.savingsYouKeep,
                        value: formatUsd(estimate.keepWithEv),
                        valueColor: AppColors.green,
                        emphasized: true,
                      ),
                    ),
                    const SizedBox(height: 6),
                    LinkText(
                      label: l10n.savingsTestDrive,
                      onTap: _openTestDrives,
                    ),
                    LinkText(
                      label: l10n.savingsFuelSpend,
                      onTap: _editFuelSpend,
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 22),
              child: PrimaryButton(
                label: l10n.savingsSeeEvs(vehicle),
                onPressed: _seeEvs,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
