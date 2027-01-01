import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/ui/back_button.dart';
import '../../data/models/driver_profile.dart';
import '../../data/models/loan_application.dart';
import '../../data/models/loan_plan.dart';
import '../../data/models/vehicle.dart';
import '../../data/repository/loan_repository.dart';
import '../widgets/chosen_plan_card.dart';
import 'package:grab_driver/shared/ui/consent_checkbox.dart';
import '../widgets/driver_details_card.dart';
import 'package:grab_driver/shared/ui/app_colors.dart';
import 'application_sent_screen.dart';

/// M.07: lets a driver check their details and apply for [plan].
class CheckAndApplyScreen extends StatefulWidget {
  const CheckAndApplyScreen({
    super.key,
    required this.repository,
    required this.profile,
    required this.vehicle,
    required this.plan,
  });

  /// Sends the application.
  final LoanRepository repository;

  final DriverProfile profile;
  final Vehicle vehicle;
  final PaymentPlan plan;

  @override
  State<CheckAndApplyScreen> createState() => _CheckAndApplyScreenState();
}

class _CheckAndApplyScreenState extends State<CheckAndApplyScreen> {
  bool _agreed = false;
  bool _sending = false;
  bool _sendFailed = false;

  /// The driver already has an application waiting, or an approved loan.
  bool _alreadyApplied = false;

  Future<void> _apply() async {
    // A second tap can arrive before the button is redrawn as disabled.
    if (_sending) return;
    setState(() {
      _sending = true;
      _sendFailed = false;
      _alreadyApplied = false;
    });

    final LoanApplication application;
    try {
      application = await widget.repository.sendApplication(
        vehicle: widget.vehicle,
        plan: widget.plan,
      );
    } on ApplicationConflictException {
      if (!mounted) return;
      setState(() {
        _sending = false;
        _alreadyApplied = true;
      });
      return;
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _sending = false;
        _sendFailed = true;
      });
      return;
    }

    if (!mounted) return;
    // Going back must not lead here again, so only the first screen of the app
    // is kept, unless that is this screen.
    final thisRoute = ModalRoute.of(context);
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(
        builder: (_) => ApplicationSentScreen(
          repository: widget.repository,
          application: application,
          vehicle: widget.vehicle,
          plan: widget.plan,
        ),
      ),
      (route) => route.isFirst && route != thisRoute,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        foregroundColor: AppColors.text,
        centerTitle: true,
        toolbarHeight: 44,
        leading: const AppBackButton(),
        title: Text(switch (widget.plan) {
          LoanPlan() => l10n.checkApplyTitle,
          RentOffer() => l10n.vehicleDetailsRent,
        }, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      l10n.checkApplyHeadline,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: AppColors.text,
                      ),
                    ),
                    Text(
                      l10n.checkApplySubtitle,
                      style: const TextStyle(
                        fontSize: 16,
                        color: AppColors.mutedText,
                      ),
                    ),
                    const SizedBox(height: 12),
                    DriverDetailsCard(
                      profile: widget.profile,
                      dailyEarnings: widget.plan.dailyEarnings,
                    ),
                    const SizedBox(height: 8),
                    ChosenPlanCard(
                      vehicleName: widget.vehicle.name,
                      plan: widget.plan,
                    ),
                    ConsentCheckbox(
                      value: _agreed,
                      label: l10n.checkApplyConsent(widget.vehicle.brand),
                      onChanged: (value) => setState(() => _agreed = value),
                    ),
                  ],
                ),
              ),
            ),
            if (_sendFailed || _alreadyApplied)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    _alreadyApplied
                        ? l10n.checkApplyAlreadyApplied
                        : l10n.applicationSentSendError,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 14, color: AppColors.red),
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 22),
              child: FilledButton(
                onPressed: _agreed && !_sending ? _apply : null,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.button,
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(
                  l10n.checkApplyApply,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
