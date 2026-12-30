/// How a driver pays for a vehicle they apply for. Amounts are in US dollars.
sealed class PaymentPlan {
  const PaymentPlan({required this.dailyEarnings});

  /// What the driver earns a day, shown next to the payment.
  final double dailyEarnings;

  /// What the driver pays at the showroom for a vehicle that costs [price].
  double upfrontPaymentFor(double price);
}

/// A loan repaid daily from driver earnings. Amounts are in US dollars.
class LoanPlan extends PaymentPlan {
  const LoanPlan({
    required this.depositPercent,
    required super.dailyEarnings,
    required this.dailyPayment,
    required this.termMonths,
  });

  final int depositPercent;
  final double dailyPayment;
  final int termMonths;

  double depositFor(double price) => price * depositPercent / 100;

  @override
  double upfrontPaymentFor(double price) => depositFor(price);
}

/// What a driver pays to rent a vehicle, in US dollars.
class RentOffer extends PaymentPlan {
  const RentOffer({
    required this.deposit,
    required this.monthlyPayment,
    required this.contractMonths,
    required super.dailyEarnings,
  });

  /// Paid before getting the vehicle, and refunded.
  final double deposit;

  final double monthlyPayment;
  final int contractMonths;

  @override
  double upfrontPaymentFor(double price) => deposit;
}
