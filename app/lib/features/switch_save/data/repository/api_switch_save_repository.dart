import '../../../../core/driver_api.dart';
import '../models/grab_account_info.dart';
import '../models/savings_estimate.dart';
import 'switch_save_repository.dart';

/// Loads Switch & Save data from the backend.
class ApiSwitchSaveRepository implements SwitchSaveRepository {
  ApiSwitchSaveRepository({DriverApi? api}) : _api = api ?? DriverApi();

  final DriverApi _api;

  @override
  Future<GrabAccountInfo> fetchGrabAccountInfo() async =>
      GrabAccountInfo.fromJson(await _api.get('/grab-info'));

  @override
  Future<SavingsEstimate> fetchSavingsEstimate() async =>
      SavingsEstimate.fromJson(await _api.get('/savings-estimate'));

  @override
  Future<SavingsEstimate> updateFuelSpend(double fuelSpendPerDay) async =>
      SavingsEstimate.fromJson(
        await _api.patch('/fuel-spend', {'fuelSpendPerDay': fuelSpendPerDay}),
      );
}
