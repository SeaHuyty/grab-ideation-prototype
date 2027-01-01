import '../models/my_loan.dart';
import '../models/vehicle.dart';
import 'my_loan_repository.dart';

/// The sample loan from the design: 9 days paid, then 2 days missed.
class MockMyLoanRepository implements MyLoanRepository {
  /// The app has no loan unless it is started with
  /// `flutter run --dart-define=SAMPLE_LOAN=true`.
  const MockMyLoanRepository({
    this.hasLoan = const bool.fromEnvironment('SAMPLE_LOAN'),
  });

  final bool hasLoan;

  @override
  Future<MyLoan?> fetchMyLoan() async {
    if (!hasLoan) return null;

    return MyLoan(
      vehicle: const Vehicle(
        id: 'wego',
        name: 'WEGO',
        brand: 'WEGO',
        type: VehicleType.tukTuk,
        price: 3900,
        imageAsset: 'assets/images/vehicles/wego.png',
      ),
      dailyPayment: 3,
      totalAmount: 3285,
      today: DateTime(2026, 12, 29),
      paidDays: [for (var day = 18; day <= 26; day++) DateTime(2026, 12, day)],
      missedDays: [DateTime(2026, 12, 27), DateTime(2026, 12, 28)],
    );
  }

  /// Sample data isn't saved: this pays today and the oldest missed day of
  /// the sample loan, and the next load starts over.
  @override
  Future<MyLoan> pay() async {
    final loan = await fetchMyLoan();
    if (loan == null || loan.payNowAmount == 0) {
      throw const NothingToPayException();
    }
    return MyLoan(
      vehicle: loan.vehicle,
      dailyPayment: loan.dailyPayment,
      totalAmount: loan.totalAmount,
      today: loan.today,
      paidDays: [
        ...loan.paidDays,
        if (!loan.paidToday) loan.today,
        ...loan.missedDays.take(1),
      ],
      missedDays: loan.missedDays.skip(1).toList(),
    );
  }

  /// Sample data isn't saved, so the next load pays by hand again.
  @override
  Future<MyLoan> setAutoPay(bool on) async {
    final loan = await fetchMyLoan();
    if (loan == null) throw StateError('No loan');
    return loan.copyWith(autoPay: on);
  }
}
