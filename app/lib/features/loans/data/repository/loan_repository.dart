import '../models/daily_loan_offer.dart';
import '../models/driver_profile.dart';
import '../models/loan_comparison.dart';

abstract interface class LoanRepository {
  Future<DailyLoanOffer> fetchDailyLoanOffer();

  Future<LoanComparison> fetchLoanComparison();

  Future<DriverProfile> fetchDriverProfile();
}
