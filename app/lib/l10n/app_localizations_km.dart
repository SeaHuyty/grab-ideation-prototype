// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Khmer Central Khmer (`km`).
class AppLocalizationsKm extends AppLocalizations {
  AppLocalizationsKm([String locale = 'km']) : super(locale);

  @override
  String get testDriveHeader => 'ប្ដូរ & សន្សំ';

  @override
  String get testDriveListen => 'ស្ដាប់';

  @override
  String get testDriveComingSoon => 'មកដល់ឆាប់ៗនេះ';

  @override
  String get testDriveRetry => 'ព្យាយាមម្ដងទៀត';

  @override
  String get testDriveLinkFailed => 'មិនអាចបើកតំណនេះបានទេ';

  @override
  String get testDriveTitle => 'កម្មវិធីសាកល្បងបើក';

  @override
  String get testDriveEvsForYou => 'EV សម្រាប់អ្នក';

  @override
  String get testDrivePickedForYou => 'ជ្រើសសម្រាប់រ៉ឺម៉ករបស់អ្នក';

  @override
  String get testDrivePlace => 'ទីកន្លែង';

  @override
  String get testDriveDates => 'កាលបរិច្ឆេទ';

  @override
  String testDriveUntil(String date) {
    return 'ដល់ថ្ងៃទី $date';
  }

  @override
  String get testDriveStories => 'ស្គាល់ EV និងអ្នកបើក Grab ដែលប្រើវា';

  @override
  String get testDriveNoEvents => 'មិនទាន់មានកម្មវិធីសាកល្បងបើកទេ';

  @override
  String get testDriveLoadError => 'មិនអាចទាញយកកម្មវិធីបានទេ';

  @override
  String get testDriveDetailsHeader => 'សាកល្បងបើក';

  @override
  String get testDriveModels => 'ម៉ូដែល';

  @override
  String get testDriveBooking => 'ការកក់';

  @override
  String get testDriveBookingNotNeeded => 'មិនចាំបាច់ · មកដោយផ្ទាល់';

  @override
  String get testDriveBookingNeeded => 'ត្រូវកក់ជាមុន';

  @override
  String get testDriveBring => 'យកមកជាមួយ';

  @override
  String get testDriveOpenMaps => 'បើកក្នុង Google Maps';

  @override
  String get dailyLoanTitle => 'បង់រំលោះ ជាប្រចាំថ្ងៃ';

  @override
  String dailyLoanHeadline(String vehicle) {
    return '$vehicle អាចជារបស់អ្នក';
  }

  @override
  String get dailyLoanListen => 'ស្ដាប់';

  @override
  String get dailyLoanPrice => 'តម្លៃ';

  @override
  String dailyLoanDeposit(int percent) {
    return 'ប្រាក់កក់ $percent%';
  }

  @override
  String get dailyLoanPayToday => 'អ្នកបង់ថ្ងៃនេះ';

  @override
  String dailyLoanEarnings(String amount) {
    return 'ចំណូលប្រចាំថ្ងៃរបស់អ្នក · $amount';
  }

  @override
  String get dailyLoanThenPay => 'បន្ទាប់មក បង់រាល់ថ្ងៃ';

  @override
  String dailyLoanPerDay(String amount) {
    return '$amount / ថ្ងៃ';
  }

  @override
  String dailyLoanTerms(String brand, int months) {
    return 'កាត់ពីចំណូល Grab ដោយស្វ័យប្រវត្តិ · Grab បង់ឲ្យ $brand ប្រចាំខែ · $months ខែ';
  }

  @override
  String get dailyLoanContinue => 'បន្ត';

  @override
  String get dailyLoanLoadError => 'មិនអាចផ្ទុកព័ត៌មានកម្ចីបានទេ';

  @override
  String get dailyLoanRetry => 'ព្យាយាមម្តងទៀត';

  @override
  String get loanUnknownVehicle => 'រកមិនឃើញកម្ចីសម្រាប់យានយន្តនេះទេ';

  @override
  String get compareLoanTitle => 'បង់រំលោះ';

  @override
  String get compareLoanHeadline => 'ត្រូវបង់ប៉ុន្មាន?';

  @override
  String compareLoanVehicle(String vehicle, String price) {
    return '$vehicle · $price';
  }

  @override
  String compareLoanBrandTitle(String brand) {
    return 'ការផ្ដល់ជូនពី $brand';
  }

  @override
  String get compareLoanBrandTag => 'ម៉ាក';

  @override
  String compareLoanBankTitle(String bank) {
    return 'ធនាគារ $bank';
  }

  @override
  String get compareLoanLowestTag => 'ការប្រាក់ទាបបំផុត';

  @override
  String get compareLoanPayUpfront => 'បង់មុន';

  @override
  String get compareLoanAutoLoan => 'កម្ចីស្វ័យប្រវត្តិ';

  @override
  String get compareLoanBank => 'ធនាគារ';

  @override
  String get compareLoanInterest => 'ការប្រាក់';

