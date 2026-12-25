/// The steps an application goes through, in order.
enum LoanApplicationStep { applied, grabCheck, answer }

/// An application the driver has sent.
class LoanApplication {
  const LoanApplication({required this.appliedAt, required this.currentStep});

  final DateTime appliedAt;
  final LoanApplicationStep currentStep;
}
