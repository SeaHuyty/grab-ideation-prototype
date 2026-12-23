import '../models/daily_loan_offer.dart';
import '../models/loan_plan.dart';
import '../models/vehicle.dart';
import 'loan_repository.dart';

class MockLoanRepository implements LoanRepository {
  const MockLoanRepository();

  @override
  Future<DailyLoanOffer> fetchDailyLoanOffer() async {
    return const DailyLoanOffer(
      vehicle: Vehicle(
        name: 'WEGO',
        price: 3900,
        imageAsset: 'assets/images/vehicles/wego.png',
      ),
      plan: LoanPlan(
        depositPercent: 20,
        dailyEarnings: 20,
        dailyPayment: 3,
        termMonths: 36,
      ),
    );
  }
}
