import '../models/daily_loan_offer.dart';
import '../models/driver_profile.dart';
import '../models/loan_application.dart';
import '../models/loan_approval.dart';
import '../models/loan_comparison.dart';
import '../models/loan_partner.dart';
import '../models/loan_plan.dart';
import '../models/vehicle.dart';

/// Thrown when there are no loans for [vehicleId].
class UnknownVehicleException implements Exception {
  const UnknownVehicleException(this.vehicleId);

  final String vehicleId;

  @override
  String toString() => 'UnknownVehicleException: $vehicleId';
}

/// Thrown when there is no brand or bank called [name].
class UnknownPartnerException implements Exception {
  const UnknownPartnerException(this.name);

  final String name;

  @override
  String toString() => 'UnknownPartnerException: $name';
}

abstract interface class LoanRepository {
  /// Fails with an [UnknownVehicleException] if the vehicle is not known.
  Future<DailyLoanOffer> fetchDailyLoanOffer({required String vehicleId});

  /// Fails with an [UnknownVehicleException] if the vehicle is not known.
  Future<LoanComparison> fetchLoanComparison({required String vehicleId});

  Future<DriverProfile> fetchDriverProfile();

  /// Applies to get [vehicle] with [plan], a loan or a rent.
  Future<LoanApplication> sendApplication({
    required Vehicle vehicle,
    required PaymentPlan plan,
  });

  /// The approval of the application for [vehicle].
  Future<LoanApproval> fetchLoanApproval({required Vehicle vehicle});

  /// The brand or bank called [name], which is the brand of a vehicle or the
  /// name of a loan offer.
  ///
  /// Fails with an [UnknownPartnerException] if it is not known.
  Future<LoanPartner> fetchLoanPartner({required String name});
}
