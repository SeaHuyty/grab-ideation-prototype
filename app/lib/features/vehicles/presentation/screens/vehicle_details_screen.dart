import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/ui/back_button.dart';
import '../../../loans/data/repository/loan_repository.dart';
import '../../../loans/presentation/screens/compare_loan_offers_loader.dart';
import '../../../loans/presentation/screens/daily_auto_loan_loader.dart';
import 'package:grab_driver/shared/ui/app_colors.dart';
import '../../data/models/vehicle_details.dart';
import '../../data/repository/buy_offers.dart';
import '../widgets/purchase_option_card.dart';
import '../widgets/vehicle_photo.dart';
import '../widgets/vehicle_specs.dart';
import 'buy_vehicle_screen.dart';
import 'rent_vehicle_screen.dart';
import 'vehicle_option_next_screen.dart';

/// O.03V: shows a vehicle and the ways a driver can get it.
class VehicleDetailsScreen extends StatelessWidget {
  const VehicleDetailsScreen({
    super.key,
    required this.loanRepository,
    required this.details,
  });

  /// Passed on to the loan screens.
  final LoanRepository loanRepository;

  final VehicleDetails details;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final vehicle = details.vehicle;
    final rentOffer = details.rentOffer;
    final buyOffer = buyOfferFor(vehicle.id);
    final isKhmer = Localizations.localeOf(context).languageCode == 'km';

    void open(Widget screen) {
      Navigator.of(
        context,
      ).push(MaterialPageRoute<void>(builder: (_) => screen));
    }

    final options = [
      if (!details.buyOnly) ...[
        PurchaseOptionCard(
          title: l10n.vehicleDetailsAutoLoan,
          subtitle: l10n.vehicleDetailsWithDeposit,
          onTap: () => open(
            CompareLoanOffersLoader(
              repository: loanRepository,
              vehicleId: vehicle.id,
            ),
          ),
        ),
        PurchaseOptionCard(
          title: l10n.vehicleDetailsDailyLoan,
          subtitle: l10n.vehicleDetailsWithDeposit,
          onTap: () => open(
            DailyAutoLoanLoader(
              repository: loanRepository,
              vehicleId: vehicle.id,
            ),
          ),
        ),
        PurchaseOptionCard(
          title: l10n.vehicleDetailsRent,
          subtitle: l10n.vehicleDetailsRentDeposit,
          onTap: () => open(
            rentOffer == null
                ? VehicleOptionNextScreen(title: l10n.vehicleDetailsRent)
                : RentVehicleScreen(
                    loanRepository: loanRepository,
                    vehicle: vehicle,
                    offer: rentOffer,
                  ),
          ),
        ),
      ],
      PurchaseOptionCard(
        title: l10n.vehicleDetailsBuy,
        subtitle: l10n.vehicleDetailsPayInFull,
        onTap: () => open(
          buyOffer == null
              ? VehicleOptionNextScreen(title: l10n.vehicleDetailsBuy)
              : BuyVehicleScreen(vehicle: vehicle, offer: buyOffer),
        ),
      ),
    ];

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        foregroundColor: AppColors.text,
        centerTitle: true,
        toolbarHeight: 44,
        leading: const AppBackButton(),
        title: Text(
          vehicle.name,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                vehicle.name,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: AppColors.text,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                isKhmer ? details.khmerDescription : details.description,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 15,
                  color: AppColors.mutedText,
                ),
              ),
              const SizedBox(height: 16),
              VehiclePhoto(vehicle: vehicle, height: 190),
              const SizedBox(height: 16),
              VehicleSpecs(details: details),
              const SizedBox(height: 16),
              Text(
                l10n.vehicleDetailsHowToGet,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: AppColors.text,
                ),
              ),
              for (final option in options) ...[
                const SizedBox(height: 12),
                option,
              ],
            ],
          ),
        ),
      ),
    );
  }
}
