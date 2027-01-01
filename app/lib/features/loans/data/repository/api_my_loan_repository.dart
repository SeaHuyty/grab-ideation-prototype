import '../../../../core/driver_api.dart';
import '../../../vehicles/data/repository/vehicle_content.dart';
import '../models/my_loan.dart';
import '../models/vehicle.dart';
import 'my_loan_repository.dart';

/// Reads the driver's loan from the backend, and pays it (simulated).
class ApiMyLoanRepository implements MyLoanRepository {
  ApiMyLoanRepository({DriverApi? api}) : _api = api ?? DriverApi();

  final DriverApi _api;

  @override
  Future<MyLoan?> fetchMyLoan() async {
    try {
      return _fromJson(await _api.get('/loan'));
    } on DriverApiException catch (error) {
      if (error.statusCode == 404) return null;
      rethrow;
    }
  }

  @override
  Future<MyLoan> pay() async {
    try {
      return _fromJson(await _api.post('/loan/payments', {}));
    } on DriverApiException catch (error) {
      if (error.statusCode == 409) throw const NothingToPayException();
      rethrow;
    }
  }

  @override
  Future<MyLoan> setAutoPay(bool on) async =>
      _fromJson(await _api.patch('/loan/auto-pay', {'on': on}));

  /// A YYYY-MM-DD day, without a time, as the model expects.
  static DateTime _day(String date) {
    final parts = date.split('-').map(int.parse).toList();
    return DateTime(parts[0], parts[1], parts[2]);
  }

  static MyLoan _fromJson(Map<String, dynamic> json) {
    final vehicle = json['vehicle'] as Map<String, dynamic>;
    final id = vehicle['id'] as String;
    final plan = json['plan'] as Map<String, dynamic>?;
    final reason = plan?['reason'] as String?;
    final lastReminder = json['lastReminderOn'] as String?;
    List<DateTime> days(String key) => [
      for (final day in json[key] as List) _day(day as String),
    ];
    return MyLoan(
      vehicle: Vehicle(
        id: id,
        name: vehicle['name'] as String,
        brand: vehicle['brand'] as String,
        type: VehicleType.values.byName(vehicle['type'] as String),
        price: (vehicle['price'] as num).toDouble(),
        imageAsset: vehicleContentById[id]?.imageAsset ?? '',
      ),
      dailyPayment: (json['dailyPayment'] as num).toDouble(),
      totalAmount: (json['totalAmount'] as num).toDouble(),
      today: _day(json['today'] as String),
      paidDays: days('paidDays'),
      missedDays: days('missedDays'),
      payNowAmount: (json['payNowAmount'] as num).toDouble(),
      autoPay: json['autoPay'] as bool? ?? false,
      plan: plan == null
          ? null
          : LoanPlanNotice(
              kind: LoanPlanKind.values.byName(plan['type'] as String),
              endsOn: _day(plan['endsOn'] as String),
              reason: reason == null
                  ? null
                  : PauseReasonKind.values.byName(reason),
            ),
      lastReminderOn: lastReminder == null ? null : _day(lastReminder),
    );
  }
}
