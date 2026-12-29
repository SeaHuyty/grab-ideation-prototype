import 'package:flutter/material.dart';

import 'package:grab_driver/features/loans/data/models/vehicle.dart';
import 'package:grab_driver/features/loans/data/repository/loan_repository.dart';
import 'package:grab_driver/features/test_drive/data/repository/test_drive_repository.dart';
import 'package:grab_driver/features/test_drive/presentation/screens/test_drive_events_screen.dart';
import 'package:grab_driver/features/vehicles/data/repository/vehicle_repository.dart';
import 'package:grab_driver/l10n/app_localizations.dart';
import 'package:grab_driver/shared/format/money_format.dart';
import 'package:grab_driver/shared/ui/app_colors.dart';

import '../../data/models/savings_estimate.dart';
import '../../data/repository/switch_save_repository.dart';
import '../screens/my_savings_screen.dart';

/// The two cards above the vehicle list: the driver's daily saving, and test
/// drives for drivers who aren't sure yet.
class SwitchSaveHeader extends StatefulWidget {
  const SwitchSaveHeader({
    super.key,
    required this.vehicleType,
    required this.repository,
    required this.loanRepository,
    required this.vehicleRepository,
    required this.testDriveRepository,
  });

  /// Picks the vehicle drawn on the test drive card.
  final VehicleType vehicleType;
  final SwitchSaveRepository repository;

  /// Passed on to the screens these cards open.
  final LoanRepository loanRepository;
  final VehicleRepository vehicleRepository;
  final TestDriveRepository testDriveRepository;

  @override
  State<SwitchSaveHeader> createState() => _SwitchSaveHeaderState();
}

class _SwitchSaveHeaderState extends State<SwitchSaveHeader> {
  late Future<SavingsEstimate> _estimate = widget.repository
      .fetchSavingsEstimate();

  Future<void> _openSavings(SavingsEstimate estimate) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (savingsContext) => MySavingsScreen(
          estimate: estimate,
          // The vehicles are the screen this card is on.
          onSeeEvs: () => Navigator.of(savingsContext).pop(),
          repository: widget.repository,
          loanRepository: widget.loanRepository,
          vehicleRepository: widget.vehicleRepository,
          testDriveRepository: widget.testDriveRepository,
        ),
      ),
    );
    // The driver may have corrected their fuel spend there.
    if (mounted) {
      setState(() {
        _estimate = widget.repository.fetchSavingsEstimate();
      });
    }
  }

  void _openTestDrives() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => TestDriveEventsScreen(
          repository: widget.testDriveRepository,
          // The vehicles are the screen this card is on.
          onOpenEvsForYou: () => Navigator.of(context).pop(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<SavingsEstimate>(
      future: _estimate,
      builder: (context, snapshot) {
        final loading = snapshot.connectionState != ConnectionState.done;
        // Without an estimate, such as for a driver who already has an EV,
        // only the test drive card shows.
        final estimate = snapshot.data;
        final showSavings = loading || estimate != null;

        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (showSavings) ...[
                Expanded(
                  child: _SavingsCard(
                    estimate: estimate,
                    onOpen: estimate == null
                        ? null
                        : () => _openSavings(estimate),
                  ),
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: _TestDriveCard(
                  vehicleType: widget.vehicleType,
                  onOpen: _openTestDrives,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SavingsCard extends StatelessWidget {
  const _SavingsCard({required this.estimate, required this.onOpen});

  /// Null while loading.
  final SavingsEstimate? estimate;
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final estimate = this.estimate;

    return _Card(
      color: AppColors.card,
      children: [
        Text(
          l10n.switchSaveYouCouldSave,
          style: const TextStyle(fontSize: 13, color: AppColors.mint),
        ),
        const SizedBox(height: 2),
        SizedBox(
          height: 40,
          child: estimate == null
              ? const Align(
                  alignment: Alignment.centerLeft,
                  child: SizedBox.square(
                    dimension: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: AppColors.cardAccent,
                    ),
                  ),
                )
              : FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    formatUsd(estimate.dailySaving),
                    style: const TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w800,
                      color: AppColors.cardAccent,
                    ),
                  ),
                ),
        ),
        Text(
          l10n.switchSaveEveryDay,
          style: const TextStyle(fontSize: 13, color: AppColors.mint),
        ),
        const Spacer(),
        const SizedBox(height: 14),
        _PillButton(
          label: l10n.switchSaveSeeSavings,
          background: Colors.white,
          foreground: AppColors.card,
          onPressed: onOpen,
        ),
      ],
    );
  }
}

class _TestDriveCard extends StatelessWidget {
  const _TestDriveCard({required this.vehicleType, required this.onOpen});

  final VehicleType vehicleType;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return _Card(
      color: AppColors.mint,
      children: [
        Text(
          l10n.switchSaveNotSure,
          style: const TextStyle(fontSize: 13, color: AppColors.text),
        ),
        const SizedBox(height: 2),
        Text(
          l10n.switchSaveTryOne,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppColors.text,
          ),
        ),
        const SizedBox(height: 4),
        ExcludeSemantics(
          child: Icon(
            switch (vehicleType) {
              VehicleType.tukTuk => Icons.electric_rickshaw,
              VehicleType.motorbike => Icons.electric_moped,
              VehicleType.car => Icons.electric_car,
            },
            size: 40,
            color: AppColors.darkGreen,
          ),
        ),
        const Spacer(),
        const SizedBox(height: 8),
        _PillButton(
          label: l10n.switchSaveSeeTestDrives,
          background: AppColors.darkGreen,
          foreground: Colors.white,
          onPressed: onOpen,
        ),
      ],
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.color, required this.children});

  final Color color;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 14, 12, 12),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }
}

class _PillButton extends StatelessWidget {
  const _PillButton({
    required this.label,
    required this.background,
    required this.foreground,
    required this.onPressed,
  });

  final String label;
  final Color background;
  final Color foreground;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: background,
          foregroundColor: foreground,
          disabledBackgroundColor: background.withValues(alpha: 0.6),
          shape: const StadiumBorder(),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
          minimumSize: const Size(0, 40),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}
