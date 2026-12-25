import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/ui/outlined_card.dart';
import '../../data/models/test_drive_event.dart';
import 'event_dates.dart';

/// A square poster with its place and dates underneath.
class PosterCard extends StatelessWidget {
  const PosterCard({
    super.key,
    required this.event,
    required this.size,
    required this.onTap,
  });

  final TestDriveEvent event;
  final double size;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final dates = formatEventDates(context, event, spaced: true);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        width: size,
        child: Column(
          spacing: 10,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.asset(
                event.poster,
                width: size,
                height: size,
                fit: BoxFit.cover,
                semanticLabel: event.title.of(context),
              ),
            ),
            OutlinedCard(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Column(
                spacing: 4,
                children: [
                  _InfoRow(
                    context.l10n.testDrivePlace,
                    event.place.of(context),
                  ),
                  _InfoRow(context.l10n.testDriveDates, dates),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow(this.label, this.value);

  final String label;
  final String value;

  static const _style = TextStyle(fontSize: 11, height: 15 / 11);

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 8,
      children: [
        SizedBox(
          // The Khmer word for "Dates" is wider.
          width: context.isKhmer ? 54 : 42,
          child: Text(
            label,
            maxLines: 1,
            style: _style.copyWith(color: AppColors.mutedSmall),
          ),
        ),
        Expanded(
          child: Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: _style.copyWith(
              color: AppColors.ink,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
