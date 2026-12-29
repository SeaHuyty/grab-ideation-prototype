import '../../../loans/data/models/vehicle.dart';
import '../../../loans/data/repository/loan_repository.dart';
import '../../../loans/data/repository/mock_loan_repository.dart';
import '../models/vehicle_details.dart';
import 'vehicle_content.dart';
import 'vehicle_repository.dart';

typedef _Specs = ({
  int rangeKm,
  double? batteryKwh,
  int? homeChargeHours,
  int? fastChargeMinutes,
});

/// The specs of every vehicle, by vehicle id. The battery and charging times
/// are null until we know them.
const _specsByVehicleId = <String, _Specs>{
  'wego': (
    rangeKm: 120,
    batteryKwh: null,
    homeChargeHours: null,
    fastChargeMinutes: null,
  ),
  // tvsmotor.com/three-wheelers/king-ev-max
  // Price: Rs 295,000 at launch (autocarindia.com)
  'tvs_king_ev_max': (
    rangeKm: 179,
    batteryKwh: 9.2,
    homeChargeHours: null,
    fastChargeMinutes: null,
  ),
  // mahindralastmilemobility.com/treo
  // Price: from Rs 323,000 (91trucks.com)
  'mahindra_treo': (
    rangeKm: 139,
    batteryKwh: 7.4,
    homeChargeHours: null,
    fastChargeMinutes: null,
  ),
  // mahindralastmilemobility.com/treo-plus
  // Price: Rs 377,000 (91trucks.com)
  'mahindra_treo_plus': (
    rangeKm: 167,
    batteryKwh: 10.24,
    homeChargeHours: null,
    fastChargeMinutes: null,
  ),
  'chetak': (
    rangeKm: 113,
    batteryKwh: null,
    homeChargeHours: null,
    fastChargeMinutes: null,
  ),
  // tvsmotor.com/electric-scooters/tvs-iqube-price-in-india
  // Price: Rs 148,700 before Indian subsidies
  'tvs_iqube': (
    rangeKm: 145,
    batteryKwh: 3.5,
    homeChargeHours: null,
    fastChargeMinutes: null,
  ),
  // vinfastauto.ph/en/evo, with two batteries
  // Price: PHP 88,300 (topgear.com.ph)
  'vinfast_evo': (
    rangeKm: 150,
    batteryKwh: 3,
    homeChargeHours: null,
    fastChargeMinutes: null,
  ),
  // vinfastauto.ph/en/feliz-ii, with two batteries
  // Price: PHP 90,300 (topgear.com.ph)
  'vinfast_feliz_ii': (
    rangeKm: 145,
    batteryKwh: 3,
    homeChargeHours: null,
    fastChargeMinutes: null,
  ),
  'byd_m6': (
    rangeKm: 530,
    batteryKwh: 71.8,
    homeChargeHours: 10,
    fastChargeMinutes: 35,
  ),
  'changan_eado': (
    rangeKm: 410,
    batteryKwh: null,
    homeChargeHours: null,
    fastChargeMinutes: null,
  ),
  'gac_aion_y_plus': (
    rangeKm: 490,
    batteryKwh: null,
    homeChargeHours: null,
    fastChargeMinutes: null,
  ),
};

/// Sample data, for the tests.
class MockVehicleRepository implements VehicleRepository {
  const MockVehicleRepository();

  @override
  Future<List<VehicleDetails>> fetchVehicles() => Future.wait([
    for (final id in vehicleContentById.keys)
      fetchVehicleDetails(vehicleId: id),
  ]);

  @override
  Future<VehicleDetails> fetchVehicleDetails({
    required String vehicleId,
  }) async {
    final specs = _specsByVehicleId[vehicleId];
    final content = vehicleContentById[vehicleId];
    if (specs == null || content == null) {
      throw UnknownVehicleException(vehicleId);
    }

    // The name and price come from the loans, so that they always match.
    final offer = await const MockLoanRepository().fetchDailyLoanOffer(
      vehicleId: vehicleId,
    );
    return VehicleDetails(
      vehicle: Vehicle(
        id: vehicleId,
        name: offer.vehicle.name,
        brand: offer.vehicle.brand,
        type: offer.vehicle.type,
        price: offer.vehicle.price,
        imageAsset: content.imageAsset,
      ),
      description: content.description,
      khmerDescription: content.khmerDescription,
      rangeKm: specs.rangeKm,
      batteryKwh: specs.batteryKwh,
      homeChargeHours: specs.homeChargeHours,
      fastChargeMinutes: specs.fastChargeMinutes,
      rentOffer: content.rentOffer,
    );
  }
}
