// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Marathi (`mr`).
class AppLocalizationsMr extends AppLocalizations {
  AppLocalizationsMr([String locale = 'mr']) : super(locale);

  @override
  String get navHome => 'होम';

  @override
  String get navExplore => 'शोधा';

  @override
  String get navPortfolio => 'पोर्टफोलिओ';

  @override
  String get navGoals => 'उद्दिष्टे';

  @override
  String get navLearn => 'शिका';

  @override
  String get navProfile => 'प्रोफाइल';

  @override
  String get sakhiName => 'सखी';

  @override
  String get sakhiTooltip => 'सखीला विचारा, तुमची सुरगम कॅपिटल सहाय्यक';

  @override
  String get sakhiSubtitle => 'सुरगम कॅपिटल सहाय्यक';

  @override
  String get sakhiIntro =>
      'नमस्कार, मी सखी! एखादा छोटा प्रश्न विचारा, किंवा गुंतवणुकीबद्दल सुरगम कॅपिटल टीमशी बोला.';

  @override
  String get sakhiHint => 'सखीला प्रश्न विचारा';

  @override
  String get sakhiDisclaimer =>
      'सखी सर्वसाधारण माहिती देते, गुंतवणूक सल्ला नाही.';

  @override
  String get sakhiTyping => 'सखी लिहित आहे…';

  @override
  String get sakhiCallback => 'कॉल बॅकची विनंती करा';

  @override
  String get sakhiAdvisor => 'सल्लागाराशी चॅट करा';

  @override
  String get sakhiAskKyc => 'KYC स्थिती';

  @override
  String get sakhiAskSip => 'SIP कशी सुरू करायची?';

  @override
  String get sakhiAskPause => 'SIP थांबवा किंवा बंद करा';

  @override
  String get sakhiAskRedeem => 'पैसे काढा';

  @override
  String get sakhiAskNav => 'NAV कट-ऑफ वेळ';

  @override
  String get sakhiAskTax => 'कर विवरण';

  @override
  String get sakhiAskCharges => 'शुल्क';

  @override
  String get callbackTitle => 'कॉल बॅकची विनंती';

  @override
  String get callbackAbout => 'विषय';

  @override
  String get callbackWhen => 'केव्हा';

  @override
  String get callbackBook => 'कॉल बॅक बुक करा';

  @override
  String get mobileNumber => 'मोबाईल नंबर';

  @override
  String get goodMorning => 'सुप्रभात';

  @override
  String get tax => 'कर';

  @override
  String get redeem => 'रिडीम';

  @override
  String get allGoals => 'सर्व उद्दिष्टे';

  @override
  String get family => 'कुटुंब';

  @override
  String get currentValueSample => 'सध्याचे मूल्य · नमुना डेटा';

  @override
  String get invested => 'गुंतवणूक';

  @override
  String get gain => 'नफा';

  @override
  String get monthlySip => 'मासिक SIP';

  @override
  String get xirrNote =>
      '*XIRR हे उदाहरणादाखल गृहीत धरलेले आहे, प्रत्यक्ष गणना नाही.';

  @override
  String get yourGoals => 'तुमची उद्दिष्टे';

  @override
  String get seeAll => 'सर्व पहा';

  @override
  String get assetMixSample => 'मालमत्ता मिश्रण (नमुना)';

  @override
  String get rebalanceSuggested => 'पुनर्संतुलनाचा सल्ला.';

  @override
  String equityAboveTarget(int gap, int target) {
    return 'इक्विटी तुमच्या $target% लक्ष्यापेक्षा $gap% जास्त आहे.';
  }

  @override
  String get review => 'पहा';

  @override
  String get holdings => 'होल्डिंग्ज';

  @override
  String get noActiveSip => 'सक्रिय SIP नाही';

  @override
  String sipWithStatus(String amount, String status) {
    return 'SIP $amount · $status';
  }

  @override
  String get statusActive => 'सक्रिय';

  @override
  String get statusUpcoming => 'आगामी';

  @override
  String get sips => 'SIP';

  @override
  String get orders => 'ऑर्डर';

  @override
  String get transactions => 'व्यवहार';

  @override
  String get allocation => 'वाटप';

  @override
  String yourAdvisor(String name) {
    return 'तुमचे सल्लागार: $name';
  }

