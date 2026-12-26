import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';
import 'package:grab_driver/shared/ui/app_colors.dart';

typedef BringItem = ({String title, String detail});

/// The numbered list of what the driver brings.
class BringListCard extends StatelessWidget {
  const BringListCard({super.key, required this.items});

  final List<BringItem> items;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.offerBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            AppLocalizations.of(context).whatToBringTitle,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.mutedText,
            ),
          ),
          for (final (index, item) in items.indexed)
            _BringRow(number: index + 1, item: item),
        ],
      ),
    );
  }
}

class _BringRow extends StatelessWidget {
  const _BringRow({required this.number, required this.item});

  final int number;
  final BringItem item;

  @override
  Widget build(BuildContext context) {
    final isFirst = number == 1;

    return Container(
      constraints: const BoxConstraints(minHeight: 64),
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: isFirst ? AppColors.green : AppColors.mint,
            child: Transform.translate(
              // The digit 1 is drawn left of the middle of its own space.
              offset: Offset(isFirst ? 0.7 : 0, 0),
              child: Text(
                '$number',
                // The circle does not grow with the text size.
                textScaler: TextScaler.noScaling,
                style: TextStyle(
                  fontSize: 15,
                  letterSpacing: 0,
                  fontWeight: FontWeight.w700,
                  color: isFirst ? Colors.white : AppColors.darkGreen,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppColors.text,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  item.detail,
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
    );
  }
}
