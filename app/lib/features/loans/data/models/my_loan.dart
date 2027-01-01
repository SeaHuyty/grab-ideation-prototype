import 'vehicle.dart';

/// What Grab staff agreed with the driver on a call. Names match the
/// backend's `plan.type`.
enum LoanPlanKind { pause, catchUp }

/// Why payments are paused. Names match the backend's `plan.reason`.
enum PauseReasonKind { illness, repair }

/// A plan agreed with Grab staff, while it lasts.
class LoanPlanNotice {
  const LoanPlanNotice({required this.kind, required this.endsOn, this.reason});

  final LoanPlanKind kind;

  /// The plan's last day.
  final DateTime endsOn;

  /// Only for a pause.
  final PauseReasonKind? reason;
}

/// How a day looks in the payment calendar.
enum PaymentDayStatus { paid, missed, today, none }

/// A loan the driver is paying back a little every day.
/// Amounts are in US dollars. Days have no time, such as DateTime(2026, 12, 29).
class MyLoan {
  const MyLoan({
    required this.vehicle,
    required this.dailyPayment,
    required this.totalAmount,
    required this.today,
    required this.paidDays,
    required this.missedDays,
    double? payNowAmount,
    this.autoPay = false,
    this.plan,
    this.lastReminderOn,
  }) : _payNowAmount = payNowAmount;

  /// The plan agreed with Grab staff, while it lasts.
  final LoanPlanNotice? plan;

  /// The last day Grab reminded the driver about missed days.
  final DateTime? lastReminderOn;

  /// Takes each day's payment from the driver's earnings by itself. Off, the
  /// driver taps Pay, and a day they forget is missed.
  final bool autoPay;

  MyLoan copyWith({bool? autoPay}) => MyLoan(
    vehicle: vehicle,
    dailyPayment: dailyPayment,
    totalAmount: totalAmount,
    today: today,
    paidDays: paidDays,
    missedDays: missedDays,
    payNowAmount: _payNowAmount,
    autoPay: autoPay ?? this.autoPay,
    plan: plan,
    lastReminderOn: lastReminderOn,
  );

  final Vehicle vehicle;
  final double dailyPayment;

  /// Everything the driver pays back, from the first day to the last.
  final double totalAmount;

  final DateTime today;
  final List<DateTime> paidDays;

  /// The days still to catch up, oldest first.
  final List<DateTime> missedDays;

  /// What the backend says a tap on Pay takes now, or null to work it out.
  final double? _payNowAmount;

  bool get hasMissedDays => missedDays.isNotEmpty;

  bool get paidToday => paidDays.contains(today);

  /// What a tap on Pay takes now: today's payment, if it isn't paid, and one
  /// missed day. Never more than [maxDailyPayment].
  double get payNowAmount =>
      _payNowAmount ??
      (paidToday ? 0 : dailyPayment) + (hasMissedDays ? dailyPayment : 0);

  double get amountPaid => paidDays.length * dailyPayment;
  double get amountLeft => totalAmount - amountPaid;
  double get amountToCatchUp => missedDays.length * dailyPayment;

  /// The full months left, when the driver pays every day.
  int get monthsLeft {
    final daysLeft = amountLeft / dailyPayment;
    return daysLeft * 12 ~/ 365;
  }

  /// Today's payment and one missed payment. Grab never takes more in a day.
  double get maxDailyPayment => dailyPayment * 2;

  PaymentDayStatus statusOf(DateTime day) {
    if (paidDays.contains(day)) return PaymentDayStatus.paid;
    if (missedDays.contains(day)) return PaymentDayStatus.missed;
    if (day == today) return PaymentDayStatus.today;
    return PaymentDayStatus.none;
  }
}
