import '../models/vehicle_details.dart';

abstract interface class VehicleRepository {
  /// Every vehicle a driver can choose, of all types.
  Future<List<VehicleDetails>> fetchVehicles();

  /// Fails with an `UnknownVehicleException` if the vehicle is not known.
  Future<VehicleDetails> fetchVehicleDetails({required String vehicleId});
}
