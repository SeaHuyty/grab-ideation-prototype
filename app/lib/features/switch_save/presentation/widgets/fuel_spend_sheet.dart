import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:grab_driver/l10n/app_localizations.dart';
import 'package:grab_driver/shared/ui/app_colors.dart';
import 'package:grab_driver/shared/ui/primary_button.dart';

import '../../data/models/savings_estimate.dart';
import '../../data/repository/switch_save_repository.dart';

/// Asks the driver what they really spend on fuel a day, saves it, and
/// returns the new estimate. Returns null when the driver closes the sheet.
Future<SavingsEstimate?> showFuelSpendSheet(
  BuildContext context, {
  required SavingsEstimate estimate,
  required SwitchSaveRepository repository,
}) {
  return showModalBottomSheet<SavingsEstimate>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: Colors.white,
    builder: (_) => FuelSpendSheet(estimate: estimate, repository: repository),
  );
}

class FuelSpendSheet extends StatefulWidget {
  const FuelSpendSheet({
    super.key,
    required this.estimate,
    required this.repository,
  });

  final SavingsEstimate estimate;
  final SwitchSaveRepository repository;

  /// The range the backend accepts.
  static const minAmount = 0.01;
  static const maxAmount = 1000.0;

  @override
  State<FuelSpendSheet> createState() => _FuelSpendSheetState();
}

class _FuelSpendSheetState extends State<FuelSpendSheet> {
  late final _controller = TextEditingController(
    text: widget.estimate.fuelPerDay.toStringAsFixed(2),
  );
  bool _invalid = false;
  bool _saving = false;
  bool _saveFailed = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// The amount typed, or null when it isn't one the backend accepts.
  double? get _amount {
    final value = double.tryParse(_controller.text.trim());
    if (value == null ||
        value < FuelSpendSheet.minAmount ||
        value > FuelSpendSheet.maxAmount) {
      return null;
    }
    // The backend keeps cents only.
    return (value * 100).round() / 100;
  }

  Future<void> _save() async {
    final amount = _amount;
    setState(() {
      _invalid = amount == null;
      _saveFailed = false;
    });
    if (amount == null) return;

    setState(() => _saving = true);
    try {
      final estimate = await widget.repository.updateFuelSpend(amount);
      if (mounted) Navigator.of(context).pop(estimate);
    } on Exception {
      if (mounted) {
        setState(() {
          _saving = false;
          _saveFailed = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final error = _invalid
        ? l10n.fuelSpendInvalid
        : _saveFailed
        ? l10n.fuelSpendSaveError
        : null;

    return Padding(
      // Keeps the field above the keyboard.
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.fuelSpendTitle,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: AppColors.text,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                l10n.fuelSpendBody(
                  l10n.fuelTypeName(widget.estimate.fuelType.name),
                ),
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.mutedText,
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _controller,
                autofocus: true,
                enabled: !_saving,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                ],
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _save(),
                decoration: InputDecoration(
                  labelText: l10n.fuelSpendLabel,
                  prefixText: r'$ ',
                  errorText: error,
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              PrimaryButton(
                label: l10n.fuelSpendSave,
                onPressed: _saving ? null : _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
