import '../../../loans/data/models/vehicle.dart';
import '../../../switch_save/data/models/fuel_type.dart';

/// What the home screen shows about the driver.
class DriverHomeSummary {
  const DriverHomeSummary({
    required this.rating,
    this.isOnline = false,
    this.vehicleType = VehicleType.tukTuk,
    this.fuelType = FuelType.petrol,
  });

  factory DriverHomeSummary.fromJson(Map<String, dynamic> json) {
    return DriverHomeSummary(
      rating: (json['rating'] as num).toDouble(),
      isOnline: json['isOnline'] as bool,
      vehicleType: VehicleType.values.byName(json['vehicleType'] as String),
      fuelType: FuelType.values.byName(json['fuelType'] as String),
    );
  }

  final double rating;

  /// Whether the driver is taking jobs when the screen opens.
  final bool isOnline;

  /// The vehicle the driver uses now. Switch & Save opens on EVs of this type.
  final VehicleType vehicleType;
  final FuelType fuelType;

  /// Switch & Save is for drivers who don't have an EV yet.
  bool get drivesEv => fuelType == FuelType.electric;
}
