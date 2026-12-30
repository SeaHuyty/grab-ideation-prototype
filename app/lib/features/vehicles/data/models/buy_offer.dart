import '../../../../core/locale/localized_text.dart';

/// What a driver gets for paying the full price at once.
class BuyOffer {
  const BuyOffer({
    required this.discount,
    required this.gift,
    required this.shopName,
    required this.shopArea,
    required this.mapQuery,
    required this.endDate,
  });

  /// Taken off the full price, in US dollars.
  final double discount;

  final LocalizedText gift;
  final LocalizedText shopName;

  /// Such as "Toul Kork · Phnom Penh".
  final LocalizedText shopArea;

  /// What to search for in Google Maps to find the shop.
  final String mapQuery;

  /// The last day of the offer.
  final DateTime endDate;

  double totalFor(double price) => price - discount;

  Uri get mapUri => Uri.https('www.google.com', '/maps/search/', {
    'api': '1',
    'query': mapQuery,
  });
}
