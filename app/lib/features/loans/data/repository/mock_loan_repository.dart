import '../models/daily_loan_offer.dart';
import '../models/driver_profile.dart';
import '../models/loan_application.dart';
import '../models/loan_approval.dart';
import '../models/loan_comparison.dart';
import '../models/loan_offer.dart';
import '../models/loan_partner.dart';
import '../models/loan_plan.dart';
import '../models/vehicle.dart';
import 'loan_repository.dart';

typedef _VehicleLoans = ({
  Vehicle vehicle,
  LoanPlan dailyPlan,
  List<LoanOffer> offers,
});

/// Every vehicle with its loans, by vehicle id. To add a vehicle, add it here.
const _loansByVehicleId = <String, _VehicleLoans>{
  'wego': (
    vehicle: Vehicle(
      id: 'wego',
      name: 'WEGO',
      brand: 'WEGO',
      type: VehicleType.tukTuk,
      price: 3900,
      imageAsset: 'assets/images/vehicles/wego.png',
    ),
    dailyPlan: LoanPlan(
      depositPercent: 20,
      dailyEarnings: 22,
      dailyPayment: 3,
      termMonths: 36,
    ),
    offers: [
      BrandLoanOffer(
        name: 'WEGO',
        logoAsset: 'assets/images/partners/wego.png',
        upfrontPayment: 300,
        monthlyPayment: 100,
        termYears: 3,
        acceptsBadCbc: true,
      ),
      BankLoanOffer(
        name: 'Woori Bank',
        shortName: 'WOORI',
        logoAsset: 'assets/images/partners/woori.png',
        yearlyInterestPercent: 9.5,
        monthlyPayment: 125,
        termYears: 3,
        acceptsBadCbc: false,
      ),
    ],
  ),
  'tvs_king_ev_max': (
    vehicle: Vehicle(
      id: 'tvs_king_ev_max',
      name: 'TVS King EV MAX',
      brand: 'TVS',
      type: VehicleType.tukTuk,
      price: 3170,
      imageAsset: 'assets/images/vehicles/tvs_king_ev_max.png',
    ),
    dailyPlan: LoanPlan(
      depositPercent: 20,
      dailyEarnings: 22,
      dailyPayment: 2.35,
      termMonths: 36,
    ),
    offers: [
      BrandLoanOffer(
        name: 'TVS',
        upfrontPayment: 290,
        monthlyPayment: 80,
        termYears: 3,
        acceptsBadCbc: true,
      ),
      BankLoanOffer(
        name: 'Woori Bank',
        shortName: 'WOORI',
        logoAsset: 'assets/images/partners/woori.png',
        yearlyInterestPercent: 9.5,
        monthlyPayment: 102,
        termYears: 3,
        acceptsBadCbc: false,
      ),
    ],
  ),
  'mahindra_treo': (
    vehicle: Vehicle(
      id: 'mahindra_treo',
      name: 'Mahindra Treo',
      brand: 'Mahindra',
      type: VehicleType.tukTuk,
      price: 3480,
      imageAsset: 'assets/images/vehicles/mahindra_treo.png',
    ),
    dailyPlan: LoanPlan(
      depositPercent: 20,
      dailyEarnings: 22,
      dailyPayment: 2.6,
      termMonths: 36,
    ),
    offers: [
      BrandLoanOffer(
        name: 'Mahindra',
        upfrontPayment: 240,
        monthlyPayment: 90,
        termYears: 3,
        acceptsBadCbc: true,
      ),
      BankLoanOffer(
        name: 'Woori Bank',
        shortName: 'WOORI',
        logoAsset: 'assets/images/partners/woori.png',
        yearlyInterestPercent: 9.5,
        monthlyPayment: 111,
        termYears: 3,
        acceptsBadCbc: false,
      ),
    ],
  ),
  'mahindra_treo_plus': (
    vehicle: Vehicle(
      id: 'mahindra_treo_plus',
      name: 'Mahindra Treo Plus',
      brand: 'Mahindra',
      type: VehicleType.tukTuk,
      price: 4060,
      imageAsset: 'assets/images/vehicles/mahindra_treo_plus.png',
    ),
    dailyPlan: LoanPlan(
      depositPercent: 20,
      dailyEarnings: 22,
      dailyPayment: 3.05,
      termMonths: 36,
    ),
    offers: [
      BrandLoanOffer(
        name: 'Mahindra',
        upfrontPayment: 280,
        monthlyPayment: 105,
        termYears: 3,
        acceptsBadCbc: true,
      ),
      BankLoanOffer(
        name: 'Woori Bank',
        shortName: 'WOORI',
        logoAsset: 'assets/images/partners/woori.png',
        yearlyInterestPercent: 9.5,
        monthlyPayment: 130,
        termYears: 3,
        acceptsBadCbc: false,
      ),
    ],
  ),
  'chetak': (
    vehicle: Vehicle(
      id: 'chetak',
      name: 'Chetak',
      brand: 'Chetak',
      type: VehicleType.motorbike,
      price: 1600,
      imageAsset: 'assets/images/vehicles/chetak.png',
    ),
    dailyPlan: LoanPlan(
      depositPercent: 20,
      dailyEarnings: 15,
      dailyPayment: 1.20,
      termMonths: 36,
    ),
    offers: [
      BrandLoanOffer(
        name: 'Chetak',
        upfrontPayment: 150,
        monthlyPayment: 50,
        termYears: 3,
        acceptsBadCbc: false,
      ),
      BankLoanOffer(
        name: 'ABA Bank',
        shortName: 'ABA',
        logoAsset: 'assets/images/partners/aba.png',
        yearlyInterestPercent: 9,
        monthlyPayment: 47,
        termYears: 3,
        acceptsBadCbc: true,
      ),
    ],
  ),
  'tvs_iqube': (
    vehicle: Vehicle(
      id: 'tvs_iqube',
      name: 'TVS iQube 3.5 kWh',
      brand: 'TVS',
      type: VehicleType.motorbike,
      price: 1600,
      imageAsset: 'assets/images/vehicles/tvs_iqube.png',
    ),
    dailyPlan: LoanPlan(
      depositPercent: 20,
      dailyEarnings: 15,
      dailyPayment: 1.2,
      termMonths: 36,
    ),
    offers: [
      BrandLoanOffer(
        name: 'TVS',
        upfrontPayment: 160,
        monthlyPayment: 40,
        termYears: 3,
        acceptsBadCbc: false,
      ),
      BankLoanOffer(
        name: 'ABA Bank',
        shortName: 'ABA',
        logoAsset: 'assets/images/partners/aba.png',
        yearlyInterestPercent: 9,
        monthlyPayment: 51,
        termYears: 3,
        acceptsBadCbc: true,
      ),
    ],
  ),
  'vinfast_evo': (
    vehicle: Vehicle(
      id: 'vinfast_evo',
      name: 'VinFast Evo',
      brand: 'VinFast',
      type: VehicleType.motorbike,
      price: 1380,
      imageAsset: 'assets/images/vehicles/vinfast_evo.png',
    ),
    dailyPlan: LoanPlan(
      depositPercent: 20,
      dailyEarnings: 15,
      dailyPayment: 1.05,
      termMonths: 36,
    ),
    offers: [
      BrandLoanOffer(
        name: 'VinFast',
        upfrontPayment: 120,
        monthlyPayment: 35,
        termYears: 3,
        acceptsBadCbc: false,
      ),
      BankLoanOffer(
        name: 'ABA Bank',
        shortName: 'ABA',
        logoAsset: 'assets/images/partners/aba.png',
        yearlyInterestPercent: 9,
        monthlyPayment: 44,
        termYears: 3,
        acceptsBadCbc: true,
      ),
    ],
  ),
  'vinfast_feliz_ii': (
    vehicle: Vehicle(
      id: 'vinfast_feliz_ii',
      name: 'VinFast Feliz II',
      brand: 'VinFast',
      type: VehicleType.motorbike,
      price: 1410,
      imageAsset: 'assets/images/vehicles/vinfast_feliz_ii.png',
    ),
    dailyPlan: LoanPlan(
      depositPercent: 20,
      dailyEarnings: 15,
      dailyPayment: 1.05,
      termMonths: 36,
    ),
    offers: [
      BrandLoanOffer(
        name: 'VinFast',
        upfrontPayment: 150,
        monthlyPayment: 35,
        termYears: 3,
        acceptsBadCbc: false,
      ),
      BankLoanOffer(
        name: 'ABA Bank',
        shortName: 'ABA',
        logoAsset: 'assets/images/partners/aba.png',
        yearlyInterestPercent: 9,
        monthlyPayment: 45,
        termYears: 3,
        acceptsBadCbc: true,
      ),
    ],
  ),
  'byd_m6': (
    vehicle: Vehicle(
      id: 'byd_m6',
      name: 'BYD M6',
      brand: 'BYD',
      type: VehicleType.car,
      price: 32900,
      imageAsset: 'assets/images/vehicles/byd_m6.png',
    ),
    dailyPlan: LoanPlan(
      depositPercent: 20,
      dailyEarnings: 45,
      dailyPayment: 14,
      termMonths: 60,
    ),
    offers: [
      BrandLoanOffer(
        name: 'BYD',
        logoAsset: 'assets/images/partners/byd.png',
        upfrontPayment: 1000,
        monthlyPayment: 660,
        termYears: 5,
        acceptsBadCbc: true,
      ),
      BankLoanOffer(
        name: 'ABA Bank',
        shortName: 'ABA',
        logoAsset: 'assets/images/partners/aba.png',
        yearlyInterestPercent: 7.5,
        monthlyPayment: 639,
        termYears: 5,
        acceptsBadCbc: false,
      ),
    ],
  ),
  'changan_eado': (
    vehicle: Vehicle(
      id: 'changan_eado',
      name: 'Changan EADO EV',
      brand: 'Changan',
      type: VehicleType.car,
      price: 16900,
      imageAsset: 'assets/images/vehicles/changan_eado.png',
    ),
    dailyPlan: LoanPlan(
      depositPercent: 20,
      dailyEarnings: 40,
      dailyPayment: 8,
      termMonths: 60,
    ),
    offers: [
      BrandLoanOffer(
        name: 'Changan',
        logoAsset: 'assets/images/partners/changan.png',
        upfrontPayment: 500,
        monthlyPayment: 345,
        termYears: 5,
        acceptsBadCbc: false,
      ),
      BankLoanOffer(
        name: 'Woori Bank',
        shortName: 'WOORI',
        logoAsset: 'assets/images/partners/woori.png',
        yearlyInterestPercent: 8,
        monthlyPayment: 333,
        termYears: 5,
        acceptsBadCbc: false,
      ),
    ],
  ),
  'gac_aion_y_plus': (
    vehicle: Vehicle(
      id: 'gac_aion_y_plus',
      name: 'GAC Aion Y Plus',
      brand: 'GAC Aion',
      type: VehicleType.car,
      price: 26000,
      imageAsset: 'assets/images/vehicles/gac_aion_y_plus.png',
    ),
    dailyPlan: LoanPlan(
      depositPercent: 20,
      dailyEarnings: 45,
      dailyPayment: 12,
      termMonths: 60,
    ),
    offers: [
      BrandLoanOffer(
        name: 'GAC Aion',
        logoAsset: 'assets/images/partners/gac_aion.png',
        upfrontPayment: 800,
        monthlyPayment: 525,
        termYears: 5,
        acceptsBadCbc: false,
      ),
      BankLoanOffer(
        name: 'ABA Bank',
        shortName: 'ABA',
        logoAsset: 'assets/images/partners/aba.png',
        yearlyInterestPercent: 7.9,
        monthlyPayment: 510,
        termYears: 5,
        acceptsBadCbc: true,
      ),
    ],
  ),
};

