import 'package:intl/intl.dart';

/// Formats dollars as $3,900, or $2.50 when there are cents.
/// The format is the same in every language, as in the design.
String formatUsd(double amount) {
  return NumberFormat.currency(
    locale: 'en_US',
    symbol: r'$',
    decimalDigits: amount == amount.roundToDouble() ? 0 : 2,
  ).format(amount);
}
