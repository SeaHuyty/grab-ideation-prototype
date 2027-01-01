import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/format/money_format.dart';
import '../../../../shared/ui/back_button.dart';
import '../../../loans/data/repository/loan_repository.dart';
import '../../../loans/presentation/screens/compare_loan_offers_loader.dart';
import '../../../loans/presentation/screens/daily_auto_loan_loader.dart';
import 'package:grab_driver/shared/ui/app_colors.dart';
import '../../data/models/payment_options.dart';
import '../../data/models/vehicle_details.dart';
import '../../data/repository/buy_offers.dart';
import '../../data/repository/payment_options_repository.dart';
import '../widgets/purchase_option_card.dart';
import '../widgets/suggested_option_card.dart';
import '../widgets/vehicle_photo.dart';
import '../widgets/vehicle_specs.dart';
import 'buy_vehicle_screen.dart';
import 'rent_vehicle_screen.dart';
import 'vehicle_option_next_screen.dart';

/// O.03V: shows a vehicle and the ways a driver can get it, with the one
/// that suits the driver's earnings first.
class VehicleDetailsScreen extends StatefulWidget {
  const VehicleDetailsScreen({
    super.key,
    required this.loanRepository,
    required this.details,
    this.paymentOptionsRepository,
  });

  /// Passed on to the loan screens.
  final LoanRepository loanRepository;

  final VehicleDetails details;

  /// Suggests a way to pay. Without it, no way is suggested.
  final PaymentOptionsRepository? paymentOptionsRepository;

  /// A deposit counts as low up to this share of the price.
  static const lowDepositPercent = 20;

  @override
  State<VehicleDetailsScreen> createState() => _VehicleDetailsScreenState();
}

class _VehicleDetailsScreenState extends State<VehicleDetailsScreen> {
  late final Future<PaymentOptions?> _paymentOptions = _fetchPaymentOptions();

  /// Null when it can't be loaded: the ways are then shown without one
  /// suggested.
  Future<PaymentOptions?> _fetchPaymentOptions() async {
    final repository = widget.paymentOptionsRepository;
    // A vehicle sold only in full has no loans or rent to suggest.
    if (repository == null || widget.details.buyOnly) return null;
    try {
      return await repository.fetchPaymentOptions(
        vehicleId: widget.details.vehicle.id,
      );
    } on Exception {
      return null;
    }
  }

  void _open(Widget screen) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));
  }

  void _openKind(PaymentKind kind) {
    final l10n = AppLocalizations.of(context);
    final vehicle = widget.details.vehicle;
    final rentOffer = widget.details.rentOffer;
    switch (kind) {
      case PaymentKind.autoLoan:
        _open(
          CompareLoanOffersLoader(
            repository: widget.loanRepository,
            vehicleId: vehicle.id,
          ),
        );
      case PaymentKind.dailyAutoLoan:
        _open(
          DailyAutoLoanLoader(
            repository: widget.loanRepository,
            vehicleId: vehicle.id,
          ),
        );
      case PaymentKind.rent:
        _open(
          rentOffer == null
              ? VehicleOptionNextScreen(title: l10n.vehicleDetailsRent)
              : RentVehicleScreen(
                  loanRepository: widget.loanRepository,
                  vehicle: vehicle,
                  offer: rentOffer,
                ),
        );
    }
  }

  String _kindName(AppLocalizations l10n, PaymentKind kind) => switch (kind) {
    PaymentKind.dailyAutoLoan => l10n.vehicleDetailsDailyLoan,
    PaymentKind.autoLoan => l10n.vehicleDetailsAutoLoan,
    PaymentKind.rent => l10n.vehicleDetailsRent,
  };

  Widget _suggestedCard(
    AppLocalizations l10n,
    PaymentOptions options,
    PaymentOption suggested,
  ) {
    final price = widget.details.vehicle.price;
    final deposit = suggested.deposit;
    final lowDeposit =
        deposit != null &&
        deposit <= price * VehicleDetailsScreen.lowDepositPercent / 100;
    final isRent = suggested.kind == PaymentKind.rent;
    final isMonthly = suggested.paymentPeriod == PaymentPeriod.month;
    final name = _kindName(l10n, suggested.kind);

    return SuggestedOptionCard(
      label: isRent ? l10n.suggestedStartByRenting : l10n.suggestedForYou,
      // The real payment. A monthly one also says what it comes to a day,
      // next to the driver's daily earnings.
      title: isMonthly
          ? l10n.suggestedTitleMonthly(name, formatUsd(suggested.payment))
          : l10n.suggestedTitle(name, formatUsd(suggested.payment)),
      reason:
          '${isMonthly ? '${l10n.suggestedAboutDaily(formatUsd(suggested.dailyCost))} · ' : ''}'
          '${l10n.suggestedReason(suggested.sharePercent, formatUsd(options.earningsPerDay), formatUsd(suggested.keepPerDay))}\n'
          '${lowDeposit ? l10n.suggestedLowDeposit : l10n.suggestedFits}',
      onTap: () => _openKind(suggested.kind),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final details = widget.details;
    final vehicle = details.vehicle;
    final isKhmer = Localizations.localeOf(context).languageCode == 'km';

    final buyOffer = buyOfferFor(vehicle.id);
    final cards = <PaymentKind?, PurchaseOptionCard>{
      if (!details.buyOnly) ...{
      PaymentKind.autoLoan: PurchaseOptionCard(
        title: l10n.vehicleDetailsAutoLoan,
        subtitle: l10n.vehicleDetailsWithDeposit,
        onTap: () => _openKind(PaymentKind.autoLoan),
      ),
      PaymentKind.dailyAutoLoan: PurchaseOptionCard(
        title: l10n.vehicleDetailsDailyLoan,
        subtitle: l10n.vehicleDetailsWithDeposit,
        onTap: () => _openKind(PaymentKind.dailyAutoLoan),
      ),
      PaymentKind.rent: PurchaseOptionCard(
        title: l10n.vehicleDetailsRent,
        subtitle: l10n.vehicleDetailsRentDeposit,
        onTap: () => _openKind(PaymentKind.rent),
      ),
      },
      // Buying is never suggested: partners handle it.
      null: PurchaseOptionCard(
        title: l10n.vehicleDetailsBuy,
        subtitle: l10n.vehicleDetailsPayInFull,
        onTap: () => _open(
          buyOffer == null
              ? VehicleOptionNextScreen(title: l10n.vehicleDetailsBuy)
              : BuyVehicleScreen(vehicle: vehicle, offer: buyOffer),
        ),
      ),
    };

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
              FutureBuilder<PaymentOptions?>(
                future: _paymentOptions,
                builder: (context, snapshot) {
                  final options = snapshot.data;
                  final suggested = options?.suggested;
                  final others = [
                    for (final MapEntry(:key, :value) in cards.entries)
                      if (suggested == null || key != suggested.kind) value,
                  ];

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (options != null && suggested != null) ...[
                        const SizedBox(height: 12),
                        _suggestedCard(l10n, options, suggested),
                        const SizedBox(height: 20),
                        Text(
                          l10n.vehicleDetailsOtherWays,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppColors.mutedText,
                          ),
                        ),
                      ],
                      for (final card in others) ...[
                        const SizedBox(height: 12),
                        card,
                      ],
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
