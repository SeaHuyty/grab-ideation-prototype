import '../../../loans/data/models/loan_plan.dart';
import '../../../loans/data/models/vehicle.dart';

/// A vehicle together with what a driver wants to know before choosing it.
class VehicleDetails {
  const VehicleDetails({
    required this.vehicle,
    required this.description,
    required this.khmerDescription,
    required this.rangeKm,
    this.batteryKwh,
    this.homeChargeHours,
    this.fastChargeMinutes,
    this.rentOffer,
    this.buyOnly = false,
  });

  final Vehicle vehicle;

  /// Such as "7-seat car · 100% electric".
  final String description;
  final String khmerDescription;

  /// How far it drives on a full charge.
  final int rangeKm;

  /// Not shown if it is null.
  final double? batteryKwh;

  /// Not shown if it is null.
  final int? homeChargeHours;

  /// Not shown if it is null.
  final int? fastChargeMinutes;

  /// Null until we know what it costs to rent.
  final RentOffer? rentOffer;

  /// Whether the app has no loans or rent for this vehicle, because staff
  /// added it later. The driver can then only buy it.
  final bool buyOnly;
}
