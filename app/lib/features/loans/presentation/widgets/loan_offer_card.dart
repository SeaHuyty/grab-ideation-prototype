import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../l10n/app_localizations.dart';
import '../../data/models/loan_offer.dart';
import 'package:grab_driver/shared/ui/app_colors.dart';
import 'loan_offer_row.dart';
import 'package:grab_driver/shared/ui/tag_chip.dart';
import 'package:grab_driver/shared/format/money_format.dart';
import 'partner_logo.dart';

/// One loan offer, with a row at the bottom to apply for it.
class LoanOfferCard extends StatelessWidget {
  const LoanOfferCard({
    super.key,
    required this.offer,
    required this.hasLowestInterest,
    required this.onApply,
  });

  final LoanOffer offer;

  /// Shows the "Lowest bank rate" tag on a bank offer.
  final bool hasLowestInterest;

  final VoidCallback onApply;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final offer = this.offer;
    final monthly = l10n.compareLoanMonthlyTerms(
      formatUsd(offer.monthlyPayment),
      offer.termYears,
    );

    final (title, tag, rows) = switch (offer) {
      BrandLoanOffer() => (
        l10n.compareLoanBrandTitle(offer.name),
        l10n.compareLoanBrandTag,
        [
          LoanOfferRow(
            label: l10n.compareLoanPayUpfront,
            value: formatUsd(offer.upfrontPayment),
            valueColor: AppColors.green,
          ),
          LoanOfferRow(label: l10n.compareLoanAutoLoan, value: monthly),
        ],
      ),
      BankLoanOffer() => (
        l10n.compareLoanBankTitle(offer.shortName),
        hasLowestInterest ? l10n.compareLoanLowestTag : null,
        [
          LoanOfferRow(label: l10n.compareLoanBank, value: offer.name),
          LoanOfferRow(
            label: l10n.compareLoanInterest,
            value: l10n.compareLoanInterestPerYear(
              NumberFormat('0.##', 'en_US').format(offer.yearlyInterestPercent),
            ),
            valueColor: AppColors.green,
          ),
          LoanOfferRow(label: l10n.compareLoanMonthly, value: monthly),
        ],
      ),
    };

    return Material(
      color: Colors.white,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: AppColors.offerBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Header(logoAsset: offer.logoAsset, title: title, tag: tag),
          ...rows,
          LoanOfferRow(
            label: l10n.compareLoanBadCbc,
            value: offer.acceptsBadCbc
                ? l10n.compareLoanAccepted
                : l10n.compareLoanNotAccepted,
            valueColor: offer.acceptsBadCbc ? AppColors.green : AppColors.red,
          ),
          _ApplyRow(label: l10n.compareLoanApply(offer.name), onTap: onApply),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.logoAsset,
    required this.title,
    required this.tag,
  });

  /// Only the title shows when this is null.
  final String? logoAsset;

  final String title;
  final String? tag;

  @override
  Widget build(BuildContext context) {
    final logoAsset = this.logoAsset;
    final tag = this.tag;

    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 4),
      child: Row(
        children: [
          if (logoAsset != null) ...[
            PartnerLogo(asset: logoAsset),
            const SizedBox(width: 8),
          ],
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.text,
              ),
            ),
          ),
          if (tag != null) ...[const SizedBox(width: 8), TagChip(label: tag)],
        ],
      ),
    );
  }
}

class _ApplyRow extends StatelessWidget {
  const _ApplyRow({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 5, 10, 13),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.green,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              const Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: AppColors.green,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
