import 'loan_offer.dart';
import 'vehicle.dart';

/// A vehicle together with the loan offers a driver can choose from.
class LoanComparison {
  const LoanComparison({required this.vehicle, required this.offers});

  final Vehicle vehicle;
  final List<LoanOffer> offers;

  /// Whether no other bank in [offers] has a lower interest rate.
  bool hasLowestBankInterest(BankLoanOffer offer) {
    return offers.whereType<BankLoanOffer>().every(
      (other) => offer.yearlyInterestPercent <= other.yearlyInterestPercent,
    );
  }
}
