import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/ui/app_card.dart';
import '../../../../shared/ui/app_colors.dart';
import '../../../../shared/ui/listen_button.dart';
import '../../../../shared/ui/primary_button.dart';
import '../../../../shared/ui/simple_app_bar.dart';
import '../../../loans/data/models/vehicle.dart';
import '../../../loans/presentation/widgets/vehicle_summary.dart';
import '../../data/models/buy_offer.dart';
import '../widgets/buy_gift_card.dart';
import '../widgets/buy_price_card.dart';
import '../widgets/buy_shop_card.dart';
import 'vehicle_option_next_screen.dart';

/// O.04B: shows what a driver pays to buy [vehicle] in full, and where.
class BuyVehicleScreen extends StatelessWidget {
  const BuyVehicleScreen({
    super.key,
    required this.vehicle,
    required this.offer,
  });

  final Vehicle vehicle;
  final BuyOffer offer;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final languageCode = Localizations.localeOf(context).languageCode;
    final endDate = DateFormat('d MMM y', languageCode).format(offer.endDate);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: SimpleAppBar(title: l10n.vehicleDetailsBuy),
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
                            l10n.buyHeadline(vehicle.name),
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
                    BuyPriceCard(
                      price: vehicle.price,
                      discount: offer.discount,
                      total: offer.totalFor(vehicle.price),
                    ),
                    const SizedBox(height: 10),
                    BuyGiftCard(gift: offer.gift.of(context)),
                    const SizedBox(height: 10),
                    BuyShopCard(offer: offer),
                    const SizedBox(height: 10),
                    AppCard(
                      color: AppColors.offerNotice,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      child: Text(
                        l10n.buyOfferEnds(endDate, vehicle.brand),
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          height: 1.45,
                          color: AppColors.text,
                        ),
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
                        VehicleOptionNextScreen(title: l10n.vehicleDetailsBuy),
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
