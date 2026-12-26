import 'package:flutter/material.dart';

import 'app_colors.dart';

enum PillButtonVariant { light, dark }

/// A rounded button with an icon, such as "Earnings" or "Go Online".
class PillButton extends StatelessWidget {
  const PillButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.variant = PillButtonVariant.light,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final PillButtonVariant variant;

  @override
  Widget build(BuildContext context) {
    final dark = variant == PillButtonVariant.dark;
    final foreground = dark ? Colors.white : AppColors.text;

    return Material(
      color: dark ? AppColors.text : Colors.white,
      shape: const StadiumBorder(),
      elevation: 3,
      shadowColor: Colors.black26,
      child: InkWell(
        onTap: onPressed,
        customBorder: const StadiumBorder(),
        child: Padding(
          padding: dark
              ? const EdgeInsets.symmetric(horizontal: 24, vertical: 14)
              : const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: dark ? 22 : 20, color: foreground),
              const SizedBox(width: 10),
              Flexible(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: dark ? 17 : 15,
                    fontWeight: FontWeight.w700,
                    color: foreground,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