  @override
  String nextReview(String date) {
    return 'पुढील आढावा: $date';
  }

  @override
  String get callAdvisor => 'सल्लागाराला कॉल करा';

  @override
  String get messageAdvisor => 'सल्लागाराला संदेश पाठवा';

  @override
  String get samplePortfolio => 'नमुना पोर्टफोलिओ';

  @override
  String get samplePortfolioNote =>
      'काल्पनिक नोंदी आणि मूल्ये; कोणतीही खरी ऑर्डर दिली जात नाही.';

  @override
  String goalOnTrack(String year) {
    return '$year · योग्य मार्गावर';
  }

  @override
  String goalAddPerMonth(String year, String amount) {
    return '$year · $amount/महिना वाढवा';
  }

  @override
  String goalProgress(int percent, String target) {
    return '$target पैकी $percent%';
  }

  @override
  String get goalTarget => 'लक्ष्य';

  @override
  String get goalSaved => 'जमा';

  @override
  String get goalProgressLabel => 'प्रगती';

  @override
  String goalByYear(String year, int years) {
    return '$year पर्यंत · $years वर्षे बाकी';
  }

  @override
  String goalDueNow(String year) {
    return '$year पर्यंत · आता देय';
  }

  @override
  String get goalStatusOnTrack => 'योग्य मार्गावर';

  @override
  String goalBehindBy(String amount) {
    return '$amount/महिना मागे';
  }

  @override
  String get goalSipNotStarted => 'SIP सुरू झालेली नाही';

  @override
  String get goalSipNeeded => 'आवश्यक SIP';

  @override
  String get goalTargetAmount => 'लक्ष्य रक्कम';

  @override
  String get goalSavedSoFar => 'आतापर्यंत जमा';

  @override
  String get goalNotStarted => 'सुरू झालेली नाही';

  @override
  String get goalFunds => 'या उद्दिष्टासाठी फंड';

  @override
  String goalShareOfSip(String assetClass, int percent) {
    return '$assetClass · SIP च्या $percent%';
  }

  @override
  String goalAddToStayOnTrack(String amount) {
    return 'योग्य मार्गावर राहण्यासाठी $amount/महिना वाढवा';
  }

  @override
  String goalStartSip(String amount) {
    return 'SIP सुरू करा · $amount/महिना';
  }

  @override
  String get goalNotFound => 'हे उद्दिष्ट सापडले नाही.';

  @override
  String perMonth(String amount) {
    return '$amount/महिना';
  }

  @override
  String get languageTitle => 'भाषा · Language';

  @override
  String get languageIntro =>
      'ॲप तुमच्याशी कोणत्या भाषेत बोलेल ते निवडा. तुम्ही हे कधीही बदलू शकता, आणि तुमच्या सल्लागाराला तुमची आवडती भाषा दिसते.';

  @override
  String get languageNote =>
      'मेनू, उद्दिष्टे आणि सहाय्यकाची भाषा बदलते. योजनांची नावे, NAV आणि कायदेशीर जोखीम इशारे SEBI आणि AMC कडे नोंदवलेल्या भाषेतच राहतात.';

  @override
  String get languageApply => 'भाषा लागू करा';

  @override
  String get languageLink => 'भाषा';

  @override
  String get languageLinkSubtitle => 'English, हिन्दी, मराठी';

  @override
  String get appearanceTitle => 'रंगरूप · Appearance';

  @override
  String get appearanceLink => 'रंगरूप';

  @override
  String get appearanceLinkSubtitle => 'लाइट, डार्क, रोझ';

  @override
  String get appearanceIntro =>
      'ॲपचा रंग निवडा. तो लगेच लागू होतो आणि या फोनवर लक्षात राहतो.';

  @override
  String get themeLight => 'लाइट';

  @override
  String get themeLightNote => 'टील आणि नेव्ही, स्वच्छ हलकी पार्श्वभूमी.';

  @override
  String get themeDark => 'डार्क';

  @override
  String get themeDarkNote => 'रात्री डोळ्यांना आरामदायक.';

  @override
  String get themeRose => 'रोझ';

  @override
  String get themeRoseNote => 'गुलाबी आणि जांभळे रंग, हलकी ब्लश पार्श्वभूमी.';
}