const _brandHours = LocalizedText(
  en: 'Mon–Sat 8:00–17:30',
  km: 'ចន្ទ–សៅរ៍ 8:00–17:30',
);
const _bankHours = LocalizedText(
  en: 'Mon–Fri 8:00–16:00',
  km: 'ចន្ទ–សុក្រ 8:00–16:00',
);
const _toulKorkMap = 'assets/images/places/map_toul_kork.png';

/// Every brand and bank, by the name used in [_loansByVehicleId]. The people
/// and phone numbers are made up.
final _partnersByName = <String, LoanPartner>{
  'WEGO': const LoanPartner(
    type: LoanPartnerType.brand,
    name: LocalizedText(en: 'WEGO', km: 'WEGO'),
    contactName: LocalizedText(en: 'WEGO Cambodia', km: 'WEGO Cambodia'),
    contactPerson: LocalizedText(en: 'Sokha (sales)', km: 'សុខា (ផ្នែកលក់)'),
    phone: '012 345 678',
    openingHours: _brandHours,
    placeName: LocalizedText(
      en: 'WEGO showroom · Toul Kork',
      km: 'ហាង WEGO · ទួលគោក',
    ),
    address: LocalizedText(
      en: '#45 St. 289, Toul Kork, Phnom Penh',
      km: '#45 ផ្លូវ 289 ទួលគោក ភ្នំពេញ',
    ),
    distanceKm: 2.3,
    mapAsset: _toulKorkMap,
  ),
  'Woori Bank': const LoanPartner(
    type: LoanPartnerType.bank,
    name: LocalizedText(en: 'Woori Bank', km: 'ធនាគារ Woori'),
    contactName: LocalizedText(en: 'Woori Bank', km: 'ធនាគារ Woori'),
    contactPerson: LocalizedText(en: 'Dara (loans)', km: 'តារា (ផ្នែកកម្ចី)'),
    phone: '023 999 888',
    openingHours: _bankHours,
    placeName: LocalizedText(
      en: 'Woori Bank · Toul Kork branch',
      km: 'ធនាគារ Woori · សាខាទួលគោក',
    ),
    address: LocalizedText(
      en: '#120 Russian Blvd, Phnom Penh',
      km: '#120 មហាវិថីសហព័ន្ធរុស្ស៊ី ភ្នំពេញ',
    ),
    distanceKm: 3.1,
    mapAsset: _toulKorkMap,
  ),
  // TODO: Replace these placeholders with the real contacts and addresses.
  'TVS': _placeholderBrand('TVS'),
  'Mahindra': _placeholderBrand('Mahindra'),
  'Chetak': _placeholderBrand('Chetak'),
  'VinFast': _placeholderBrand('VinFast'),
  'BYD': _placeholderBrand('BYD'),
  'Changan': _placeholderBrand('Changan'),
  'GAC Aion': _placeholderBrand('GAC Aion'),
  'ABA Bank': _placeholderBank('ABA'),
};

