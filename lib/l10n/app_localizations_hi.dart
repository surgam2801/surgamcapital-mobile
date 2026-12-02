// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get navHome => 'होम';

  @override
  String get navExplore => 'खोजें';

  @override
  String get navPortfolio => 'पोर्टफोलियो';

  @override
  String get navGoals => 'लक्ष्य';

  @override
  String get navLearn => 'सीखें';

  @override
  String get navProfile => 'प्रोफ़ाइल';

  @override
  String get sakhiName => 'सखी';

  @override
  String get sakhiTooltip => 'सखी से पूछें, आपकी सुरगम कैपिटल सहायक';

  @override
  String get sakhiSubtitle => 'सुरगम कैपिटल सहायक';

  @override
  String get sakhiIntro =>
      'नमस्ते, मैं सखी हूँ! कोई छोटा सवाल पूछें, या निवेश के बारे में सुरगम कैपिटल टीम से बात करें।';

  @override
  String get sakhiHint => 'सखी से सवाल पूछें';

  @override
  String get sakhiDisclaimer => 'सखी सामान्य जानकारी देती है, निवेश सलाह नहीं।';

  @override
  String get sakhiTyping => 'सखी लिख रही है…';

  @override
  String get sakhiCallback => 'कॉल बैक का अनुरोध करें';

  @override
  String get sakhiAdvisor => 'सलाहकार से चैट करें';

  @override
  String get sakhiAskKyc => 'KYC स्थिति';

  @override
  String get sakhiAskSip => 'SIP कैसे शुरू करें?';

  @override
  String get sakhiAskPause => 'SIP रोकें या बंद करें';

  @override
  String get sakhiAskRedeem => 'पैसे निकालें';

  @override
  String get sakhiAskNav => 'NAV कट-ऑफ़ समय';

  @override
  String get sakhiAskTax => 'टैक्स स्टेटमेंट';

  @override
  String get sakhiAskCharges => 'शुल्क';

  @override
  String get callbackTitle => 'कॉल बैक का अनुरोध';

  @override
  String get callbackAbout => 'विषय';

  @override
  String get callbackWhen => 'कब';

  @override
  String get callbackBook => 'कॉल बैक बुक करें';

  @override
  String get mobileNumber => 'मोबाइल नंबर';

  @override
  String get goodMorning => 'सुप्रभात';

  @override
  String get tax => 'टैक्स';

  @override
  String get redeem => 'रिडीम';

  @override
  String get allGoals => 'सभी लक्ष्य';

  @override
  String get family => 'परिवार';

  @override
  String get currentValueSample => 'मौजूदा मूल्य · सैंपल डेटा';

  @override
  String get invested => 'निवेश';

  @override
  String get gain => 'लाभ';

  @override
  String get monthlySip => 'मासिक SIP';

  @override
  String get xirrNote =>
      '*XIRR एक उदाहरण के लिए मानी गई संख्या है, असली गणना नहीं।';

  @override
  String get yourGoals => 'आपके लक्ष्य';

  @override
  String get seeAll => 'सभी देखें';

  @override
  String get assetMixSample => 'एसेट मिक्स (सैंपल)';

  @override
  String get rebalanceSuggested => 'रीबैलेंस करने की सलाह।';

  @override
  String equityAboveTarget(int gap, int target) {
    return 'इक्विटी आपके $target% लक्ष्य से $gap% ज़्यादा है।';
  }

  @override
  String get review => 'देखें';

  @override
  String get holdings => 'होल्डिंग्स';

  @override
  String get noActiveSip => 'कोई सक्रिय SIP नहीं';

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
  String get transactions => 'लेन-देन';

  @override
  String get allocation => 'आवंटन';

  @override
  String yourAdvisor(String name) {
    return 'आपके सलाहकार: $name';
  }

  @override
  String nextReview(String date) {
    return 'अगली समीक्षा: $date';
  }

  @override
  String get callAdvisor => 'सलाहकार को कॉल करें';

  @override
  String get messageAdvisor => 'सलाहकार को संदेश भेजें';

  @override
  String get samplePortfolio => 'सैंपल पोर्टफोलियो';

  @override
  String get samplePortfolioNote =>
      'काल्पनिक रिकॉर्ड और मूल्य; कोई असली ऑर्डर नहीं होता।';

  @override
  String goalOnTrack(String year) {
    return '$year · सही राह पर';
  }

  @override
  String goalAddPerMonth(String year, String amount) {
    return '$year · $amount/माह बढ़ाएँ';
  }

  @override
  String goalProgress(int percent, String target) {
    return '$target का $percent%';
  }

  @override
  String get goalTarget => 'लक्ष्य';

  @override
  String get goalSaved => 'जमा';

  @override
  String get goalProgressLabel => 'प्रगति';

  @override
  String goalByYear(String year, int years) {
    return '$year तक · $years साल बाकी';
  }

  @override
  String goalDueNow(String year) {
    return '$year तक · अब देय';
  }

  @override
  String get goalStatusOnTrack => 'सही राह पर';

  @override
  String goalBehindBy(String amount) {
    return '$amount/माह से पीछे';
  }

  @override
  String get goalSipNotStarted => 'SIP शुरू नहीं हुई';

  @override
  String get goalSipNeeded => 'ज़रूरी SIP';

  @override
  String get goalTargetAmount => 'लक्ष्य राशि';

  @override
  String get goalSavedSoFar => 'अब तक जमा';

  @override
  String get goalNotStarted => 'शुरू नहीं हुई';

  @override
  String get goalFunds => 'इस लक्ष्य के फंड';

  @override
  String goalShareOfSip(String assetClass, int percent) {
    return '$assetClass · SIP का $percent%';
  }

  @override
  String goalAddToStayOnTrack(String amount) {
    return 'सही राह पर रहने के लिए $amount/माह जोड़ें';
  }

  @override
  String goalStartSip(String amount) {
    return 'SIP शुरू करें · $amount/माह';
  }

  @override
  String get goalNotFound => 'यह लक्ष्य नहीं मिला।';

  @override
  String perMonth(String amount) {
    return '$amount/माह';
  }

  @override
  String get languageTitle => 'भाषा · Language';

  @override
  String get languageIntro =>
      'चुनें कि ऐप आपसे किस भाषा में बात करे। आप इसे कभी भी बदल सकते हैं, और आपके सलाहकार को आपकी पसंदीदा भाषा दिखती है।';

  @override
  String get languageNote =>
      'मेनू, लक्ष्य और सहायक की भाषा बदलती है। स्कीम के नाम, NAV और कानूनी जोखिम चेतावनियाँ SEBI और AMC में दर्ज भाषा में ही रहती हैं।';

  @override
  String get languageApply => 'भाषा लागू करें';

  @override
  String get languageLink => 'भाषा';

  @override
  String get languageLinkSubtitle => 'English, हिन्दी, मराठी';

  @override
  String get appearanceTitle => 'रूप-रंग · Appearance';

  @override
  String get appearanceLink => 'रूप-रंग';

  @override
  String get appearanceLinkSubtitle => 'लाइट, डार्क, रोज़';

  @override
  String get appearanceIntro =>
      'ऐप का रंग चुनें। यह तुरंत लागू होता है और इस फ़ोन पर याद रहता है।';

  @override
  String get themeLight => 'लाइट';

  @override
  String get themeLightNote => 'टील और नेवी, साफ़ हल्की पृष्ठभूमि।';

  @override
  String get themeDark => 'डार्क';

  @override
  String get themeDarkNote => 'रात में आँखों के लिए आरामदायक।';

  @override
  String get themeRose => 'रोज़';

  @override
  String get themeRoseNote => 'गुलाबी और बैंगनी रंग, हल्की ब्लश पृष्ठभूमि।';
}
