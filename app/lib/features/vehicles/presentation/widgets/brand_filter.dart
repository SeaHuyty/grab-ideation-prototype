import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../loans/presentation/widgets/loan_colors.dart';

/// Buttons to show all [brands] or only one of them.
class BrandFilter extends StatelessWidget {
  const BrandFilter({
    super.key,
    required this.brands,
    required this.selected,
    required this.onChanged,
  });

  final List<String> brands;

  /// Null means all brands.
  final String? selected;

  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final brand in [null, ...brands])
          ChoiceChip(
            label: Text(brand ?? AppLocalizations.of(context).vehicleListAll),
            selected: brand == selected,
            onSelected: (_) => onChanged(brand),
            showCheckmark: false,
            backgroundColor: Colors.white,
            selectedColor: LoanColors.green,
            labelStyle: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: brand == selected ? Colors.white : LoanColors.text,
            ),
            shape: const StadiumBorder(),
            side: BorderSide(
              color: brand == selected ? LoanColors.green : LoanColors.border,
            ),
          ),
      ],
    );
  }
}
