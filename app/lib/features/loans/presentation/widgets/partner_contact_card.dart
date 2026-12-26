import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';
import '../../data/models/loan_partner.dart';
import 'package:grab_driver/shared/ui/app_colors.dart';

/// Who to contact at [partner] and when it is open.
class PartnerContactCard extends StatelessWidget {
  const PartnerContactCard({
    super.key,
    required this.label,
    required this.partner,
    required this.onCall,
    required this.onTelegram,
  });

  final String label;
  final LoanPartner partner;
  final VoidCallback onCall;
  final VoidCallback onTelegram;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final languageCode = Localizations.localeOf(context).languageCode;
    const detailStyle = TextStyle(fontSize: 13, color: AppColors.mutedText);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.tagBackground,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.darkGreen,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  partner.contactName.of(languageCode),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.text,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.whatToBringContact(
                    partner.contactPerson.of(languageCode),
                    partner.phone,
                  ),
                  style: detailStyle,
                ),
                Text(partner.openingHours.of(languageCode), style: detailStyle),
              ],
            ),
          ),
          const SizedBox(width: 12),
          ConstrainedBox(
            // Leaves room for the contact details when the text is large.
            constraints: const BoxConstraints(maxWidth: 140),
            child: IntrinsicWidth(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _ContactButton(
                    label: l10n.whatToBringCall,
                    onPressed: onCall,
                    filled: true,
                  ),
                  const SizedBox(height: 6),
                  _ContactButton(
                    label: l10n.whatToBringTelegram,
                    onPressed: onTelegram,
                    filled: false,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ContactButton extends StatelessWidget {
  const _ContactButton({
    required this.label,
    required this.onPressed,
    required this.filled,
  });

  final String label;
  final VoidCallback onPressed;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        backgroundColor: filled ? AppColors.green : Colors.white,
        foregroundColor: filled ? Colors.white : AppColors.green,
        side: const BorderSide(color: AppColors.green),
        shape: const StadiumBorder(),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        minimumSize: const Size(84, 28),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        visualDensity: VisualDensity.standard,
      ),
      // Shrinks instead of wrapping when the text size is large.
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          label,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}
