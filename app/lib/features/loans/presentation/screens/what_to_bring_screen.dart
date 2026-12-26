import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/ui/back_button.dart';
import '../../data/models/loan_partner.dart';
import '../widgets/bring_list_card.dart';
import 'package:grab_driver/shared/ui/listen_button.dart';
import 'package:grab_driver/shared/ui/app_colors.dart';
import 'package:grab_driver/shared/format/money_format.dart';
import '../widgets/partner_contact_card.dart';
import '../widgets/partner_place_card.dart';

/// O.05V: tells the driver what to bring to [partner], and where it is.
class WhatToBringScreen extends StatelessWidget {
  WhatToBringScreen({super.key, required this.partner, this.upfrontPayment})
    : assert(
        partner.type == LoanPartnerType.bank || upfrontPayment != null,
        'A brand needs an upfront payment',
      );

  final LoanPartner partner;

  /// What the driver pays at the showroom, in US dollars. Required for a
  /// brand and not used for a bank.
  final double? upfrontPayment;

  void _showComingSoon(BuildContext context) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).whatToBringComingSoon),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final languageCode = Localizations.localeOf(context).languageCode;
    final name = partner.name.of(languageCode);

    final (headline, contactLabel, lastItem) = switch (partner.type) {
      LoanPartnerType.brand => (
        l10n.whatToBringBrandHeadline(name),
        l10n.whatToBringContactBrand,
        (
          title: l10n.whatToBringUpfront(formatUsd(upfrontPayment!)),
          detail: l10n.whatToBringUpfrontDetail,
        ),
      ),
      LoanPartnerType.bank => (
        l10n.whatToBringBankHeadline,
        l10n.whatToBringContactBank,
        (
          title: l10n.whatToBringEarnings,
          detail: l10n.whatToBringEarningsDetail,
        ),
      ),
    };

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        foregroundColor: AppColors.text,
        centerTitle: true,
        toolbarHeight: 44,
        leading: const AppBackButton(),
        title: Text(
          name,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // The Listen button is 48 high with its tap area on phones, but
              // not on the web. The minimum keeps the space below it the same.
              ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: Row(
                  children: [
                    Expanded(
                      child: Padding(
                        // Keeps a long title away from the card.
                        padding: const EdgeInsets.symmetric(vertical: 7),
                        child: Text(
                          headline,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: AppColors.text,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    const ListenButton(),
                  ],
                ),
              ),
              const SizedBox(height: 5),
              PartnerContactCard(
                label: contactLabel,
                partner: partner,
                onCall: () => _showComingSoon(context),
                onTelegram: () => _showComingSoon(context),
              ),
              const SizedBox(height: 12),
              BringListCard(
                items: [
                  (
                    title: l10n.whatToBringIdCard,
                    detail: l10n.whatToBringIdCardDetail,
                  ),
                  (
                    title: l10n.whatToBringFamilyBook,
                    detail: l10n.whatToBringFamilyBookDetail,
                  ),
                  lastItem,
                ],
              ),
              const SizedBox(height: 12),
              PartnerPlaceCard(
                partner: partner,
                onOpenMap: () => _showComingSoon(context),
              ),
            ],
          ),
        ),
      ),
      // Here the "Coming soon" message shows above the button, not over it.
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 22),
          child: FilledButton(
            onPressed: () =>
                Navigator.of(context).popUntil((route) => route.isFirst),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.button,
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(48),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Text(
              l10n.whatToBringDone,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ),
        ),
      ),
    );
  }
}
