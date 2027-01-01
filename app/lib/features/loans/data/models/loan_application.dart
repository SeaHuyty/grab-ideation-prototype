import 'loan_approval.dart';

/// The steps an application goes through, in order.
enum LoanApplicationStep { applied, grabCheck, answer }

/// An application the driver has sent.
class LoanApplication {
  const LoanApplication({required this.appliedAt, required this.currentStep});

  final DateTime appliedAt;
  final LoanApplicationStep currentStep;
}

/// Why Grab staff rejected an application. Names match the backend's
/// `rejection.reason`.
enum RejectionReason {
  documentExpired,
  documentNotVerified,
  paymentTooHigh,
  notEnoughHistory,
  other,
}

/// A document Grab holds for the driver. Names match the backend's
/// `rejection.document`.
enum DriverDocumentKind { nationalId, drivingLicence, vehicleRegistration }

/// What staff said when rejecting: a reason the app words in the driver's
/// language, the document it's about, and a note shown as written.
class Rejection {
  const Rejection({required this.reason, this.document, this.note});

  factory Rejection.fromJson(Map<String, dynamic> json) {
    final document = json['document'] as String?;
    return Rejection(
      reason: RejectionReason.values.byName(json['reason'] as String),
      document: document == null
          ? null
          : DriverDocumentKind.values.byName(document),
      note: json['note'] as String?,
    );
  }

  final RejectionReason reason;
  final DriverDocumentKind? document;
  final String? note;
}

/// Where an application stands.
sealed class LoanApplicationResult {
  const LoanApplicationResult();
}

/// Grab hasn't answered yet.
class ApplicationPending extends LoanApplicationResult {
  const ApplicationPending();
}

class ApplicationApproved extends LoanApplicationResult {
  const ApplicationApproved(this.approval);

  final LoanApproval approval;
}

class ApplicationRejected extends LoanApplicationResult {
  const ApplicationRejected(this.rejection);

  final Rejection rejection;
}

/// Thrown when the driver can't apply: an application is already waiting,
/// or one was approved.
class ApplicationConflictException implements Exception {
  const ApplicationConflictException();

  @override
  String toString() => 'ApplicationConflictException';
}

/// Where the driver's newest daily auto-loan application stands. Names match
/// the backend's `status`.
enum LoanApplicationStatus { pending, approved, rejected }

/// The driver's newest application, as home shows it.
class LoanApplicationSummary {
  const LoanApplicationSummary({
    required this.vehicleId,
    required this.vehicleName,
    required this.status,
    required this.appliedAt,
    this.rejection,
    this.pickup,
    this.pickedUpOn,
  });

  factory LoanApplicationSummary.fromJson(Map<String, dynamic> json) {
    final vehicle = json['vehicle'] as Map<String, dynamic>;
    final rejection = json['rejection'] as Map<String, dynamic>?;
    return LoanApplicationSummary(
      vehicleId: vehicle['id'] as String,
      vehicleName: vehicle['name'] as String,
      status: LoanApplicationStatus.values.byName(json['status'] as String),
      appliedAt: DateTime.parse(json['appliedAt'] as String).toLocal(),
      rejection: rejection == null ? null : Rejection.fromJson(rejection),
      pickup: pickupFromJson(json['pickup'] as Map<String, dynamic>?),
      pickedUpOn: switch (json['pickedUpOn']) {
        final String day => DateTime.parse(day),
        _ => null,
      },
    );
  }

  final String vehicleId;
  final String vehicleName;
  final LoanApplicationStatus status;
  final DateTime appliedAt;

  /// Set only when rejected.
  final Rejection? rejection;

  /// When and where to collect the vehicle, once Grab staff arrange it on
  /// approval.
  final LoanApproval? pickup;

  /// The day the driver collected the vehicle. The loan starts the next day.
  final DateTime? pickedUpOn;
}

/// Reads the backend's `pickup`: a YYYY-MM-DD day and a partner showroom.
/// Staff type the showroom's name, so it's the same in both languages.
LoanApproval? pickupFromJson(Map<String, dynamic>? json) {
  if (json == null) return null;
  final showroom = json['showroom'] as Map<String, dynamic>;
  final name = showroom['name'] as String;
  return LoanApproval(
    pickupDate: DateTime.parse(json['on'] as String),
    pickupPlace: name,
    khmerPickupPlace: name,
  );
}
