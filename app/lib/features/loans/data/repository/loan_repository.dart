import '../models/daily_loan_offer.dart';
import '../models/driver_profile.dart';
import '../models/loan_application.dart';
import '../models/loan_approval.dart';
import '../models/loan_comparison.dart';
import '../models/loan_plan.dart';
import '../models/vehicle.dart';

abstract interface class LoanRepository {
  Future<DailyLoanOffer> fetchDailyLoanOffer();

  Future<LoanComparison> fetchLoanComparison();

  Future<DriverProfile> fetchDriverProfile();

  /// Applies for [plan] to buy [vehicle].
  Future<LoanApplication> sendApplication({
    required Vehicle vehicle,
    required LoanPlan plan,
  });

  /// The approval of the application for [vehicle].
  Future<LoanApproval> fetchLoanApproval({required Vehicle vehicle});
}
