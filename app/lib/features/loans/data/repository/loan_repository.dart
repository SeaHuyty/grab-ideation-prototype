import '../models/daily_loan_offer.dart';
import '../models/driver_profile.dart';
import '../models/loan_application.dart';
import '../models/loan_approval.dart';
import '../models/loan_comparison.dart';
import '../models/loan_plan.dart';
import '../models/vehicle.dart';

/// Thrown when there are no loans for [vehicleId].
class UnknownVehicleException implements Exception {
  const UnknownVehicleException(this.vehicleId);

  final String vehicleId;

  @override
  String toString() => 'UnknownVehicleException: $vehicleId';
}

abstract interface class LoanRepository {
  /// Fails with an [UnknownVehicleException] if the vehicle is not known.
  Future<DailyLoanOffer> fetchDailyLoanOffer({required String vehicleId});

  /// Fails with an [UnknownVehicleException] if the vehicle is not known.
  Future<LoanComparison> fetchLoanComparison({required String vehicleId});

  Future<DriverProfile> fetchDriverProfile();

  /// Applies for [plan] to buy [vehicle].
  Future<LoanApplication> sendApplication({
    required Vehicle vehicle,
    required LoanPlan plan,
  });

  /// The approval of the application for [vehicle].
  Future<LoanApproval> fetchLoanApproval({required Vehicle vehicle});
}
