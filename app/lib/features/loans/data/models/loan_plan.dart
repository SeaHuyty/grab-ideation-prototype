/// A loan repaid daily from driver earnings. Amounts are in US dollars.
class LoanPlan {
  const LoanPlan({
    required this.depositPercent,
    required this.dailyEarnings,
    required this.dailyPayment,
    required this.termMonths,
  });

  final int depositPercent;
  final double dailyEarnings;
  final double dailyPayment;
  final int termMonths;

  double depositFor(double price) => price * depositPercent / 100;
}
