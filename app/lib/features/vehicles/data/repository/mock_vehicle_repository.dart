import '../../../loans/data/repository/loan_repository.dart';
import '../../../loans/data/repository/mock_loan_repository.dart';
import '../models/rent_offer.dart';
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
  // tvsmotor.com/three-wheelers/king-ev-max
  // Price: Rs 295,000 at launch (autocarindia.com)
  'tvs_king_ev_max': (
    description: 'Electric tuk-tuk · 3 passengers',
    khmerDescription: 'រ៉ឺម៉កអគ្គិសនី · អ្នកដំណើរ 3 នាក់',
    rangeKm: 179,
    batteryKwh: 9.2,
    chargingTime: null,
  ),
  // mahindralastmilemobility.com/treo
  // Price: from Rs 323,000 (91trucks.com)
  'mahindra_treo': (
    description: 'Electric tuk-tuk · 3 passengers',
    khmerDescription: 'រ៉ឺម៉កអគ្គិសនី · អ្នកដំណើរ 3 នាក់',
    rangeKm: 139,
    batteryKwh: 7.4,
    chargingTime: null,
  ),
  // mahindralastmilemobility.com/treo-plus
  // Price: Rs 377,000 (91trucks.com)
  'mahindra_treo_plus': (
    description: 'Electric tuk-tuk · 3 passengers',
    khmerDescription: 'រ៉ឺម៉កអគ្គិសនី · អ្នកដំណើរ 3 នាក់',
    rangeKm: 167,
    batteryKwh: 10.24,
    chargingTime: null,
  ),
  'chetak': (
    description: 'Electric moto',
    khmerDescription: 'ម៉ូតូអគ្គិសនី',
    rangeKm: 113,
    batteryKwh: null,
    chargingTime: null,
  ),
  // tvsmotor.com/electric-scooters/tvs-iqube-price-in-india
  // Price: Rs 148,700 before Indian subsidies
  'tvs_iqube': (
    description: 'Electric moto',
    khmerDescription: 'ម៉ូតូអគ្គិសនី',
    rangeKm: 145,
    batteryKwh: 3.5,
    chargingTime: null,
  ),
  // vinfastauto.ph/en/evo, with two batteries
  // Price: PHP 88,300 (topgear.com.ph)
  'vinfast_evo': (
    description: 'Electric moto',
    khmerDescription: 'ម៉ូតូអគ្គិសនី',
    rangeKm: 150,
    batteryKwh: 3,
    chargingTime: null,
  ),
  // vinfastauto.ph/en/feliz-ii, with two batteries
  // Price: PHP 90,300 (topgear.com.ph)
  'vinfast_feliz_ii': (
    description: 'Electric moto',
    khmerDescription: 'ម៉ូតូអគ្គិសនី',
    rangeKm: 145,
    batteryKwh: 3,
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

/// The rent of the vehicles we know it for, by vehicle id.
const _rentOffersByVehicleId = <String, RentOffer>{
  'wego': RentOffer(
    deposit: 150,
    monthlyPayment: 70,
    contractMonths: 12,
    dailyEarnings: 20,
  ),
};

class MockVehicleRepository implements VehicleRepository {
  const MockVehicleRepository();

  @override
  Future<List<VehicleDetails>> fetchVehicles() => Future.wait([
    for (final id in _specsByVehicleId.keys) fetchVehicleDetails(vehicleId: id),
  ]);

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
      rentOffer: _rentOffersByVehicleId[vehicleId],
    );
  }
}
