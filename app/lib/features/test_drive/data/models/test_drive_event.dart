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

  final String id;

  /// Asset path for now. Becomes an image URL once the API is ready.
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
