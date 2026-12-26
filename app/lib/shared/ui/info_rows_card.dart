import 'package:flutter/material.dart';

import 'app_card.dart';
import 'app_colors.dart';

/// One "label ……… value" line.
class InfoRow extends StatelessWidget {
  const InfoRow({
    super.key,
    required this.label,
    required this.value,
    this.valueColor = AppColors.text,
    this.emphasized = false,
  });

  final String label;
  final String value;
  final Color valueColor;

  /// Makes the label dark and the value bold, as on a total line.
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                color: emphasized ? AppColors.text : AppColors.mutedText,
              ),
            ),
          ),
          const SizedBox(width: 12),
          // Expanded (not Flexible) so the value fills its half and its
          // right-aligned text sits against the card's right edge.
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                fontSize: 13,
                fontWeight: emphasized ? FontWeight.w700 : FontWeight.w600,
                color: valueColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// An outlined card with an optional [title] and [tag], then [rows].
/// Set [totalRow] to show a last row under a divider.
class InfoRowsCard extends StatelessWidget {
  const InfoRowsCard({
    super.key,
    this.title,
    this.titleIsSmall = false,
    this.tag,
    required this.rows,
    this.totalRow,
  });

  final String? title;

  /// Shows the title as a small grey caption instead of a bold heading.
  final bool titleIsSmall;
  final Widget? tag;
  final List<InfoRow> rows;
  final InfoRow? totalRow;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      outlined: true,
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (title != null || tag != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      title ?? '',
                      style: titleIsSmall
                          ? const TextStyle(
                              fontSize: 12,
                              color: AppColors.mutedText,
                            )
                          : const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.text,
                            ),
                    ),
                  ),
                  ?tag,
                ],
              ),
            ),
          ...rows,
          if (totalRow != null) ...[
            const Divider(height: 8, color: AppColors.border),
            totalRow!,
          ],
        ],
      ),
    );
  }
}
