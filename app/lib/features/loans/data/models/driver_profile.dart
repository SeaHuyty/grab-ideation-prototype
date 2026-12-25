/// What Grab already knows about a driver.
class DriverProfile {
  const DriverProfile({
    required this.name,
    required this.khmerName,
    required this.phone,
    required this.yearsDriving,
    required this.monthsDriving,
    required this.rating,
  });

  /// The highest rating a driver can have.
  static const maxRating = 5;

  final String name;
  final String khmerName;
  final String phone;

  /// Time driving with Grab: full years, then the months left over.
  final int yearsDriving;
  final int monthsDriving;

  final double rating;

  String nameFor(String languageCode) =>
      languageCode == 'km' ? khmerName : name;
}
