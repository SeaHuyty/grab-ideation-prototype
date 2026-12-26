import '../../../loans/data/models/vehicle.dart';

/// What a driver keeps each day with their petrol vehicle and with an EV.
/// Amounts are US dollars a day.
class SavingsEstimate {
  const SavingsEstimate({
    required this.vehicleType,
    required this.kmPerDay,
    required this.earnedPerDay,
    required this.petrolPerDay,
    required this.chargingPerDay,
  });

  /// Days a month a driver usually works, used for the monthly figure.
  static const workingDaysPerMonth = 26;

  final VehicleType vehicleType;
  final int kmPerDay;
  final double earnedPerDay;
  final double petrolPerDay;
  final double chargingPerDay;

  double get keepWithPetrol => earnedPerDay - petrolPerDay;
  double get keepWithEv => earnedPerDay - chargingPerDay;
  double get dailySaving => keepWithEv - keepWithPetrol;
  double get monthlySaving => dailySaving * workingDaysPerMonth;
}
