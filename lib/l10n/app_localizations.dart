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

  /// No description provided for @currentValueSample.
  ///
  /// In en, this message translates to:
  /// **'Current value · SAMPLE DATA'**
  String get currentValueSample;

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

  /// No description provided for @xirrNote.
  ///
  /// In en, this message translates to:
  /// **'*XIRR is an illustrative demo assumption, not computed performance.'**
  String get xirrNote;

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

  /// No description provided for @assetMixSample.
  ///
  /// In en, this message translates to:
  /// **'Asset mix (sample)'**
  String get assetMixSample;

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

  /// No description provided for @statusUpcoming.
  ///
  /// In en, this message translates to:
  /// **'upcoming'**
  String get statusUpcoming;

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

  /// No description provided for @samplePortfolio.
  ///
  /// In en, this message translates to:
  /// **'Sample portfolio'**
  String get samplePortfolio;

  /// No description provided for @samplePortfolioNote.
  ///
  /// In en, this message translates to:
  /// **'Fictional records and values; no real orders are placed.'**
  String get samplePortfolioNote;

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
