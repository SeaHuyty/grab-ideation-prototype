import '../../../../core/locale/localized_text.dart';
import '../../../loans/data/models/loan_plan.dart';
import '../../../loans/data/models/vehicle.dart';

typedef VehicleContent = ({
  String imageAsset,
  String description,
  String khmerDescription,
  RentOffer? rentOffer,
});

/// What the app itself knows about a vehicle, by vehicle id: the backend's
/// code. The list shows the vehicles in this order. The rent offer is null
/// until we know it.
///
/// Every vehicle here also has sample loans in `MockLoanRepository`.
const vehicleContentById = <String, VehicleContent>{
  'wego': (
    imageAsset: 'assets/images/vehicles/wego.png',
    description: 'Electric tuk-tuk · 6 seats',
    khmerDescription: 'រ៉ឺម៉កអគ្គិសនី · 6 កៅអី',
    rentOffer: RentOffer(
      deposit: 150,
      monthlyPayment: 70,
      contractMonths: 12,
      dailyEarnings: 20,
    ),
  ),
  'tvs_king_ev_max': (
    imageAsset: 'assets/images/vehicles/tvs_king_ev_max.png',
    description: 'Electric tuk-tuk · 3 passengers',
    khmerDescription: 'រ៉ឺម៉កអគ្គិសនី · អ្នកដំណើរ 3 នាក់',
    rentOffer: null,
  ),
  'mahindra_treo': (
    imageAsset: 'assets/images/vehicles/mahindra_treo.png',
    description: 'Electric tuk-tuk · 3 passengers',
    khmerDescription: 'រ៉ឺម៉កអគ្គិសនី · អ្នកដំណើរ 3 នាក់',
    rentOffer: null,
  ),
  'mahindra_treo_plus': (
    imageAsset: 'assets/images/vehicles/mahindra_treo_plus.png',
    description: 'Electric tuk-tuk · 3 passengers',
    khmerDescription: 'រ៉ឺម៉កអគ្គិសនី · អ្នកដំណើរ 3 នាក់',
    rentOffer: null,
  ),
  'chetak': (
    imageAsset: 'assets/images/vehicles/chetak.png',
    description: 'Electric moto',
    khmerDescription: 'ម៉ូតូអគ្គិសនី',
    rentOffer: null,
  ),
  'tvs_iqube': (
    imageAsset: 'assets/images/vehicles/tvs_iqube.png',
    description: 'Electric moto',
    khmerDescription: 'ម៉ូតូអគ្គិសនី',
    rentOffer: null,
  ),
  'vinfast_evo': (
    imageAsset: 'assets/images/vehicles/vinfast_evo.png',
    description: 'Electric moto',
    khmerDescription: 'ម៉ូតូអគ្គិសនី',
    rentOffer: null,
  ),
  'vinfast_feliz_ii': (
    imageAsset: 'assets/images/vehicles/vinfast_feliz_ii.png',
    description: 'Electric moto',
    khmerDescription: 'ម៉ូតូអគ្គិសនី',
    rentOffer: null,
  ),
  'byd_m6': (
    imageAsset: 'assets/images/vehicles/byd_m6.png',
    description: '7-seat car · 100% electric',
    khmerDescription: 'រថយន្ត 7 កៅអី · អគ្គិសនី 100%',
    rentOffer: null,
  ),
  'changan_eado': (
    imageAsset: 'assets/images/vehicles/changan_eado.png',
    description: 'Sedan · 100% electric',
    khmerDescription: 'រថយន្ត Sedan · អគ្គិសនី 100%',
    rentOffer: null,
  ),
  'gac_aion_y_plus': (
    imageAsset: 'assets/images/vehicles/gac_aion_y_plus.png',
    description: 'SUV · 100% electric',
    khmerDescription: 'រថយន្ត SUV · អគ្គិសនី 100%',
    rentOffer: null,
  ),
};

/// Describes a vehicle that is not in [vehicleContentById].
LocalizedText generalDescription(VehicleType type) => switch (type) {
  VehicleType.tukTuk => const LocalizedText(
    en: 'Electric tuk-tuk',
    km: 'រ៉ឺម៉កអគ្គិសនី',
  ),
  VehicleType.motorbike => const LocalizedText(
    en: 'Electric moto',
    km: 'ម៉ូតូអគ្គិសនី',
  ),
  VehicleType.car => const LocalizedText(
    en: 'Electric car',
    km: 'រថយន្តអគ្គិសនី',
  ),
};
