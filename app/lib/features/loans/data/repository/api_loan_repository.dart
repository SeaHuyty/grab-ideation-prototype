import '../../../../core/driver_api.dart';
import '../models/daily_loan_offer.dart';
import '../models/driver_profile.dart';
import '../models/loan_application.dart';
import '../models/loan_approval.dart';
import '../models/loan_comparison.dart';
import '../models/loan_partner.dart';
import '../models/loan_plan.dart';
import '../models/vehicle.dart';
import 'loan_repository.dart';
import 'mock_loan_repository.dart';

/// Sends daily auto-loan applications to the backend and reads their status.
/// Everything the backend doesn't have yet (offers, partners, rent) comes
/// from [fallback].
class ApiLoanRepository implements LoanRepository, LatestApplicationSource {
  ApiLoanRepository({
    DriverApi? api,
    this.fallback = const MockLoanRepository(),
  }) : _api = api ?? DriverApi();

  final DriverApi _api;
  final LoanRepository fallback;

  @override
  Future<DailyLoanOffer> fetchDailyLoanOffer({required String vehicleId}) =>
      fallback.fetchDailyLoanOffer(vehicleId: vehicleId);

  @override
  Future<LoanComparison> fetchLoanComparison({required String vehicleId}) =>
      fallback.fetchLoanComparison(vehicleId: vehicleId);

  @override
  Future<DriverProfile> fetchDriverProfile() => fallback.fetchDriverProfile();

  @override
  Future<LoanPartner> fetchLoanPartner({required String name}) =>
      fallback.fetchLoanPartner(name: name);

  /// A sample pickup, for plans not applied for through Grab.
  @override
  Future<LoanApproval> fetchLoanApproval({required Vehicle vehicle}) =>
      fallback.fetchLoanApproval(vehicle: vehicle);

  @override
  Future<LoanApplication> sendApplication({
    required Vehicle vehicle,
    required PaymentPlan plan,
  }) async {
    // Only the daily auto-loan is applied for through Grab.
    if (plan is! LoanPlan) {
      return fallback.sendApplication(vehicle: vehicle, plan: plan);
    }
    try {
      final data = await _api.post('/loan-applications', {
        'vehicleId': vehicle.id,
      });
      return LoanApplication(
        appliedAt: DateTime.parse(data['appliedAt'] as String).toLocal(),
        currentStep: LoanApplicationStep.grabCheck,
      );
    } on DriverApiException catch (error) {
      if (error.statusCode == 409) throw const ApplicationConflictException();
      rethrow;
    }
  }

  @override
  Future<LoanApplicationSummary?> fetchLatestApplication() async {
    try {
      return LoanApplicationSummary.fromJson(
        await _api.get('/loan-applications/latest'),
      );
    } on DriverApiException catch (error) {
      if (error.statusCode == 404) return null;
      rethrow;
    }
  }

  @override
  Future<LoanApplicationResult> fetchApplicationResult({
    required Vehicle vehicle,
    required PaymentPlan plan,
  }) async {
    if (plan is! LoanPlan) {
      return fallback.fetchApplicationResult(vehicle: vehicle, plan: plan);
    }
    final data = await _api.get('/loan-applications/latest');
    return switch (data['status'] as String) {
      'approved' => ApplicationApproved(
        pickupFromJson(data['pickup'] as Map<String, dynamic>?) ??
            await fallback.fetchLoanApproval(vehicle: vehicle),
      ),
      'rejected' => ApplicationRejected(
        Rejection.fromJson(data['rejection'] as Map<String, dynamic>),
      ),
      _ => const ApplicationPending(),
    };
  }
}
