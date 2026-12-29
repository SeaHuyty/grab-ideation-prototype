import '../models/driver_home_summary.dart';

abstract interface class HomeRepository {
  Future<DriverHomeSummary> fetchHomeSummary();

  /// Starts or stops taking jobs.
  Future<void> setOnline(bool isOnline);
}

class MockHomeRepository implements HomeRepository {
  const MockHomeRepository();

  @override
  Future<DriverHomeSummary> fetchHomeSummary() async {
    return const DriverHomeSummary(rating: 4.85);
  }

  @override
  Future<void> setOnline(bool isOnline) async {}
}
