import '../models/my_loan.dart';

abstract interface class MyLoanRepository {
  /// The loan the driver is paying now, or null if there is none.
  Future<MyLoan?> fetchMyLoan();
}
