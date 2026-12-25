import 'package:flutter/material.dart' show DateUtils;
import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import '../../../../l10n/l10n.dart';
import '../../data/models/test_drive_event.dart';

/// "9–10 Jan 2027", or "30 Jan – 2 Feb 2027" when the months differ.
/// Without a start date: "Until 10 Jan 2027".
/// [spaced] gives "9 – 10 Jan 2027", as on the poster cards.
String formatEventDates(
  BuildContext context,
  TestDriveEvent event, {
  bool spaced = false,
}) {
  final start = event.startDate;
  final end = event.endDate;
  final languageCode = context.languageCode;
  final full = DateFormat('d MMM y', languageCode);
  if (start == null) return context.l10n.testDriveUntil(full.format(end));
  if (DateUtils.isSameDay(start, end)) return full.format(end);
  if (start.year != end.year) {
    return '${full.format(start)} – ${full.format(end)}';
  }
  if (start.month != end.month) {
    final dayMonth = DateFormat('d MMM', languageCode);
    return '${dayMonth.format(start)} – ${full.format(end)}';
  }
  return '${start.day}${spaced ? ' – ' : '–'}${full.format(end)}';
}
