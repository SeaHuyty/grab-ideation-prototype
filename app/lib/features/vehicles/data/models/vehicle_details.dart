import '../../../loans/data/models/vehicle.dart';
import 'rent_offer.dart';

/// How long a battery takes to charge.
class ChargingTime {
  const ChargingTime({required this.fastMinutes, required this.homeHours});

  final int fastMinutes;
  final int homeHours;
}

/// A vehicle together with what a driver wants to know before choosing it.
class VehicleDetails {
  const VehicleDetails({
    required this.vehicle,
    required this.description,
    required this.khmerDescription,
    required this.rangeKm,
    this.batteryKwh,
    this.chargingTime,
    this.rentOffer,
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
  final ChargingTime? chargingTime;

  /// Null until we know what it costs to rent.
  final RentOffer? rentOffer;
}