const _placeholderAddress = LocalizedText(
  en: 'Toul Kork, Phnom Penh',
  km: 'ទួលគោក ភ្នំពេញ',
);

/// Placeholder details for a brand that has no design yet.
LoanPartner _placeholderBrand(String brand) {
  final name = LocalizedText(en: brand, km: brand);
  return LoanPartner(
    type: LoanPartnerType.brand,
    name: name,
    contactName: name,
    contactPerson: const LocalizedText(en: 'Sales team', km: 'ផ្នែកលក់'),
    phone: '012 345 678',
    openingHours: _brandHours,
    placeName: LocalizedText(
      en: '$brand showroom · Toul Kork',
      km: 'ហាង $brand · ទួលគោក',
    ),
    address: _placeholderAddress,
    mapAsset: _toulKorkMap,
  );
}

/// Placeholder details for a bank that has no design yet. The [shortName] has
/// no "Bank" in it.
LoanPartner _placeholderBank(String shortName) {
  final name = LocalizedText(en: '$shortName Bank', km: 'ធនាគារ $shortName');
  return LoanPartner(
    type: LoanPartnerType.bank,
    name: name,
    contactName: name,
    contactPerson: const LocalizedText(en: 'Loan team', km: 'ផ្នែកកម្ចី'),
    phone: '023 999 888',
    openingHours: _bankHours,
    placeName: LocalizedText(
      en: '${name.en} · Toul Kork branch',
      km: '${name.km} · សាខាទួលគោក',
    ),
    address: _placeholderAddress,
    mapAsset: _toulKorkMap,
  );
}

