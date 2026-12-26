import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/ui/back_button.dart';
import '../../../loans/data/models/vehicle.dart';
import '../../../loans/data/repository/loan_repository.dart';
import '../../../loans/presentation/screens/compare_loan_offers_loader.dart';
import '../../../loans/presentation/screens/daily_auto_loan_loader.dart';
import '../../../loans/presentation/widgets/loan_colors.dart';
import '../../data/models/vehicle_details.dart';
import '../widgets/purchase_option_card.dart';
import '../widgets/vehicle_specs.dart';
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
    final isKhmer = Localizations.localeOf(context).languageCode == 'km';

    void open(Widget screen) {
      Navigator.of(
        context,
      ).push(MaterialPageRoute<void>(builder: (_) => screen));
    }

    final options = [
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
        onTap: () =>
            open(VehicleOptionNextScreen(title: l10n.vehicleDetailsRent)),
      ),
      PurchaseOptionCard(
        title: l10n.vehicleDetailsBuy,
        subtitle: l10n.vehicleDetailsPayInFull,
        onTap: () =>
            open(VehicleOptionNextScreen(title: l10n.vehicleDetailsBuy)),
      ),
    ];

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        foregroundColor: LoanColors.text,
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
                  color: LoanColors.text,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                isKhmer ? details.khmerDescription : details.description,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 15,
                  color: LoanColors.mutedText,
                ),
              ),
              const SizedBox(height: 16),
              _Photo(vehicle: vehicle),
              const SizedBox(height: 16),
              VehicleSpecs(details: details),
              const SizedBox(height: 16),
              Text(
                l10n.vehicleDetailsHowToGet,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: LoanColors.text,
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

class _Photo extends StatelessWidget {
  const _Photo({required this.vehicle});

  final Vehicle vehicle;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      vehicle.imageAsset,
      height: 190,
      fit: BoxFit.contain,
      semanticLabel: vehicle.name,
      errorBuilder: (_, _, _) => SizedBox(
        height: 190,
        child: Icon(
          switch (vehicle.type) {
            VehicleType.tukTuk => Icons.electric_rickshaw,
            VehicleType.motorbike => Icons.two_wheeler,
            VehicleType.car => Icons.directions_car,
          },
          size: 120,
          color: LoanColors.darkGreen,
          semanticLabel: vehicle.name,
        ),
      ),
    );
  }
}