  @override
  String compareLoanInterestPerYear(String percent) {
    return '$percent% / ឆ្នាំ';
  }

  @override
  String get compareLoanMonthly => 'បង់ប្រចាំខែ';

  @override
  String compareLoanMonthlyTerms(String amount, int years) {
    return '$amount / ខែ · $years ឆ្នាំ';
  }

  @override
  String get compareLoanBadCbc => 'CBC មិនល្អ';

  @override
  String get compareLoanAccepted => 'ទទួលយក';

  @override
  String get compareLoanNotAccepted => 'មិនទទួលយក';

  @override
  String compareLoanApply(String name) {
    return 'ដាក់ពាក្យ · $name';
  }

  @override
  String get compareLoanLoadError => 'មិនអាចផ្ទុកព័ត៌មានកម្ចីបានទេ';

  @override
  String get compareLoanRetry => 'ព្យាយាមម្តងទៀត';

  @override
  String get checkApplyTitle => 'បង់រំលោះ';

  @override
  String get checkApplyHeadline => 'ពិនិត្យ ហើយដាក់ពាក្យ';

  @override
  String get checkApplySubtitle => 'យើងបំពេញឲ្យរួចហើយ ពីប្រវត្តិ Grab របស់អ្នក';

  @override
  String get checkApplyDetails => 'ព័ត៌មានរបស់អ្នក';

  @override
  String get checkApplyFromGrab => 'ពី Grab';

  @override
  String get checkApplyName => 'ឈ្មោះ';

  @override
  String get checkApplyPhone => 'លេខទូរស័ព្ទ';

  @override
  String get checkApplyDriving => 'បើកជាមួយ Grab';

  @override
  String checkApplyDrivingTime(int years, int months) {
    return '$years ឆ្នាំ $months ខែ';
  }

  @override
  String get checkApplyRating => 'ពិន្ទុ';

  @override
  String checkApplyRatingValue(String rating, int max) {
    return '$rating / $max';
  }

  @override
  String get checkApplyEarnings => 'ចំណូលជាមធ្យម';

  @override
  String checkApplyPerDay(String amount) {
    return '$amount / ថ្ងៃ';
  }

  @override
  String get checkApplyPlan => 'ជម្រើសរបស់អ្នក';

  @override
  String checkApplyPlanName(String vehicle) {
    return '$vehicle · បង់រំលោះប្រចាំថ្ងៃ';
  }

  @override
  String checkApplyPlanTerms(String amount, int months) {
    return '$amount / ថ្ងៃ · កាត់ពីចំណូល Grab · $months ខែ';
  }

  @override
  String checkApplyConsent(String brand) {
    return 'ខ្ញុំយល់ព្រមឲ្យ Grab ផ្ញើព័ត៌មាននេះទៅ $brand';
  }

  @override
  String get checkApplyApply => 'ដាក់ពាក្យ';

  @override
  String get checkApplyLoadError => 'មិនអាចផ្ទុកព័ត៌មានកម្ចីបានទេ';

  @override
  String get checkApplyRetry => 'ព្យាយាមម្តងទៀត';

  @override
  String get applicationSentTitle => 'បង់រំលោះ';

  @override
  String get applicationSentHeadline => 'បានផ្ញើពាក្យ';

  @override
  String get applicationSentSubtitle => 'Grab កំពុងពិនិត្យពាក្យរបស់អ្នក';

  @override
  String get applicationSentAnswerIn => 'ចម្លើយក្នុង';

  @override
  String get applicationSentToday => 'ថ្ងៃនេះ';

  @override
  String get applicationSentMessage =>
      'យើងនឹងផ្ញើសារទៅអ្នក · មិនបាច់បើកកម្មវិធីរាល់ម៉ោងទេ';

  @override
  String get applicationSentApplied => 'បានដាក់ពាក្យ';

  @override
  String applicationSentAppliedTime(String time) {
    return 'ថ្ងៃនេះ $time';
  }

  @override
  String get applicationSentGrabCheck => 'Grab ពិនិត្យ';

  @override
  String get applicationSentInProgress => 'កំពុងធ្វើ';

  @override
  String get applicationSentAnswer => 'ចម្លើយ និងឯកសារត្រូវយកមក';

  @override
  String get applicationSentOk => 'យល់ហើយ';

  @override
  String get applicationSentSendError =>
      'មិនអាចផ្ញើពាក្យបានទេ។ សូមព្យាយាមម្តងទៀត។';

  @override
  String get applicationApprovedTitle => 'បង់រំលោះ';

  @override
  String get applicationApprovedHeadline => 'បានអនុម័ត!';

