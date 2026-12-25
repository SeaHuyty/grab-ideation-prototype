import '../models/daily_loan_offer.dart';
import '../models/driver_profile.dart';
import '../models/loan_application.dart';
import '../models/loan_approval.dart';
import '../models/loan_comparison.dart';
import '../models/loan_offer.dart';
import '../models/loan_plan.dart';
import '../models/vehicle.dart';
import 'loan_repository.dart';

class MockLoanRepository implements LoanRepository {
  const MockLoanRepository({this.now = DateTime.now});

  /// The current time. Tests can replace it with a fixed one.
  final DateTime Function() now;

  @override
  Future<DailyLoanOffer> fetchDailyLoanOffer() async {
    return const DailyLoanOffer(
      vehicle: Vehicle(
        name: 'WEGO',
        type: VehicleType.tukTuk,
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
        type: VehicleType.tukTuk,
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
      appliedAt: now(),
      currentStep: LoanApplicationStep.grabCheck,
    );
  }

  @override
  Future<LoanApproval> fetchLoanApproval({required Vehicle vehicle}) async {
    return LoanApproval(
      pickupDate: _pickupDate(),
      pickupPlace: '${vehicle.name} shop, Toul Kork',
      khmerPickupPlace: 'ហាង ${vehicle.name} ទួលគោក',
    );
  }

  /// Three days from today, or the Monday after if that is a Sunday, because
  /// the showroom is closed on Sundays.
  DateTime _pickupDate() {
    final today = now();
    final date = DateTime(today.year, today.month, today.day + 3);
    if (date.weekday != DateTime.sunday) return date;
    return DateTime(date.year, date.month, date.day + 1);
  }
}
