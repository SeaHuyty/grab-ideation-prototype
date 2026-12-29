import '../../../loans/data/models/vehicle.dart';
import '../models/fuel_type.dart';
import '../models/grab_account_info.dart';
import '../models/savings_estimate.dart';

abstract interface class SwitchSaveRepository {
  Future<GrabAccountInfo> fetchGrabAccountInfo();

  Future<SavingsEstimate> fetchSavingsEstimate();

  /// Saves what the driver spends on fuel a day, in US dollars, and returns
  /// the estimate worked out with it.
  Future<SavingsEstimate> updateFuelSpend(double fuelSpendPerDay);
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

  /// Sample data isn't saved, so the next load shows the default again.
  @override
  Future<SavingsEstimate> updateFuelSpend(double fuelSpendPerDay) async {
    final estimate = await fetchSavingsEstimate();
    return estimate.copyWith(fuelPerDay: fuelSpendPerDay);
  }
}
