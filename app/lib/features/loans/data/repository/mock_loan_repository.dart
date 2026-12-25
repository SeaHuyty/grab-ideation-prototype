import '../models/daily_loan_offer.dart';
import '../models/driver_profile.dart';
import '../models/loan_application.dart';
import '../models/loan_comparison.dart';
import '../models/loan_offer.dart';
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
        dailyEarnings: 22,
        dailyPayment: 3,
        termMonths: 36,
      ),
    );
  }

  @override
  Future<LoanComparison> fetchLoanComparison() async {
    return const LoanComparison(
      vehicle: Vehicle(
        name: 'WEGO',
        price: 3900,
        imageAsset: 'assets/images/vehicles/wego.png',
      ),
      offers: [
        BrandLoanOffer(
          name: 'WEGO',
          logoAsset: 'assets/images/partners/wego.png',
          upfrontPayment: 300,
          monthlyPayment: 100,
          termYears: 3,
          acceptsBadCbc: true,
        ),
        BankLoanOffer(
          name: 'Woori Bank',
          shortName: 'WOORI',
          logoAsset: 'assets/images/partners/woori.png',
          yearlyInterestPercent: 9.5,
          monthlyPayment: 125,
          termYears: 3,
          acceptsBadCbc: false,
        ),
      ],
    );
  }

  @override
  Future<DriverProfile> fetchDriverProfile() async {
    return const DriverProfile(
      name: 'Sok Dara',
      khmerName: 'សុខ ដារ៉ា',
      phone: '012 345 678',
      yearsDriving: 2,
      monthsDriving: 4,
      rating: 4.9,
    );
  }

  @override
  Future<LoanApplication> sendApplication({
    required Vehicle vehicle,
    required LoanPlan plan,
  }) async {
    return LoanApplication(
      appliedAt: DateTime.now(),
      currentStep: LoanApplicationStep.grabCheck,
    );
  }
}
