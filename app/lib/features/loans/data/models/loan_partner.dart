enum LoanPartnerType { brand, bank }

/// A text in both languages of the app.
class LocalizedText {
  const LocalizedText({required this.en, required this.km});

  final String en;
  final String km;

  String of(String languageCode) => languageCode == 'km' ? km : en;
}

/// A brand or bank the driver visits to finish a loan.
class LoanPartner {
  const LoanPartner({
    required this.type,
    required this.name,
    required this.contactName,
    required this.contactPerson,
    required this.phone,
    required this.openingHours,
    required this.placeName,
    required this.address,
    this.distanceKm,
    required this.mapAsset,
  });

  final LoanPartnerType type;

  /// The short name, such as "WEGO".
  final LocalizedText name;

  /// The name on the contact card, such as "WEGO Cambodia".
  final LocalizedText contactName;

  /// Who to ask for, such as "Sokha (sales)".
  final LocalizedText contactPerson;

  final String phone;
  final LocalizedText openingHours;
  final LocalizedText placeName;
  final LocalizedText address;

  /// Distance from the driver. Not shown if this is null.
  final double? distanceKm;

  /// Asset path of a map that already marks the place.
  final String mapAsset;
}
