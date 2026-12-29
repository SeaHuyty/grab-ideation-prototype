import '../../../loans/data/models/vehicle.dart';
import '../models/fuel_type.dart';
import '../models/grab_account_info.dart';
import '../models/savings_estimate.dart';

abstract interface class SwitchSaveRepository {
  Future<GrabAccountInfo> fetchGrabAccountInfo();

  Future<SavingsEstimate> fetchSavingsEstimate();
}

class MockSwitchSaveRepository implements SwitchSaveRepository {
  const MockSwitchSaveRepository();

  static const _account = GrabAccountInfo(
    name: 'Sok Dara',
    khmerName: 'សុខ ដារ៉ា',
    vehicleModel: 'Bajaj RE',
    vehicleType: VehicleType.tukTuk,
    fuelType: FuelType.petrol,
    kmPerDay: 90,
    fuelSpendPerDay: 6,
    earningsPerDay: 22,
  );

  @override
  Future<GrabAccountInfo> fetchGrabAccountInfo() async => _account;

  @override
  Future<SavingsEstimate> fetchSavingsEstimate() async {
    return SavingsEstimate(
      vehicleType: _account.vehicleType,
      fuelType: _account.fuelType,
      kmPerDay: _account.kmPerDay,
      earnedPerDay: _account.earningsPerDay,
      fuelPerDay: _account.fuelSpendPerDay,
      chargingPerDay: 1.5,
    );
  }
}
