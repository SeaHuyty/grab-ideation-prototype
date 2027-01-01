import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_km.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('km'),
  ];

  /// No description provided for @testDriveHeader.
  ///
  /// In en, this message translates to:
  /// **'Switch & Save'**
  String get testDriveHeader;

  /// No description provided for @testDriveListen.
  ///
  /// In en, this message translates to:
  /// **'Listen'**
  String get testDriveListen;

  /// No description provided for @testDriveComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get testDriveComingSoon;

  /// No description provided for @testDriveRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get testDriveRetry;

  /// No description provided for @testDriveLinkFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open the link'**
  String get testDriveLinkFailed;

  /// No description provided for @testDriveTitle.
  ///
  /// In en, this message translates to:
  /// **'Test drive events'**
  String get testDriveTitle;

  /// No description provided for @testDriveEvsForYou.
  ///
  /// In en, this message translates to:
  /// **'EVs for you'**
  String get testDriveEvsForYou;

  /// No description provided for @testDrivePickedForYou.
  ///
  /// In en, this message translates to:
  /// **'Picked for your tuk-tuk'**
  String get testDrivePickedForYou;

  /// No description provided for @testDrivePlace.
  ///
  /// In en, this message translates to:
  /// **'Place'**
  String get testDrivePlace;

  /// No description provided for @testDriveDates.
  ///
  /// In en, this message translates to:
  /// **'Dates'**
  String get testDriveDates;

  /// No description provided for @testDriveUntil.
  ///
  /// In en, this message translates to:
  /// **'Until {date}'**
  String testDriveUntil(String date);

  /// No description provided for @testDriveStories.
  ///
  /// In en, this message translates to:
  /// **'Meet the EVs and their Grab drivers'**
  String get testDriveStories;

  /// No description provided for @testDriveNoEvents.
  ///
  /// In en, this message translates to:
  /// **'No test drive events right now'**
  String get testDriveNoEvents;

  /// No description provided for @testDriveLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load the events'**
  String get testDriveLoadError;

  /// No description provided for @testDriveDetailsHeader.
  ///
  /// In en, this message translates to:
  /// **'Test drive'**
  String get testDriveDetailsHeader;

  /// No description provided for @testDriveModels.
  ///
  /// In en, this message translates to:
  /// **'Models'**
  String get testDriveModels;

  /// No description provided for @testDriveBooking.
  ///
  /// In en, this message translates to:
  /// **'Booking'**
  String get testDriveBooking;

  /// No description provided for @testDriveBookingNotNeeded.
  ///
  /// In en, this message translates to:
  /// **'Not needed · just come'**
  String get testDriveBookingNotNeeded;

  /// No description provided for @testDriveBookingNeeded.
  ///
  /// In en, this message translates to:
  /// **'Needed'**
  String get testDriveBookingNeeded;

  /// No description provided for @testDriveBring.
  ///
  /// In en, this message translates to:
  /// **'Bring'**
  String get testDriveBring;

  /// No description provided for @testDriveOpenMaps.
  ///
  /// In en, this message translates to:
  /// **'Open in Google Maps'**
  String get testDriveOpenMaps;

  /// No description provided for @dailyLoanTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily auto-loan'**
  String get dailyLoanTitle;

  /// No description provided for @dailyLoanHeadline.
  ///
  /// In en, this message translates to:
  /// **'{vehicle} can be yours'**
  String dailyLoanHeadline(String vehicle);

  /// No description provided for @dailyLoanListen.
  ///
  /// In en, this message translates to:
  /// **'Listen'**
  String get dailyLoanListen;

  /// No description provided for @dailyLoanPrice.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get dailyLoanPrice;

  /// No description provided for @dailyLoanDeposit.
  ///
  /// In en, this message translates to:
  /// **'Deposit {percent}%'**
  String dailyLoanDeposit(int percent);

  /// No description provided for @dailyLoanPayToday.
  ///
  /// In en, this message translates to:
  /// **'You pay today'**
  String get dailyLoanPayToday;

  /// No description provided for @dailyLoanEarnings.
  ///
  /// In en, this message translates to:
  /// **'Your daily earnings · {amount}'**
  String dailyLoanEarnings(String amount);

  /// No description provided for @dailyLoanThenPay.
  ///
  /// In en, this message translates to:
  /// **'Then pay every day'**
  String get dailyLoanThenPay;

  /// No description provided for @dailyLoanPerDay.
  ///
  /// In en, this message translates to:
  /// **'{amount} / day'**
  String dailyLoanPerDay(String amount);

  /// No description provided for @dailyLoanTerms.
  ///
  /// In en, this message translates to:
  /// **'Taken from Grab earnings · Grab pays {brand} monthly · {months} months'**
  String dailyLoanTerms(String brand, int months);

  /// No description provided for @dailyLoanContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get dailyLoanContinue;

  /// No description provided for @dailyLoanLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load the loan'**
  String get dailyLoanLoadError;

  /// No description provided for @dailyLoanRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get dailyLoanRetry;

  /// No description provided for @loanUnknownVehicle.
  ///
  /// In en, this message translates to:
  /// **'We could not find a loan for this vehicle'**
  String get loanUnknownVehicle;

  /// No description provided for @compareLoanTitle.
  ///
  /// In en, this message translates to:
  /// **'Auto-loan'**
  String get compareLoanTitle;

  /// No description provided for @compareLoanHeadline.
  ///
  /// In en, this message translates to:
  /// **'What you need to pay'**
  String get compareLoanHeadline;

  /// No description provided for @compareLoanVehicle.
  ///
  /// In en, this message translates to:
  /// **'{vehicle} · {price}'**
  String compareLoanVehicle(String vehicle, String price);

  /// No description provided for @compareLoanBrandTitle.
  ///
  /// In en, this message translates to:
  /// **'{brand} offer'**
  String compareLoanBrandTitle(String brand);

  /// No description provided for @compareLoanBrandTag.
  ///
  /// In en, this message translates to:
  /// **'Brand'**
  String get compareLoanBrandTag;

  /// No description provided for @compareLoanBankTitle.
  ///
  /// In en, this message translates to:
  /// **'{bank} Bank'**
  String compareLoanBankTitle(String bank);

  /// No description provided for @compareLoanLowestTag.
  ///
  /// In en, this message translates to:
  /// **'Lowest bank rate'**
  String get compareLoanLowestTag;

  /// No description provided for @compareLoanPayUpfront.
  ///
  /// In en, this message translates to:
  /// **'Pay upfront'**
  String get compareLoanPayUpfront;

  /// No description provided for @compareLoanAutoLoan.
  ///
  /// In en, this message translates to:
  /// **'Auto-loan'**
  String get compareLoanAutoLoan;

  /// No description provided for @compareLoanBank.
  ///
  /// In en, this message translates to:
  /// **'Bank'**
  String get compareLoanBank;

  /// No description provided for @compareLoanInterest.
  ///
  /// In en, this message translates to:
  /// **'Interest'**
  String get compareLoanInterest;

  /// No description provided for @compareLoanInterestPerYear.
  ///
  /// In en, this message translates to:
  /// **'{percent}% / year'**
  String compareLoanInterestPerYear(String percent);

  /// No description provided for @compareLoanMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get compareLoanMonthly;

  /// No description provided for @compareLoanMonthlyTerms.
  ///
  /// In en, this message translates to:
  /// **'{amount} / month · {years, plural, =1{1 year} other{{years} years}}'**
  String compareLoanMonthlyTerms(String amount, int years);

  /// No description provided for @compareLoanBadCbc.
  ///
  /// In en, this message translates to:
  /// **'Bad CBC'**
  String get compareLoanBadCbc;

  /// No description provided for @compareLoanAccepted.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get compareLoanAccepted;

  /// No description provided for @compareLoanNotAccepted.
  ///
  /// In en, this message translates to:
  /// **'Not accepted'**
  String get compareLoanNotAccepted;

  /// No description provided for @compareLoanApply.
  ///
  /// In en, this message translates to:
  /// **'Apply · {name}'**
  String compareLoanApply(String name);

  /// No description provided for @compareLoanLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load the loan offers'**
  String get compareLoanLoadError;

  /// No description provided for @compareLoanRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get compareLoanRetry;

  /// No description provided for @checkApplyTitle.
  ///
  /// In en, this message translates to:
  /// **'Auto-loan'**
  String get checkApplyTitle;

  /// No description provided for @checkApplyHeadline.
  ///
  /// In en, this message translates to:
  /// **'Check and apply'**
  String get checkApplyHeadline;

  /// No description provided for @checkApplySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Already filled in from your Grab record'**
  String get checkApplySubtitle;

  /// No description provided for @checkApplyDetails.
  ///
  /// In en, this message translates to:
  /// **'Your details'**
  String get checkApplyDetails;

  /// No description provided for @checkApplyFromGrab.
  ///
  /// In en, this message translates to:
  /// **'From Grab'**
  String get checkApplyFromGrab;

  /// No description provided for @checkApplyName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get checkApplyName;

  /// No description provided for @checkApplyPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get checkApplyPhone;

  /// No description provided for @checkApplyDriving.
  ///
  /// In en, this message translates to:
  /// **'Driving with Grab'**
  String get checkApplyDriving;

  /// No description provided for @checkApplyDrivingTime.
  ///
  /// In en, this message translates to:
  /// **'{years, plural, =1{1 yr} other{{years} yrs}} {months} mo'**
  String checkApplyDrivingTime(int years, int months);

  /// No description provided for @checkApplyRating.
  ///
  /// In en, this message translates to:
  /// **'Rating'**
  String get checkApplyRating;

  /// No description provided for @checkApplyRatingValue.
  ///
  /// In en, this message translates to:
  /// **'{rating} / {max}'**
  String checkApplyRatingValue(String rating, int max);

  /// No description provided for @checkApplyEarnings.
  ///
  /// In en, this message translates to:
  /// **'Avg. earnings'**
  String get checkApplyEarnings;

  /// No description provided for @checkApplyPerDay.
  ///
  /// In en, this message translates to:
  /// **'{amount} / day'**
  String checkApplyPerDay(String amount);

  /// No description provided for @checkApplyPlan.
  ///
  /// In en, this message translates to:
  /// **'Your plan'**
  String get checkApplyPlan;

  /// No description provided for @checkApplyPlanName.
  ///
  /// In en, this message translates to:
  /// **'{vehicle} · daily auto-loan'**
  String checkApplyPlanName(String vehicle);

  /// No description provided for @checkApplyPlanTerms.
  ///
  /// In en, this message translates to:
  /// **'{amount} / day · from Grab earnings · {months} months'**
  String checkApplyPlanTerms(String amount, int months);

  /// No description provided for @checkApplyConsent.
  ///
  /// In en, this message translates to:
  /// **'I agree that Grab can send these details to {brand}'**
  String checkApplyConsent(String brand);

  /// No description provided for @checkApplyApply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get checkApplyApply;

  /// No description provided for @checkApplyLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load the loan'**
  String get checkApplyLoadError;

  /// No description provided for @checkApplyRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get checkApplyRetry;

  /// No description provided for @applicationSentTitle.
  ///
  /// In en, this message translates to:
  /// **'Auto-loan'**
  String get applicationSentTitle;

  /// No description provided for @applicationSentHeadline.
  ///
  /// In en, this message translates to:
  /// **'Application sent'**
  String get applicationSentHeadline;

  /// No description provided for @applicationSentSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Grab is checking your application'**
  String get applicationSentSubtitle;

  /// No description provided for @applicationSentAnswerIn.
  ///
  /// In en, this message translates to:
  /// **'Answer in'**
  String get applicationSentAnswerIn;

  /// No description provided for @applicationSentToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get applicationSentToday;

  /// No description provided for @applicationSentMessage.
  ///
  /// In en, this message translates to:
  /// **'We will message you · no need to keep checking'**
  String get applicationSentMessage;

  /// No description provided for @applicationSentApplied.
  ///
  /// In en, this message translates to:
  /// **'Applied'**
  String get applicationSentApplied;

  /// No description provided for @applicationSentAppliedTime.
  ///
  /// In en, this message translates to:
  /// **'Today {time}'**
  String applicationSentAppliedTime(String time);

  /// No description provided for @applicationSentGrabCheck.
  ///
  /// In en, this message translates to:
  /// **'Grab check'**
  String get applicationSentGrabCheck;

  /// No description provided for @applicationSentInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get applicationSentInProgress;

  /// No description provided for @applicationSentAnswer.
  ///
  /// In en, this message translates to:
  /// **'Answer + what to bring'**
  String get applicationSentAnswer;

  /// No description provided for @applicationSentOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get applicationSentOk;

  /// No description provided for @applicationSentSendError.
  ///
  /// In en, this message translates to:
  /// **'Could not send your application. Try again.'**
  String get applicationSentSendError;

  /// No description provided for @applicationApprovedTitle.
  ///
  /// In en, this message translates to:
  /// **'Auto-loan'**
  String get applicationApprovedTitle;

  /// No description provided for @applicationApprovedHeadline.
  ///
  /// In en, this message translates to:
  /// **'Approved!'**
  String get applicationApprovedHeadline;

  /// No description provided for @applicationApprovedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{vehicle} {type, select, tukTuk{electric tuk-tuk} motorbike{electric motorbike} car{electric car} other{electric vehicle}} · daily auto-loan'**
  String applicationApprovedSubtitle(String vehicle, String type);

  /// No description provided for @applicationApprovedPayDaily.
  ///
  /// In en, this message translates to:
  /// **'You pay every day'**
  String get applicationApprovedPayDaily;

  /// No description provided for @applicationApprovedFromEarnings.
  ///
  /// In en, this message translates to:
  /// **'Auto-pay from Grab earnings, or pay in the app'**
  String get applicationApprovedFromEarnings;

  /// No description provided for @applicationApprovedPickup.
  ///
  /// In en, this message translates to:
  /// **'Pick up your {type, select, tukTuk{tuk-tuk} motorbike{motorbike} car{car} other{vehicle}}'**
  String applicationApprovedPickup(String type);

  /// No description provided for @applicationApprovedPickupDetails.
  ///
  /// In en, this message translates to:
  /// **'{date} · {place}'**
  String applicationApprovedPickupDetails(String date, String place);

  /// No description provided for @applicationApprovedWhatToBring.
  ///
  /// In en, this message translates to:
  /// **'What to bring'**
  String get applicationApprovedWhatToBring;

  /// No description provided for @applicationApprovedLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load the loan'**
  String get applicationApprovedLoadError;

  /// No description provided for @applicationApprovedRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get applicationApprovedRetry;

  /// No description provided for @whatToBringTitle.
  ///
  /// In en, this message translates to:
  /// **'What to bring'**
  String get whatToBringTitle;

  /// No description provided for @whatToBringBrandHeadline.
  ///
  /// In en, this message translates to:
  /// **'Visit {brand} to finish'**
  String whatToBringBrandHeadline(String brand);

  /// No description provided for @whatToBringBankHeadline.
  ///
  /// In en, this message translates to:
  /// **'Visit the bank'**
  String get whatToBringBankHeadline;

  /// No description provided for @whatToBringContactBrand.
  ///
  /// In en, this message translates to:
  /// **'Contact the brand'**
  String get whatToBringContactBrand;

  /// No description provided for @whatToBringContactBank.
  ///
  /// In en, this message translates to:
  /// **'Contact the bank'**
  String get whatToBringContactBank;

  /// No description provided for @whatToBringContact.
  ///
  /// In en, this message translates to:
  /// **'{person} · {phone}'**
  String whatToBringContact(String person, String phone);

  /// No description provided for @whatToBringCall.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get whatToBringCall;

  /// No description provided for @whatToBringTelegram.
  ///
  /// In en, this message translates to:
  /// **'Telegram'**
  String get whatToBringTelegram;

  /// No description provided for @whatToBringIdCard.
  ///
  /// In en, this message translates to:
  /// **'ID card'**
  String get whatToBringIdCard;

  /// No description provided for @whatToBringIdCardDetail.
  ///
  /// In en, this message translates to:
  /// **'The name must match your Grab account'**
  String get whatToBringIdCardDetail;

  /// No description provided for @whatToBringFamilyBook.
  ///
  /// In en, this message translates to:
  /// **'Family book'**
  String get whatToBringFamilyBook;

  /// No description provided for @whatToBringFamilyBookDetail.
  ///
  /// In en, this message translates to:
  /// **'Bring the original, not a copy'**
  String get whatToBringFamilyBookDetail;

  /// No description provided for @whatToBringUpfront.
  ///
  /// In en, this message translates to:
  /// **'Upfront payment · {amount}'**
  String whatToBringUpfront(String amount);

  /// No description provided for @whatToBringUpfrontDetail.
  ///
  /// In en, this message translates to:
  /// **'Cash or ABA Pay at the showroom'**
  String get whatToBringUpfrontDetail;

  /// No description provided for @whatToBringEarnings.
  ///
  /// In en, this message translates to:
  /// **'Grab earnings · last 3 months'**
  String get whatToBringEarnings;

  /// No description provided for @whatToBringEarningsDetail.
  ///
  /// In en, this message translates to:
  /// **'Download it from Grab Driver › Earnings'**
  String get whatToBringEarningsDetail;

  /// No description provided for @whatToBringAddress.
  ///
  /// In en, this message translates to:
  /// **'{address} · {distance} km'**
  String whatToBringAddress(String address, String distance);

  /// No description provided for @whatToBringOpenMap.
  ///
  /// In en, this message translates to:
  /// **'Open in Google Maps ›'**
  String get whatToBringOpenMap;

  /// No description provided for @whatToBringDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get whatToBringDone;

  /// No description provided for @whatToBringComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get whatToBringComingSoon;

  /// No description provided for @whatToBringLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load the details'**
  String get whatToBringLoadError;

  /// No description provided for @whatToBringRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get whatToBringRetry;

  /// No description provided for @myLoanVehicle.
  ///
  /// In en, this message translates to:
  /// **'{vehicle} {type, select, tukTuk{tuk-tuk} motorbike{motorbike} car{car} other{vehicle}}'**
  String myLoanVehicle(String vehicle, String type);

  /// No description provided for @myLoanDaysMissed.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day missed} other{{count} days missed}}'**
  String myLoanDaysMissed(int count);

  /// No description provided for @myLoanCardTitle.
  ///
  /// In en, this message translates to:
  /// **'My loan · {vehicle}'**
  String myLoanCardTitle(String vehicle);

  /// No description provided for @myLoanCardCatchUp.
  ///
  /// In en, this message translates to:
  /// **'{amount} to catch up · no fine'**
  String myLoanCardCatchUp(String amount);

  /// No description provided for @myLoanCardNoMissedDays.
  ///
  /// In en, this message translates to:
  /// **'No missed days'**
  String get myLoanCardNoMissedDays;

  /// No description provided for @myLoanCardDetails.
  ///
  /// In en, this message translates to:
  /// **'Paid {paid} · {left} left · {daily} a day from earnings'**
  String myLoanCardDetails(String paid, String left, String daily);

  /// No description provided for @myLoanCardSeeDays.
  ///
  /// In en, this message translates to:
  /// **'See payment days'**
  String get myLoanCardSeeDays;

  /// No description provided for @myLoanTitle.
  ///
  /// In en, this message translates to:
  /// **'My loan'**
  String get myLoanTitle;

  /// No description provided for @myLoanPerDay.
  ///
  /// In en, this message translates to:
  /// **'{vehicle} · {amount} a day'**
  String myLoanPerDay(String vehicle, String amount);

  /// No description provided for @myLoanPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid {amount}'**
  String myLoanPaid(String amount);

  /// No description provided for @myLoanProgress.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{1 day} other{{days} days}} paid · {left} left · about {months, plural, =1{1 month} other{{months} months}}'**
  String myLoanProgress(int days, String left, int months);

  /// No description provided for @myLoanWeekdays.
  ///
  /// In en, this message translates to:
  /// **'S,M,T,W,T,F,S'**
  String get myLoanWeekdays;

  /// No description provided for @myLoanLegendPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get myLoanLegendPaid;

  /// No description provided for @myLoanLegendMissed.
  ///
  /// In en, this message translates to:
  /// **'Missed'**
  String get myLoanLegendMissed;

  /// No description provided for @myLoanLegendToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get myLoanLegendToday;

  /// No description provided for @myLoanYouMissed.
  ///
  /// In en, this message translates to:
  /// **'You missed {count, plural, =1{1 day} other{{count} days}} ({dates})'**
  String myLoanYouMissed(int count, String dates);

  /// No description provided for @myLoanSeeCatchUp.
  ///
  /// In en, this message translates to:
  /// **'{amount} to catch up. No fine. See how it works ›'**
  String myLoanSeeCatchUp(String amount);

  /// No description provided for @myLoanHowTitle.
  ///
  /// In en, this message translates to:
  /// **'How daily payments work'**
  String get myLoanHowTitle;

  /// No description provided for @myLoanHowDaily.
  ///
  /// In en, this message translates to:
  /// **'With auto-pay, {amount} is taken from your Grab earnings each day. Or turn it off and pay in the app.'**
  String myLoanHowDaily(String amount);

  /// No description provided for @myLoanHowGrey.
  ///
  /// In en, this message translates to:
  /// **'Grey days are still to come.'**
  String get myLoanHowGrey;

  /// No description provided for @myLoanHowMissed.
  ///
  /// In en, this message translates to:
  /// **'If you pay yourself and haven\'t paid {amount} by midnight, the day shows as missed and carries over.'**
  String myLoanHowMissed(String amount);

  /// No description provided for @myLoanDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get myLoanDone;

  /// No description provided for @missedPaymentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Missed payments'**
  String get missedPaymentsTitle;

  /// No description provided for @missedPaymentsSummary.
  ///
  /// In en, this message translates to:
  /// **'{amount} to catch up · {dates}'**
  String missedPaymentsSummary(String amount, String dates);

  /// No description provided for @missedPaymentsDays.
  ///
  /// In en, this message translates to:
  /// **'{others} and {last}'**
  String missedPaymentsDays(String others, String last);

  /// No description provided for @missedPaymentsHowTitle.
  ///
  /// In en, this message translates to:
  /// **'How you catch up'**
  String get missedPaymentsHowTitle;

  /// No description provided for @missedPaymentsToday.
  ///
  /// In en, this message translates to:
  /// **'Today · {date}'**
  String missedPaymentsToday(String date);

  /// No description provided for @missedPaymentsCatchUpDay.
  ///
  /// In en, this message translates to:
  /// **'{daily} + {daily} catch-up = {total}'**
  String missedPaymentsCatchUpDay(String daily, String total);

  /// No description provided for @missedPaymentsBackOnTrack.
  ///
  /// In en, this message translates to:
  /// **'{daily} · back on track'**
  String missedPaymentsBackOnTrack(String daily);

  /// No description provided for @missedPaymentsNoFine.
  ///
  /// In en, this message translates to:
  /// **'No fine. We never take more than {amount} a day.'**
  String missedPaymentsNoFine(String amount);

  /// No description provided for @missedPaymentsThreeDaysTitle.
  ///
  /// In en, this message translates to:
  /// **'If you miss 3 days in a row'**
  String get missedPaymentsThreeDaysTitle;

  /// No description provided for @missedPaymentsThreeDaysBody.
  ///
  /// In en, this message translates to:
  /// **'Grab will call you. Together you can agree a catch-up plan or a short pause, for example if you are sick or the {type, select, tukTuk{tuk-tuk} motorbike{motorbike} car{car} other{vehicle}} is in repair.'**
  String missedPaymentsThreeDaysBody(String type);

  /// No description provided for @missedPaymentsChat.
  ///
  /// In en, this message translates to:
  /// **'Need a pause? Chat with Grab ›'**
  String get missedPaymentsChat;

  /// No description provided for @missedPaymentsCall.
  ///
  /// In en, this message translates to:
  /// **'Call Grab support'**
  String get missedPaymentsCall;

  /// No description provided for @vehicleDetailsFullPrice.
  ///
  /// In en, this message translates to:
  /// **'Full price'**
  String get vehicleDetailsFullPrice;

  /// No description provided for @vehicleDetailsBattery.
  ///
  /// In en, this message translates to:
  /// **'Battery'**
  String get vehicleDetailsBattery;

  /// No description provided for @vehicleDetailsBatteryValue.
  ///
  /// In en, this message translates to:
  /// **'{amount} kWh'**
  String vehicleDetailsBatteryValue(String amount);

  /// No description provided for @vehicleDetailsCharging.
  ///
  /// In en, this message translates to:
  /// **'Charging time'**
  String get vehicleDetailsCharging;

  /// No description provided for @vehicleDetailsChargingValue.
  ///
  /// In en, this message translates to:
  /// **'Fast {minutes} min · home {hours} h'**
  String vehicleDetailsChargingValue(int minutes, int hours);

  /// No description provided for @vehicleDetailsChargingFast.
  ///
  /// In en, this message translates to:
  /// **'Fast {minutes} min'**
  String vehicleDetailsChargingFast(int minutes);

  /// No description provided for @vehicleDetailsChargingHome.
  ///
  /// In en, this message translates to:
  /// **'Home {hours} h'**
  String vehicleDetailsChargingHome(int hours);

  /// No description provided for @vehicleDetailsRange.
  ///
  /// In en, this message translates to:
  /// **'Range on full charge'**
  String get vehicleDetailsRange;

  /// No description provided for @vehicleDetailsRangeValue.
  ///
  /// In en, this message translates to:
  /// **'{km} km'**
  String vehicleDetailsRangeValue(int km);

  /// No description provided for @vehicleDetailsHowToGet.
  ///
  /// In en, this message translates to:
  /// **'How do you want to get it?'**
  String get vehicleDetailsHowToGet;

  /// No description provided for @vehicleDetailsAutoLoan.
  ///
  /// In en, this message translates to:
  /// **'Auto-loan'**
  String get vehicleDetailsAutoLoan;

  /// No description provided for @vehicleDetailsDailyLoan.
  ///
  /// In en, this message translates to:
  /// **'Daily auto-loan'**
  String get vehicleDetailsDailyLoan;

  /// No description provided for @vehicleDetailsWithDeposit.
  ///
  /// In en, this message translates to:
  /// **'Pay with a deposit'**
  String get vehicleDetailsWithDeposit;

  /// No description provided for @vehicleDetailsRent.
  ///
  /// In en, this message translates to:
  /// **'Rent'**
  String get vehicleDetailsRent;

  /// No description provided for @vehicleDetailsRentDeposit.
  ///
  /// In en, this message translates to:
  /// **'Pay a deposit'**
  String get vehicleDetailsRentDeposit;

  /// No description provided for @vehicleDetailsBuy.
  ///
  /// In en, this message translates to:
  /// **'Buy'**
  String get vehicleDetailsBuy;

  /// No description provided for @vehicleDetailsPayInFull.
  ///
  /// In en, this message translates to:
  /// **'Pay in full'**
  String get vehicleDetailsPayInFull;

  /// No description provided for @vehicleDetailsUnknown.
  ///
  /// In en, this message translates to:
  /// **'We could not find this vehicle'**
  String get vehicleDetailsUnknown;

  /// No description provided for @vehicleDetailsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load the vehicle'**
  String get vehicleDetailsLoadError;

  /// No description provided for @vehicleDetailsRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get vehicleDetailsRetry;

  /// No description provided for @vehicleDetailsNextPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get vehicleDetailsNextPlaceholder;

  /// No description provided for @buyHeadline.
  ///
  /// In en, this message translates to:
  /// **'Buy the {vehicle}'**
  String buyHeadline(String vehicle);

  /// No description provided for @buyDiscount.
  ///
  /// In en, this message translates to:
  /// **'Pay-in-full discount'**
  String get buyDiscount;

  /// No description provided for @buyYouPay.
  ///
  /// In en, this message translates to:
  /// **'You pay'**
  String get buyYouPay;

  /// No description provided for @buyGift.
  ///
  /// In en, this message translates to:
  /// **'Your gift'**
  String get buyGift;

  /// No description provided for @buyGiftCollect.
  ///
  /// In en, this message translates to:
  /// **'Collect it when you pick up'**
  String get buyGiftCollect;

  /// No description provided for @buyWhere.
  ///
  /// In en, this message translates to:
  /// **'Where to buy'**
  String get buyWhere;

  /// No description provided for @buyOfferEnds.
  ///
  /// In en, this message translates to:
  /// **'Offer ends {date} · discount and gift set by {brand}'**
  String buyOfferEnds(String date, String brand);

  /// No description provided for @rentHeadline.
  ///
  /// In en, this message translates to:
  /// **'Rent the {vehicle}'**
  String rentHeadline(String vehicle);

  /// No description provided for @rentDeposit.
  ///
  /// In en, this message translates to:
  /// **'Deposit (refundable)'**
  String get rentDeposit;

  /// No description provided for @rentPayBefore.
  ///
  /// In en, this message translates to:
  /// **'Pay before you get it'**
  String get rentPayBefore;

  /// No description provided for @rentThenPay.
  ///
  /// In en, this message translates to:
  /// **'Then pay every month'**
  String get rentThenPay;

  /// No description provided for @rentPerMonth.
  ///
  /// In en, this message translates to:
  /// **'{amount} / month'**
  String rentPerMonth(String amount);

  /// No description provided for @rentNotOwned.
  ///
  /// In en, this message translates to:
  /// **'You don\'t own it · give it back when the contract ends'**
  String get rentNotOwned;

  /// No description provided for @rentTerms.
  ///
  /// In en, this message translates to:
  /// **'Rent terms'**
  String get rentTerms;

  /// No description provided for @rentContract.
  ///
  /// In en, this message translates to:
  /// **'Contract'**
  String get rentContract;

  /// No description provided for @rentContractMonths.
  ///
  /// In en, this message translates to:
  /// **'{months, plural, =1{1 month} other{{months} months}}'**
  String rentContractMonths(int months);

  /// No description provided for @rentService.
  ///
  /// In en, this message translates to:
  /// **'Service'**
  String get rentService;

  /// No description provided for @rentServiceIncluded.
  ///
  /// In en, this message translates to:
  /// **'Included'**
  String get rentServiceIncluded;

  /// No description provided for @rentAtTheEnd.
  ///
  /// In en, this message translates to:
  /// **'At the end'**
  String get rentAtTheEnd;

  /// No description provided for @rentGiveBack.
  ///
  /// In en, this message translates to:
  /// **'Give it back'**
  String get rentGiveBack;

  /// No description provided for @rentPlanName.
  ///
  /// In en, this message translates to:
  /// **'{vehicle} · rent'**
  String rentPlanName(String vehicle);

  /// No description provided for @rentApprovedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{vehicle} {type, select, tukTuk{electric tuk-tuk} motorbike{electric motorbike} car{electric car} other{electric vehicle}} · rent'**
  String rentApprovedSubtitle(String vehicle, String type);

  /// No description provided for @rentPayMonthly.
  ///
  /// In en, this message translates to:
  /// **'You pay every month'**
  String get rentPayMonthly;

  /// No description provided for @vehicleListTukTukTitle.
  ///
  /// In en, this message translates to:
  /// **'Electric tuk-tuk'**
  String get vehicleListTukTukTitle;

  /// No description provided for @vehicleListScooterTitle.
  ///
  /// In en, this message translates to:
  /// **'Electric scooter'**
  String get vehicleListScooterTitle;

  /// No description provided for @vehicleListCarTitle.
  ///
  /// In en, this message translates to:
  /// **'Electric car'**
  String get vehicleListCarTitle;

  /// No description provided for @vehicleListHeadline.
  ///
  /// In en, this message translates to:
  /// **'Choose a vehicle'**
  String get vehicleListHeadline;

  /// No description provided for @vehicleListSubtitle.
  ///
  /// In en, this message translates to:
  /// **'From Grab partners'**
  String get vehicleListSubtitle;

  /// No description provided for @vehicleListTukTuk.
  ///
  /// In en, this message translates to:
  /// **'Tuk-tuk'**
  String get vehicleListTukTuk;

  /// No description provided for @vehicleListScooter.
  ///
  /// In en, this message translates to:
  /// **'Scooter'**
  String get vehicleListScooter;

  /// No description provided for @vehicleListCar.
  ///
  /// In en, this message translates to:
  /// **'Car'**
  String get vehicleListCar;

  /// No description provided for @vehicleListAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get vehicleListAll;

  /// No description provided for @vehicleListRange.
  ///
  /// In en, this message translates to:
  /// **'{km} km / full charge'**
  String vehicleListRange(int km);

  /// No description provided for @vehicleListLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load the vehicles'**
  String get vehicleListLoadError;

  /// No description provided for @vehicleListRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get vehicleListRetry;

  /// No description provided for @commonRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get commonRetry;

  /// No description provided for @commonComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get commonComingSoon;

  /// No description provided for @vehicleTypeName.
  ///
  /// In en, this message translates to:
  /// **'{type, select, tukTuk{tuk-tuk} motorbike{motorbike} car{car} other{vehicle}}'**
  String vehicleTypeName(String type);

  /// No description provided for @homeEarnings.
  ///
  /// In en, this message translates to:
  /// **'Earnings'**
  String get homeEarnings;

  /// No description provided for @homeGoOnline.
  ///
  /// In en, this message translates to:
  /// **'Go Online'**
  String get homeGoOnline;

  /// No description provided for @homeGoOffline.
  ///
  /// In en, this message translates to:
  /// **'Go Offline'**
  String get homeGoOffline;

  /// No description provided for @homeOffline.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline.'**
  String get homeOffline;

  /// No description provided for @homeOnline.
  ///
  /// In en, this message translates to:
  /// **'You\'re online.'**
  String get homeOnline;

  /// No description provided for @homeAutoAccept.
  ///
  /// In en, this message translates to:
  /// **'Auto Accept'**
  String get homeAutoAccept;

  /// No description provided for @homeServiceTypes.
  ///
  /// In en, this message translates to:
  /// **'Service types'**
  String get homeServiceTypes;

  /// No description provided for @homeWorkingCapital.
  ///
  /// In en, this message translates to:
  /// **'Working Capital'**
  String get homeWorkingCapital;

  /// No description provided for @homeMyDestination.
  ///
  /// In en, this message translates to:
  /// **'My Destination'**
  String get homeMyDestination;

  /// No description provided for @homeMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get homeMore;

  /// No description provided for @homeSwitchSave.
  ///
  /// In en, this message translates to:
  /// **'Switch & Save'**
  String get homeSwitchSave;

  /// No description provided for @homeVehicleTypes.
  ///
  /// In en, this message translates to:
  /// **'Car · Moto · Tuk-tuk'**
  String get homeVehicleTypes;

  /// No description provided for @homeEvTitle.
  ///
  /// In en, this message translates to:
  /// **'Save every day with an EV'**
  String get homeEvTitle;

  /// No description provided for @homeEvSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose an EV · Pay daily from earnings'**
  String get homeEvSubtitle;

  /// No description provided for @homeGetStarted.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get homeGetStarted;

  /// No description provided for @homeMapLayers.
  ///
  /// In en, this message translates to:
  /// **'Map layers'**
  String get homeMapLayers;

  /// No description provided for @homeProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get homeProfile;

  /// No description provided for @homeLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load your home screen'**
  String get homeLoadError;

  /// No description provided for @savingsTitle.
  ///
  /// In en, this message translates to:
  /// **'My savings'**
  String get savingsTitle;

  /// No description provided for @savingsHeadline.
  ///
  /// In en, this message translates to:
  /// **'Switch and save'**
  String get savingsHeadline;

  /// No description provided for @savingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your {vehicle} · {km} km a day on Grab trips'**
  String savingsSubtitle(String vehicle, int km);

  /// No description provided for @savingsYouSave.
  ///
  /// In en, this message translates to:
  /// **'You save every day'**
  String get savingsYouSave;

  /// No description provided for @savingsPerDay.
  ///
  /// In en, this message translates to:
  /// **'{amount} / day'**
  String savingsPerDay(String amount);

  /// No description provided for @savingsMonthly.
  ///
  /// In en, this message translates to:
  /// **'About {amount} a month'**
  String savingsMonthly(String amount);

  /// No description provided for @savingsNowPetrol.
  ///
  /// In en, this message translates to:
  /// **'Now · {fuel} {vehicle}'**
  String savingsNowPetrol(String fuel, String vehicle);

  /// No description provided for @savingsWithEv.
  ///
  /// In en, this message translates to:
  /// **'With an electric {vehicle}'**
  String savingsWithEv(String vehicle);

  /// No description provided for @savingsEarned.
  ///
  /// In en, this message translates to:
  /// **'Earned'**
  String get savingsEarned;

  /// No description provided for @savingsPetrol.
  ///
  /// In en, this message translates to:
  /// **'{fuel, select, petrol{Petrol} diesel{Diesel} lpg{LPG} electric{Charging} other{Fuel}}'**
  String savingsPetrol(String fuel);

  /// No description provided for @savingsCharging.
  ///
  /// In en, this message translates to:
  /// **'Charging'**
  String get savingsCharging;

  /// No description provided for @savingsYouKeep.
  ///
  /// In en, this message translates to:
  /// **'You keep'**
  String get savingsYouKeep;

  /// No description provided for @savingsCost.
  ///
  /// In en, this message translates to:
  /// **'− {amount}'**
  String savingsCost(String amount);

  /// No description provided for @savingsTestDrive.
  ///
  /// In en, this message translates to:
  /// **'Just want a test drive? See events ›'**
  String get savingsTestDrive;

  /// No description provided for @savingsFuelSpend.
  ///
  /// In en, this message translates to:
  /// **'Not right? Enter your daily fuel spend ›'**
  String get savingsFuelSpend;

  /// No description provided for @savingsSeeEvs.
  ///
  /// In en, this message translates to:
  /// **'See EVs for your {vehicle}'**
  String savingsSeeEvs(String vehicle);

  /// No description provided for @savingsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load your savings'**
  String get savingsLoadError;

  /// No description provided for @fuelTypeName.
  ///
  /// In en, this message translates to:
  /// **'{fuel, select, petrol{petrol} diesel{diesel} lpg{LPG} electric{electric} other{petrol}}'**
  String fuelTypeName(String fuel);

  /// No description provided for @homeStatusError.
  ///
  /// In en, this message translates to:
  /// **'Could not change your status. Try again.'**
  String get homeStatusError;

  /// No description provided for @switchSaveYouCouldSave.
  ///
  /// In en, this message translates to:
  /// **'You could save'**
  String get switchSaveYouCouldSave;

  /// No description provided for @switchSaveEveryDay.
  ///
  /// In en, this message translates to:
  /// **'every day'**
  String get switchSaveEveryDay;

  /// No description provided for @switchSaveSeeSavings.
  ///
  /// In en, this message translates to:
  /// **'See your savings'**
  String get switchSaveSeeSavings;

  /// No description provided for @switchSaveNotSure.
  ///
  /// In en, this message translates to:
  /// **'Not sure yet?'**
  String get switchSaveNotSure;

  /// No description provided for @switchSaveTryOne.
  ///
  /// In en, this message translates to:
  /// **'Try one first'**
  String get switchSaveTryOne;

  /// No description provided for @switchSaveSeeTestDrives.
  ///
  /// In en, this message translates to:
  /// **'See test drives'**
  String get switchSaveSeeTestDrives;

  /// No description provided for @savingsHowLink.
  ///
  /// In en, this message translates to:
  /// **'How we calculated this ›'**
  String get savingsHowLink;

  /// No description provided for @savingsHowTitle.
  ///
  /// In en, this message translates to:
  /// **'How we calculated this'**
  String get savingsHowTitle;

  /// No description provided for @savingsHowDistance.
  ///
  /// In en, this message translates to:
  /// **'You drive about {km} km a day on Grab'**
  String savingsHowDistance(int km);

  /// No description provided for @savingsHowRate.
  ///
  /// In en, this message translates to:
  /// **'{km} km × about {rate}'**
  String savingsHowRate(int km, String rate);

  /// No description provided for @savingsHowSaveEachDay.
  ///
  /// In en, this message translates to:
  /// **'You save each day'**
  String get savingsHowSaveEachDay;

  /// No description provided for @savingsHowMonthly.
  ///
  /// In en, this message translates to:
  /// **'About {amount} a month ({days} days)'**
  String savingsHowMonthly(String amount, int days);

  /// No description provided for @savingsHowDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Estimates. Your real costs may differ.'**
  String get savingsHowDisclaimer;

  /// No description provided for @savingsHowGotIt.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get savingsHowGotIt;

  /// No description provided for @fuelSpendTitle.
  ///
  /// In en, this message translates to:
  /// **'Your daily fuel spend'**
  String get fuelSpendTitle;

  /// No description provided for @fuelSpendBody.
  ///
  /// In en, this message translates to:
  /// **'How much do you spend on {fuel} on a usual working day?'**
  String fuelSpendBody(String fuel);

  /// No description provided for @fuelSpendLabel.
  ///
  /// In en, this message translates to:
  /// **'US dollars a day'**
  String get fuelSpendLabel;

  /// No description provided for @fuelSpendInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount from \$0.01 to \$1,000'**
  String get fuelSpendInvalid;

  /// No description provided for @fuelSpendSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get fuelSpendSave;

  /// No description provided for @fuelSpendSaveError.
  ///
  /// In en, this message translates to:
  /// **'Could not save. Try again.'**
  String get fuelSpendSaveError;

  /// No description provided for @suggestedForYou.
  ///
  /// In en, this message translates to:
  /// **'Suggested for you'**
  String get suggestedForYou;

  /// No description provided for @suggestedStartByRenting.
  ///
  /// In en, this message translates to:
  /// **'Start by renting'**
  String get suggestedStartByRenting;

  /// No description provided for @suggestedTitle.
  ///
  /// In en, this message translates to:
  /// **'{option} · {amount} / day'**
  String suggestedTitle(String option, String amount);

  /// No description provided for @suggestedReason.
  ///
  /// In en, this message translates to:
  /// **'{percent}% of your {earnings} a day · you still keep {keep}.'**
  String suggestedReason(int percent, String earnings, String keep);

  /// No description provided for @suggestedLowDeposit.
  ///
  /// In en, this message translates to:
  /// **'Low deposit, fits your earnings.'**
  String get suggestedLowDeposit;

  /// No description provided for @suggestedFits.
  ///
  /// In en, this message translates to:
  /// **'Fits your earnings.'**
  String get suggestedFits;

  /// No description provided for @vehicleDetailsOtherWays.
  ///
  /// In en, this message translates to:
  /// **'Other ways'**
  String get vehicleDetailsOtherWays;

  /// No description provided for @suggestedTitleMonthly.
  ///
  /// In en, this message translates to:
  /// **'{option} · {amount} / month'**
  String suggestedTitleMonthly(String option, String amount);

  /// No description provided for @suggestedAboutDaily.
  ///
  /// In en, this message translates to:
  /// **'About {amount} a day'**
  String suggestedAboutDaily(String amount);

  /// No description provided for @checkApplyAlreadyApplied.
  ///
  /// In en, this message translates to:
  /// **'You already applied for a daily auto-loan, so you can\'t apply again for now.'**
  String get checkApplyAlreadyApplied;

  /// No description provided for @applicationPendingHeadline.
  ///
  /// In en, this message translates to:
  /// **'Grab is still checking'**
  String get applicationPendingHeadline;

  /// No description provided for @applicationPendingBody.
  ///
  /// In en, this message translates to:
  /// **'We\'ll send you a message when there\'s an answer.'**
  String get applicationPendingBody;

  /// No description provided for @applicationPendingCheckAgain.
  ///
  /// In en, this message translates to:
  /// **'Check again'**
  String get applicationPendingCheckAgain;

  /// No description provided for @applicationRejectedHeadline.
  ///
  /// In en, this message translates to:
  /// **'Your application wasn\'t approved'**
  String get applicationRejectedHeadline;

  /// No description provided for @applicationRejectedHome.
  ///
  /// In en, this message translates to:
  /// **'Back to home'**
  String get applicationRejectedHome;

  /// No description provided for @rejectionDocumentExpired.
  ///
  /// In en, this message translates to:
  /// **'Your {document} has expired. Renew it in the Grab app, then apply again.'**
  String rejectionDocumentExpired(String document);

  /// No description provided for @rejectionDocumentNotVerified.
  ///
  /// In en, this message translates to:
  /// **'Grab couldn\'t check your {document}. Update it in the Grab app, then apply again.'**
  String rejectionDocumentNotVerified(String document);

  /// No description provided for @rejectionPaymentTooHigh.
  ///
  /// In en, this message translates to:
  /// **'The daily payment is too high for your earnings. Try a cheaper vehicle, or renting.'**
  String get rejectionPaymentTooHigh;

  /// No description provided for @rejectionNotEnoughHistory.
  ///
  /// In en, this message translates to:
  /// **'You need more time driving with Grab first. Try again later.'**
  String get rejectionNotEnoughHistory;

  /// No description provided for @documentName.
  ///
  /// In en, this message translates to:
  /// **'{document, select, nationalId{national ID} drivingLicence{driving licence} vehicleRegistration{vehicle registration} other{document}}'**
  String documentName(String document);

  /// No description provided for @homeApplicationWaitingTitle.
  ///
  /// In en, this message translates to:
  /// **'Application sent · {vehicle}'**
  String homeApplicationWaitingTitle(String vehicle);

  /// No description provided for @homeApplicationWaitingBody.
  ///
  /// In en, this message translates to:
  /// **'Grab is checking your daily auto-loan application.'**
  String get homeApplicationWaitingBody;

  /// No description provided for @homeApplicationApprovedTitle.
  ///
  /// In en, this message translates to:
  /// **'Approved · {vehicle}'**
  String homeApplicationApprovedTitle(String vehicle);

  /// No description provided for @homeApplicationApprovedBody.
  ///
  /// In en, this message translates to:
  /// **'Your daily auto-loan is approved. See when and where to collect it.'**
  String get homeApplicationApprovedBody;

  /// No description provided for @homeApplicationApprovedPickup.
  ///
  /// In en, this message translates to:
  /// **'Collect it on {date} at {place}. Payments start the day after.'**
  String homeApplicationApprovedPickup(String date, String place);

  /// No description provided for @homeApplicationRejectedTitle.
  ///
  /// In en, this message translates to:
  /// **'Not approved · {vehicle}'**
  String homeApplicationRejectedTitle(String vehicle);

  /// No description provided for @homeApplicationRejectedBody.
  ///
  /// In en, this message translates to:
  /// **'Your application wasn\'t approved. See why, then try again.'**
  String get homeApplicationRejectedBody;

  /// No description provided for @homeApplicationView.
  ///
  /// In en, this message translates to:
  /// **'View application'**
  String get homeApplicationView;

  /// No description provided for @homeApplicationSeeDetails.
  ///
  /// In en, this message translates to:
  /// **'See details'**
  String get homeApplicationSeeDetails;

  /// No description provided for @homeApplicationSeeWhy.
  ///
  /// In en, this message translates to:
  /// **'See why'**
  String get homeApplicationSeeWhy;

  /// No description provided for @homeApplicationChooseAgain.
  ///
  /// In en, this message translates to:
  /// **'Choose a vehicle again'**
  String get homeApplicationChooseAgain;

  /// No description provided for @homeApplicationOpenError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open your application. Try again.'**
  String get homeApplicationOpenError;

  /// No description provided for @applicationBackToHome.
  ///
  /// In en, this message translates to:
  /// **'Back to home'**
  String get applicationBackToHome;

  /// No description provided for @myLoanPayNow.
  ///
  /// In en, this message translates to:
  /// **'Pay {amount}'**
  String myLoanPayNow(String amount);

  /// No description provided for @myLoanPaidMessage.
  ///
  /// In en, this message translates to:
  /// **'Paid {amount} from your Grab earnings.'**
  String myLoanPaidMessage(String amount);

  /// No description provided for @myLoanPayError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t pay. Try again.'**
  String get myLoanPayError;

  /// No description provided for @myLoanNothingToPay.
  ///
  /// In en, this message translates to:
  /// **'Nothing to pay right now.'**
  String get myLoanNothingToPay;

  /// No description provided for @myLoanPayNote.
  ///
  /// In en, this message translates to:
  /// **'From your Grab earnings. Today, and one missed day if you have one.'**
  String get myLoanPayNote;

  /// No description provided for @myLoanAutoPay.
  ///
  /// In en, this message translates to:
  /// **'Auto-pay from my Grab earnings'**
  String get myLoanAutoPay;

  /// No description provided for @myLoanAutoPayOn.
  ///
  /// In en, this message translates to:
  /// **'{amount} is taken each day. Pay missed days yourself.'**
  String myLoanAutoPayOn(String amount);

  /// No description provided for @myLoanAutoPayOff.
  ///
  /// In en, this message translates to:
  /// **'Tap Pay each day. A day you forget is missed.'**
  String get myLoanAutoPayOff;

  /// No description provided for @myLoanAutoPayError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t change auto-pay. Try again.'**
  String get myLoanAutoPayError;

  /// No description provided for @myLoanPlanPause.
  ///
  /// In en, this message translates to:
  /// **'Payments paused until {date} ({reason, select, illness{illness} repair{repair} other{agreed with Grab}}). Nothing is due until then.'**
  String myLoanPlanPause(String date, String reason);

  /// No description provided for @myLoanPlanCatchUp.
  ///
  /// In en, this message translates to:
  /// **'Catch-up agreed with Grab: {amount} a day until {date}.'**
  String myLoanPlanCatchUp(String amount, String date);

  /// No description provided for @myLoanReminder.
  ///
  /// In en, this message translates to:
  /// **'Grab reminded you about missed days on {date}.'**
  String myLoanReminder(String date);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'km'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'km':
      return AppLocalizationsKm();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
