import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/ui/app_colors.dart';
import '../../../../shared/ui/info_rows_card.dart';
import '../../../../shared/ui/listen_button.dart';
import '../../../../shared/ui/primary_button.dart';
import '../../../../shared/ui/simple_app_bar.dart';
import '../../../loans/data/models/vehicle.dart';
import '../../../loans/presentation/widgets/vehicle_summary.dart';
import '../../data/models/rent_offer.dart';
import '../widgets/rent_deposit_card.dart';
import '../widgets/rent_payment_card.dart';
import 'vehicle_option_next_screen.dart';

/// O.04R: shows what a driver pays to rent [vehicle], and the terms.
class RentVehicleScreen extends StatelessWidget {
  const RentVehicleScreen({
    super.key,
    required this.vehicle,
    required this.offer,
  });

  final Vehicle vehicle;
  final RentOffer offer;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: SimpleAppBar(title: l10n.vehicleDetailsRent),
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
                            l10n.rentHeadline(vehicle.name),
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: AppColors.text,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        const ListenButton(),
                      ],
                    ),
                    const SizedBox(height: 8),
                    VehicleSummary(vehicle: vehicle),
                    const SizedBox(height: 14),
                    RentDepositCard(deposit: offer.deposit),
                    const SizedBox(height: 10),
                    RentPaymentCard(offer: offer),
                    const SizedBox(height: 10),
                    InfoRowsCard(
                      title: l10n.rentTerms,
                      titleIsSmall: true,
                      rows: [
                        InfoRow(
                          label: l10n.rentContract,
                          value: l10n.rentContractMonths(offer.contractMonths),
                          emphasized: true,
                        ),
                        InfoRow(
                          label: l10n.rentService,
                          value: l10n.rentServiceIncluded,
                          emphasized: true,
                        ),
                      ],
                      totalRow: InfoRow(
                        label: l10n.rentAtTheEnd,
                        value: l10n.rentGiveBack,
                        emphasized: true,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 22),
              child: PrimaryButton(
                label: l10n.dailyLoanContinue,
                // The next step is not designed yet.
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) =>
                        VehicleOptionNextScreen(title: l10n.vehicleDetailsRent),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
