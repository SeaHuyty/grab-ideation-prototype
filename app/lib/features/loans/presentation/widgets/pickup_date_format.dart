import 'package:intl/intl.dart';

/// Formats a pickup date as Thu 17 Dec, or ព្រហស្បតិ៍ 17 ធ្នូ in Khmer.
String formatPickupDate(DateTime date, String languageCode) {
  // Khmer shows the full day name. cccc spells Monday ចន្ទ, but EEEE does not.
  final pattern = languageCode == 'km' ? 'cccc d MMMM' : 'E d MMM';
  return DateFormat(pattern, languageCode).format(date);
}
