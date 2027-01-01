import 'package:flutter/material.dart';

import 'package:grab_driver/core/locale/locale_controller.dart';
import 'package:grab_driver/features/loans/data/models/loan_application.dart';
import 'package:grab_driver/features/loans/data/models/my_loan.dart';
import 'package:grab_driver/features/loans/data/repository/loan_repository.dart';
import 'package:grab_driver/features/loans/data/repository/my_loan_repository.dart';
import 'package:grab_driver/features/loans/presentation/screens/application_approved_loader.dart';
import 'package:grab_driver/features/loans/presentation/screens/application_sent_screen.dart';
import 'package:grab_driver/features/loans/presentation/screens/my_loan_screen.dart';
import 'package:grab_driver/features/loans/presentation/widgets/my_loan_card.dart';
import 'package:grab_driver/features/switch_save/data/repository/switch_save_repository.dart';
import 'package:grab_driver/features/switch_save/presentation/widgets/switch_save_header.dart';
import 'package:grab_driver/features/test_drive/data/repository/test_drive_repository.dart';
import 'package:grab_driver/features/vehicles/data/repository/payment_options_repository.dart';
import 'package:grab_driver/features/vehicles/data/repository/vehicle_repository.dart';
import 'package:grab_driver/features/vehicles/presentation/screens/vehicle_list_loader.dart';
import 'package:grab_driver/l10n/app_localizations.dart';
import 'package:grab_driver/shared/ui/app_colors.dart';
import 'package:grab_driver/shared/ui/circle_icon_button.dart';
import 'package:grab_driver/shared/ui/language_toggle.dart';
import 'package:grab_driver/shared/ui/pill_button.dart';
import 'package:grab_driver/shared/ui/quick_actions.dart';
import 'package:grab_driver/shared/ui/rating_badge.dart';
import 'package:grab_driver/shared/ui/status_banner.dart';

import '../../data/models/driver_home_summary.dart';
import '../../data/repository/home_repository.dart';
import '../widgets/map_background.dart';
import '../widgets/switch_and_save_card.dart';

