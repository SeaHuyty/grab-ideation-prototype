import '../models/payment_options.dart';

abstract interface class PaymentOptionsRepository {
  /// The ways to pay for the vehicle with [vehicleId], for the driver.
  Future<PaymentOptions> fetchPaymentOptions({required String vehicleId});
}

/// Suggests the daily auto-loan, as the backend does for WEGO and a driver
/// earning $22 a day.
class MockPaymentOptionsRepository implements PaymentOptionsRepository {
  const MockPaymentOptionsRepository();

  @override
  Future<PaymentOptions> fetchPaymentOptions({
    required String vehicleId,
  }) async {
    return const PaymentOptions(
      earningsPerDay: 22,
      suggested: PaymentOption(
        kind: PaymentKind.dailyAutoLoan,
        lender: 'Grab',
        deposit: 780,
        payment: 3,
        paymentPeriod: PaymentPeriod.day,
        dailyCost: 3,
        sharePercent: 14,
        keepPerDay: 19,
      ),
    );
  }
}
