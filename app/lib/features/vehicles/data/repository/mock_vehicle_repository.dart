import '../../../loans/data/repository/loan_repository.dart';
import '../../../loans/data/repository/mock_loan_repository.dart';
import '../models/vehicle_details.dart';
import 'vehicle_repository.dart';

typedef _Specs = ({
  String description,
  String khmerDescription,
  int rangeKm,
  double? batteryKwh,
  ChargingTime? chargingTime,
});

/// The specs of every vehicle, by vehicle id. The battery and charging time
/// are null until we know them.
const _specsByVehicleId = <String, _Specs>{
  'wego': (
    description: 'Electric tuk-tuk · 6 seats',
    khmerDescription: 'រ៉ឺម៉កអគ្គិសនី · 6 កៅអី',
    rangeKm: 120,
    batteryKwh: null,
    chargingTime: null,
  ),
  'chetak': (
    description: 'Electric moto',
    khmerDescription: 'ម៉ូតូអគ្គិសនី',
    rangeKm: 113,
    batteryKwh: null,
    chargingTime: null,
  ),
  'byd_m6': (
    description: '7-seat car · 100% electric',
    khmerDescription: 'រថយន្ត 7 កៅអី · អគ្គិសនី 100%',
    rangeKm: 530,
    batteryKwh: 71.8,
    chargingTime: ChargingTime(fastMinutes: 35, homeHours: 10),
  ),
  'changan_eado': (
    description: 'Sedan · 100% electric',
    khmerDescription: 'រថយន្ត Sedan · អគ្គិសនី 100%',
    rangeKm: 410,
    batteryKwh: null,
    chargingTime: null,
  ),
  'gac_aion_y_plus': (
    description: 'SUV · 100% electric',
    khmerDescription: 'រថយន្ត SUV · អគ្គិសនី 100%',
    rangeKm: 490,
    batteryKwh: null,
    chargingTime: null,
  ),
};

class MockVehicleRepository implements VehicleRepository {
  const MockVehicleRepository();

  @override
  Future<VehicleDetails> fetchVehicleDetails({
    required String vehicleId,
  }) async {
    final specs = _specsByVehicleId[vehicleId];
    if (specs == null) throw UnknownVehicleException(vehicleId);

    // The name, price and photo come from the loans, so that they always match.
    final offer = await const MockLoanRepository().fetchDailyLoanOffer(
      vehicleId: vehicleId,
    );
    return VehicleDetails(
      vehicle: offer.vehicle,
      description: specs.description,
      khmerDescription: specs.khmerDescription,
      rangeKm: specs.rangeKm,
      batteryKwh: specs.batteryKwh,
      chargingTime: specs.chargingTime,
    );
  }
}
