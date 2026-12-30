import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/format/money_format.dart';
import '../../../../shared/ui/app_card.dart';
import '../../../../shared/ui/app_colors.dart';

/// The full price, the discount and what is left to pay.
class BuyPriceCard extends StatelessWidget {
  const BuyPriceCard({
    super.key,
    required this.price,
    required this.discount,
    required this.total,
  });

  final double price;
  final double discount;
  final double total;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return AppCard(
      outlined: true,
      child: Column(
        children: [
          _PriceRow(label: l10n.dailyLoanPrice, value: formatUsd(price)),
          const SizedBox(height: 8),
          _PriceRow(
            label: l10n.buyDiscount,
            value: '− ${formatUsd(discount)}',
            valueColor: AppColors.green,
          ),
          const Divider(height: 18, thickness: 1, color: AppColors.border),
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.buyYouPay,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.text,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              // Shrinks instead of being cut off when the text size is large.
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    formatUsd(total),
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      color: AppColors.darkGreen,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PriceRow extends StatelessWidget {
  const _PriceRow({
    required this.label,
    required this.value,
    this.valueColor = AppColors.text,
  });

  final String label;
  final String value;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(fontSize: 14, color: AppColors.text),
          ),
        ),
        const SizedBox(width: 12),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: valueColor,
          ),
        ),
      ],
    );
  }
}