/// The driver's home: a map, the online switch, quick actions and the
/// Switch & Save invitation, or the driver's loan once it has started.
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.summary,
    required this.homeRepository,
    required this.switchSaveRepository,
    required this.loanRepository,
    required this.vehicleRepository,
    required this.testDriveRepository,
    this.paymentOptionsRepository,
    this.loan,
    this.myLoanRepository,
    this.applicationSource,
    this.map = const MapBackground(),
  });

  final DriverHomeSummary summary;

  /// Saves the online status.
  final HomeRepository homeRepository;

  /// Passed on to the Switch & Save screens and the ones after them.
  final SwitchSaveRepository switchSaveRepository;
  final LoanRepository loanRepository;
  final VehicleRepository vehicleRepository;
  final TestDriveRepository testDriveRepository;

  /// Suggests a way to pay on vehicle details. Null suggests nothing.
  final PaymentOptionsRepository? paymentOptionsRepository;

  /// The loan the driver is paying now, if any.
  final MyLoan? loan;

  /// Pays the loan from My loan. Without it, My loan only shows it.
  final MyLoanRepository? myLoanRepository;

  /// Where the driver's daily auto-loan application stands, for the
  /// Switch & Save card. Null shows no application.
  final LatestApplicationSource? applicationSource;

  /// The map behind the controls. Tests replace it so they need no network.
  final Widget map;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late bool _isOnline = widget.summary.isOnline;

  /// The loan, updated after each payment on My loan.
  late MyLoan? _loan = widget.loan;

  /// The driver's newest application, once loaded.
  LoanApplicationSummary? _application;
  bool _wasCurrent = true;

  @override
  void initState() {
    super.initState();
    _loadApplication();
  }

  // Loads the application and the loan again each time the driver comes
  // back to home, so a decision or a pickup made meanwhile shows up.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final isCurrent = ModalRoute.of(context)?.isCurrent ?? true;
    if (isCurrent && !_wasCurrent) {
      _loadApplication();
      _loadLoan();
    }
    _wasCurrent = isCurrent;
  }

  /// The loan starts once the driver collects the vehicle, so home swaps the
  /// application card for My loan.
  Future<void> _loadLoan() async {
    final repository = widget.myLoanRepository;
    if (repository == null) return;
    try {
      final loan = await repository.fetchMyLoan();
      if (mounted) setState(() => _loan = loan);
    } on Exception {
      // Home keeps the loan it showed.
    }
  }

  Future<void> _loadApplication() async {
    final source = widget.applicationSource;
    if (source == null) return;
    try {
      final application = await source.fetchLatestApplication();
      if (mounted) setState(() => _application = application);
    } on Exception {
      // The card keeps what it showed; home still works without it.
    }
  }

  /// Opens the application at the screen for where it stands.
  Future<void> _openApplication(LoanApplicationSummary application) async {
    try {
      final offer = await widget.loanRepository.fetchDailyLoanOffer(
        vehicleId: application.vehicleId,
      );
      if (!mounted) return;
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => application.status == LoanApplicationStatus.pending
              ? ApplicationSentScreen(
                  repository: widget.loanRepository,
                  application: LoanApplication(
                    appliedAt: application.appliedAt,
                    currentStep: LoanApplicationStep.grabCheck,
                  ),
                  vehicle: offer.vehicle,
                  plan: offer.plan,
                )
              : ApplicationApprovedLoader(
                  repository: widget.loanRepository,
                  vehicle: offer.vehicle,
                  plan: offer.plan,
                ),
        ),
      );
    } on Exception {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context).homeApplicationOpenError,
            ),
          ),
        );
    }
  }

  /// Shows the new status at once, and goes back to the old one if the
  /// backend can't save it.
  Future<void> _toggleOnline() async {
    final isOnline = !_isOnline;
    setState(() => _isOnline = isOnline);
    try {
      await widget.homeRepository.setOnline(isOnline);
    } on Exception {
      if (!mounted) return;
      setState(() => _isOnline = !isOnline);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).homeStatusError)),
        );
    }
  }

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
        // Opens on EVs of the type the driver uses now.
        builder: (_) => VehicleListLoader(
          repository: widget.vehicleRepository,
          loanRepository: widget.loanRepository,
          initialType: widget.summary.vehicleType,
          paymentOptionsRepository: widget.paymentOptionsRepository,
          header: SwitchSaveHeader(
            vehicleType: widget.summary.vehicleType,
            repository: widget.switchSaveRepository,
            loanRepository: widget.loanRepository,
            vehicleRepository: widget.vehicleRepository,
            testDriveRepository: widget.testDriveRepository,
          ),
        ),
      ),
    );
  }

  void _openMyLoan(MyLoan loan) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MyLoanScreen(
          loan: loan,
          repository: widget.myLoanRepository,
          onPaid: (loan) => setState(() => _loan = loan),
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
                            onPressed: _toggleOnline,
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
            loan: _loan,
            application: _application,
            onViewApplication: _openApplication,
            onSeeLoan: _openMyLoan,
            isOnline: _isOnline,
            onAction: _showComingSoon,
            // A driver who already has an EV has nothing to switch.
            onGetStarted: widget.summary.drivesEv ? null : _openSwitchAndSave,
          ),
        ],
      ),
    );
  }
}

class _BottomPanel extends StatelessWidget {
  const _BottomPanel({
    required this.loan,
    required this.application,
    required this.onViewApplication,
    required this.onSeeLoan,
    required this.isOnline,
    required this.onAction,
    required this.onGetStarted,
  });

  final MyLoan? loan;
  final LoanApplicationSummary? application;
  final ValueChanged<LoanApplicationSummary> onViewApplication;
  final ValueChanged<MyLoan> onSeeLoan;
  final bool isOnline;
  final VoidCallback onAction;

  /// Null hides the Switch & Save card.
  final VoidCallback? onGetStarted;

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
            if (loan case final loan?)
              MyLoanCard(loan: loan, onSeeDays: () => onSeeLoan(loan))
            else if (onGetStarted case final onGetStarted?)
              SwitchAndSaveCard(
                onGetStarted: onGetStarted,
                application: application,
                onViewApplication: switch (application) {
                  final application? => () => onViewApplication(application),
                  null => null,
                },
              ),
          ],
        ),
      ),
    );
  }
}
