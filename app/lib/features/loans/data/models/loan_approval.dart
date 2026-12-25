/// An approved application, with when and where to collect the vehicle.
class LoanApproval {
  const LoanApproval({
    required this.pickupDate,
    required this.pickupPlace,
    required this.khmerPickupPlace,
  });

  final DateTime pickupDate;
  final String pickupPlace;
  final String khmerPickupPlace;

  String pickupPlaceFor(String languageCode) =>
      languageCode == 'km' ? khmerPickupPlace : pickupPlace;
}
