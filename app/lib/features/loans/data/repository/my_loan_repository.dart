import '../models/my_loan.dart';

abstract interface class MyLoanRepository {
  /// The loan the driver is paying now, or null if there is none.
  Future<MyLoan?> fetchMyLoan();

  /// Pays today and the oldest missed day from the driver's earnings
  /// (simulated, no real money), and returns the loan after paying.
  ///
  /// Fails with a [NothingToPayException] if nothing is due now.
  Future<MyLoan> pay();

  /// Turns auto-pay from the driver's earnings on (from today) or off, and
  /// returns the loan after the change.
  Future<MyLoan> setAutoPay(bool on);
}

/// Thrown when the driver taps Pay with nothing due.
class NothingToPayException implements Exception {
  const NothingToPayException();

  @override
  String toString() => 'NothingToPayException';
}
