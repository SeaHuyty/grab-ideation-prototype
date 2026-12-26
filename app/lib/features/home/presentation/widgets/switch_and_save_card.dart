import 'package:flutter/material.dart';

import 'package:grab_driver/l10n/app_localizations.dart';
import 'package:grab_driver/shared/ui/app_card.dart';
import 'package:grab_driver/shared/ui/app_colors.dart';
import 'package:grab_driver/shared/ui/primary_button.dart';
import 'package:grab_driver/shared/ui/tag_chip.dart';

/// Invites the driver to see how much an EV would save them.
class SwitchAndSaveCard extends StatelessWidget {
  const SwitchAndSaveCard({super.key, required this.onGetStarted});

  final VoidCallback onGetStarted;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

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
            Positioned(left: 0, top: 0, child: bubble(Icons.electric_rickshaw, 28)),
            Positioned(right: 0, top: 2, child: bubble(Icons.electric_moped, 26)),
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
