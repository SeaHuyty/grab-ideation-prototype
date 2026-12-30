import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/ui/back_button.dart';
import '../../data/models/loan_approval.dart';
import '../../data/models/loan_plan.dart';
import '../../data/models/vehicle.dart';
import '../../data/repository/loan_repository.dart';
import 'package:grab_driver/shared/ui/highlight_card.dart';
import 'package:grab_driver/shared/ui/app_colors.dart';
import 'package:grab_driver/shared/format/money_format.dart';
import '../widgets/pickup_card.dart';
import 'what_to_bring_loader.dart';

/// M.09: tells the driver that the loan or rent for [vehicle] is approved.
class ApplicationApprovedScreen extends StatelessWidget {
  const ApplicationApprovedScreen({
    super.key,
    required this.repository,
    required this.approval,
    required this.vehicle,
    required this.plan,
  });

  /// Loads the brand for the next step, O.05V.
  final LoanRepository repository;

  final LoanApproval approval;
  final Vehicle vehicle;
  final PaymentPlan plan;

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
        title: Text(switch (plan) {
          LoanPlan() => l10n.applicationApprovedTitle,
          RentOffer() => l10n.vehicleDetailsRent,
        }, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Center(
                        child: CircleAvatar(
                          radius: 36,
                          backgroundColor: AppColors.green,
                          child: Icon(
                            Icons.check_rounded,
                            size: 50,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        l10n.applicationApprovedHeadline,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w700,
                          color: AppColors.text,
                        ),
                      ),
                      const SizedBox(height: 9),
                      Text(
                        switch (plan) {
                          LoanPlan() => l10n.applicationApprovedSubtitle(
                            vehicle.name,
                            vehicle.type.name,
                          ),
                          RentOffer() => l10n.rentApprovedSubtitle(
                            vehicle.name,
                            vehicle.type.name,
                          ),
                        },
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.mutedText,
                        ),
                      ),
                      const SizedBox(height: 10),
                      switch (plan) {
                        LoanPlan(:final dailyPayment) => HighlightCard(
                          label: l10n.applicationApprovedPayDaily,
                          value: formatUsd(dailyPayment),
                          note: l10n.applicationApprovedFromEarnings,
                        ),
                        RentOffer(:final monthlyPayment) => HighlightCard(
                          label: l10n.rentPayMonthly,
                          value: formatUsd(monthlyPayment),
                          note: l10n.rentNotOwned,
                        ),
                      },
                      const SizedBox(height: 10),
                      PickupCard(vehicleType: vehicle.type, approval: approval),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 22),
              child: FilledButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => WhatToBringLoader(
                      repository: repository,
                      partnerName: vehicle.brand,
                      upfrontPayment: plan.upfrontPaymentFor(vehicle.price),
                    ),
                  ),
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.button,
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(
                  l10n.applicationApprovedWhatToBring,
                  textAlign: TextAlign.center,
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
