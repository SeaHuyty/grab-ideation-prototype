// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get testDriveHeader => 'Switch & Save';

  @override
  String get testDriveListen => 'Listen';

  @override
  String get testDriveComingSoon => 'Coming soon';

  @override
  String get testDriveRetry => 'Try again';

  @override
  String get testDriveLinkFailed => 'Could not open the link';

  @override
  String get testDriveTitle => 'Test drive events';

  @override
  String get testDriveEvsForYou => 'EVs for you';

  @override
  String get testDrivePickedForYou => 'Picked for your tuk-tuk';

  @override
  String get testDrivePlace => 'Place';

  @override
  String get testDriveDates => 'Dates';

  @override
  String testDriveUntil(String date) {
    return 'Until $date';
  }

  @override
  String get testDriveStories => 'Meet the EVs and their Grab drivers';

  @override
  String get testDriveNoEvents => 'No test drive events right now';

  @override
  String get testDriveLoadError => 'Could not load the events';

  @override
  String get testDriveDetailsHeader => 'Test drive';

  @override
  String get testDriveModels => 'Models';

  @override
  String get testDriveBooking => 'Booking';

  @override
  String get testDriveBookingNotNeeded => 'Not needed · just come';

  @override
  String get testDriveBookingNeeded => 'Needed';

  @override
  String get testDriveBring => 'Bring';

  @override
  String get testDriveOpenMaps => 'Open in Google Maps';

  @override
  String get dailyLoanTitle => 'Daily auto-loan';

  @override
  String dailyLoanHeadline(String vehicle) {
    return '$vehicle can be yours';
  }

  @override
  String get dailyLoanListen => 'Listen';

  @override
  String get dailyLoanPrice => 'Price';

  @override
  String dailyLoanDeposit(int percent) {
    return 'Deposit $percent%';
  }

  @override
  String get dailyLoanPayToday => 'You pay today';

  @override
  String dailyLoanEarnings(String amount) {
    return 'Your daily earnings · $amount';
  }

  @override
  String get dailyLoanThenPay => 'Then pay every day';

  @override
  String dailyLoanPerDay(String amount) {
    return '$amount / day';
  }

  @override
  String dailyLoanTerms(String brand, int months) {
    return 'Taken from Grab earnings · Grab pays $brand monthly · $months months';
  }

  @override
  String get dailyLoanContinue => 'Continue';

  @override
  String get dailyLoanLoadError => 'Could not load the loan';

  @override
  String get dailyLoanRetry => 'Try again';

  @override
  String get loanUnknownVehicle => 'We could not find a loan for this vehicle';

  @override
  String get compareLoanTitle => 'Auto-loan';

  @override
  String get compareLoanHeadline => 'What you need to pay';

  @override
  String compareLoanVehicle(String vehicle, String price) {
    return '$vehicle · $price';
  }

  @override
  String compareLoanBrandTitle(String brand) {
    return '$brand offer';
  }

  @override
  String get compareLoanBrandTag => 'Brand';

  @override
  String compareLoanBankTitle(String bank) {
    return '$bank Bank';
  }

  @override
  String get compareLoanLowestTag => 'Lowest bank rate';

  @override
  String get compareLoanPayUpfront => 'Pay upfront';

  @override
  String get compareLoanAutoLoan => 'Auto-loan';

  @override
  String get compareLoanBank => 'Bank';

  @override
  String get compareLoanInterest => 'Interest';

  @override
  String compareLoanInterestPerYear(String percent) {
    return '$percent% / year';
  }

  @override
  String get compareLoanMonthly => 'Monthly';

  @override
  String compareLoanMonthlyTerms(String amount, int years) {
    String _temp0 = intl.Intl.pluralLogic(
      years,
      locale: localeName,
      other: '$years years',
      one: '1 year',
    );
    return '$amount / month · $_temp0';
  }

  @override
  String get compareLoanBadCbc => 'Bad CBC';

  @override
  String get compareLoanAccepted => 'Accepted';

  @override
  String get compareLoanNotAccepted => 'Not accepted';

  @override
  String compareLoanApply(String name) {
    return 'Apply · $name';
  }

  @override
  String get compareLoanLoadError => 'Could not load the loan offers';

  @override
  String get compareLoanRetry => 'Try again';

  @override
  String get checkApplyTitle => 'Auto-loan';

  @override
  String get checkApplyHeadline => 'Check and apply';

  @override
  String get checkApplySubtitle => 'Already filled in from your Grab record';

  @override
  String get checkApplyDetails => 'Your details';

  @override
  String get checkApplyFromGrab => 'From Grab';

  @override
  String get checkApplyName => 'Name';

  @override
  String get checkApplyPhone => 'Phone';

  @override
  String get checkApplyDriving => 'Driving with Grab';

  @override
  String checkApplyDrivingTime(int years, int months) {
    String _temp0 = intl.Intl.pluralLogic(
      years,
      locale: localeName,
      other: '$years yrs',
      one: '1 yr',
    );
    return '$_temp0 $months mo';
  }

  @override
  String get checkApplyRating => 'Rating';

  @override
  String checkApplyRatingValue(String rating, int max) {
    return '$rating / $max';
  }

  @override
  String get checkApplyEarnings => 'Avg. earnings';

  @override
  String checkApplyPerDay(String amount) {
    return '$amount / day';
  }

  @override
  String get checkApplyPlan => 'Your plan';

  @override
  String checkApplyPlanName(String vehicle) {
    return '$vehicle · daily auto-loan';
  }

  @override
  String checkApplyPlanTerms(String amount, int months) {
    return '$amount / day · from Grab earnings · $months months';
  }

  @override
  String checkApplyConsent(String brand) {
    return 'I agree that Grab can send these details to $brand';
  }

  @override
  String get checkApplyApply => 'Apply';

  @override
  String get checkApplyLoadError => 'Could not load the loan';

  @override
  String get checkApplyRetry => 'Try again';

  @override
  String get applicationSentTitle => 'Auto-loan';

  @override
  String get applicationSentHeadline => 'Application sent';

  @override
  String get applicationSentSubtitle => 'Grab is checking your application';

  @override
  String get applicationSentAnswerIn => 'Answer in';

  @override
  String get applicationSentToday => 'Today';

  @override
  String get applicationSentMessage =>
      'We will message you · no need to keep checking';

  @override
  String get applicationSentApplied => 'Applied';

  @override
  String applicationSentAppliedTime(String time) {
    return 'Today $time';
  }

  @override
  String get applicationSentGrabCheck => 'Grab check';

  @override
  String get applicationSentInProgress => 'In progress';

  @override
  String get applicationSentAnswer => 'Answer + what to bring';

  @override
  String get applicationSentOk => 'OK';

  @override
  String get applicationSentSendError =>
      'Could not send your application. Try again.';

  @override
  String get applicationApprovedTitle => 'Auto-loan';

  @override
  String get applicationApprovedHeadline => 'Approved!';

  @override
  String applicationApprovedSubtitle(String vehicle, String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'tukTuk': 'electric tuk-tuk',
      'motorbike': 'electric motorbike',
      'car': 'electric car',
      'other': 'electric vehicle',
    });
    return '$vehicle $_temp0 · daily auto-loan';
  }

  @override
  String get applicationApprovedPayDaily => 'You pay every day';

  @override
  String get applicationApprovedFromEarnings =>
      'Auto-pay from Grab earnings, or pay in the app';

  @override
  String applicationApprovedPickup(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'tukTuk': 'tuk-tuk',
      'motorbike': 'motorbike',
      'car': 'car',
      'other': 'vehicle',
    });
    return 'Pick up your $_temp0';
  }

  @override
  String applicationApprovedPickupDetails(String date, String place) {
    return '$date · $place';
  }

  @override
  String get applicationApprovedWhatToBring => 'What to bring';

  @override
  String get applicationApprovedLoadError => 'Could not load the loan';

  @override
  String get applicationApprovedRetry => 'Try again';

  @override
  String get whatToBringTitle => 'What to bring';

  @override
  String whatToBringBrandHeadline(String brand) {
    return 'Visit $brand to finish';
  }

  @override
  String get whatToBringBankHeadline => 'Visit the bank';

  @override
  String get whatToBringContactBrand => 'Contact the brand';

  @override
  String get whatToBringContactBank => 'Contact the bank';

  @override
  String whatToBringContact(String person, String phone) {
    return '$person · $phone';
  }

  @override
  String get whatToBringCall => 'Call';

  @override
  String get whatToBringTelegram => 'Telegram';

  @override
  String get whatToBringIdCard => 'ID card';

  @override
  String get whatToBringIdCardDetail => 'The name must match your Grab account';

  @override
  String get whatToBringFamilyBook => 'Family book';

  @override
  String get whatToBringFamilyBookDetail => 'Bring the original, not a copy';

  @override
  String whatToBringUpfront(String amount) {
    return 'Upfront payment · $amount';
  }

  @override
  String get whatToBringUpfrontDetail => 'Cash or ABA Pay at the showroom';

  @override
  String get whatToBringEarnings => 'Grab earnings · last 3 months';

  @override
  String get whatToBringEarningsDetail =>
      'Download it from Grab Driver › Earnings';

  @override
  String whatToBringAddress(String address, String distance) {
    return '$address · $distance km';
  }

  @override
  String get whatToBringOpenMap => 'Open in Google Maps ›';

  @override
  String get whatToBringDone => 'Done';

  @override
  String get whatToBringComingSoon => 'Coming soon';

  @override
  String get whatToBringLoadError => 'Could not load the details';

  @override
  String get whatToBringRetry => 'Try again';

  @override
  String myLoanVehicle(String vehicle, String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'tukTuk': 'tuk-tuk',
      'motorbike': 'motorbike',
      'car': 'car',
      'other': 'vehicle',
    });
    return '$vehicle $_temp0';
  }

  @override
  String myLoanDaysMissed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days missed',
      one: '1 day missed',
    );
    return '$_temp0';
  }

  @override
  String myLoanCardTitle(String vehicle) {
    return 'My loan · $vehicle';
  }

  @override
  String myLoanCardCatchUp(String amount) {
    return '$amount to catch up · no fine';
  }

  @override
  String get myLoanCardNoMissedDays => 'No missed days';

  @override
  String myLoanCardDetails(String paid, String left, String daily) {
    return 'Paid $paid · $left left · $daily a day from earnings';
  }

  @override
  String get myLoanCardSeeDays => 'See payment days';

  @override
  String get myLoanTitle => 'My loan';

  @override
  String myLoanPerDay(String vehicle, String amount) {
    return '$vehicle · $amount a day';
  }

  @override
  String myLoanPaid(String amount) {
    return 'Paid $amount';
  }

  @override
  String myLoanProgress(int days, String left, int months) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    String _temp1 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: '$months months',
      one: '1 month',
    );
    return '$_temp0 paid · $left left · about $_temp1';
  }

  @override
  String get myLoanWeekdays => 'S,M,T,W,T,F,S';

  @override
  String get myLoanLegendPaid => 'Paid';

  @override
  String get myLoanLegendMissed => 'Missed';

  @override
  String get myLoanLegendToday => 'Today';

  @override
  String myLoanYouMissed(int count, String dates) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return 'You missed $_temp0 ($dates)';
  }

  @override
  String myLoanSeeCatchUp(String amount) {
    return '$amount to catch up. No fine. See how it works ›';
  }

  @override
  String get myLoanHowTitle => 'How daily payments work';

  @override
  String myLoanHowDaily(String amount) {
    return 'With auto-pay, $amount is taken from your Grab earnings each day. Or turn it off and pay in the app.';
  }

  @override
  String get myLoanHowGrey => 'Grey days are still to come.';

  @override
  String myLoanHowMissed(String amount) {
    return 'If you pay yourself and haven\'t paid $amount by midnight, the day shows as missed and carries over.';
  }

  @override
  String get myLoanDone => 'Done';

  @override
  String get missedPaymentsTitle => 'Missed payments';

  @override
  String missedPaymentsSummary(String amount, String dates) {
    return '$amount to catch up · $dates';
  }

  @override
  String missedPaymentsDays(String others, String last) {
    return '$others and $last';
  }

  @override
  String get missedPaymentsHowTitle => 'How you catch up';

  @override
  String missedPaymentsToday(String date) {
    return 'Today · $date';
  }

  @override
  String missedPaymentsCatchUpDay(String daily, String total) {
    return '$daily + $daily catch-up = $total';
  }

  @override
  String missedPaymentsBackOnTrack(String daily) {
    return '$daily · back on track';
  }

  @override
  String missedPaymentsNoFine(String amount) {
    return 'No fine. We never take more than $amount a day.';
  }

  @override
  String get missedPaymentsThreeDaysTitle => 'If you miss 3 days in a row';

  @override
  String missedPaymentsThreeDaysBody(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'tukTuk': 'tuk-tuk',
      'motorbike': 'motorbike',
      'car': 'car',
      'other': 'vehicle',
    });
    return 'Grab will call you. Together you can agree a catch-up plan or a short pause, for example if you are sick or the $_temp0 is in repair.';
  }

  @override
  String get missedPaymentsChat => 'Need a pause? Chat with Grab ›';

  @override
  String get missedPaymentsCall => 'Call Grab support';

  @override
  String get vehicleDetailsFullPrice => 'Full price';

  @override
  String get vehicleDetailsBattery => 'Battery';

  @override
  String vehicleDetailsBatteryValue(String amount) {
    return '$amount kWh';
  }

  @override
  String get vehicleDetailsCharging => 'Charging time';

  @override
  String vehicleDetailsChargingValue(int minutes, int hours) {
    return 'Fast $minutes min · home $hours h';
  }

  @override
  String vehicleDetailsChargingFast(int minutes) {
    return 'Fast $minutes min';
  }

  @override
  String vehicleDetailsChargingHome(int hours) {
    return 'Home $hours h';
  }

  @override
  String get vehicleDetailsRange => 'Range on full charge';

  @override
  String vehicleDetailsRangeValue(int km) {
    return '$km km';
  }

  @override
  String get vehicleDetailsHowToGet => 'How do you want to get it?';

  @override
  String get vehicleDetailsAutoLoan => 'Auto-loan';

  @override
  String get vehicleDetailsDailyLoan => 'Daily auto-loan';

  @override
  String get vehicleDetailsWithDeposit => 'Pay with a deposit';

  @override
  String get vehicleDetailsRent => 'Rent';

  @override
  String get vehicleDetailsRentDeposit => 'Pay a deposit';

  @override
  String get vehicleDetailsBuy => 'Buy';

  @override
  String get vehicleDetailsPayInFull => 'Pay in full';

  @override
  String get vehicleDetailsUnknown => 'We could not find this vehicle';

  @override
  String get vehicleDetailsLoadError => 'Could not load the vehicle';

  @override
  String get vehicleDetailsRetry => 'Try again';

  @override
  String get vehicleDetailsNextPlaceholder => 'Coming soon';

  @override
  String buyHeadline(String vehicle) {
    return 'Buy the $vehicle';
  }

  @override
  String get buyDiscount => 'Pay-in-full discount';

  @override
  String get buyYouPay => 'You pay';

  @override
  String get buyGift => 'Your gift';

  @override
  String get buyGiftCollect => 'Collect it when you pick up';

  @override
  String get buyWhere => 'Where to buy';

  @override
  String buyOfferEnds(String date, String brand) {
    return 'Offer ends $date · discount and gift set by $brand';
  }

  @override
  String rentHeadline(String vehicle) {
    return 'Rent the $vehicle';
  }

  @override
  String get rentDeposit => 'Deposit (refundable)';

  @override
  String get rentPayBefore => 'Pay before you get it';

  @override
  String get rentThenPay => 'Then pay every month';

  @override
  String rentPerMonth(String amount) {
    return '$amount / month';
  }

  @override
  String get rentNotOwned =>
      'You don\'t own it · give it back when the contract ends';

  @override
  String get rentTerms => 'Rent terms';

  @override
  String get rentContract => 'Contract';

  @override
  String rentContractMonths(int months) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: '$months months',
      one: '1 month',
    );
    return '$_temp0';
  }

  @override
  String get rentService => 'Service';

  @override
  String get rentServiceIncluded => 'Included';

  @override
  String get rentAtTheEnd => 'At the end';

  @override
  String get rentGiveBack => 'Give it back';

  @override
  String rentPlanName(String vehicle) {
    return '$vehicle · rent';
  }

  @override
  String rentApprovedSubtitle(String vehicle, String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'tukTuk': 'electric tuk-tuk',
      'motorbike': 'electric motorbike',
      'car': 'electric car',
      'other': 'electric vehicle',
    });
    return '$vehicle $_temp0 · rent';
  }

  @override
  String get rentPayMonthly => 'You pay every month';

  @override
  String get vehicleListTukTukTitle => 'Electric tuk-tuk';

  @override
  String get vehicleListScooterTitle => 'Electric scooter';

  @override
  String get vehicleListCarTitle => 'Electric car';

  @override
  String get vehicleListHeadline => 'Choose a vehicle';

  @override
  String get vehicleListSubtitle => 'From Grab partners';

  @override
  String get vehicleListTukTuk => 'Tuk-tuk';

  @override
  String get vehicleListScooter => 'Scooter';

  @override
  String get vehicleListCar => 'Car';

  @override
  String get vehicleListAll => 'All';

  @override
  String vehicleListRange(int km) {
    return '$km km / full charge';
  }

  @override
  String get vehicleListLoadError => 'Could not load the vehicles';

  @override
  String get vehicleListRetry => 'Try again';

  @override
  String get commonRetry => 'Try again';

  @override
  String get commonComingSoon => 'Coming soon';

  @override
  String vehicleTypeName(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'tukTuk': 'tuk-tuk',
      'motorbike': 'motorbike',
      'car': 'car',
      'other': 'vehicle',
    });
    return '$_temp0';
  }

  @override
  String get homeEarnings => 'Earnings';

  @override
  String get homeGoOnline => 'Go Online';

  @override
  String get homeGoOffline => 'Go Offline';

  @override
  String get homeOffline => 'You\'re offline.';

  @override
  String get homeOnline => 'You\'re online.';

  @override
  String get homeAutoAccept => 'Auto Accept';

  @override
  String get homeServiceTypes => 'Service types';

  @override
  String get homeWorkingCapital => 'Working Capital';

  @override
  String get homeMyDestination => 'My Destination';

  @override
  String get homeMore => 'More';

  @override
  String get homeSwitchSave => 'Switch & Save';

  @override
  String get homeVehicleTypes => 'Car · Moto · Tuk-tuk';

  @override
  String get homeEvTitle => 'Save every day with an EV';

  @override
  String get homeEvSubtitle => 'Choose an EV · Pay daily from earnings';

  @override
  String get homeGetStarted => 'Get started';

  @override
  String get homeMapLayers => 'Map layers';

  @override
  String get homeProfile => 'Profile';

  @override
  String get homeLoadError => 'Could not load your home screen';

  @override
  String get savingsTitle => 'My savings';

  @override
  String get savingsHeadline => 'Switch and save';

  @override
  String savingsSubtitle(String vehicle, int km) {
    return 'Your $vehicle · $km km a day on Grab trips';
  }

  @override
  String get savingsYouSave => 'You save every day';

  @override
  String savingsPerDay(String amount) {
    return '$amount / day';
  }

  @override
  String savingsMonthly(String amount) {
    return 'About $amount a month';
  }

  @override
  String savingsNowPetrol(String fuel, String vehicle) {
    return 'Now · $fuel $vehicle';
  }

  @override
  String savingsWithEv(String vehicle) {
    return 'With an electric $vehicle';
  }

  @override
  String get savingsEarned => 'Earned';

  @override
  String savingsPetrol(String fuel) {
    String _temp0 = intl.Intl.selectLogic(fuel, {
      'petrol': 'Petrol',
      'diesel': 'Diesel',
      'lpg': 'LPG',
      'electric': 'Charging',
      'other': 'Fuel',
    });
    return '$_temp0';
  }

  @override
  String get savingsCharging => 'Charging';

  @override
  String get savingsYouKeep => 'You keep';

  @override
  String savingsCost(String amount) {
    return '− $amount';
  }

  @override
  String get savingsTestDrive => 'Just want a test drive? See events ›';

  @override
  String get savingsFuelSpend => 'Not right? Enter your daily fuel spend ›';

  @override
  String savingsSeeEvs(String vehicle) {
    return 'See EVs for your $vehicle';
  }

  @override
  String get savingsLoadError => 'Could not load your savings';

  @override
  String fuelTypeName(String fuel) {
    String _temp0 = intl.Intl.selectLogic(fuel, {
      'petrol': 'petrol',
      'diesel': 'diesel',
      'lpg': 'LPG',
      'electric': 'electric',
      'other': 'petrol',
    });
    return '$_temp0';
  }

  @override
  String get homeStatusError => 'Could not change your status. Try again.';

  @override
  String get switchSaveYouCouldSave => 'You could save';

  @override
  String get switchSaveEveryDay => 'every day';

  @override
  String get switchSaveSeeSavings => 'See your savings';

  @override
  String get switchSaveNotSure => 'Not sure yet?';

  @override
  String get switchSaveTryOne => 'Try one first';

  @override
  String get switchSaveSeeTestDrives => 'See test drives';

  @override
  String get savingsHowLink => 'How we calculated this ›';

  @override
  String get savingsHowTitle => 'How we calculated this';

  @override
  String savingsHowDistance(int km) {
    return 'You drive about $km km a day on Grab';
  }

  @override
  String savingsHowRate(int km, String rate) {
    return '$km km × about $rate';
  }

  @override
  String get savingsHowSaveEachDay => 'You save each day';

  @override
  String savingsHowMonthly(String amount, int days) {
    return 'About $amount a month ($days days)';
  }

  @override
  String get savingsHowDisclaimer => 'Estimates. Your real costs may differ.';

  @override
  String get savingsHowGotIt => 'Got it';

  @override
  String get fuelSpendTitle => 'Your daily fuel spend';

  @override
  String fuelSpendBody(String fuel) {
    return 'How much do you spend on $fuel on a usual working day?';
  }

  @override
  String get fuelSpendLabel => 'US dollars a day';

  @override
  String get fuelSpendInvalid => 'Enter an amount from \$0.01 to \$1,000';

  @override
  String get fuelSpendSave => 'Save';

  @override
  String get fuelSpendSaveError => 'Could not save. Try again.';

  @override
  String get suggestedForYou => 'Suggested for you';

  @override
  String get suggestedStartByRenting => 'Start by renting';

  @override
  String suggestedTitle(String option, String amount) {
    return '$option · $amount / day';
  }

  @override
  String suggestedReason(int percent, String earnings, String keep) {
    return '$percent% of your $earnings a day · you still keep $keep.';
  }

  @override
  String get suggestedLowDeposit => 'Low deposit, fits your earnings.';

  @override
  String get suggestedFits => 'Fits your earnings.';

  @override
  String get vehicleDetailsOtherWays => 'Other ways';

  @override
  String suggestedTitleMonthly(String option, String amount) {
    return '$option · $amount / month';
  }

  @override
  String suggestedAboutDaily(String amount) {
    return 'About $amount a day';
  }

  @override
  String get checkApplyAlreadyApplied =>
      'You already applied for a daily auto-loan, so you can\'t apply again for now.';

  @override
  String get applicationPendingHeadline => 'Grab is still checking';

  @override
  String get applicationPendingBody =>
      'We\'ll send you a message when there\'s an answer.';

  @override
  String get applicationPendingCheckAgain => 'Check again';

  @override
  String get applicationRejectedHeadline => 'Your application wasn\'t approved';

  @override
  String get applicationRejectedHome => 'Back to home';

  @override
  String rejectionDocumentExpired(String document) {
    return 'Your $document has expired. Renew it in the Grab app, then apply again.';
  }

  @override
  String rejectionDocumentNotVerified(String document) {
    return 'Grab couldn\'t check your $document. Update it in the Grab app, then apply again.';
  }

  @override
  String get rejectionPaymentTooHigh =>
      'The daily payment is too high for your earnings. Try a cheaper vehicle, or renting.';

  @override
  String get rejectionNotEnoughHistory =>
      'You need more time driving with Grab first. Try again later.';

  @override
  String documentName(String document) {
    String _temp0 = intl.Intl.selectLogic(document, {
      'nationalId': 'national ID',
      'drivingLicence': 'driving licence',
      'vehicleRegistration': 'vehicle registration',
      'other': 'document',
    });
    return '$_temp0';
  }

  @override
  String homeApplicationWaitingTitle(String vehicle) {
    return 'Application sent · $vehicle';
  }

  @override
  String get homeApplicationWaitingBody =>
      'Grab is checking your daily auto-loan application.';

  @override
  String homeApplicationApprovedTitle(String vehicle) {
    return 'Approved · $vehicle';
  }

  @override
  String get homeApplicationApprovedBody =>
      'Your daily auto-loan is approved. See when and where to collect it.';

  @override
  String homeApplicationApprovedPickup(String date, String place) {
    return 'Collect it on $date at $place. Payments start the day after.';
  }

  @override
  String homeApplicationRejectedTitle(String vehicle) {
    return 'Not approved · $vehicle';
  }

  @override
  String get homeApplicationRejectedBody =>
      'Your application wasn\'t approved. See why, then try again.';

  @override
  String get homeApplicationView => 'View application';

  @override
  String get homeApplicationSeeDetails => 'See details';

  @override
  String get homeApplicationSeeWhy => 'See why';

  @override
  String get homeApplicationChooseAgain => 'Choose a vehicle again';

  @override
  String get homeApplicationOpenError =>
      'Couldn\'t open your application. Try again.';

  @override
  String get applicationBackToHome => 'Back to home';

  @override
  String myLoanPayNow(String amount) {
    return 'Pay $amount';
  }

  @override
  String myLoanPaidMessage(String amount) {
    return 'Paid $amount from your Grab earnings.';
  }

  @override
  String get myLoanPayError => 'Couldn\'t pay. Try again.';

  @override
  String get myLoanNothingToPay => 'Nothing to pay right now.';

  @override
  String get myLoanPayNote =>
      'From your Grab earnings. Today, and one missed day if you have one.';

  @override
  String get myLoanAutoPay => 'Auto-pay from my Grab earnings';

  @override
  String myLoanAutoPayOn(String amount) {
    return '$amount is taken each day. Pay missed days yourself.';
  }

  @override
  String get myLoanAutoPayOff =>
      'Tap Pay each day. A day you forget is missed.';

  @override
  String get myLoanAutoPayError => 'Couldn\'t change auto-pay. Try again.';

  @override
  String myLoanPlanPause(String date, String reason) {
    String _temp0 = intl.Intl.selectLogic(reason, {
      'illness': 'illness',
      'repair': 'repair',
      'other': 'agreed with Grab',
    });
    return 'Payments paused until $date ($_temp0). Nothing is due until then.';
  }

  @override
  String myLoanPlanCatchUp(String amount, String date) {
    return 'Catch-up agreed with Grab: $amount a day until $date.';
  }

  @override
  String myLoanReminder(String date) {
    return 'Grab reminded you about missed days on $date.';
  }
}
