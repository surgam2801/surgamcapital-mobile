import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_mr.dart';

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

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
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
    Locale('hi'),
    Locale('mr'),
  ];

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navExplore.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get navExplore;

  /// No description provided for @navPortfolio.
  ///
  /// In en, this message translates to:
  /// **'Portfolio'**
  String get navPortfolio;

  /// No description provided for @navGoals.
  ///
  /// In en, this message translates to:
  /// **'Goals'**
  String get navGoals;

  /// No description provided for @navLearn.
  ///
  /// In en, this message translates to:
  /// **'Learn'**
  String get navLearn;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @sakhiName.
  ///
  /// In en, this message translates to:
  /// **'Sakhi'**
  String get sakhiName;

  /// No description provided for @sakhiTooltip.
  ///
  /// In en, this message translates to:
  /// **'Ask Sakhi, your Surgam Capital assistant'**
  String get sakhiTooltip;

  /// No description provided for @sakhiSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Surgam Capital assistant'**
  String get sakhiSubtitle;

  /// No description provided for @sakhiIntro.
  ///
  /// In en, this message translates to:
  /// **'Namaste, I’m Sakhi! Ask me a quick question, or talk to the Surgam Capital team about investing.'**
  String get sakhiIntro;

  /// No description provided for @sakhiHint.
  ///
  /// In en, this message translates to:
  /// **'Ask Sakhi a question'**
  String get sakhiHint;

  /// No description provided for @sakhiDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Sakhi shares general information, not investment advice.'**
  String get sakhiDisclaimer;

  /// No description provided for @sakhiTyping.
  ///
  /// In en, this message translates to:
  /// **'Sakhi is typing…'**
  String get sakhiTyping;

  /// No description provided for @sakhiCallback.
  ///
  /// In en, this message translates to:
  /// **'Request a callback'**
  String get sakhiCallback;

  /// No description provided for @sakhiAdvisor.
  ///
  /// In en, this message translates to:
  /// **'Chat with advisor'**
  String get sakhiAdvisor;

  /// No description provided for @sakhiAskKyc.
  ///
  /// In en, this message translates to:
  /// **'KYC status'**
  String get sakhiAskKyc;

  /// No description provided for @sakhiAskSip.
  ///
  /// In en, this message translates to:
  /// **'How do I start a SIP?'**
  String get sakhiAskSip;

  /// No description provided for @sakhiAskPause.
  ///
  /// In en, this message translates to:
  /// **'Pause or stop a SIP'**
  String get sakhiAskPause;

  /// No description provided for @sakhiAskRedeem.
  ///
  /// In en, this message translates to:
  /// **'Redeem my money'**
  String get sakhiAskRedeem;

  /// No description provided for @sakhiAskNav.
  ///
  /// In en, this message translates to:
  /// **'NAV cut-off time'**
  String get sakhiAskNav;

  /// No description provided for @sakhiAskTax.
  ///
  /// In en, this message translates to:
  /// **'Tax statement'**
  String get sakhiAskTax;

  /// No description provided for @sakhiAskCharges.
  ///
  /// In en, this message translates to:
  /// **'Charges'**
  String get sakhiAskCharges;

  /// No description provided for @callbackTitle.
  ///
  /// In en, this message translates to:
  /// **'Request a callback'**
  String get callbackTitle;

  /// No description provided for @callbackAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get callbackAbout;

  /// No description provided for @callbackWhen.
  ///
  /// In en, this message translates to:
  /// **'When'**
  String get callbackWhen;

  /// No description provided for @callbackBook.
  ///
  /// In en, this message translates to:
  /// **'Book callback'**
  String get callbackBook;

  /// No description provided for @mobileNumber.
  ///
  /// In en, this message translates to:
  /// **'Mobile number'**
  String get mobileNumber;

  /// No description provided for @goodMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get goodMorning;

  /// No description provided for @tax.
  ///
  /// In en, this message translates to:
  /// **'Tax'**
  String get tax;

  /// No description provided for @redeem.
  ///
  /// In en, this message translates to:
  /// **'Redeem'**
  String get redeem;

  /// No description provided for @allGoals.
  ///
  /// In en, this message translates to:
  /// **'All goals'**
  String get allGoals;

  /// No description provided for @family.
  ///
  /// In en, this message translates to:
  /// **'Family'**
  String get family;

  /// No description provided for @invested.
  ///
  /// In en, this message translates to:
  /// **'Invested'**
  String get invested;

  /// No description provided for @gain.
  ///
  /// In en, this message translates to:
  /// **'Gain'**
  String get gain;

  /// No description provided for @monthlySip.
  ///
  /// In en, this message translates to:
  /// **'Monthly SIP'**
  String get monthlySip;

  /// No description provided for @yourGoals.
  ///
  /// In en, this message translates to:
  /// **'Your goals'**
  String get yourGoals;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get seeAll;

  /// No description provided for @rebalanceSuggested.
  ///
  /// In en, this message translates to:
  /// **'Rebalance suggested.'**
  String get rebalanceSuggested;

  /// No description provided for @equityAboveTarget.
  ///
  /// In en, this message translates to:
  /// **'Equity is {gap}% above your {target}% target.'**
  String equityAboveTarget(int gap, int target);

  /// No description provided for @review.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get review;

  /// No description provided for @holdings.
  ///
  /// In en, this message translates to:
  /// **'Holdings'**
  String get holdings;

  /// No description provided for @noActiveSip.
  ///
  /// In en, this message translates to:
  /// **'No active SIP'**
  String get noActiveSip;

  /// No description provided for @sipWithStatus.
  ///
  /// In en, this message translates to:
  /// **'SIP {amount} · {status}'**
  String sipWithStatus(String amount, String status);

  /// No description provided for @statusActive.
  ///
  /// In en, this message translates to:
  /// **'active'**
  String get statusActive;

  /// No description provided for @sips.
  ///
  /// In en, this message translates to:
  /// **'SIPs'**
  String get sips;

  /// No description provided for @orders.
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get orders;

  /// No description provided for @transactions.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get transactions;

  /// No description provided for @allocation.
  ///
  /// In en, this message translates to:
  /// **'Allocation'**
  String get allocation;

  /// No description provided for @yourAdvisor.
  ///
  /// In en, this message translates to:
  /// **'Your advisor: {name}'**
  String yourAdvisor(String name);

  /// No description provided for @nextReview.
  ///
  /// In en, this message translates to:
  /// **'Next review: {date}'**
  String nextReview(String date);

  /// No description provided for @callAdvisor.
  ///
  /// In en, this message translates to:
  /// **'Call your advisor'**
  String get callAdvisor;

  /// No description provided for @messageAdvisor.
  ///
  /// In en, this message translates to:
  /// **'Message your advisor'**
  String get messageAdvisor;

  /// No description provided for @goalOnTrack.
  ///
  /// In en, this message translates to:
  /// **'{year} · on track'**
  String goalOnTrack(String year);

  /// No description provided for @goalAddPerMonth.
  ///
  /// In en, this message translates to:
  /// **'{year} · add {amount}/mo'**
  String goalAddPerMonth(String year, String amount);

  /// No description provided for @goalProgress.
  ///
  /// In en, this message translates to:
  /// **'{percent}% of {target}'**
  String goalProgress(int percent, String target);

  /// No description provided for @goalTarget.
  ///
  /// In en, this message translates to:
  /// **'Target'**
  String get goalTarget;

  /// No description provided for @goalSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get goalSaved;

  /// No description provided for @goalProgressLabel.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get goalProgressLabel;

  /// No description provided for @goalByYear.
  ///
  /// In en, this message translates to:
  /// **'By {year} · {years} years left'**
  String goalByYear(String year, int years);

  /// No description provided for @goalDueNow.
  ///
  /// In en, this message translates to:
  /// **'By {year} · due now'**
  String goalDueNow(String year);

  /// No description provided for @goalStatusOnTrack.
  ///
  /// In en, this message translates to:
  /// **'On track'**
  String get goalStatusOnTrack;

  /// No description provided for @goalBehindBy.
  ///
  /// In en, this message translates to:
  /// **'Behind by {amount}/mo'**
  String goalBehindBy(String amount);

  /// No description provided for @goalSipNotStarted.
  ///
  /// In en, this message translates to:
  /// **'SIP not started'**
  String get goalSipNotStarted;

  /// No description provided for @goalSipNeeded.
  ///
  /// In en, this message translates to:
  /// **'SIP needed'**
  String get goalSipNeeded;

  /// No description provided for @goalTargetAmount.
  ///
  /// In en, this message translates to:
  /// **'Target amount'**
  String get goalTargetAmount;

  /// No description provided for @goalSavedSoFar.
  ///
  /// In en, this message translates to:
  /// **'Saved so far'**
  String get goalSavedSoFar;

  /// No description provided for @goalNotStarted.
  ///
  /// In en, this message translates to:
  /// **'Not started'**
  String get goalNotStarted;

  /// No description provided for @goalFunds.
  ///
  /// In en, this message translates to:
  /// **'Funds for this goal'**
  String get goalFunds;

  /// No description provided for @goalShareOfSip.
  ///
  /// In en, this message translates to:
  /// **'{assetClass} · {percent}% of SIP'**
  String goalShareOfSip(String assetClass, int percent);

  /// No description provided for @goalAddToStayOnTrack.
  ///
  /// In en, this message translates to:
  /// **'Add {amount}/mo to stay on track'**
  String goalAddToStayOnTrack(String amount);

  /// No description provided for @goalStartSip.
  ///
  /// In en, this message translates to:
  /// **'Start SIP · {amount}/mo'**
  String goalStartSip(String amount);

  /// No description provided for @goalNotFound.
  ///
  /// In en, this message translates to:
  /// **'This goal could not be found.'**
  String get goalNotFound;

  /// No description provided for @perMonth.
  ///
  /// In en, this message translates to:
  /// **'{amount}/mo'**
  String perMonth(String amount);

  /// No description provided for @languageTitle.
  ///
  /// In en, this message translates to:
  /// **'Language · भाषा'**
  String get languageTitle;

  /// No description provided for @languageIntro.
  ///
  /// In en, this message translates to:
  /// **'Choose how the app speaks to you. You can change this any time, and your advisor can see which language you prefer.'**
  String get languageIntro;

  /// No description provided for @languageNote.
  ///
  /// In en, this message translates to:
  /// **'Menus, goals and the assistant change language. Scheme names, NAV figures and legal risk warnings stay as filed with SEBI and AMCs.'**
  String get languageNote;

  /// No description provided for @languageApply.
  ///
  /// In en, this message translates to:
  /// **'Apply language'**
  String get languageApply;

  /// No description provided for @languageLink.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageLink;

  /// No description provided for @languageLinkSubtitle.
  ///
  /// In en, this message translates to:
  /// **'English, हिन्दी, मराठी'**
  String get languageLinkSubtitle;

  /// No description provided for @appearanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearanceTitle;

  /// No description provided for @appearanceLink.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearanceLink;

  /// No description provided for @appearanceLinkSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Light, Dark, Rose'**
  String get appearanceLinkSubtitle;

  /// No description provided for @appearanceIntro.
  ///
  /// In en, this message translates to:
  /// **'Choose how the app looks. It applies at once and is remembered on this phone.'**
  String get appearanceIntro;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeLightNote.
  ///
  /// In en, this message translates to:
  /// **'Teal and navy on a clean light background.'**
  String get themeLightNote;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @themeDarkNote.
  ///
  /// In en, this message translates to:
  /// **'Easier on the eyes at night.'**
  String get themeDarkNote;

  /// No description provided for @themeRose.
  ///
  /// In en, this message translates to:
  /// **'Rose'**
  String get themeRose;

  /// No description provided for @themeRoseNote.
  ///
  /// In en, this message translates to:
  /// **'Rose and violet on a soft blush background.'**
  String get themeRoseNote;

  /// No description provided for @somethingWentWrong.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please retry.'**
  String get somethingWentWrong;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @change.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get change;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @none.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get none;

  /// No description provided for @amount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amount;

  /// No description provided for @total.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get total;

  /// No description provided for @value.
  ///
  /// In en, this message translates to:
  /// **'Value'**
  String get value;

  /// No description provided for @returns.
  ///
  /// In en, this message translates to:
  /// **'Returns'**
  String get returns;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @nothingForFilter.
  ///
  /// In en, this message translates to:
  /// **'Nothing to show for this filter.'**
  String get nothingForFilter;

  /// No description provided for @previousPage.
  ///
  /// In en, this message translates to:
  /// **'Previous page'**
  String get previousPage;

  /// No description provided for @nextPage.
  ///
  /// In en, this message translates to:
  /// **'Next page'**
  String get nextPage;

  /// No description provided for @linkNotOpened.
  ///
  /// In en, this message translates to:
  /// **'The page could not be opened. Please retry.'**
  String get linkNotOpened;

  /// No description provided for @confirmYourSip.
  ///
  /// In en, this message translates to:
  /// **'Confirm your SIP'**
  String get confirmYourSip;

  /// No description provided for @confirmYourInvestment.
  ///
  /// In en, this message translates to:
  /// **'Confirm your investment'**
  String get confirmYourInvestment;

  /// No description provided for @forGoal.
  ///
  /// In en, this message translates to:
  /// **'For'**
  String get forGoal;

  /// No description provided for @noGoal.
  ///
  /// In en, this message translates to:
  /// **'No goal'**
  String get noGoal;

  /// No description provided for @investFor.
  ///
  /// In en, this message translates to:
  /// **'Invest for'**
  String get investFor;

  /// No description provided for @monthlyTotal.
  ///
  /// In en, this message translates to:
  /// **'Monthly total'**
  String get monthlyTotal;

  /// No description provided for @sipDate.
  ///
  /// In en, this message translates to:
  /// **'SIP date'**
  String get sipDate;

  /// No description provided for @debitedMonthly.
  ///
  /// In en, this message translates to:
  /// **'Debited every month'**
  String get debitedMonthly;

  /// No description provided for @dayOfMonth.
  ///
  /// In en, this message translates to:
  /// **'{day} of month'**
  String dayOfMonth(String day);

  /// No description provided for @raiseSip.
  ///
  /// In en, this message translates to:
  /// **'Raise SIP 10% every year'**
  String get raiseSip;

  /// No description provided for @raiseSipNote.
  ///
  /// In en, this message translates to:
  /// **'Keeps pace with your income and cost inflation'**
  String get raiseSipNote;

  /// No description provided for @nominee.
  ///
  /// In en, this message translates to:
  /// **'Nominee'**
  String get nominee;

  /// No description provided for @setUpMandate.
  ///
  /// In en, this message translates to:
  /// **'Set up mandate'**
  String get setUpMandate;

  /// No description provided for @addBankAccount.
  ///
  /// In en, this message translates to:
  /// **'Add bank account'**
  String get addBankAccount;

  /// No description provided for @payWith.
  ///
  /// In en, this message translates to:
  /// **'Pay with'**
  String get payWith;

  /// No description provided for @needMandate.
  ///
  /// In en, this message translates to:
  /// **'A SIP needs an active mandate.'**
  String get needMandate;

  /// No description provided for @needBankAccount.
  ///
  /// In en, this message translates to:
  /// **'A verified bank account is needed.'**
  String get needBankAccount;

  /// No description provided for @mandateTooLow.
  ///
  /// In en, this message translates to:
  /// **'This mandate allows up to {amount}. Choose another one or lower the amount.'**
  String mandateTooLow(String amount);

  /// No description provided for @firstInstalmentNote.
  ///
  /// In en, this message translates to:
  /// **'First instalment of {amount} is debited on {date}. You can pause or stop any time from Portfolio.'**
  String firstInstalmentNote(String amount, String date);

  /// No description provided for @lumpSumNote.
  ///
  /// In en, this message translates to:
  /// **'{amount} is debited now. Units are allotted at the NAV of the day the money reaches the fund house.'**
  String lumpSumNote(String amount);

  /// No description provided for @advisorServices.
  ///
  /// In en, this message translates to:
  /// **'Your advisor {name} ({arn}) services this account.'**
  String advisorServices(String name, String arn);

  /// No description provided for @confirmWithOtp.
  ///
  /// In en, this message translates to:
  /// **'Confirm with OTP'**
  String get confirmWithOtp;

  /// No description provided for @marketRisk.
  ///
  /// In en, this message translates to:
  /// **'Mutual fund investments are subject to market risks.'**
  String get marketRisk;

  /// No description provided for @monthlyAmount.
  ///
  /// In en, this message translates to:
  /// **'Monthly amount'**
  String get monthlyAmount;

  /// No description provided for @minimumAmount.
  ///
  /// In en, this message translates to:
  /// **'Minimum {amount}'**
  String minimumAmount(String amount);

  /// No description provided for @orderFailed.
  ///
  /// In en, this message translates to:
  /// **'The order could not be completed.'**
  String get orderFailed;

  /// No description provided for @completePayment.
  ///
  /// In en, this message translates to:
  /// **'Complete the payment · {reference}'**
  String completePayment(String reference);

  /// No description provided for @sipConfirmed.
  ///
  /// In en, this message translates to:
  /// **'SIP confirmed · {reference}'**
  String sipConfirmed(String reference);

  /// No description provided for @orderPlaced.
  ///
  /// In en, this message translates to:
  /// **'Order placed · {reference}'**
  String orderPlaced(String reference);

  /// No description provided for @enterOtp.
  ///
  /// In en, this message translates to:
  /// **'Enter OTP'**
  String get enterOtp;

  /// No description provided for @otpSentToConfirm.
  ///
  /// In en, this message translates to:
  /// **'Sent to {destination} to confirm this request.'**
  String otpSentToConfirm(String destination);

  /// No description provided for @sixDigitOtp.
  ///
  /// In en, this message translates to:
  /// **'Six-digit OTP'**
  String get sixDigitOtp;

  /// No description provided for @resendOtp.
  ///
  /// In en, this message translates to:
  /// **'Resend OTP'**
  String get resendOtp;

  /// No description provided for @holdingDetails.
  ///
  /// In en, this message translates to:
  /// **'Holding details'**
  String get holdingDetails;

  /// No description provided for @currentValue.
  ///
  /// In en, this message translates to:
  /// **'Current value'**
  String get currentValue;

  /// No description provided for @units.
  ///
  /// In en, this message translates to:
  /// **'Units'**
  String get units;

  /// No description provided for @averageNav.
  ///
  /// In en, this message translates to:
  /// **'Average NAV'**
  String get averageNav;

  /// No description provided for @latestNav.
  ///
  /// In en, this message translates to:
  /// **'Latest NAV'**
  String get latestNav;

  /// No description provided for @folio.
  ///
  /// In en, this message translates to:
  /// **'Folio'**
  String get folio;

  /// No description provided for @planAndOption.
  ///
  /// In en, this message translates to:
  /// **'Plan · option'**
  String get planAndOption;

  /// No description provided for @valueVsInvested.
  ///
  /// In en, this message translates to:
  /// **'Value vs invested'**
  String get valueVsInvested;

  /// No description provided for @noHistoryYet.
  ///
  /// In en, this message translates to:
  /// **'The chart will show once there is enough history.'**
  String get noHistoryYet;

  /// No description provided for @investMore.
  ///
  /// In en, this message translates to:
  /// **'Invest more'**
  String get investMore;

  /// No description provided for @myHoldings.
  ///
  /// In en, this message translates to:
  /// **'My holdings'**
  String get myHoldings;

  /// No description provided for @noHoldings.
  ///
  /// In en, this message translates to:
  /// **'No holdings yet. Units show here after your first investment is allotted.'**
  String get noHoldings;

  /// No description provided for @redeemFrom.
  ///
  /// In en, this message translates to:
  /// **'Redeem from'**
  String get redeemFrom;

  /// No description provided for @assetMix.
  ///
  /// In en, this message translates to:
  /// **'Asset mix'**
  String get assetMix;

  /// No description provided for @exploreFunds.
  ///
  /// In en, this message translates to:
  /// **'Explore funds'**
  String get exploreFunds;

  /// No description provided for @navAsOf.
  ///
  /// In en, this message translates to:
  /// **'NAV as of {date}'**
  String navAsOf(String date);

  /// No description provided for @xirrUnavailable.
  ///
  /// In en, this message translates to:
  /// **'XIRR needs a longer history.'**
  String get xirrUnavailable;

  /// No description provided for @absoluteReturn.
  ///
  /// In en, this message translates to:
  /// **'Absolute return'**
  String get absoluteReturn;

  /// No description provided for @switchReturn.
  ///
  /// In en, this message translates to:
  /// **'Switch between XIRR and absolute return'**
  String get switchReturn;

  /// No description provided for @mySips.
  ///
  /// In en, this message translates to:
  /// **'My SIPs'**
  String get mySips;

  /// No description provided for @sipStatusActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get sipStatusActive;

  /// No description provided for @sipStatusPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get sipStatusPaused;

  /// No description provided for @sipStatusStopped.
  ///
  /// In en, this message translates to:
  /// **'Stopped'**
  String get sipStatusStopped;

  /// No description provided for @noSips.
  ///
  /// In en, this message translates to:
  /// **'No SIPs yet. Start one from any fund page.'**
  String get noSips;

  /// No description provided for @runningSips.
  ///
  /// In en, this message translates to:
  /// **'Running'**
  String get runningSips;

  /// No description provided for @sipNext.
  ///
  /// In en, this message translates to:
  /// **'Next {date}'**
  String sipNext(String date);

  /// No description provided for @sipPausedUntil.
  ///
  /// In en, this message translates to:
  /// **'Paused until {date}'**
  String sipPausedUntil(String date);

  /// No description provided for @instalmentsPaid.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 instalment paid} other{{count} instalments paid}}'**
  String instalmentsPaid(int count);

  /// No description provided for @orderHistory.
  ///
  /// In en, this message translates to:
  /// **'Order history'**
  String get orderHistory;

  /// No description provided for @statusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get statusPending;

  /// No description provided for @statusProcessing.
  ///
  /// In en, this message translates to:
  /// **'Processing'**
  String get statusProcessing;

  /// No description provided for @statusSuccessful.
  ///
  /// In en, this message translates to:
  /// **'Successful'**
  String get statusSuccessful;

  /// No description provided for @statusFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get statusFailed;

  /// No description provided for @noOrders.
  ///
  /// In en, this message translates to:
  /// **'No orders yet.'**
  String get noOrders;

  /// No description provided for @transactionHistory.
  ///
  /// In en, this message translates to:
  /// **'Transaction history'**
  String get transactionHistory;

  /// No description provided for @noTransactions.
  ///
  /// In en, this message translates to:
  /// **'No transactions yet. They show here once units are allotted or redeemed.'**
  String get noTransactions;

  /// No description provided for @purchase.
  ///
  /// In en, this message translates to:
  /// **'Purchase'**
  String get purchase;

  /// No description provided for @redemption.
  ///
  /// In en, this message translates to:
  /// **'Redemption'**
  String get redemption;

  /// No description provided for @switchIn.
  ///
  /// In en, this message translates to:
  /// **'Switch in'**
  String get switchIn;

  /// No description provided for @switchOut.
  ///
  /// In en, this message translates to:
  /// **'Switch out'**
  String get switchOut;

  /// No description provided for @lumpSum.
  ///
  /// In en, this message translates to:
  /// **'Lump sum'**
  String get lumpSum;

  /// No description provided for @unitsCount.
  ///
  /// In en, this message translates to:
  /// **'{units} units'**
  String unitsCount(String units);

  /// No description provided for @assetClass.
  ///
  /// In en, this message translates to:
  /// **'Asset class'**
  String get assetClass;

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @fundHouse.
  ///
  /// In en, this message translates to:
  /// **'Fund house'**
  String get fundHouse;

  /// No description provided for @fund.
  ///
  /// In en, this message translates to:
  /// **'Fund'**
  String get fund;

  /// No description provided for @targetMix.
  ///
  /// In en, this message translates to:
  /// **'Target mix'**
  String get targetMix;

  /// No description provided for @orderType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get orderType;

  /// No description provided for @orderedOn.
  ///
  /// In en, this message translates to:
  /// **'Ordered on'**
  String get orderedOn;

  /// No description provided for @goal.
  ///
  /// In en, this message translates to:
  /// **'Goal'**
  String get goal;

  /// No description provided for @firstDebit.
  ///
  /// In en, this message translates to:
  /// **'First debit'**
  String get firstDebit;

  /// No description provided for @expectedPayout.
  ///
  /// In en, this message translates to:
  /// **'Expected payout'**
  String get expectedPayout;

  /// No description provided for @payment.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get payment;

  /// No description provided for @paymentReceived.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get paymentReceived;

  /// No description provided for @payNow.
  ///
  /// In en, this message translates to:
  /// **'Pay now'**
  String get payNow;

  /// No description provided for @approvePayment.
  ///
  /// In en, this message translates to:
  /// **'Approve the payment request in your bank or UPI app.'**
  String get approvePayment;

  /// No description provided for @refreshStatus.
  ///
  /// In en, this message translates to:
  /// **'Refresh status'**
  String get refreshStatus;

  /// No description provided for @redeemAmountError.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount up to {max}'**
  String redeemAmountError(String max);

  /// No description provided for @redeemAll.
  ///
  /// In en, this message translates to:
  /// **'Redeem everything'**
  String get redeemAll;

  /// No description provided for @redeemNote.
  ///
  /// In en, this message translates to:
  /// **'The money goes to your verified bank account. Exit load and tax may apply.'**
  String get redeemNote;

  /// No description provided for @stopSipTitle.
  ///
  /// In en, this message translates to:
  /// **'Stop this SIP?'**
  String get stopSipTitle;

  /// No description provided for @stopSipNote.
  ///
  /// In en, this message translates to:
  /// **'No more instalments will be debited. Units you already hold stay invested.'**
  String get stopSipNote;

  /// No description provided for @stopSip.
  ///
  /// In en, this message translates to:
  /// **'Stop SIP'**
  String get stopSip;

  /// No description provided for @started.
  ///
  /// In en, this message translates to:
  /// **'Started'**
  String get started;

  /// No description provided for @nextInstalment.
  ///
  /// In en, this message translates to:
  /// **'Next instalment'**
  String get nextInstalment;

  /// No description provided for @startsAgain.
  ///
  /// In en, this message translates to:
  /// **'Starts again'**
  String get startsAgain;

  /// No description provided for @yearlyStepUp.
  ///
  /// In en, this message translates to:
  /// **'Yearly step-up'**
  String get yearlyStepUp;

  /// No description provided for @paidSoFar.
  ///
  /// In en, this message translates to:
  /// **'Instalments paid'**
  String get paidSoFar;

  /// No description provided for @mandate.
  ///
  /// In en, this message translates to:
  /// **'Mandate'**
  String get mandate;

  /// No description provided for @pauseSip.
  ///
  /// In en, this message translates to:
  /// **'Pause SIP'**
  String get pauseSip;

  /// No description provided for @resumeSip.
  ///
  /// In en, this message translates to:
  /// **'Resume SIP'**
  String get resumeSip;

  /// No description provided for @skipHowMany.
  ///
  /// In en, this message translates to:
  /// **'How many instalments to skip?'**
  String get skipHowMany;

  /// No description provided for @taxReports.
  ///
  /// In en, this message translates to:
  /// **'Tax reports'**
  String get taxReports;

  /// No description provided for @capitalGains.
  ///
  /// In en, this message translates to:
  /// **'Capital gains'**
  String get capitalGains;

  /// No description provided for @transactionStatement.
  ///
  /// In en, this message translates to:
  /// **'Transaction statement'**
  String get transactionStatement;

  /// No description provided for @financialYear.
  ///
  /// In en, this message translates to:
  /// **'Financial year'**
  String get financialYear;

  /// No description provided for @downloadReport.
  ///
  /// In en, this message translates to:
  /// **'Download report'**
  String get downloadReport;

  /// No description provided for @bankChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking'**
  String get bankChecking;

  /// No description provided for @bankVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get bankVerified;

  /// No description provided for @bankNotVerified.
  ///
  /// In en, this message translates to:
  /// **'Not verified'**
  String get bankNotVerified;

  /// No description provided for @bankNameMismatch.
  ///
  /// In en, this message translates to:
  /// **'Name mismatch'**
  String get bankNameMismatch;

  /// No description provided for @bankAccounts.
  ///
  /// In en, this message translates to:
  /// **'Bank accounts'**
  String get bankAccounts;

  /// No description provided for @bankAccountsIntro.
  ///
  /// In en, this message translates to:
  /// **'Investments are paid from, and redemptions paid to, an account in your own name.'**
  String get bankAccountsIntro;

  /// No description provided for @noBankAccounts.
  ///
  /// In en, this message translates to:
  /// **'No bank account added yet.'**
  String get noBankAccounts;

  /// No description provided for @primaryAccount.
  ///
  /// In en, this message translates to:
  /// **'Primary'**
  String get primaryAccount;

  /// No description provided for @accountSavings.
  ///
  /// In en, this message translates to:
  /// **'Savings'**
  String get accountSavings;

  /// No description provided for @accountCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get accountCurrent;

  /// No description provided for @bankFailedNote.
  ///
  /// In en, this message translates to:
  /// **'The bank could not verify this account. Check the number and IFSC, then add it again.'**
  String get bankFailedNote;

  /// No description provided for @bankMismatchNote.
  ///
  /// In en, this message translates to:
  /// **'The name on this account does not match your KYC name. Use an account in your own name.'**
  String get bankMismatchNote;

  /// No description provided for @accountNumber.
  ///
  /// In en, this message translates to:
  /// **'Account number'**
  String get accountNumber;

  /// No description provided for @accountNumberError.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid account number'**
  String get accountNumberError;

  /// No description provided for @confirmAccountNumber.
  ///
  /// In en, this message translates to:
  /// **'Confirm account number'**
  String get confirmAccountNumber;

  /// No description provided for @accountNumberMismatch.
  ///
  /// In en, this message translates to:
  /// **'The account numbers do not match'**
  String get accountNumberMismatch;

  /// No description provided for @ifscError.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid IFSC, such as HDFC0001234'**
  String get ifscError;

  /// No description provided for @accountType.
  ///
  /// In en, this message translates to:
  /// **'Account type'**
  String get accountType;

  /// No description provided for @bankCheckNote.
  ///
  /// In en, this message translates to:
  /// **'We check with your bank that the account is in your name.'**
  String get bankCheckNote;

  /// No description provided for @verifyAccount.
  ///
  /// In en, this message translates to:
  /// **'Verify account'**
  String get verifyAccount;

  /// No description provided for @mandates.
  ///
  /// In en, this message translates to:
  /// **'Mandates'**
  String get mandates;

  /// No description provided for @mandatesIntro.
  ///
  /// In en, this message translates to:
  /// **'A mandate lets your bank pay SIP instalments automatically, up to the limit you set.'**
  String get mandatesIntro;

  /// No description provided for @noMandates.
  ///
  /// In en, this message translates to:
  /// **'No mandate set up yet.'**
  String get noMandates;

  /// No description provided for @mandateRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get mandateRejected;

  /// No description provided for @mandateCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get mandateCancelled;

  /// No description provided for @tapToApprove.
  ///
  /// In en, this message translates to:
  /// **'Tap to approve with your bank'**
  String get tapToApprove;

  /// No description provided for @mandateLimit.
  ///
  /// In en, this message translates to:
  /// **'Up to {amount} a month'**
  String mandateLimit(String amount);

  /// No description provided for @mandateNeedsBank.
  ///
  /// In en, this message translates to:
  /// **'Add a verified bank account first.'**
  String get mandateNeedsBank;

  /// No description provided for @mandateAmountError.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount from {min} to {max}'**
  String mandateAmountError(String min, String max);

  /// No description provided for @upiAutopayNote.
  ///
  /// In en, this message translates to:
  /// **'Approve once in your UPI app.'**
  String get upiAutopayNote;

  /// No description provided for @enachNote.
  ///
  /// In en, this message translates to:
  /// **'Approve with net banking or your debit card. Allows higher limits.'**
  String get enachNote;

  /// No description provided for @bankAccount.
  ///
  /// In en, this message translates to:
  /// **'Bank account'**
  String get bankAccount;

  /// No description provided for @monthlyLimit.
  ///
  /// In en, this message translates to:
  /// **'Monthly limit'**
  String get monthlyLimit;

  /// No description provided for @monthlyLimitNote.
  ///
  /// In en, this message translates to:
  /// **'The most your bank may debit in a month. Only your SIP amount is debited.'**
  String get monthlyLimitNote;

  /// No description provided for @nominees.
  ///
  /// In en, this message translates to:
  /// **'Nominees'**
  String get nominees;

  /// No description provided for @nomineesIntro.
  ///
  /// In en, this message translates to:
  /// **'A nominee can claim your investments if something happens to you.'**
  String get nomineesIntro;

  /// No description provided for @nomineeRequired.
  ///
  /// In en, this message translates to:
  /// **'Add a nominee, or choose not to nominate anyone.'**
  String get nomineeRequired;

  /// No description provided for @nomineeShareTotal.
  ///
  /// In en, this message translates to:
  /// **'Shares must add up to 100%. They now add up to {total}%.'**
  String nomineeShareTotal(String total);

  /// No description provided for @nomineesSaved.
  ///
  /// In en, this message translates to:
  /// **'Nominees saved.'**
  String get nomineesSaved;

  /// No description provided for @noNominees.
  ///
  /// In en, this message translates to:
  /// **'No nominee added yet.'**
  String get noNominees;

  /// No description provided for @guardianIs.
  ///
  /// In en, this message translates to:
  /// **'Guardian: {name}'**
  String guardianIs(String name);

  /// No description provided for @addNominee.
  ///
  /// In en, this message translates to:
  /// **'Add nominee'**
  String get addNominee;

  /// No description provided for @nomineeOptOut.
  ///
  /// In en, this message translates to:
  /// **'I do not want to nominate anyone'**
  String get nomineeOptOut;

  /// No description provided for @nomineeOptOutNote.
  ///
  /// In en, this message translates to:
  /// **'Your family may need court papers to claim your investments.'**
  String get nomineeOptOutNote;

  /// No description provided for @relationSpouse.
  ///
  /// In en, this message translates to:
  /// **'Spouse'**
  String get relationSpouse;

  /// No description provided for @relationFather.
  ///
  /// In en, this message translates to:
  /// **'Father'**
  String get relationFather;

  /// No description provided for @relationMother.
  ///
  /// In en, this message translates to:
  /// **'Mother'**
  String get relationMother;

  /// No description provided for @relationSon.
  ///
  /// In en, this message translates to:
  /// **'Son'**
  String get relationSon;

  /// No description provided for @relationDaughter.
  ///
  /// In en, this message translates to:
  /// **'Daughter'**
  String get relationDaughter;

  /// No description provided for @relationBrother.
  ///
  /// In en, this message translates to:
  /// **'Brother'**
  String get relationBrother;

  /// No description provided for @relationSister.
  ///
  /// In en, this message translates to:
  /// **'Sister'**
  String get relationSister;

  /// No description provided for @relationOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get relationOther;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get fullName;

  /// No description provided for @nomineeNameError.
  ///
  /// In en, this message translates to:
  /// **'Enter the nominee’s full name'**
  String get nomineeNameError;

  /// No description provided for @relationship.
  ///
  /// In en, this message translates to:
  /// **'Relationship'**
  String get relationship;

  /// No description provided for @relationshipError.
  ///
  /// In en, this message translates to:
  /// **'Choose a relationship'**
  String get relationshipError;

  /// No description provided for @dateOfBirth.
  ///
  /// In en, this message translates to:
  /// **'Date of birth'**
  String get dateOfBirth;

  /// No description provided for @dateOfBirthError.
  ///
  /// In en, this message translates to:
  /// **'Choose the date of birth'**
  String get dateOfBirthError;

  /// No description provided for @guardianName.
  ///
  /// In en, this message translates to:
  /// **'Guardian’s name'**
  String get guardianName;

  /// No description provided for @guardianError.
  ///
  /// In en, this message translates to:
  /// **'A nominee under 18 needs a guardian'**
  String get guardianError;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @shareError.
  ///
  /// In en, this message translates to:
  /// **'Enter a share from 1 to 100'**
  String get shareError;

  /// No description provided for @goalPlanEmpty.
  ///
  /// In en, this message translates to:
  /// **'Your advisor has not set a plan for this goal yet. You can invest here once the plan is ready.'**
  String get goalPlanEmpty;

  /// No description provided for @welcomeName.
  ///
  /// In en, this message translates to:
  /// **'Welcome, {name}'**
  String welcomeName(String name);

  /// No description provided for @bankAccountsLinkNote.
  ///
  /// In en, this message translates to:
  /// **'The accounts you invest from and redeem to'**
  String get bankAccountsLinkNote;

  /// No description provided for @mandatesLinkNote.
  ///
  /// In en, this message translates to:
  /// **'Automatic payments for your SIPs'**
  String get mandatesLinkNote;

  /// No description provided for @nomineesLinkNote.
  ///
  /// In en, this message translates to:
  /// **'Who can claim your investments'**
  String get nomineesLinkNote;

  /// No description provided for @advisorChatTitle.
  ///
  /// In en, this message translates to:
  /// **'Advisor chat'**
  String get advisorChatTitle;

  /// No description provided for @advisorChatEmpty.
  ///
  /// In en, this message translates to:
  /// **'No messages yet. Write to your advisor below; replies show here.'**
  String get advisorChatEmpty;

  /// No description provided for @advisorChatHint.
  ///
  /// In en, this message translates to:
  /// **'Write a message'**
  String get advisorChatHint;

  /// No description provided for @sendMessage.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get sendMessage;

  /// No description provided for @noArticles.
  ///
  /// In en, this message translates to:
  /// **'No articles yet.'**
  String get noArticles;

  /// No description provided for @articleNotFound.
  ///
  /// In en, this message translates to:
  /// **'This article could not be found.'**
  String get articleNotFound;

  /// No description provided for @pageEmpty.
  ///
  /// In en, this message translates to:
  /// **'This page has no content yet.'**
  String get pageEmpty;

  /// No description provided for @riskProfile.
  ///
  /// In en, this message translates to:
  /// **'Client risk profile'**
  String get riskProfile;

  /// No description provided for @riskProfileLinkNote.
  ///
  /// In en, this message translates to:
  /// **'How much risk suits you, and a model portfolio for each goal'**
  String get riskProfileLinkNote;

  /// No description provided for @riskProfileIntro.
  ///
  /// In en, this message translates to:
  /// **'Answer 12 questions about your finances and how you feel about losses. There are no right or wrong answers.'**
  String get riskProfileIntro;

  /// No description provided for @riskCapacitySection.
  ///
  /// In en, this message translates to:
  /// **'Your finances'**
  String get riskCapacitySection;

  /// No description provided for @riskToleranceSection.
  ///
  /// In en, this message translates to:
  /// **'Your comfort with risk'**
  String get riskToleranceSection;

  /// No description provided for @riskAge.
  ///
  /// In en, this message translates to:
  /// **'How old are you?'**
  String get riskAge;

  /// No description provided for @riskAge1.
  ///
  /// In en, this message translates to:
  /// **'60 or older'**
  String get riskAge1;

  /// No description provided for @riskAge2.
  ///
  /// In en, this message translates to:
  /// **'45–59'**
  String get riskAge2;

  /// No description provided for @riskAge3.
  ///
  /// In en, this message translates to:
  /// **'35–44'**
  String get riskAge3;

  /// No description provided for @riskAge4.
  ///
  /// In en, this message translates to:
  /// **'Under 35'**
  String get riskAge4;

  /// No description provided for @riskIncome.
  ///
  /// In en, this message translates to:
  /// **'How steady is your income?'**
  String get riskIncome;

  /// No description provided for @riskIncome1.
  ///
  /// In en, this message translates to:
  /// **'Irregular, or I am retired'**
  String get riskIncome1;

  /// No description provided for @riskIncome2.
  ///
  /// In en, this message translates to:
  /// **'It varies'**
  String get riskIncome2;

  /// No description provided for @riskIncome3.
  ///
  /// In en, this message translates to:
  /// **'Stable salary'**
  String get riskIncome3;

  /// No description provided for @riskIncome4.
  ///
  /// In en, this message translates to:
  /// **'Very stable and growing'**
  String get riskIncome4;

  /// No description provided for @riskDependants.
  ///
  /// In en, this message translates to:
  /// **'How many people depend on your income?'**
  String get riskDependants;

  /// No description provided for @riskDependants1.
  ///
  /// In en, this message translates to:
  /// **'4 or more'**
  String get riskDependants1;

  /// No description provided for @riskDependants2.
  ///
  /// In en, this message translates to:
  /// **'3'**
  String get riskDependants2;

  /// No description provided for @riskDependants3.
  ///
  /// In en, this message translates to:
  /// **'1–2'**
  String get riskDependants3;

  /// No description provided for @riskDependants4.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get riskDependants4;

  /// No description provided for @riskEmergency.
  ///
  /// In en, this message translates to:
  /// **'How many months of expenses could your emergency savings cover?'**
  String get riskEmergency;

  /// No description provided for @riskEmergency1.
  ///
  /// In en, this message translates to:
  /// **'I have no emergency savings'**
  String get riskEmergency1;

  /// No description provided for @riskEmergency2.
  ///
  /// In en, this message translates to:
  /// **'Under 3 months'**
  String get riskEmergency2;

  /// No description provided for @riskEmergency3.
  ///
  /// In en, this message translates to:
  /// **'3–6 months'**
  String get riskEmergency3;

  /// No description provided for @riskEmergency4.
  ///
  /// In en, this message translates to:
  /// **'More than 6 months'**
  String get riskEmergency4;

  /// No description provided for @riskEmi.
  ///
  /// In en, this message translates to:
  /// **'How much of your income goes to EMIs?'**
  String get riskEmi;

  /// No description provided for @riskNetWorth.
  ///
  /// In en, this message translates to:
  /// **'How much of your net worth will you invest here?'**
  String get riskNetWorth;

  /// No description provided for @riskOver50.
  ///
  /// In en, this message translates to:
  /// **'Over 50%'**
  String get riskOver50;

  /// No description provided for @riskUnder10.
  ///
  /// In en, this message translates to:
  /// **'Under 10%'**
  String get riskUnder10;

  /// No description provided for @riskExperience.
  ///
  /// In en, this message translates to:
  /// **'How long have you invested in mutual funds or shares?'**
  String get riskExperience;

  /// No description provided for @riskExperience1.
  ///
  /// In en, this message translates to:
  /// **'I have not invested yet'**
  String get riskExperience1;

  /// No description provided for @riskExperience2.
  ///
  /// In en, this message translates to:
  /// **'Under 2 years'**
  String get riskExperience2;

  /// No description provided for @riskExperience3.
  ///
  /// In en, this message translates to:
  /// **'2–5 years'**
  String get riskExperience3;

  /// No description provided for @riskExperience4.
  ///
  /// In en, this message translates to:
  /// **'Over 5 years'**
  String get riskExperience4;

  /// No description provided for @riskFall.
  ///
  /// In en, this message translates to:
  /// **'If your portfolio fell 20% in a month, what would you do?'**
  String get riskFall;

  /// No description provided for @riskFall1.
  ///
  /// In en, this message translates to:
  /// **'Sell everything'**
  String get riskFall1;

  /// No description provided for @riskFall2.
  ///
  /// In en, this message translates to:
  /// **'Sell some'**
  String get riskFall2;

  /// No description provided for @riskFall3.
  ///
  /// In en, this message translates to:
  /// **'Hold'**
  String get riskFall3;

  /// No description provided for @riskFall4.
  ///
  /// In en, this message translates to:
  /// **'Invest more'**
  String get riskFall4;

  /// No description provided for @riskTradeOff.
  ///
  /// In en, this message translates to:
  /// **'Which would you choose?'**
  String get riskTradeOff;

  /// No description provided for @riskTradeOff1.
  ///
  /// In en, this message translates to:
  /// **'Protect my capital'**
  String get riskTradeOff1;

  /// No description provided for @riskTradeOff2.
  ///
  /// In en, this message translates to:
  /// **'Mostly stability'**
  String get riskTradeOff2;

  /// No description provided for @riskTradeOff3.
  ///
  /// In en, this message translates to:
  /// **'A balance of stability and growth'**
  String get riskTradeOff3;

  /// No description provided for @riskTradeOff4.
  ///
  /// In en, this message translates to:
  /// **'Maximum growth'**
  String get riskTradeOff4;

  /// No description provided for @riskLossPeriod.
  ///
  /// In en, this message translates to:
  /// **'What is the longest you could wait for a loss to recover?'**
  String get riskLossPeriod;

  /// No description provided for @riskLossPeriod1.
  ///
  /// In en, this message translates to:
  /// **'Under 6 months'**
  String get riskLossPeriod1;

  /// No description provided for @riskLossPeriod2.
  ///
  /// In en, this message translates to:
  /// **'6–12 months'**
  String get riskLossPeriod2;

  /// No description provided for @riskLossPeriod3.
  ///
  /// In en, this message translates to:
  /// **'1–3 years'**
  String get riskLossPeriod3;

  /// No description provided for @riskLossPeriod4.
  ///
  /// In en, this message translates to:
  /// **'Over 3 years'**
  String get riskLossPeriod4;

  /// No description provided for @riskObjective.
  ///
  /// In en, this message translates to:
  /// **'What is your main objective?'**
  String get riskObjective;

  /// No description provided for @riskObjective1.
  ///
  /// In en, this message translates to:
  /// **'Regular income'**
  String get riskObjective1;

  /// No description provided for @riskObjective2.
  ///
  /// In en, this message translates to:
  /// **'Beat inflation'**
  String get riskObjective2;

  /// No description provided for @riskObjective3.
  ///
  /// In en, this message translates to:
  /// **'Long-term growth'**
  String get riskObjective3;

  /// No description provided for @riskObjective4.
  ///
  /// In en, this message translates to:
  /// **'Aggressive wealth building'**
  String get riskObjective4;

  /// No description provided for @riskSwings.
  ///
  /// In en, this message translates to:
  /// **'How comfortable are you with returns that rise and fall each year?'**
  String get riskSwings;

  /// No description provided for @riskSwings1.
  ///
  /// In en, this message translates to:
  /// **'Very low comfort'**
  String get riskSwings1;

  /// No description provided for @riskSwings2.
  ///
  /// In en, this message translates to:
  /// **'Low comfort'**
  String get riskSwings2;

  /// No description provided for @riskSwings3.
  ///
  /// In en, this message translates to:
  /// **'Medium comfort'**
  String get riskSwings3;

  /// No description provided for @riskSwings4.
  ///
  /// In en, this message translates to:
  /// **'High comfort'**
  String get riskSwings4;

  /// No description provided for @riskAnswerRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose an answer'**
  String get riskAnswerRequired;

  /// No description provided for @riskAnswerAll.
  ///
  /// In en, this message translates to:
  /// **'Answer every question to see your profile.'**
  String get riskAnswerAll;

  /// No description provided for @riskSeeProfile.
  ///
  /// In en, this message translates to:
  /// **'See my profile'**
  String get riskSeeProfile;

  /// No description provided for @riskRetake.
  ///
  /// In en, this message translates to:
  /// **'Answer again'**
  String get riskRetake;

  /// No description provided for @riskKeepProfile.
  ///
  /// In en, this message translates to:
  /// **'Keep my current profile'**
  String get riskKeepProfile;

  /// No description provided for @riskResult.
  ///
  /// In en, this message translates to:
  /// **'Your risk profile'**
  String get riskResult;

  /// No description provided for @riskResultNote.
  ///
  /// In en, this message translates to:
  /// **'This is the lower of the two results below.'**
  String get riskResultNote;

  /// No description provided for @riskCapacity.
  ///
  /// In en, this message translates to:
  /// **'Risk capacity'**
  String get riskCapacity;

  /// No description provided for @riskCapacityNote.
  ///
  /// In en, this message translates to:
  /// **'The loss your finances can bear'**
  String get riskCapacityNote;

  /// No description provided for @riskTolerance.
  ///
  /// In en, this message translates to:
  /// **'Risk tolerance'**
  String get riskTolerance;

  /// No description provided for @riskToleranceNote.
  ///
  /// In en, this message translates to:
  /// **'The loss you are comfortable with'**
  String get riskToleranceNote;

  /// No description provided for @riskValidUntil.
  ///
  /// In en, this message translates to:
  /// **'Valid until'**
  String get riskValidUntil;

  /// No description provided for @riskExpired.
  ///
  /// In en, this message translates to:
  /// **'This profile is more than 12 months old. Answer the questions again to update it.'**
  String get riskExpired;

  /// No description provided for @riskConservative.
  ///
  /// In en, this message translates to:
  /// **'Conservative'**
  String get riskConservative;

  /// No description provided for @riskModerate.
  ///
  /// In en, this message translates to:
  /// **'Moderate'**
  String get riskModerate;

  /// No description provided for @riskModeratelyAggressive.
  ///
  /// In en, this message translates to:
  /// **'Moderately aggressive'**
  String get riskModeratelyAggressive;

  /// No description provided for @riskAggressive.
  ///
  /// In en, this message translates to:
  /// **'Aggressive'**
  String get riskAggressive;

  /// No description provided for @riskModelPortfolios.
  ///
  /// In en, this message translates to:
  /// **'Model portfolio for each goal'**
  String get riskModelPortfolios;

  /// No description provided for @riskModelPortfoliosNote.
  ///
  /// In en, this message translates to:
  /// **'Money you need in under 3 years always goes to the short-term goal portfolio.'**
  String get riskModelPortfoliosNote;

  /// No description provided for @riskNoGoals.
  ///
  /// In en, this message translates to:
  /// **'Add a goal to see which model portfolio fits it.'**
  String get riskNoGoals;

  /// No description provided for @riskPortfolioShortTerm.
  ///
  /// In en, this message translates to:
  /// **'Short-term goal'**
  String get riskPortfolioShortTerm;

  /// No description provided for @riskPortfolioRetiree.
  ///
  /// In en, this message translates to:
  /// **'Retiree'**
  String get riskPortfolioRetiree;

  /// No description provided for @riskPortfolioGrowthLite.
  ///
  /// In en, this message translates to:
  /// **'Growth-lite'**
  String get riskPortfolioGrowthLite;

  /// No description provided for @riskPortfolioGrowth.
  ///
  /// In en, this message translates to:
  /// **'Growth'**
  String get riskPortfolioGrowth;

  /// No description provided for @riskYearsLeft.
  ///
  /// In en, this message translates to:
  /// **'{years, plural, =0{Due now} =1{1 year left} other{{years} years left}}'**
  String riskYearsLeft(int years);

  /// No description provided for @riskApprovalNote.
  ///
  /// In en, this message translates to:
  /// **'Your advisor needs to approve this profile before recommending funds. Each fund’s riskometer should be at or below your profile.'**
  String get riskApprovalNote;

  /// No description provided for @aboutYou.
  ///
  /// In en, this message translates to:
  /// **'About you'**
  String get aboutYou;

  /// No description provided for @aboutYouLinkNote.
  ///
  /// In en, this message translates to:
  /// **'Occupation, income and address for your investment account'**
  String get aboutYouLinkNote;

  /// No description provided for @aboutYouIntro.
  ///
  /// In en, this message translates to:
  /// **'Fund houses and the exchange need these details to open your investment account. They stay private.'**
  String get aboutYouIntro;

  /// No description provided for @occupationLabel.
  ///
  /// In en, this message translates to:
  /// **'Occupation'**
  String get occupationLabel;

  /// No description provided for @yearlyIncome.
  ///
  /// In en, this message translates to:
  /// **'Yearly income'**
  String get yearlyIncome;

  /// No description provided for @sourceOfWealth.
  ///
  /// In en, this message translates to:
  /// **'Source of wealth'**
  String get sourceOfWealth;

  /// No description provided for @pepQuestion.
  ///
  /// In en, this message translates to:
  /// **'Are you, or a close relative, politically exposed?'**
  String get pepQuestion;

  /// No description provided for @birthPlace.
  ///
  /// In en, this message translates to:
  /// **'Place of birth'**
  String get birthPlace;

  /// No description provided for @addressLine1.
  ///
  /// In en, this message translates to:
  /// **'Address line 1'**
  String get addressLine1;

  /// No description provided for @addressLine2.
  ///
  /// In en, this message translates to:
  /// **'Address line 2 (optional)'**
  String get addressLine2;

  /// No description provided for @addressLine3.
  ///
  /// In en, this message translates to:
  /// **'Address line 3 (optional)'**
  String get addressLine3;

  /// No description provided for @cityLabel.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get cityLabel;

  /// No description provided for @stateLabel.
  ///
  /// In en, this message translates to:
  /// **'State'**
  String get stateLabel;

  /// No description provided for @pincodeLabel.
  ///
  /// In en, this message translates to:
  /// **'PIN code'**
  String get pincodeLabel;

  /// No description provided for @ckycOptional.
  ///
  /// In en, this message translates to:
  /// **'CKYC number (optional)'**
  String get ckycOptional;

  /// No description provided for @bornInIndiaDeclaration.
  ///
  /// In en, this message translates to:
  /// **'I was born in India'**
  String get bornInIndiaDeclaration;

  /// No description provided for @taxIndiaDeclaration.
  ///
  /// In en, this message translates to:
  /// **'I pay tax only in India'**
  String get taxIndiaDeclaration;

  /// No description provided for @fatcaDeclaration.
  ///
  /// In en, this message translates to:
  /// **'I confirm these details are correct'**
  String get fatcaDeclaration;

  /// No description provided for @aboutYouSaved.
  ///
  /// In en, this message translates to:
  /// **'Your details are saved.'**
  String get aboutYouSaved;

  /// No description provided for @chooseAnOption.
  ///
  /// In en, this message translates to:
  /// **'Choose an option'**
  String get chooseAnOption;

  /// No description provided for @addressError.
  ///
  /// In en, this message translates to:
  /// **'Enter your address (letters and numbers only, up to 40 characters).'**
  String get addressError;

  /// No description provided for @pincodeError.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid 6-digit PIN code.'**
  String get pincodeError;

  /// No description provided for @ckycError.
  ///
  /// In en, this message translates to:
  /// **'A CKYC number has 14 digits.'**
  String get ckycError;

  /// No description provided for @declarationNeeded.
  ///
  /// In en, this message translates to:
  /// **'Please tick this to continue.'**
  String get declarationNeeded;

  /// No description provided for @saveDetails.
  ///
  /// In en, this message translates to:
  /// **'Save details'**
  String get saveDetails;

  /// No description provided for @nomineePan.
  ///
  /// In en, this message translates to:
  /// **'Nominee\'s PAN (optional)'**
  String get nomineePan;

  /// No description provided for @nomineePanError.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid PAN, for example ABCDE1234F.'**
  String get nomineePanError;

  /// No description provided for @nomineePanOnFile.
  ///
  /// In en, this message translates to:
  /// **'PAN on file: {pan}. Leave blank to keep it.'**
  String nomineePanOnFile(String pan);

  /// No description provided for @aboutYouNeededToInvest.
  ///
  /// In en, this message translates to:
  /// **'Tell us a little more about you before you invest. It takes a minute.'**
  String get aboutYouNeededToInvest;

  /// No description provided for @completeAboutYou.
  ///
  /// In en, this message translates to:
  /// **'Complete About you'**
  String get completeAboutYou;

  /// No description provided for @confirmWithFundHouse.
  ///
  /// In en, this message translates to:
  /// **'Confirm with the fund house'**
  String get confirmWithFundHouse;

  /// No description provided for @signedOutOnDevice.
  ///
  /// In en, this message translates to:
  /// **'You have been signed out on this device.'**
  String get signedOutOnDevice;

  /// No description provided for @investorHome.
  ///
  /// In en, this message translates to:
  /// **'Investor home'**
  String get investorHome;

  /// No description provided for @signingOut.
  ///
  /// In en, this message translates to:
  /// **'Signing out…'**
  String get signingOut;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @investorWorkspace.
  ///
  /// In en, this message translates to:
  /// **'Investor workspace'**
  String get investorWorkspace;

  /// No description provided for @welcomeInvestorHome.
  ///
  /// In en, this message translates to:
  /// **'Welcome to your investor home'**
  String get welcomeInvestorHome;

  /// No description provided for @investorHomeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'A clear place to continue onboarding, explore schemes and revisit your research.'**
  String get investorHomeSubtitle;

  /// No description provided for @explorePlatform.
  ///
  /// In en, this message translates to:
  /// **'Explore your platform'**
  String get explorePlatform;

  /// No description provided for @explorePlatformNote.
  ///
  /// In en, this message translates to:
  /// **'Manage your details, research funds and learn the basics.'**
  String get explorePlatformNote;

  /// No description provided for @yourWatchlist.
  ///
  /// In en, this message translates to:
  /// **'Your watchlist'**
  String get yourWatchlist;

  /// No description provided for @yourWatchlistNote.
  ///
  /// In en, this message translates to:
  /// **'Return to the schemes you have saved for research.'**
  String get yourWatchlistNote;

  /// No description provided for @planAnInvestment.
  ///
  /// In en, this message translates to:
  /// **'Plan an investment'**
  String get planAnInvestment;

  /// No description provided for @planAnInvestmentNote.
  ///
  /// In en, this message translates to:
  /// **'Use free calculators to explore goal and SIP projections.'**
  String get planAnInvestmentNote;

  /// No description provided for @learnTheBasics.
  ///
  /// In en, this message translates to:
  /// **'Learn the basics'**
  String get learnTheBasics;

  /// No description provided for @learnTheBasicsNote.
  ///
  /// In en, this message translates to:
  /// **'Build your understanding with plain-language education.'**
  String get learnTheBasicsNote;

  /// No description provided for @researchDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Research information is not personalised investment advice. KYC and account activation require authorised verification.'**
  String get researchDisclaimer;

  /// No description provided for @yourKyc.
  ///
  /// In en, this message translates to:
  /// **'Your KYC'**
  String get yourKyc;

  /// No description provided for @startKyc.
  ///
  /// In en, this message translates to:
  /// **'Start KYC'**
  String get startKyc;

  /// No description provided for @viewKycStatus.
  ///
  /// In en, this message translates to:
  /// **'View KYC status'**
  String get viewKycStatus;

  /// No description provided for @viewKycDetails.
  ///
  /// In en, this message translates to:
  /// **'View KYC details'**
  String get viewKycDetails;

  /// No description provided for @continueKyc.
  ///
  /// In en, this message translates to:
  /// **'Continue KYC'**
  String get continueKyc;

  /// No description provided for @placeOfBirthError.
  ///
  /// In en, this message translates to:
  /// **'Enter your place of birth (letters and numbers only, up to 40 characters).'**
  String get placeOfBirthError;

  /// No description provided for @cityError.
  ///
  /// In en, this message translates to:
  /// **'Enter your city (letters and numbers only, up to 35 characters).'**
  String get cityError;

  /// No description provided for @refundPending.
  ///
  /// In en, this message translates to:
  /// **'These funds were not bought, so the {amount} you paid goes back to the bank account it came from. If it does not arrive, contact your advisor.'**
  String refundPending(String amount);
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
      <String>['en', 'hi', 'mr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'hi':
      return AppLocalizationsHi();
    case 'mr':
      return AppLocalizationsMr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