class MockLoanRepository implements LoanRepository {
  const MockLoanRepository({this.now = DateTime.now});

  /// The current time. Tests can replace it with a fixed one.
  final DateTime Function() now;

  @override
  Future<DailyLoanOffer> fetchDailyLoanOffer({
    required String vehicleId,
  }) async {
    final loans = _loansFor(vehicleId);
    return DailyLoanOffer(vehicle: loans.vehicle, plan: loans.dailyPlan);
  }

  @override
  Future<LoanComparison> fetchLoanComparison({
    required String vehicleId,
  }) async {
    final loans = _loansFor(vehicleId);
    return LoanComparison(vehicle: loans.vehicle, offers: loans.offers);
  }

  @override
  Future<DriverProfile> fetchDriverProfile() async {
    return const DriverProfile(
      name: 'Sok Dara',
      khmerName: 'សុខ ដារ៉ា',
      phone: '012 345 678',
      yearsDriving: 2,
      monthsDriving: 4,
      rating: 4.9,
    );
  }

  @override
  Future<LoanApplication> sendApplication({
    required Vehicle vehicle,
    required PaymentPlan plan,
  }) async {
    return LoanApplication(
      appliedAt: now(),
      currentStep: LoanApplicationStep.grabCheck,
    );
  }

  @override
  Future<LoanApproval> fetchLoanApproval({required Vehicle vehicle}) async {
    return LoanApproval(
      pickupDate: _pickupDate(),
      pickupPlace: '${vehicle.brand} shop, Toul Kork',
      khmerPickupPlace: 'ហាង ${vehicle.brand} ទួលគោក',
    );
  }

  /// Sample data approves every application at once.
  @override
  Future<LoanApplicationResult> fetchApplicationResult({
    required Vehicle vehicle,
    required PaymentPlan plan,
  }) async => ApplicationApproved(await fetchLoanApproval(vehicle: vehicle));

  @override
  Future<LoanPartner> fetchLoanPartner({required String name}) async =>
      _partnersByName[name] ?? (throw UnknownPartnerException(name));

  _VehicleLoans _loansFor(String vehicleId) =>
      _loansByVehicleId[vehicleId] ??
      (throw UnknownVehicleException(vehicleId));

  /// Three days from today, or the Monday after if that is a Sunday, because
  /// the showroom is closed on Sundays.
  DateTime _pickupDate() {
    final today = now();
    final date = DateTime(today.year, today.month, today.day + 3);
    if (date.weekday != DateTime.sunday) return date;
    return DateTime(date.year, date.month, date.day + 1);
  }
}
