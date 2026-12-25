import 'loan_plan.dart';
import 'vehicle.dart';

/// A vehicle together with the loan plan offered for it.
class DailyLoanOffer {
  const DailyLoanOffer({required this.vehicle, required this.plan});

  final Vehicle vehicle;
  final LoanPlan plan;
}
