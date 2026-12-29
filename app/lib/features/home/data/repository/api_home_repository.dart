import '../../../../core/driver_api.dart';
import '../models/driver_home_summary.dart';
import 'home_repository.dart';

/// Loads the home summary from the backend and saves the online status.
class ApiHomeRepository implements HomeRepository {
  ApiHomeRepository({DriverApi? api}) : _api = api ?? DriverApi();

  final DriverApi _api;

  @override
  Future<DriverHomeSummary> fetchHomeSummary() async =>
      DriverHomeSummary.fromJson(await _api.get('/home'));

  @override
  Future<void> setOnline(bool isOnline) =>
      _api.patch('/status', {'isOnline': isOnline});
}
