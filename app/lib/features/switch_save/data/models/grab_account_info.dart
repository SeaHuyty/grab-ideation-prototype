import '../../../loans/data/models/vehicle.dart';
import 'fuel_type.dart';

/// What Switch & Save reads from the driver's Grab account.
class GrabAccountInfo {
  const GrabAccountInfo({
    required this.name,
    required this.khmerName,
    required this.vehicleModel,
    required this.vehicleType,
    required this.fuelType,
    required this.kmPerDay,
    required this.fuelSpendPerDay,
    required this.earningsPerDay,
  });

  factory GrabAccountInfo.fromJson(Map<String, dynamic> json) {
    return GrabAccountInfo(
      name: json['name'] as String,
      khmerName: json['khmerName'] as String,
      vehicleModel: json['vehicleModel'] as String,
      vehicleType: VehicleType.values.byName(json['vehicleType'] as String),
      fuelType: FuelType.values.byName(json['fuelType'] as String),
      kmPerDay: json['kmPerDay'] as int,
      fuelSpendPerDay: (json['fuelSpendPerDay'] as num).toDouble(),
      earningsPerDay: (json['earningsPerDay'] as num).toDouble(),
    );
  }

  final String name;
  final String khmerName;

  /// The vehicle the driver uses now, such as "Bajaj RE".
  final String vehicleModel;
  final VehicleType vehicleType;
  final FuelType fuelType;

  final int kmPerDay;

  /// US dollars a day, estimated from the distance driven.
  final double fuelSpendPerDay;

  /// Average US dollars a day from Grab trips.
  final double earningsPerDay;

  String nameFor(String languageCode) =>
      languageCode == 'km' ? khmerName : name;
}
