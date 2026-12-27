import 'package:flutter/material.dart';

import 'package:grab_driver/features/loans/data/repository/loan_repository.dart';
import 'package:grab_driver/features/test_drive/data/repository/test_drive_repository.dart';
import 'package:grab_driver/features/vehicles/data/repository/vehicle_repository.dart';
import 'package:grab_driver/l10n/app_localizations.dart';
import 'package:grab_driver/shared/format/money_format.dart';
import 'package:grab_driver/shared/ui/app_colors.dart';
import 'package:grab_driver/shared/ui/consent_checkbox.dart';
import 'package:grab_driver/shared/ui/info_rows_card.dart';
import 'package:grab_driver/shared/ui/listen_button.dart';
import 'package:grab_driver/shared/ui/notice_card.dart';
import 'package:grab_driver/shared/ui/primary_button.dart';
import 'package:grab_driver/shared/ui/simple_app_bar.dart';
import 'package:grab_driver/shared/ui/tag_chip.dart';

import '../../data/models/grab_account_info.dart';
import '../../data/repository/switch_save_repository.dart';
import 'my_savings_loader.dart';

/// Asks the driver to let Switch & Save use their Grab info.
class GrabConsentScreen extends StatefulWidget {
  const GrabConsentScreen({
    super.key,
    required this.account,
    required this.repository,
    required this.loanRepository,
    required this.vehicleRepository,
    required this.testDriveRepository,
  });

  final GrabAccountInfo account;
  final SwitchSaveRepository repository;
  final LoanRepository loanRepository;
  final VehicleRepository vehicleRepository;
  final TestDriveRepository testDriveRepository;

  @override
  State<GrabConsentScreen> createState() => _GrabConsentScreenState();
}

class _GrabConsentScreenState extends State<GrabConsentScreen> {
  bool _allowed = false;

  void _allow() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MySavingsLoader(
          repository: widget.repository,
          loanRepository: widget.loanRepository,
          vehicleRepository: widget.vehicleRepository,
          testDriveRepository: widget.testDriveRepository,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final languageCode = Localizations.localeOf(context).languageCode;
    final account = widget.account;
    final vehicle = l10n.vehicleTypeName(account.vehicleType.name);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: SimpleAppBar(title: l10n.consentTitle),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            l10n.consentHeadline,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              color: AppColors.text,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        const ListenButton(),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l10n.consentSubtitle,
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.mutedText,
                      ),
                    ),
                    const SizedBox(height: 14),
                    InfoRowsCard(
                      title: l10n.consentFromAccount,
                      tag: TagChip(label: l10n.consentFromGrab),
                      rows: [
                        InfoRow(
                          label: l10n.consentName,
                          value: account.nameFor(languageCode),
                        ),
                        InfoRow(
                          label: l10n.consentVehicle,
                          value: l10n.consentVehicleValue(
                            account.vehicleModel,
                            vehicle,
                          ),
                        ),
                        InfoRow(
                          label: l10n.consentDistance,
                          value: l10n.consentKmPerDay(account.kmPerDay),
                        ),
                        InfoRow(
                          label: l10n.consentFuelSpend,
                          value: l10n.consentPerDay(
                            formatUsd(account.fuelSpendPerDay),
                          ),
                        ),
                        InfoRow(
                          label: l10n.consentAvgEarnings,
                          value: l10n.consentPerDay(
                            formatUsd(account.earningsPerDay),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    NoticeCard(
                      eyebrow: l10n.consentNoticeEyebrow,
                      title: l10n.consentNoticeTitle,
                      body: l10n.consentNoticeBody(vehicle),
                    ),
                    const SizedBox(height: 4),
                    ConsentCheckbox(
                      value: _allowed,
                      label: l10n.consentCheckbox,
                      onChanged: (value) => setState(() => _allowed = value),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 22),
              child: PrimaryButton(
                label: l10n.consentAllow,
                onPressed: _allowed ? _allow : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
