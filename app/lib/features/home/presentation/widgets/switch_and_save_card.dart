import 'package:flutter/material.dart';

import 'package:grab_driver/features/loans/data/models/loan_application.dart';
import 'package:grab_driver/features/loans/presentation/widgets/pickup_date_format.dart';
import 'package:grab_driver/l10n/app_localizations.dart';
import 'package:grab_driver/shared/ui/app_card.dart';
import 'package:grab_driver/shared/ui/app_colors.dart';
import 'package:grab_driver/shared/ui/primary_button.dart';
import 'package:grab_driver/shared/ui/tag_chip.dart';

/// Invites the driver to see how much an EV would save them, or, once they've
/// applied for a daily auto-loan, shows where the application stands.
class SwitchAndSaveCard extends StatelessWidget {
  const SwitchAndSaveCard({
    super.key,
    required this.onGetStarted,
    this.application,
    this.onViewApplication,
  });

  final VoidCallback onGetStarted;

  /// The driver's newest application. Null when they haven't applied.
  final LoanApplicationSummary? application;

  /// Opens [application].
  final VoidCallback? onViewApplication;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final application = this.application;
    if (application != null) {
      return _ApplicationStatus(
        application: application,
        onView: onViewApplication,
        onChooseAgain: onGetStarted,
      );
    }

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.homeSwitchSave,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.mutedText,
                  ),
                ),
              ),
              TagChip(label: l10n.homeVehicleTypes, filled: true),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const _EvIllustration(),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.homeEvTitle,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.text,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.homeEvSubtitle,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.mutedText,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          PrimaryButton(label: l10n.homeGetStarted, onPressed: onGetStarted),
        ],
      ),
    );
  }
}

/// Where the driver's application stands, with a way to open it.
class _ApplicationStatus extends StatelessWidget {
  const _ApplicationStatus({
    required this.application,
    required this.onView,
    required this.onChooseAgain,
  });

  final LoanApplicationSummary application;
  final VoidCallback? onView;
  final VoidCallback onChooseAgain;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final vehicle = application.vehicleName;
    final languageCode = Localizations.localeOf(context).languageCode;
    final pickup = application.pickup;
    final (
      icon,
      color,
      background,
      title,
      body,
      action,
    ) = switch (application.status) {
      LoanApplicationStatus.pending => (
        Icons.hourglass_top_rounded,
        AppColors.orange,
        AppColors.offerNotice,
        l10n.homeApplicationWaitingTitle(vehicle),
        l10n.homeApplicationWaitingBody,
        l10n.homeApplicationView,
      ),
      LoanApplicationStatus.approved => (
        Icons.check_circle_rounded,
        AppColors.green,
        AppColors.tagBackground,
        l10n.homeApplicationApprovedTitle(vehicle),
        pickup == null
            ? l10n.homeApplicationApprovedBody
            : l10n.homeApplicationApprovedPickup(
                formatPickupDate(pickup.pickupDate, languageCode),
                pickup.pickupPlaceFor(languageCode),
              ),
        l10n.homeApplicationSeeDetails,
      ),
      LoanApplicationStatus.rejected => (
        Icons.info_outline_rounded,
        AppColors.missedText,
        AppColors.missedBackground,
        l10n.homeApplicationRejectedTitle(vehicle),
        l10n.homeApplicationRejectedBody,
        l10n.homeApplicationSeeWhy,
      ),
    };

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.homeSwitchSave,
            style: const TextStyle(fontSize: 13, color: AppColors.mutedText),
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: background,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 26),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.text,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      body,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.mutedText,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          PrimaryButton(label: action, onPressed: onView),
          if (application.status == LoanApplicationStatus.rejected)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: TextButton(
                onPressed: onChooseAgain,
                style: TextButton.styleFrom(foregroundColor: AppColors.green),
                child: Text(
                  l10n.homeApplicationChooseAgain,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Three EV icons in mint circles.
class _EvIllustration extends StatelessWidget {
  const _EvIllustration();

  @override
  Widget build(BuildContext context) {
    Widget bubble(IconData icon, double size) => Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        color: AppColors.mint,
        shape: BoxShape.circle,
      ),
      child: Icon(icon, size: size * 0.55, color: AppColors.darkGreen),
    );

    return ExcludeSemantics(
      child: SizedBox(
        width: 56,
        height: 56,
        child: Stack(
          children: [
            Positioned(
              left: 0,
              top: 0,
              child: bubble(Icons.electric_rickshaw, 28),
            ),
            Positioned(
              right: 0,
              top: 2,
              child: bubble(Icons.electric_moped, 26),
            ),
            Positioned(
              left: 10,
              bottom: 0,
              child: bubble(Icons.electric_car, 30),
            ),
          ],
        ),
      ),
    );
  }
}
