import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/ui/back_button.dart';
import '../../data/models/loan_comparison.dart';
import '../../data/models/loan_offer.dart';
import '../../data/repository/loan_repository.dart';
import '../widgets/listen_button.dart';
import '../widgets/loan_colors.dart';
import '../widgets/loan_offer_card.dart';
import '../widgets/money_format.dart';
import 'what_to_bring_loader.dart';

/// O.04V: lets a driver compare the loan offers for a vehicle.
class CompareLoanOffersScreen extends StatelessWidget {
  const CompareLoanOffersScreen({
    super.key,
    required this.repository,
    required this.comparison,
  });

  /// Loads the chosen brand or bank for the next step, O.05V.
  final LoanRepository repository;

  final LoanComparison comparison;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final vehicle = comparison.vehicle;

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
          l10n.compareLoanTitle,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.compareLoanHeadline,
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
                l10n.compareLoanVehicle(vehicle.name, formatUsd(vehicle.price)),
                style: const TextStyle(
                  fontSize: 16,
                  color: LoanColors.mutedText,
                ),
              ),
              const SizedBox(height: 12),
              for (final (index, offer) in comparison.offers.indexed) ...[
                if (index > 0) const SizedBox(height: 8),
                LoanOfferCard(
                  offer: offer,
                  hasLowestInterest:
                      offer is BankLoanOffer &&
                      comparison.hasLowestBankInterest(offer),
                  onApply: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => WhatToBringLoader(
                        repository: repository,
                        partnerName: offer.name,
                        upfrontPayment: switch (offer) {
                          BrandLoanOffer() => offer.upfrontPayment,
                          BankLoanOffer() => null,
                        },
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
