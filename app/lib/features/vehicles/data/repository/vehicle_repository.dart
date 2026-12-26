import '../models/vehicle_details.dart';

abstract interface class VehicleRepository {
  /// Fails with an `UnknownVehicleException` if the vehicle is not known.
  Future<VehicleDetails> fetchVehicleDetails({required String vehicleId});
}
