import '../../../../core/locale/localized_text.dart';

class TestDriveEvent {
  const TestDriveEvent({
    required this.id,
    required this.poster,
    required this.title,
    required this.place,
    this.startDate,
    required this.endDate,
    required this.hours,
    required this.models,
    required this.bookingNeeded,
    required this.bring,
    required this.mapsQuery,
  });

  factory TestDriveEvent.fromJson(Map<String, dynamic> json) {
    final startsOn = json['startsOn'] as String?;
    return TestDriveEvent(
      id: json['id'] as String,
      poster: json['posterUrl'] as String,
      title: LocalizedText.fromJson(json['title']),
      place: LocalizedText.fromJson(json['place']),
      startDate: startsOn == null ? null : DateTime.parse(startsOn),
      endDate: DateTime.parse(json['endsOn'] as String),
      hours: '${_shortTime(json['opensAt'])}–${_shortTime(json['closesAt'])}',
      models: LocalizedText.fromJson(json['models']),
      bookingNeeded: json['bookingNeeded'] as bool,
      bring: LocalizedText.fromJson(json['bring']),
      mapsQuery: json['mapsQuery'] as String,
    );
  }

  /// "08:00" to "8:00".
  static String _shortTime(dynamic time) =>
      (time as String).replaceFirst(RegExp('^0'), '');

  final String id;

  /// Image URL, or an asset path in the sample data.
  final String poster;

  /// Read out by screen readers in place of the poster image.
  final LocalizedText title;
  final LocalizedText place;

  /// Null when the poster only says when the event ends.
  final DateTime? startDate;
  final DateTime endDate;
  final String hours;
  final LocalizedText models;
  final bool bookingNeeded;
  final LocalizedText bring;

  /// What to search for in Google Maps.
  final String mapsQuery;

  Uri get mapsUri => Uri.https('www.google.com', '/maps/search/', {
    'api': '1',
    'query': mapsQuery,
  });
}
