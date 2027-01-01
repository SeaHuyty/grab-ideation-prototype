/// A way to pay for a vehicle. Names match the backend's `type`.
enum PaymentKind { dailyAutoLoan, autoLoan, rent }

/// How often the driver pays. Names match the backend's `paymentPeriod`.
enum PaymentPeriod { day, month }

/// One way to pay for a vehicle, worked out for the driver by the backend.
/// Amounts are US dollars.
class PaymentOption {
  const PaymentOption({
    required this.kind,
    required this.lender,
    required this.deposit,
    required this.payment,
    required this.paymentPeriod,
    required this.dailyCost,
    required this.sharePercent,
    required this.keepPerDay,
  });

  factory PaymentOption.fromJson(Map<String, dynamic> json) {
    return PaymentOption(
      kind: PaymentKind.values.byName(json['type'] as String),
      lender: json['lender'] as String,
      deposit: (json['deposit'] as num?)?.toDouble(),
      payment: (json['payment'] as num).toDouble(),
      paymentPeriod: PaymentPeriod.values.byName(
        json['paymentPeriod'] as String,
      ),
      dailyCost: (json['dailyCost'] as num).toDouble(),
      sharePercent: json['sharePercent'] as int,
      keepPerDay: (json['keepPerDay'] as num).toDouble(),
    );
  }

  final PaymentKind kind;

  /// Such as "Grab", "WEGO" or "Woori Bank".
  final String lender;

  /// Null when it isn't known.
  final double? deposit;

  /// What the driver pays each [paymentPeriod], such as $100 a month.
  final double payment;
  final PaymentPeriod paymentPeriod;

  /// [payment] as a cost a day, to compare ways and earnings.
  final double dailyCost;

  /// [dailyCost] as a share of the driver's earnings.
  final int sharePercent;

  /// What the driver still earns a day after paying.
  final double keepPerDay;
}

/// The ways to pay for one vehicle, with the one that suits the driver best.
class PaymentOptions {
  const PaymentOptions({required this.earningsPerDay, this.suggested});

  factory PaymentOptions.fromJson(Map<String, dynamic> json) {
    final suggested = json['suggested'];
    return PaymentOptions(
      earningsPerDay: (json['earningsPerDay'] as num).toDouble(),
      suggested: suggested == null
          ? null
          : PaymentOption.fromJson(suggested as Map<String, dynamic>),
    );
  }

  final double earningsPerDay;

  /// Null when no way fits the driver's earnings.
  final PaymentOption? suggested;
}
