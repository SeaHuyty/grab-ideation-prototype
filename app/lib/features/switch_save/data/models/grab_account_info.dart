import '../../../loans/data/models/vehicle.dart';

/// What Switch & Save reads from the driver's Grab account.
class GrabAccountInfo {
  const GrabAccountInfo({
    required this.name,
    required this.khmerName,
    required this.vehicleModel,
    required this.vehicleType,
    required this.kmPerDay,
    required this.fuelSpendPerDay,
    required this.earningsPerDay,
  });

  final String name;
  final String khmerName;

  /// The petrol vehicle the driver uses now, such as "Bajaj RE".
  final String vehicleModel;
  final VehicleType vehicleType;

  final int kmPerDay;

  /// US dollars a day, estimated from the distance driven.
  final double fuelSpendPerDay;

  /// Average US dollars a day from Grab trips.
  final double earningsPerDay;

  String nameFor(String languageCode) =>
      languageCode == 'km' ? khmerName : name;
}
