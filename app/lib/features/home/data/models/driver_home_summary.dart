/// What the home screen shows about the driver.
class DriverHomeSummary {
  const DriverHomeSummary({required this.rating, this.isOnline = false});

  final double rating;

  /// Whether the driver is taking jobs when the screen opens.
  final bool isOnline;
}
