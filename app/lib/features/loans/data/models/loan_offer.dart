/// An offer to finance a vehicle. Amounts are in US dollars.
sealed class LoanOffer {
  const LoanOffer({
    required this.name,
    this.logoAsset,
    required this.monthlyPayment,
    required this.termYears,
    required this.acceptsBadCbc,
  });

  /// Who the driver applies to, such as "WEGO" or "Woori Bank".
  final String name;

  /// Asset path of the logo. A neutral icon shows if the file is missing, and
  /// nothing shows if this is null.
  final String? logoAsset;

  final double monthlyPayment;
  final int termYears;

  /// Whether drivers with a bad CBC (credit bureau) record can apply.
  final bool acceptsBadCbc;
}

/// An offer from the vehicle brand itself.
class BrandLoanOffer extends LoanOffer {
  const BrandLoanOffer({
    required super.name,
    super.logoAsset,
    required super.monthlyPayment,
    required super.termYears,
    required super.acceptsBadCbc,
    required this.upfrontPayment,
  });

  final double upfrontPayment;
}

/// An offer from a bank.
class BankLoanOffer extends LoanOffer {
  const BankLoanOffer({
    required super.name,
    super.logoAsset,
    required super.monthlyPayment,
    required super.termYears,
    required super.acceptsBadCbc,
    required this.shortName,
    required this.yearlyInterestPercent,
  });

  /// The name without the word "Bank", such as "WOORI".
  final String shortName;

  final double yearlyInterestPercent;
}
