import '../models/daily_loan_offer.dart';

abstract interface class LoanRepository {
  Future<DailyLoanOffer> fetchDailyLoanOffer();
}
