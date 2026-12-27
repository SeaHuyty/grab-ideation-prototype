import 'package:flutter/material.dart';

import 'package:grab_driver/core/locale/locale_controller.dart';
import 'package:grab_driver/features/loans/data/repository/loan_repository.dart';
import 'package:grab_driver/features/switch_save/data/repository/switch_save_repository.dart';
import 'package:grab_driver/features/switch_save/presentation/screens/grab_consent_loader.dart';
import 'package:grab_driver/features/test_drive/data/repository/test_drive_repository.dart';
import 'package:grab_driver/features/vehicles/data/repository/vehicle_repository.dart';
import 'package:grab_driver/l10n/app_localizations.dart';
import 'package:grab_driver/shared/ui/app_colors.dart';
import 'package:grab_driver/shared/ui/circle_icon_button.dart';
import 'package:grab_driver/shared/ui/language_toggle.dart';
import 'package:grab_driver/shared/ui/pill_button.dart';
import 'package:grab_driver/shared/ui/quick_actions.dart';
import 'package:grab_driver/shared/ui/rating_badge.dart';
import 'package:grab_driver/shared/ui/status_banner.dart';

import '../../data/models/driver_home_summary.dart';
import '../widgets/map_background.dart';
import '../widgets/switch_and_save_card.dart';

/// The driver's home: a map, the online switch, quick actions and the
/// Switch & Save invitation.
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.summary,
    required this.switchSaveRepository,
    required this.loanRepository,
    required this.vehicleRepository,
    required this.testDriveRepository,
    this.map = const MapBackground(),
  });

  final DriverHomeSummary summary;

  /// Passed on to the Switch & Save screens and the ones after them.
  final SwitchSaveRepository switchSaveRepository;
  final LoanRepository loanRepository;
  final VehicleRepository vehicleRepository;
  final TestDriveRepository testDriveRepository;

  /// The map behind the controls. Tests replace it so they need no network.
  final Widget map;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late bool _isOnline = widget.summary.isOnline;

  void _showComingSoon() {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).commonComingSoon)),
      );
  }

  void _openSwitchAndSave() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => GrabConsentLoader(
          repository: widget.switchSaveRepository,
          loanRepository: widget.loanRepository,
          vehicleRepository: widget.vehicleRepository,
          testDriveRepository: widget.testDriveRepository,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final languageCode = Localizations.localeOf(context).languageCode;

    return Scaffold(
      backgroundColor: AppColors.surfaceGrey,
      body: Column(
        children: [
          Expanded(
            child: Stack(
              children: [
                Positioned.fill(child: widget.map),
                SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                    child: Stack(
                      children: [
                        Align(
                          alignment: Alignment.topLeft,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              PillButton(
                                icon: Icons.bar_chart_rounded,
                                label: l10n.homeEarnings,
                                onPressed: _showComingSoon,
                              ),
                              const SizedBox(height: 10),
                              LanguageToggle(
                                languageCode: languageCode,
                                onChanged: (code) => LocaleScope.of(
                                  context,
                                ).change(Locale(code)),
                              ),
                            ],
                          ),
                        ),
                        Align(
                          alignment: Alignment.topRight,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              CircleIconButton(
                                icon: Icons.account_circle_outlined,
                                tooltip: l10n.homeProfile,
                                size: 52,
                                backgroundColor: AppColors.mint,
                                onPressed: _showComingSoon,
                              ),
                              const SizedBox(height: 4),
                              RatingBadge(rating: widget.summary.rating),
                            ],
                          ),
                        ),
                        Align(
                          alignment: Alignment.bottomCenter,
                          child: PillButton(
                            variant: PillButtonVariant.dark,
                            icon: Icons.power_settings_new_rounded,
                            label: _isOnline
                                ? l10n.homeGoOffline
                                : l10n.homeGoOnline,
                            onPressed: () =>
                                setState(() => _isOnline = !_isOnline),
                          ),
                        ),
                        Align(
                          alignment: Alignment.bottomRight,
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: CircleIconButton(
                              icon: Icons.layers_outlined,
                              tooltip: l10n.homeMapLayers,
                              onPressed: _showComingSoon,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          _BottomPanel(
            isOnline: _isOnline,
            onAction: _showComingSoon,
            onGetStarted: _openSwitchAndSave,
          ),
        ],
      ),
    );
  }
}

class _BottomPanel extends StatelessWidget {
  const _BottomPanel({
    required this.isOnline,
    required this.onAction,
    required this.onGetStarted,
  });

  final bool isOnline;
  final VoidCallback onAction;
  final VoidCallback onGetStarted;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.62,
      ),
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          12,
          12,
          12,
          12 + MediaQuery.paddingOf(context).bottom,
        ),
        child: Column(
          children: [
            StatusBanner(
              label: isOnline ? l10n.homeOnline : l10n.homeOffline,
              dotColor: isOnline ? AppColors.green : AppColors.red,
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: QuickActionsRow(
                actions: [
                  QuickAction(
                    icon: Icons.bolt_outlined,
                    label: l10n.homeAutoAccept,
                    onTap: onAction,
                  ),
                  QuickAction(
                    icon: Icons.directions_car_outlined,
                    label: l10n.homeServiceTypes,
                    onTap: onAction,
                  ),
                  QuickAction(
                    icon: Icons.work_outline_rounded,
                    label: l10n.homeWorkingCapital,
                    onTap: onAction,
                  ),
                  QuickAction(
                    icon: Icons.location_on_outlined,
                    label: l10n.homeMyDestination,
                    onTap: onAction,
                  ),
                  QuickAction(
                    icon: Icons.more_horiz_rounded,
                    label: l10n.homeMore,
                    onTap: onAction,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            SwitchAndSaveCard(onGetStarted: onGetStarted),
          ],
        ),
      ),
    );
  }
}
