/// What a driver pays to rent a vehicle, in US dollars.
class RentOffer {
  const RentOffer({
    required this.deposit,
    required this.monthlyPayment,
    required this.contractMonths,
    required this.dailyEarnings,
  });

  /// Paid before getting the vehicle, and refunded.
  final double deposit;

  final double monthlyPayment;
  final int contractMonths;

  /// What the driver earns a day, shown next to the payment.
  final double dailyEarnings;
}
