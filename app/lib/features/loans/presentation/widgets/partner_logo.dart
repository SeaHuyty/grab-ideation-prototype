import 'package:flutter/material.dart';

import 'package:grab_driver/shared/ui/app_colors.dart';

/// The logo of a brand or bank. The name is always shown beside it.
class PartnerLogo extends StatelessWidget {
  const PartnerLogo({super.key, required this.asset});

  /// A square image that already includes its rounded frame.
  final String asset;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      asset,
      width: 32,
      height: 32,
      fit: BoxFit.contain,
      excludeFromSemantics: true,
      errorBuilder: (_, _, _) => Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: AppColors.offerBorder),
        ),
        child: const Icon(
          Icons.business_outlined,
          size: 18,
          color: AppColors.mutedText,
        ),
      ),
    );
  }
}
