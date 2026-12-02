// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get navHome => 'Home';

  @override
  String get navExplore => 'Explore';

  @override
  String get navPortfolio => 'Portfolio';

  @override
  String get navGoals => 'Goals';

  @override
  String get navLearn => 'Learn';

  @override
  String get navProfile => 'Profile';

  @override
  String get sakhiName => 'Sakhi';

  @override
  String get sakhiTooltip => 'Ask Sakhi, your Surgam Capital assistant';

  @override
  String get sakhiSubtitle => 'Surgam Capital assistant';

  @override
  String get sakhiIntro =>
      'Namaste, I’m Sakhi! Ask me a quick question, or talk to the Surgam Capital team about investing.';

  @override
  String get sakhiHint => 'Ask Sakhi a question';

  @override
  String get sakhiDisclaimer =>
      'Sakhi shares general information, not investment advice.';

  @override
  String get sakhiTyping => 'Sakhi is typing…';

  @override
  String get sakhiCallback => 'Request a callback';

  @override
  String get sakhiAdvisor => 'Chat with advisor';

  @override
  String get sakhiAskKyc => 'KYC status';

  @override
  String get sakhiAskSip => 'How do I start a SIP?';

  @override
  String get sakhiAskPause => 'Pause or stop a SIP';

  @override
  String get sakhiAskRedeem => 'Redeem my money';

  @override
  String get sakhiAskNav => 'NAV cut-off time';

  @override
  String get sakhiAskTax => 'Tax statement';

  @override
  String get sakhiAskCharges => 'Charges';

  @override
  String get callbackTitle => 'Request a callback';

  @override
  String get callbackAbout => 'About';

  @override
  String get callbackWhen => 'When';

  @override
  String get callbackBook => 'Book callback';

  @override
  String get mobileNumber => 'Mobile number';

  @override
  String get goodMorning => 'Good morning';

  @override
  String get tax => 'Tax';

  @override
  String get redeem => 'Redeem';

  @override
  String get allGoals => 'All goals';

  @override
  String get family => 'Family';

  @override
  String get currentValueSample => 'Current value · SAMPLE DATA';

  @override
  String get invested => 'Invested';

  @override
  String get gain => 'Gain';

  @override
  String get monthlySip => 'Monthly SIP';

  @override
  String get xirrNote =>
      '*XIRR is an illustrative demo assumption, not computed performance.';

  @override
  String get yourGoals => 'Your goals';

  @override
  String get seeAll => 'See all';

  @override
  String get assetMixSample => 'Asset mix (sample)';

  @override
  String get rebalanceSuggested => 'Rebalance suggested.';

  @override
  String equityAboveTarget(int gap, int target) {
    return 'Equity is $gap% above your $target% target.';
  }

  @override
  String get review => 'Review';

  @override
  String get holdings => 'Holdings';

  @override
  String get noActiveSip => 'No active SIP';

  @override
  String sipWithStatus(String amount, String status) {
    return 'SIP $amount · $status';
  }

  @override
  String get statusActive => 'active';

  @override
  String get statusUpcoming => 'upcoming';

  @override
  String get sips => 'SIPs';

  @override
  String get orders => 'Orders';

  @override
  String get transactions => 'Transactions';

  @override
  String get allocation => 'Allocation';

  @override
  String yourAdvisor(String name) {
    return 'Your advisor: $name';
  }

  @override
  String nextReview(String date) {
    return 'Next review: $date';
  }

  @override
  String get callAdvisor => 'Call your advisor';

  @override
  String get messageAdvisor => 'Message your advisor';

  @override
  String get samplePortfolio => 'Sample portfolio';

  @override
  String get samplePortfolioNote =>
      'Fictional records and values; no real orders are placed.';

  @override
  String goalOnTrack(String year) {
    return '$year · on track';
  }

  @override
  String goalAddPerMonth(String year, String amount) {
    return '$year · add $amount/mo';
  }

  @override
  String goalProgress(int percent, String target) {
    return '$percent% of $target';
  }

  @override
  String get goalTarget => 'Target';

  @override
  String get goalSaved => 'Saved';

  @override
  String get goalProgressLabel => 'Progress';

  @override
  String goalByYear(String year, int years) {
    return 'By $year · $years years left';
  }

  @override
  String goalDueNow(String year) {
    return 'By $year · due now';
  }

  @override
  String get goalStatusOnTrack => 'On track';

  @override
  String goalBehindBy(String amount) {
    return 'Behind by $amount/mo';
  }

  @override
  String get goalSipNotStarted => 'SIP not started';

  @override
  String get goalSipNeeded => 'SIP needed';

  @override
  String get goalTargetAmount => 'Target amount';

  @override
  String get goalSavedSoFar => 'Saved so far';

  @override
  String get goalNotStarted => 'Not started';

  @override
  String get goalFunds => 'Funds for this goal';

  @override
  String goalShareOfSip(String assetClass, int percent) {
    return '$assetClass · $percent% of SIP';
  }

  @override
  String goalAddToStayOnTrack(String amount) {
    return 'Add $amount/mo to stay on track';
  }

  @override
  String goalStartSip(String amount) {
    return 'Start SIP · $amount/mo';
  }

  @override
  String get goalNotFound => 'This goal could not be found.';

  @override
  String perMonth(String amount) {
    return '$amount/mo';
  }

  @override
  String get languageTitle => 'Language · भाषा';

  @override
  String get languageIntro =>
      'Choose how the app speaks to you. You can change this any time, and your advisor can see which language you prefer.';

  @override
  String get languageNote =>
      'Menus, goals and the assistant change language. Scheme names, NAV figures and legal risk warnings stay as filed with SEBI and AMCs.';

  @override
  String get languageApply => 'Apply language';

  @override
  String get languageLink => 'Language';

  @override
  String get languageLinkSubtitle => 'English, हिन्दी, मराठी';

  @override
  String get appearanceTitle => 'Appearance';

  @override
  String get appearanceLink => 'Appearance';

  @override
  String get appearanceLinkSubtitle => 'Light, Dark, Rose';

  @override
  String get appearanceIntro =>
      'Choose how the app looks. It applies at once and is remembered on this phone.';

  @override
  String get themeLight => 'Light';

  @override
  String get themeLightNote => 'Teal and navy on a clean light background.';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeDarkNote => 'Easier on the eyes at night.';

  @override
  String get themeRose => 'Rose';

  @override
  String get themeRoseNote => 'Rose and violet on a soft blush background.';
}
