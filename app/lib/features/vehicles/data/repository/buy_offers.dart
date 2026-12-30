import '../../../../core/locale/localized_text.dart';
import '../models/buy_offer.dart';

/// The pay-in-full offers we know, by vehicle id. Sample data.
final _buyOffersByVehicleId = <String, BuyOffer>{
  'wego': BuyOffer(
    discount: 200,
    gift: const LocalizedText(
      en: 'Free phone holder & helmet',
      km: 'ជើងទម្រទូរស័ព្ទ និងមួកសុវត្ថិភាព ឥតគិតថ្លៃ',
    ),
    shopName: const LocalizedText(en: 'WEGO Shop', km: 'ហាង WEGO'),
    shopArea: const LocalizedText(
      en: 'Toul Kork · Phnom Penh',
      km: 'ទួលគោក · ភ្នំពេញ',
    ),
    mapQuery: 'WEGO Shop, Toul Kork, Phnom Penh',
    endDate: DateTime(2026, 12, 31),
  ),
};

/// The offer for paying in full, or null until we know it.
BuyOffer? buyOfferFor(String vehicleId) => _buyOffersByVehicleId[vehicleId];
