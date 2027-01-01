import '../../../../core/driver_api.dart';
import '../models/payment_options.dart';
import 'payment_options_repository.dart';

/// Loads the ways to pay for a vehicle, worked out for the driver.
class ApiPaymentOptionsRepository implements PaymentOptionsRepository {
  ApiPaymentOptionsRepository({DriverApi? api}) : _api = api ?? DriverApi();

  final DriverApi _api;

  @override
  Future<PaymentOptions> fetchPaymentOptions({
    required String vehicleId,
  }) async => PaymentOptions.fromJson(
    await _api.get(
      '/vehicles/${Uri.encodeComponent(vehicleId)}/payment-options',
    ),
  );
}
