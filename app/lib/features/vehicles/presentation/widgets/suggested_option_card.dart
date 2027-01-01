import 'package:flutter/material.dart';

import 'package:grab_driver/shared/ui/app_colors.dart';

/// The way to get a vehicle that suits the driver best, above the others.
/// The whole card can be tapped.
class SuggestedOptionCard extends StatelessWidget {
  const SuggestedOptionCard({
    super.key,
    required this.label,
    required this.title,
    required this.reason,
    required this.onTap,
  });

  /// Such as "Suggested for you".
  final String label;
  final String title;
  final String reason;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.tagBackground,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.green, width: 1.5),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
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
                        fontWeight: FontWeight.w700,
                        color: AppColors.darkGreen,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: AppColors.text,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      reason,
                      style: const TextStyle(
                        fontSize: 14,
                        height: 1.35,
                        color: AppColors.mutedText,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              const Icon(
                Icons.arrow_forward_ios,
                size: 20,
                color: AppColors.text,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