  @override
  String applicationApprovedSubtitle(String vehicle, String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'tukTuk': 'រ៉ឺម៉កអគ្គិសនី',
      'motorbike': 'ម៉ូតូអគ្គិសនី',
      'car': 'រថយន្តអគ្គិសនី',
      'other': 'យានយន្តអគ្គិសនី',
    });
    return '$vehicle $_temp0 · បង់រំលោះប្រចាំថ្ងៃ';
  }

  @override
  String get applicationApprovedPayDaily => 'បង់រាល់ថ្ងៃ';

  @override
  String get applicationApprovedFromEarnings =>
      'បង់ស្វ័យប្រវត្តិពីចំណូល Grab ឬបង់ក្នុងកម្មវិធី';

  @override
  String applicationApprovedPickup(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'tukTuk': 'រ៉ឺម៉ក',
      'motorbike': 'ម៉ូតូ',
      'car': 'រថយន្ត',
      'other': 'យានយន្ត',
    });
    return 'ទទួល$_temp0របស់អ្នក';
  }

  @override
  String applicationApprovedPickupDetails(String date, String place) {
    return 'ថ្ងៃ$date · $place';
  }

  @override
  String get applicationApprovedWhatToBring => 'ឯកសារត្រូវយកមក';

  @override
  String get applicationApprovedLoadError => 'មិនអាចផ្ទុកព័ត៌មានកម្ចីបានទេ';

  @override
  String get applicationApprovedRetry => 'ព្យាយាមម្តងទៀត';

  @override
  String get whatToBringTitle => 'ឯកសារត្រូវយកមក';

  @override
  String whatToBringBrandHeadline(String brand) {
    return 'ទៅ $brand ដើម្បីបញ្ចប់';
  }

  @override
  String get whatToBringBankHeadline => 'ទៅធនាគារ';

  @override
  String get whatToBringContactBrand => 'ទាក់ទងម៉ាក';

  @override
  String get whatToBringContactBank => 'ទាក់ទងធនាគារ';

  @override
  String whatToBringContact(String person, String phone) {
    return '$person · $phone';
  }

  @override
  String get whatToBringCall => 'តេ';

  @override
  String get whatToBringTelegram => 'តេឡេក្រាម';

  @override
  String get whatToBringIdCard => 'អត្តសញ្ញាណប័ណ្ណ';

  @override
  String get whatToBringIdCardDetail => 'ឈ្មោះត្រូវដូចគណនី Grab របស់អ្នក';

  @override
  String get whatToBringFamilyBook => 'សៀវភៅគ្រួសារ';

  @override
  String get whatToBringFamilyBookDetail => 'យកច្បាប់ដើម មិនមែនច្បាប់ចម្លង';

  @override
  String whatToBringUpfront(String amount) {
    return 'ប្រាក់បង់មុន · $amount';
  }

  @override
  String get whatToBringUpfrontDetail => 'សាច់ប្រាក់ ឬ ABA Pay នៅហាង';

  @override
  String get whatToBringEarnings => 'ចំណូល Grab · 3 ខែចុងក្រោយ';

  @override
  String get whatToBringEarningsDetail => 'ទាញយកពី Grab Driver › ចំណូល';

  @override
  String whatToBringAddress(String address, String distance) {
    return '$address · $distance គ.ម';
  }

  @override
  String get whatToBringOpenMap => 'បើកក្នុង Google Maps ›';

  @override
  String get whatToBringDone => 'រួចរាល់';

  @override
  String get whatToBringComingSoon => 'នឹងមកដល់ឆាប់ៗ';

  @override
  String get whatToBringLoadError => 'មិនអាចផ្ទុកព័ត៌មានបានទេ';

  @override
  String get whatToBringRetry => 'ព្យាយាមម្តងទៀត';

  @override
  String myLoanVehicle(String vehicle, String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'tukTuk': 'រ៉ឺម៉ក',
      'motorbike': 'ម៉ូតូ',
      'car': 'រថយន្ត',
      'other': 'យានយន្ត',
    });
    return '$_temp0 $vehicle';
  }

  @override
  String myLoanDaysMissed(int count) {
    return 'ខកខាន $count ថ្ងៃ';
  }

  @override
  String myLoanCardTitle(String vehicle) {
    return 'កម្ចីរបស់ខ្ញុំ · $vehicle';
  }

  @override
  String myLoanCardCatchUp(String amount) {
    return 'ត្រូវបង់ $amount · គ្មានពិន័យ';
  }

  @override
  String get myLoanCardNoMissedDays => 'គ្មានថ្ងៃខកខាន';

  @override
  String myLoanCardDetails(String paid, String left, String daily) {
    return 'បានបង់ $paid · នៅសល់ $left · $daily ក្នុងមួយថ្ងៃ';
  }

  @override
  String get myLoanCardSeeDays => 'មើលថ្ងៃបង់';

  @override
  String get myLoanTitle => 'កម្ចីរបស់ខ្ញុំ';

  @override
  String myLoanPerDay(String vehicle, String amount) {
    return '$vehicle · $amount ក្នុងមួយថ្ងៃ';
  }

  @override
  String myLoanPaid(String amount) {
    return 'បានបង់ $amount';
  }

  @override
  String myLoanProgress(int days, String left, int months) {
    return 'បានបង់ $days ថ្ងៃ · នៅសល់ $left · ប្រហែល $months ខែ';
  }

  @override
  String get myLoanWeekdays => 'អា,ច,អ,ព,ព្រ,សុ,ស';

  @override
  String get myLoanLegendPaid => 'បានបង់';

  @override
  String get myLoanLegendMissed => 'ខកខាន';

  @override
  String get myLoanLegendToday => 'ថ្ងៃនេះ';

  @override
  String myLoanYouMissed(int count, String dates) {
    return 'អ្នកខកខាន $count ថ្ងៃ ($dates)';
  }

  @override
  String myLoanSeeCatchUp(String amount) {
    return 'ត្រូវបង់ $amount ដើម្បីគ្រប់។ គ្មានការពិន័យ។ មើលរបៀប ›';
  }

  @override
  String get myLoanHowTitle => 'របៀបបង់ប្រចាំថ្ងៃ';

  @override
  String myLoanHowDaily(String amount) {
    return 'ពេលបើកបង់ស្វ័យប្រវត្តិ $amount ត្រូវកាត់ពីចំណូល Grab របស់អ្នករៀងរាល់ថ្ងៃ។ ឬបិទវា ហើយបង់ក្នុងកម្មវិធី។';
  }

  @override
  String get myLoanHowGrey => 'ថ្ងៃពណ៌ប្រផេះ ជាថ្ងៃខាងមុខ។';

  @override
  String myLoanHowMissed(String amount) {
    return 'បើអ្នកបង់ដោយខ្លួនឯង ហើយមិនទាន់បង់ $amount មុនពាក់កណ្ដាលអធ្រាត្រ ថ្ងៃនោះបង្ហាញថាខកខាន ហើយរំកិលទៅថ្ងៃបន្ទាប់។';
  }

  @override
  String get myLoanDone => 'រួចរាល់';

  @override
  String get missedPaymentsTitle => 'ការបង់ដែលខកខាន';

  @override
  String missedPaymentsSummary(String amount, String dates) {
    return 'ត្រូវបង់ $amount · ថ្ងៃ $dates';
  }

  @override
  String missedPaymentsDays(String others, String last) {
    return '$others និង $last';
  }

  @override
  String get missedPaymentsHowTitle => 'របៀបបង់ឱ្យគ្រប់';

  @override
  String missedPaymentsToday(String date) {
    return 'ថ្ងៃនេះ · $date';
  }

  @override
  String missedPaymentsCatchUpDay(String daily, String total) {
    return '$daily + $daily បង់បន្ថែម = $total';
  }

  @override
  String missedPaymentsBackOnTrack(String daily) {
    return '$daily · ត្រឡប់មកធម្មតាវិញ';
  }

  @override
  String missedPaymentsNoFine(String amount) {
    return 'គ្មានការពិន័យ។ យើងមិនកាត់លើស $amount ក្នុងមួយថ្ងៃទេ។';
  }

  @override
  String get missedPaymentsThreeDaysTitle => 'បើខកខាន 3 ថ្ងៃជាប់គ្នា';

  @override
  String missedPaymentsThreeDaysBody(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'tukTuk': 'រ៉ឺម៉ក',
      'motorbike': 'ម៉ូតូ',
      'car': 'រថយន្ត',
      'other': 'យានយន្ត',
    });
    return 'Grab នឹងទូរស័ព្ទមកអ្នក។ អ្នកអាចព្រមព្រៀងផែនការបង់បន្ថែម ឬផ្អាកមួយរយៈ ឧ. ពេលឈឺ ឬ$_temp0កំពុងជួសជុល។';
  }

  @override
  String get missedPaymentsChat => 'ត្រូវការផ្អាក? ជជែកជាមួយ Grab ›';

  @override
  String get missedPaymentsCall => 'ទូរស័ព្ទទៅ Grab';

  @override
  String get vehicleDetailsFullPrice => 'តម្លៃពេញ';

  @override
  String get vehicleDetailsBattery => 'ថ្ម';

  @override
  String vehicleDetailsBatteryValue(String amount) {
    return '$amount kWh';
  }

  @override
  String get vehicleDetailsCharging => 'រយៈពេលសាកថ្ម';

  @override
  String vehicleDetailsChargingValue(int minutes, int hours) {
    return 'លឿន $minutes នាទី · នៅផ្ទះ $hours ម៉ោង';
  }

  @override
  String vehicleDetailsChargingFast(int minutes) {
    return 'លឿន $minutes នាទី';
  }

  @override
  String vehicleDetailsChargingHome(int hours) {
    return 'នៅផ្ទះ $hours ម៉ោង';
  }

  @override
  String get vehicleDetailsRange => 'ចម្ងាយពេលសាកពេញ';

  @override
  String vehicleDetailsRangeValue(int km) {
    return '$km គ.ម.';
  }

  @override
  String get vehicleDetailsHowToGet => 'តើអ្នកចង់បានវាតាមវិធីណា?';

  @override
  String get vehicleDetailsAutoLoan => 'បង់រំលោះ';

  @override
  String get vehicleDetailsDailyLoan => 'បង់រំលោះ ជាប្រចាំថ្ងៃ';

  @override
  String get vehicleDetailsWithDeposit => 'បង់ដោយមានប្រាក់កក់';

  @override
  String get vehicleDetailsRent => 'ជួល';

  @override
  String get vehicleDetailsRentDeposit => 'បង់ប្រាក់កក់';

  @override
  String get vehicleDetailsBuy => 'ទិញ';

  @override
  String get vehicleDetailsPayInFull => 'បង់ពេញ';

  @override
  String get vehicleDetailsUnknown => 'រកមិនឃើញយានយន្តនេះទេ';

  @override
  String get vehicleDetailsLoadError => 'មិនអាចផ្ទុកព័ត៌មានយានយន្តបានទេ';

  @override
  String get vehicleDetailsRetry => 'ព្យាយាមម្តងទៀត';

  @override
  String get vehicleDetailsNextPlaceholder => 'នឹងមកដល់ឆាប់ៗ';

  @override
  String buyHeadline(String vehicle) {
    return 'ទិញ $vehicle';
  }

  @override
  String get buyDiscount => 'បញ្ចុះតម្លៃពេលបង់ពេញ';

  @override
  String get buyYouPay => 'អ្នកបង់';

  @override
  String get buyGift => 'កាដូរបស់អ្នក';

  @override
  String get buyGiftCollect => 'ទទួលវានៅពេលមកយកយាន';

  @override
  String get buyWhere => 'កន្លែងទិញ';

  @override
  String buyOfferEnds(String date, String brand) {
    return 'ការផ្តល់ជូនផុតកំណត់ $date · ការបញ្ចុះតម្លៃ និងកាដូកំណត់ដោយ $brand';
  }

  @override
  String rentHeadline(String vehicle) {
    return 'ជួល $vehicle';
  }

  @override
  String get rentDeposit => 'ប្រាក់កក់ (សងវិញ)';

  @override
  String get rentPayBefore => 'បង់មុនពេលទទួលយាន';

  @override
  String get rentThenPay => 'បន្ទាប់មក បង់រាល់ខែ';

  @override
  String rentPerMonth(String amount) {
    return '$amount / ខែ';
  }

  @override
  String get rentNotOwned => 'វាមិនមែនជារបស់អ្នកទេ · ប្រគល់វិញពេលចប់កិច្ចសន្យា';

  @override
  String get rentTerms => 'លក្ខខណ្ឌជួល';

  @override
  String get rentContract => 'កិច្ចសន្យា';

  @override
  String rentContractMonths(int months) {
    return '$months ខែ';
  }

  @override
  String get rentService => 'សេវាថែទាំ';

  @override
  String get rentServiceIncluded => 'រួមបញ្ចូល';

  @override
  String get rentAtTheEnd => 'នៅពេលចប់';

  @override
  String get rentGiveBack => 'ប្រគល់វិញ';

  @override
  String rentPlanName(String vehicle) {
    return '$vehicle · ជួល';
  }

  @override
  String rentApprovedSubtitle(String vehicle, String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'tukTuk': 'រ៉ឺម៉កអគ្គិសនី',
      'motorbike': 'ម៉ូតូអគ្គិសនី',
      'car': 'រថយន្តអគ្គិសនី',
      'other': 'យានយន្តអគ្គិសនី',
    });
    return '$vehicle $_temp0 · ជួល';
  }

  @override
  String get rentPayMonthly => 'បង់រាល់ខែ';

  @override
  String get vehicleListTukTukTitle => 'រ៉ឺម៉កអគ្គិសនី';

  @override
  String get vehicleListScooterTitle => 'ម៉ូតូអគ្គិសនី';

  @override
  String get vehicleListCarTitle => 'រថយន្តអគ្គិសនី';

  @override
  String get vehicleListHeadline => 'ជ្រើសរើសយានយន្ត';

  @override
  String get vehicleListSubtitle => 'ពីដៃគូរបស់ Grab';

  @override
  String get vehicleListTukTuk => 'រ៉ឺម៉ក';

  @override
  String get vehicleListScooter => 'ម៉ូតូ';

  @override
  String get vehicleListCar => 'រថយន្ត';

  @override
  String get vehicleListAll => 'ទាំងអស់';

  @override
  String vehicleListRange(int km) {
    return '$km គ.ម. / សាកពេញ';
  }

  @override
  String get vehicleListLoadError => 'មិនអាចផ្ទុកព័ត៌មានយានយន្តបានទេ';

  @override
  String get vehicleListRetry => 'ព្យាយាមម្តងទៀត';

  @override
  String get commonRetry => 'ព្យាយាមម្តងទៀត';

  @override
  String get commonComingSoon => 'នឹងមកដល់ឆាប់ៗ';

  @override
  String vehicleTypeName(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'tukTuk': 'រ៉ឺម៉ក',
      'motorbike': 'ម៉ូតូ',
      'car': 'រថយន្ត',
      'other': 'យានយន្ត',
    });
    return '$_temp0';
  }

  @override
  String get homeEarnings => 'ចំណូល';

  @override
  String get homeGoOnline => 'បើកទទួលការងារ';

  @override
  String get homeGoOffline => 'បិទទទួលការងារ';

  @override
  String get homeOffline => 'អ្នកកំពុងបិទ មិនទទួលការងារ';

  @override
  String get homeOnline => 'អ្នកកំពុងបើក ទទួលការងារ';

  @override
  String get homeAutoAccept => 'ទទួលស្វ័យប្រវត្តិ';

  @override
  String get homeServiceTypes => 'ប្រភេទសេវា';

  @override
  String get homeWorkingCapital => 'ទុនបង្វិល';

  @override
  String get homeMyDestination => 'គោលដៅរបស់ខ្ញុំ';

  @override
  String get homeMore => 'ច្រើនទៀត';

  @override
  String get homeSwitchSave => 'ប្តូរ & សន្សំ';

  @override
  String get homeVehicleTypes => 'ឡាន ម៉ូតូ រ៉ឺម៉ក';

  @override
  String get homeEvTitle => 'EV សន្សំប្រាក់បានរាល់ថ្ងៃ';

  @override
  String get homeEvSubtitle => 'ជ្រើស EV · បង់តិចៗពីចំណូល Grab';

  @override
  String get homeGetStarted => 'ចាប់ផ្ដើម';

  @override
  String get homeMapLayers => 'ស្រទាប់ផែនទី';

  @override
  String get homeProfile => 'ប្រវត្តិរូប';

  @override
  String get homeLoadError => 'មិនអាចផ្ទុកទំព័រដើមបានទេ';

  @override
  String get savingsTitle => 'ប្រាក់សន្សំរបស់ខ្ញុំ';

  @override
  String get savingsHeadline => 'ប្តូរ ហើយសន្សំ';

  @override
  String savingsSubtitle(String vehicle, int km) {
    return '$vehicleរបស់អ្នក · $km គ.ម ក្នុងមួយថ្ងៃ លើដំណើរ Grab';
  }

  @override
  String get savingsYouSave => 'អ្នកសន្សំបានរាល់ថ្ងៃ';

  @override
  String savingsPerDay(String amount) {
    return '$amount / ថ្ងៃ';
  }

  @override
  String savingsMonthly(String amount) {
    return 'ប្រហែល $amount ក្នុងមួយខែ';
  }

  @override
  String savingsNowPetrol(String fuel, String vehicle) {
    return 'ឥឡូវ · $vehicle$fuel';
  }

  @override
  String savingsWithEv(String vehicle) {
    return 'ជាមួយ$vehicleអគ្គិសនី';
  }

  @override
  String get savingsEarned => 'ចំណូល';

  @override
  String savingsPetrol(String fuel) {
    String _temp0 = intl.Intl.selectLogic(fuel, {
      'petrol': 'សាំង',
      'diesel': 'ម៉ាស៊ូត',
      'lpg': 'ហ្គាស',
      'electric': 'សាកថ្ម',
      'other': 'ប្រេង',
    });
    return '$_temp0';
  }

  @override
  String get savingsCharging => 'សាកថ្ម';

  @override
  String get savingsYouKeep => 'អ្នកនៅសល់';

  @override
  String savingsCost(String amount) {
    return '− $amount';
  }

  @override
  String get savingsTestDrive => 'ចង់សាកបើកតែប៉ុណ្ណោះ? មើលព្រឹត្តិការណ៍ ›';

  @override
  String get savingsFuelSpend => 'មិនត្រឹមត្រូវ? បញ្ចូលចំណាយប្រេងប្រចាំថ្ងៃ ›';

  @override
  String savingsSeeEvs(String vehicle) {
    return 'មើល EV សម្រាប់$vehicleរបស់អ្នក';
  }

  @override
  String get savingsLoadError => 'មិនអាចផ្ទុកប្រាក់សន្សំរបស់អ្នកបានទេ';

  @override
  String fuelTypeName(String fuel) {
    String _temp0 = intl.Intl.selectLogic(fuel, {
      'petrol': 'សាំង',
      'diesel': 'ម៉ាស៊ូត',
      'lpg': 'ហ្គាស',
      'electric': 'អគ្គិសនី',
      'other': 'សាំង',
    });
    return '$_temp0';
  }

  @override
  String get homeStatusError =>
      'មិនអាចប្តូរស្ថានភាពរបស់អ្នកបានទេ។ សូមព្យាយាមម្តងទៀត។';

  @override
  String get switchSaveYouCouldSave => 'អ្នកអាចសន្សំបាន';

  @override
  String get switchSaveEveryDay => 'រាល់ថ្ងៃ';

  @override
  String get switchSaveSeeSavings => 'មើលប្រាក់សន្សំ';

  @override
  String get switchSaveNotSure => 'មិនទាន់ប្រាកដ?';

  @override
  String get switchSaveTryOne => 'សាកបើកសិន';

  @override
  String get switchSaveSeeTestDrives => 'មើលការសាកបើក';

  @override
  String get savingsHowLink => 'របៀបដែលយើងគណនា ›';

  @override
  String get savingsHowTitle => 'របៀបដែលយើងគណនា';

  @override
  String savingsHowDistance(int km) {
    return 'អ្នកបើកប្រហែល $km គ.ម ក្នុងមួយថ្ងៃ លើ Grab';
  }

  @override
  String savingsHowRate(int km, String rate) {
    return '$km គ.ម × ប្រហែល $rate';
  }

  @override
  String get savingsHowSaveEachDay => 'អ្នកសន្សំបានរាល់ថ្ងៃ';

  @override
  String savingsHowMonthly(String amount, int days) {
    return 'ប្រហែល $amount ក្នុងមួយខែ ($days ថ្ងៃ)';
  }

  @override
  String get savingsHowDisclaimer =>
      'ជាការប៉ាន់ស្មាន។ ចំណាយពិតរបស់អ្នកអាចខុសគ្នា។';

  @override
  String get savingsHowGotIt => 'យល់ហើយ';

  @override
  String get fuelSpendTitle => 'ចំណាយប្រេងប្រចាំថ្ងៃរបស់អ្នក';

  @override
  String fuelSpendBody(String fuel) {
    return 'តើអ្នកចំណាយលើ$fuelប៉ុន្មាន ក្នុងមួយថ្ងៃធ្វើការធម្មតា?';
  }

  @override
  String get fuelSpendLabel => 'ដុល្លារ ក្នុងមួយថ្ងៃ';

  @override
  String get fuelSpendInvalid => 'បញ្ចូលចំនួនពី \$0.01 ដល់ \$1,000';

  @override
  String get fuelSpendSave => 'រក្សាទុក';

  @override
  String get fuelSpendSaveError => 'មិនអាចរក្សាទុកបានទេ។ សូមព្យាយាមម្តងទៀត។';

  @override
  String get suggestedForYou => 'ណែនាំសម្រាប់អ្នក';

  @override
  String get suggestedStartByRenting => 'ចាប់ផ្តើមដោយការជួល';

  @override
  String suggestedTitle(String option, String amount) {
    return '$option · $amount / ថ្ងៃ';
  }

  @override
  String suggestedReason(int percent, String earnings, String keep) {
    return '$percent% នៃចំណូល $earnings ក្នុងមួយថ្ងៃ · អ្នកនៅសល់ $keep។';
  }

  @override
  String get suggestedLowDeposit => 'ប្រាក់កក់ទាប សមនឹងចំណូលរបស់អ្នក។';

  @override
  String get suggestedFits => 'សមនឹងចំណូលរបស់អ្នក។';

  @override
  String get vehicleDetailsOtherWays => 'វិធីផ្សេងទៀត';

  @override
  String suggestedTitleMonthly(String option, String amount) {
    return '$option · $amount / ខែ';
  }

  @override
  String suggestedAboutDaily(String amount) {
    return 'ប្រហែល $amount ក្នុងមួយថ្ងៃ';
  }

  @override
  String get checkApplyAlreadyApplied =>
      'អ្នកបានដាក់ពាក្យសុំបង់រំលោះប្រចាំថ្ងៃរួចហើយ ដូច្នេះមិនអាចដាក់ម្តងទៀតបានទេពេលនេះ។';

  @override
  String get applicationPendingHeadline => 'Grab កំពុងពិនិត្យនៅឡើយ';

  @override
  String get applicationPendingBody => 'យើងនឹងផ្ញើសារទៅអ្នក នៅពេលមានចម្លើយ។';

  @override
  String get applicationPendingCheckAgain => 'ពិនិត្យម្តងទៀត';

  @override
  String get applicationRejectedHeadline =>
      'ពាក្យសុំរបស់អ្នកមិនត្រូវបានអនុម័តទេ';

  @override
  String get applicationRejectedHome => 'ត្រឡប់ទៅទំព័រដើម';

  @override
  String rejectionDocumentExpired(String document) {
    return '$documentរបស់អ្នកផុតកំណត់ហើយ។ សូមបន្តសុពលភាពក្នុងកម្មវិធី Grab រួចដាក់ពាក្យម្តងទៀត។';
  }

  @override
  String rejectionDocumentNotVerified(String document) {
    return 'Grab មិនអាចពិនិត្យ$documentរបស់អ្នកបានទេ។ សូមធ្វើបច្ចុប្បន្នភាពក្នុងកម្មវិធី Grab រួចដាក់ពាក្យម្តងទៀត។';
  }

  @override
  String get rejectionPaymentTooHigh =>
      'ការបង់ប្រចាំថ្ងៃខ្ពស់ពេកសម្រាប់ចំណូលរបស់អ្នក។ សាកល្បងយានយន្តថោកជាង ឬការជួល។';

  @override
  String get rejectionNotEnoughHistory =>
      'អ្នកត្រូវបើកជាមួយ Grab បន្ថែមទៀតសិន។ សូមព្យាយាមម្តងទៀតនៅពេលក្រោយ។';

  @override
  String documentName(String document) {
    String _temp0 = intl.Intl.selectLogic(document, {
      'nationalId': 'អត្តសញ្ញាណប័ណ្ណ',
      'drivingLicence': 'ប័ណ្ណបើកបរ',
      'vehicleRegistration': 'ប័ណ្ណកម្មសិទ្ធិយានយន្ត',
      'other': 'ឯកសារ',
    });
    return '$_temp0';
  }

  @override
  String homeApplicationWaitingTitle(String vehicle) {
    return 'បានផ្ញើពាក្យ · $vehicle';
  }

  @override
  String get homeApplicationWaitingBody =>
      'Grab កំពុងពិនិត្យពាក្យសុំបង់រំលោះប្រចាំថ្ងៃរបស់អ្នក។';

  @override
  String homeApplicationApprovedTitle(String vehicle) {
    return 'បានអនុម័ត · $vehicle';
  }

  @override
  String get homeApplicationApprovedBody =>
      'ការបង់រំលោះប្រចាំថ្ងៃរបស់អ្នកត្រូវបានអនុម័ត។ មើលពេលវេលា និងទីកន្លែងទទួល។';

  @override
  String homeApplicationApprovedPickup(String date, String place) {
    return 'មកទទួលនៅថ្ងៃ $date នៅ $place។ ការបង់ចាប់ផ្តើមនៅថ្ងៃបន្ទាប់។';
  }

  @override
  String homeApplicationRejectedTitle(String vehicle) {
    return 'មិនបានអនុម័ត · $vehicle';
  }

  @override
  String get homeApplicationRejectedBody =>
      'ពាក្យសុំរបស់អ្នកមិនត្រូវបានអនុម័តទេ។ មើលមូលហេតុ រួចព្យាយាមម្តងទៀត។';

  @override
  String get homeApplicationView => 'មើលពាក្យសុំ';

  @override
  String get homeApplicationSeeDetails => 'មើលព័ត៌មាន';

  @override
  String get homeApplicationSeeWhy => 'មើលមូលហេតុ';

  @override
  String get homeApplicationChooseAgain => 'ជ្រើសរើសយានយន្តម្តងទៀត';

  @override
  String get homeApplicationOpenError =>
      'មិនអាចបើកពាក្យសុំរបស់អ្នកបានទេ។ សូមព្យាយាមម្តងទៀត។';

  @override
  String get applicationBackToHome => 'ត្រឡប់ទៅទំព័រដើម';

  @override
  String myLoanPayNow(String amount) {
    return 'បង់ $amount';
  }

  @override
  String myLoanPaidMessage(String amount) {
    return 'បានបង់ $amount ពីចំណូល Grab របស់អ្នក។';
  }

  @override
  String get myLoanPayError => 'មិនអាចបង់បានទេ។ សូមព្យាយាមម្តងទៀត។';

  @override
  String get myLoanNothingToPay => 'ពេលនេះមិនមានអ្វីត្រូវបង់ទេ។';

  @override
  String get myLoanPayNote =>
      'ពីចំណូល Grab របស់អ្នក។ ថ្ងៃនេះ និងថ្ងៃខកខានមួយ ប្រសិនបើមាន។';

  @override
  String get myLoanAutoPay => 'បង់ស្វ័យប្រវត្តិពីចំណូល Grab របស់ខ្ញុំ';

  @override
  String myLoanAutoPayOn(String amount) {
    return '$amount ត្រូវកាត់រៀងរាល់ថ្ងៃ។ បង់ថ្ងៃខកខានដោយខ្លួនឯង។';
  }

  @override
  String get myLoanAutoPayOff =>
      'ចុចបង់រៀងរាល់ថ្ងៃ។ ថ្ងៃដែលអ្នកភ្លេច នឹងខកខាន។';

  @override
  String get myLoanAutoPayError =>
      'មិនអាចប្តូរការបង់ស្វ័យប្រវត្តិបានទេ។ សូមព្យាយាមម្តងទៀត។';

  @override
  String myLoanPlanPause(String date, String reason) {
    String _temp0 = intl.Intl.selectLogic(reason, {
      'illness': 'ឈឺ',
      'repair': 'ជួសជុល',
      'other': 'បានព្រមព្រៀងជាមួយ Grab',
    });
    return 'ការបង់ត្រូវផ្អាករហូតដល់ $date ($_temp0)។ មិនចាំបាច់បង់រហូតដល់ពេលនោះទេ។';
  }

  @override
  String myLoanPlanCatchUp(String amount, String date) {
    return 'ការបង់បង្គ្រប់បានព្រមព្រៀងជាមួយ Grab៖ $amount ក្នុងមួយថ្ងៃ រហូតដល់ $date។';
  }

  @override
  String myLoanReminder(String date) {
    return 'Grab បានរំលឹកអ្នកអំពីថ្ងៃខកខាន នៅថ្ងៃ $date។';
  }
}
