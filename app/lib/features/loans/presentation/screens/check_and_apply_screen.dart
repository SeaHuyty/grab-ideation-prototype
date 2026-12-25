import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/ui/back_button.dart';
import '../../data/models/driver_profile.dart';
import '../../data/models/loan_plan.dart';
import '../../data/models/vehicle.dart';
import '../widgets/chosen_plan_card.dart';
import '../widgets/consent_checkbox.dart';
import '../widgets/driver_details_card.dart';
import '../widgets/listen_button.dart';
import '../widgets/loan_colors.dart';
import 'check_and_apply_next_screen.dart';

/// M.07: lets a driver check their details and apply for [plan].
class CheckAndApplyScreen extends StatefulWidget {
  const CheckAndApplyScreen({
    super.key,
    required this.profile,
    required this.vehicle,
    required this.plan,
  });

  final DriverProfile profile;
  final Vehicle vehicle;
  final LoanPlan plan;

  @override
  State<CheckAndApplyScreen> createState() => _CheckAndApplyScreenState();
}

class _CheckAndApplyScreenState extends State<CheckAndApplyScreen> {
  bool _agreed = false;

  void _apply() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const CheckAndApplyNextScreen()),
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
        foregroundColor: LoanColors.text,
        centerTitle: true,
        toolbarHeight: 44,
        leading: const AppBackButton(),
        title: Text(
          l10n.checkApplyTitle,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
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
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            l10n.checkApplyHeadline,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              color: LoanColors.text,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        const ListenButton(),
                      ],
                    ),
                    Text(
                      l10n.checkApplySubtitle,
                      style: const TextStyle(
                        fontSize: 16,
                        color: LoanColors.mutedText,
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
                      label: l10n.checkApplyConsent(widget.vehicle.name),
                      onChanged: (value) => setState(() => _agreed = value),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 22),
              child: FilledButton(
                onPressed: _agreed ? _apply : null,
                style: FilledButton.styleFrom(
                  backgroundColor: LoanColors.button,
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
