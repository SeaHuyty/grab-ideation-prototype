import 'package:intl/intl.dart';

import '../../../../l10n/app_localizations.dart';

/// Formats a day as 29 Dec, or 29 ធ្នូ in Khmer.
String formatPaymentDay(DateTime day, String languageCode) =>
    DateFormat('d MMM', languageCode).format(day);

/// Formats a month as December 2026, or ធ្នូ 2026 in Khmer.
String formatPaymentMonth(DateTime day, String languageCode) =>
    DateFormat('MMMM y', languageCode).format(day);

/// Formats days in a row as 27–28 Dec. Other days are listed, as in
/// [formatPaymentDays].
String formatPaymentRange(List<DateTime> days, AppLocalizations l10n) {
  final first = days.first;
  final last = days.last;
  final lastIfInARow = DateTime(
    first.year,
    first.month,
    first.day + days.length - 1,
  );
  if (days.length == 1 || last != lastIfInARow) {
    return formatPaymentDays(days, l10n);
  }

  final end = formatPaymentDay(last, l10n.localeName);
  return first.month == last.month
      ? '${first.day}–$end'
      : '${formatPaymentDay(first, l10n.localeName)} – $end';
}

/// Lists days as 27 and 28 Dec, or 31 Dec and 1 Jan.
String formatPaymentDays(List<DateTime> days, AppLocalizations l10n) {
  final last = formatPaymentDay(days.last, l10n.localeName);
  if (days.length == 1) return last;

  final sameMonth = days.first.month == days.last.month;
  final others = days
      .take(days.length - 1)
      .map(
        (day) =>
            sameMonth ? '${day.day}' : formatPaymentDay(day, l10n.localeName),
      )
      .join(', ');
  return l10n.missedPaymentsDays(others, last);
}
