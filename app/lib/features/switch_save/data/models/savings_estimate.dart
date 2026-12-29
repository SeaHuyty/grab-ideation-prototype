import '../../../loans/data/models/vehicle.dart';
import 'fuel_type.dart';

/// What a driver keeps each day with their current vehicle and with an EV.
/// Amounts are US dollars a day.
class SavingsEstimate {
  const SavingsEstimate({
    required this.vehicleType,
    required this.fuelType,
    required this.kmPerDay,
    required this.earnedPerDay,
    required this.fuelPerDay,
    required this.chargingPerDay,
  });

  factory SavingsEstimate.fromJson(Map<String, dynamic> json) {
    return SavingsEstimate(
      vehicleType: VehicleType.values.byName(json['vehicleType'] as String),
      fuelType: FuelType.values.byName(json['fuelType'] as String),
      kmPerDay: json['kmPerDay'] as int,
      earnedPerDay: (json['earnedPerDay'] as num).toDouble(),
      fuelPerDay: (json['fuelPerDay'] as num).toDouble(),
      chargingPerDay: (json['chargingPerDay'] as num).toDouble(),
    );
  }

  /// Days a month a driver usually works, used for the monthly figure.
  static const workingDaysPerMonth = 26;

  final VehicleType vehicleType;

  /// What the current vehicle runs on: petrol, diesel or LPG.
  final FuelType fuelType;
  final int kmPerDay;
  final double earnedPerDay;
  final double fuelPerDay;
  final double chargingPerDay;

  /// What the current vehicle costs per km, and what an EV would.
  double get fuelPerKm => fuelPerDay / kmPerDay;
  double get chargingPerKm => chargingPerDay / kmPerDay;

  SavingsEstimate copyWith({double? fuelPerDay}) => SavingsEstimate(
    vehicleType: vehicleType,
    fuelType: fuelType,
    kmPerDay: kmPerDay,
    earnedPerDay: earnedPerDay,
    fuelPerDay: fuelPerDay ?? this.fuelPerDay,
    chargingPerDay: chargingPerDay,
  );

  double get keepNow => earnedPerDay - fuelPerDay;
  double get keepWithEv => earnedPerDay - chargingPerDay;
  double get dailySaving => keepWithEv - keepNow;
  double get monthlySaving => dailySaving * workingDaysPerMonth;
}
