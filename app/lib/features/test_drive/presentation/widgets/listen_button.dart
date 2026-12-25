import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../l10n/l10n.dart';

class ListenButton extends StatelessWidget {
  const ListenButton({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.greenLight,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 4, 12, 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(
                'assets/images/test_drive/ic_play.png',
                width: 16,
                height: 16,
              ),
              const SizedBox(width: 4),
              Text(
                context.l10n.testDriveListen,
                style: const TextStyle(
                  fontSize: 13,
                  height: 20 / 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.greenDark,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
