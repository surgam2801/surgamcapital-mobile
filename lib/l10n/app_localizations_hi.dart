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
  String get invested => 'निवेश';

  @override
  String get gain => 'लाभ';

  @override
  String get monthlySip => 'मासिक SIP';

  @override
  String get yourGoals => 'आपके लक्ष्य';

  @override
  String get seeAll => 'सभी देखें';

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

  @override
  String get somethingWentWrong => 'कुछ गड़बड़ हुई। फिर से कोशिश करें।';

  @override
  String get retry => 'फिर से कोशिश करें';

  @override
  String get ok => 'ठीक है';

  @override
  String get cancel => 'रद्द करें';

  @override
  String get save => 'सेव करें';

  @override
  String get edit => 'बदलें';

  @override
  String get change => 'बदलें';

  @override
  String get done => 'हो गया';

  @override
  String get remove => 'हटाएँ';

  @override
  String get confirm => 'पुष्टि करें';

  @override
  String get none => 'कोई नहीं';

  @override
  String get amount => 'राशि';

  @override
  String get total => 'कुल';

  @override
  String get value => 'मूल्य';

  @override
  String get returns => 'रिटर्न';

  @override
  String get filterAll => 'सभी';

  @override
  String get nothingForFilter => 'इस फ़िल्टर के लिए कुछ नहीं है।';

  @override
  String get previousPage => 'पिछला पेज';

  @override
  String get nextPage => 'अगला पेज';

  @override
  String get linkNotOpened => 'पेज नहीं खुल सका। फिर से कोशिश करें।';

  @override
  String get confirmYourSip => 'अपनी SIP की पुष्टि करें';

  @override
  String get confirmYourInvestment => 'अपने निवेश की पुष्टि करें';

  @override
  String get forGoal => 'लक्ष्य:';

  @override
  String get noGoal => 'कोई लक्ष्य नहीं';

  @override
  String get investFor => 'किसके लिए निवेश';

  @override
  String get monthlyTotal => 'मासिक कुल';

  @override
  String get sipDate => 'SIP की तारीख';

  @override
  String get debitedMonthly => 'हर महीने कटेगी';

  @override
  String dayOfMonth(String day) {
    return 'महीने की $day';
  }

  @override
  String get raiseSip => 'हर साल SIP 10% बढ़ाएँ';

  @override
  String get raiseSipNote => 'आपकी आय और महँगाई के साथ चलती है';

  @override
  String get nominee => 'नॉमिनी';

  @override
  String get setUpMandate => 'मैंडेट बनाएँ';

  @override
  String get addBankAccount => 'बैंक खाता जोड़ें';

  @override
  String get payWith => 'भुगतान का तरीका';

  @override
  String get needMandate => 'SIP के लिए सक्रिय मैंडेट ज़रूरी है।';

  @override
  String get needBankAccount => 'सत्यापित बैंक खाता ज़रूरी है।';

  @override
  String mandateTooLow(String amount) {
    return 'इस मैंडेट की सीमा $amount है। दूसरा मैंडेट चुनें या राशि घटाएँ।';
  }

  @override
  String firstInstalmentNote(String amount, String date) {
    return '$amount की पहली किस्त $date को कटेगी। आप पोर्टफोलियो से कभी भी रोक या बंद कर सकते हैं।';
  }

  @override
  String lumpSumNote(String amount) {
    return '$amount अभी कटेगी। यूनिट उस दिन की NAV पर मिलेंगी जिस दिन पैसा फंड हाउस पहुँचेगा।';
  }

  @override
  String advisorServices(String name, String arn) {
    return 'आपके सलाहकार $name ($arn) इस खाते को सेवा देते हैं।';
  }

  @override
  String get confirmWithOtp => 'OTP से पुष्टि करें';

  @override
  String get marketRisk =>
      'Mutual fund investments are subject to market risks.';

  @override
  String get monthlyAmount => 'मासिक राशि';

  @override
  String minimumAmount(String amount) {
    return 'न्यूनतम $amount';
  }

  @override
  String get orderFailed => 'ऑर्डर पूरा नहीं हो सका।';

  @override
  String completePayment(String reference) {
    return 'भुगतान पूरा करें · $reference';
  }

  @override
  String sipConfirmed(String reference) {
    return 'SIP की पुष्टि हुई · $reference';
  }

  @override
  String orderPlaced(String reference) {
    return 'ऑर्डर दिया गया · $reference';
  }

  @override
  String get enterOtp => 'OTP डालें';

  @override
  String otpSentToConfirm(String destination) {
    return 'इस अनुरोध की पुष्टि के लिए $destination पर भेजा गया।';
  }

  @override
  String get sixDigitOtp => 'छह अंकों का OTP';

  @override
  String get resendOtp => 'OTP फिर भेजें';

  @override
  String get holdingDetails => 'होल्डिंग का विवरण';

  @override
  String get currentValue => 'मौजूदा मूल्य';

  @override
  String get units => 'यूनिट';

  @override
  String get averageNav => 'औसत NAV';

  @override
  String get latestNav => 'नवीनतम NAV';

  @override
  String get folio => 'फ़ोलियो';

  @override
  String get planAndOption => 'प्लान · विकल्प';

  @override
  String get valueVsInvested => 'मूल्य बनाम निवेश';

  @override
  String get noHistoryYet => 'पर्याप्त इतिहास होने पर चार्ट दिखेगा।';

  @override
  String get investMore => 'और निवेश करें';

  @override
  String get myHoldings => 'मेरी होल्डिंग्स';

  @override
  String get noHoldings =>
      'अभी कोई होल्डिंग नहीं। पहले निवेश की यूनिट मिलने पर यहाँ दिखेंगी।';

  @override
  String get redeemFrom => 'किस फंड से रिडीम करें';

  @override
  String get assetMix => 'एसेट मिक्स';

  @override
  String get exploreFunds => 'फंड खोजें';

  @override
  String navAsOf(String date) {
    return '$date की NAV';
  }

  @override
  String get xirrUnavailable => 'XIRR के लिए लंबा इतिहास चाहिए।';

  @override
  String get absoluteReturn => 'कुल रिटर्न';

  @override
  String get switchReturn => 'XIRR और कुल रिटर्न के बीच बदलें';

  @override
  String get mySips => 'मेरी SIP';

  @override
  String get sipStatusActive => 'सक्रिय';

  @override
  String get sipStatusPaused => 'रुकी हुई';

  @override
  String get sipStatusStopped => 'बंद';

  @override
  String get noSips => 'अभी कोई SIP नहीं। किसी भी फंड पेज से शुरू करें।';

  @override
  String get runningSips => 'चालू';

  @override
  String sipNext(String date) {
    return 'अगली $date';
  }

  @override
  String sipPausedUntil(String date) {
    return '$date तक रुकी है';
  }

  @override
  String instalmentsPaid(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count किस्तें जमा',
      one: '1 किस्त जमा',
    );
    return '$_temp0';
  }

  @override
  String get orderHistory => 'ऑर्डर का इतिहास';

  @override
  String get statusPending => 'लंबित';

  @override
  String get statusProcessing => 'प्रक्रिया में';

  @override
  String get statusSuccessful => 'सफल';

  @override
  String get statusFailed => 'विफल';

  @override
  String get noOrders => 'अभी कोई ऑर्डर नहीं।';

  @override
  String get transactionHistory => 'लेन-देन का इतिहास';

  @override
  String get noTransactions =>
      'अभी कोई लेन-देन नहीं। यूनिट मिलने या रिडीम होने पर यहाँ दिखेंगे।';

  @override
  String get purchase => 'खरीद';

  @override
  String get redemption => 'रिडेम्प्शन';

  @override
  String get switchIn => 'स्विच इन';

  @override
  String get switchOut => 'स्विच आउट';

  @override
  String get lumpSum => 'एकमुश्त';

  @override
  String unitsCount(String units) {
    return '$units यूनिट';
  }

  @override
  String get assetClass => 'एसेट क्लास';

  @override
  String get category => 'श्रेणी';

  @override
  String get fundHouse => 'फंड हाउस';

  @override
  String get fund => 'फंड';

  @override
  String get targetMix => 'लक्ष्य मिश्रण';

  @override
  String get orderType => 'प्रकार';

  @override
  String get orderedOn => 'ऑर्डर की तारीख';

  @override
  String get goal => 'लक्ष्य';

  @override
  String get firstDebit => 'पहली कटौती';

  @override
  String get expectedPayout => 'भुगतान की संभावित तारीख';

  @override
  String get payment => 'भुगतान';

  @override
  String get paymentReceived => 'मिल गया';

  @override
  String get payNow => 'अभी भुगतान करें';

  @override
  String get approvePayment =>
      'अपने बैंक या UPI ऐप में भुगतान अनुरोध को मंज़ूरी दें।';

  @override
  String get refreshStatus => 'स्थिति रीफ़्रेश करें';

  @override
  String redeemAmountError(String max) {
    return '$max तक की राशि डालें';
  }

  @override
  String get redeemAll => 'पूरा रिडीम करें';

  @override
  String get redeemNote =>
      'पैसा आपके सत्यापित बैंक खाते में जाता है। एग्ज़िट लोड और टैक्स लग सकता है।';

  @override
  String get stopSipTitle => 'यह SIP बंद करें?';

  @override
  String get stopSipNote =>
      'आगे कोई किस्त नहीं कटेगी। आपकी मौजूदा यूनिट निवेशित रहेंगी।';

  @override
  String get stopSip => 'SIP बंद करें';

  @override
  String get started => 'शुरू हुई';

  @override
  String get nextInstalment => 'अगली किस्त';

  @override
  String get startsAgain => 'फिर शुरू होगी';

  @override
  String get yearlyStepUp => 'सालाना बढ़ोतरी';

  @override
  String get paidSoFar => 'जमा किस्तें';

  @override
  String get mandate => 'मैंडेट';

  @override
  String get pauseSip => 'SIP रोकें';

  @override
  String get resumeSip => 'SIP फिर शुरू करें';

  @override
  String get skipHowMany => 'कितनी किस्तें छोड़नी हैं?';

  @override
  String get taxReports => 'टैक्स रिपोर्ट';

  @override
  String get capitalGains => 'कैपिटल गेन';

  @override
  String get transactionStatement => 'लेन-देन स्टेटमेंट';

  @override
  String get financialYear => 'वित्तीय वर्ष';

  @override
  String get downloadReport => 'रिपोर्ट डाउनलोड करें';

  @override
  String get bankChecking => 'जाँच जारी';

  @override
  String get bankVerified => 'सत्यापित';

  @override
  String get bankNotVerified => 'सत्यापित नहीं';

  @override
  String get bankNameMismatch => 'नाम मेल नहीं खाता';

  @override
  String get bankAccounts => 'बैंक खाते';

  @override
  String get bankAccountsIntro =>
      'निवेश का भुगतान और रिडेम्प्शन का पैसा आपके अपने नाम के खाते से ही होता है।';

  @override
  String get noBankAccounts => 'अभी कोई बैंक खाता नहीं जोड़ा गया।';

  @override
  String get primaryAccount => 'मुख्य';

  @override
  String get accountSavings => 'बचत';

  @override
  String get accountCurrent => 'चालू';

  @override
  String get bankFailedNote =>
      'बैंक इस खाते को सत्यापित नहीं कर सका। नंबर और IFSC जाँचकर फिर से जोड़ें।';

  @override
  String get bankMismatchNote =>
      'इस खाते का नाम आपके KYC नाम से मेल नहीं खाता। अपने नाम का खाता इस्तेमाल करें।';

  @override
  String get accountNumber => 'खाता नंबर';

  @override
  String get accountNumberError => 'सही खाता नंबर डालें';

  @override
  String get confirmAccountNumber => 'खाता नंबर फिर से डालें';

  @override
  String get accountNumberMismatch => 'खाता नंबर मेल नहीं खाते';

  @override
  String get ifscError => 'सही IFSC डालें, जैसे HDFC0001234';

  @override
  String get accountType => 'खाते का प्रकार';

  @override
  String get bankCheckNote =>
      'हम आपके बैंक से जाँचते हैं कि खाता आपके नाम पर है।';

  @override
  String get verifyAccount => 'खाता सत्यापित करें';

  @override
  String get mandates => 'मैंडेट';

  @override
  String get mandatesIntro =>
      'मैंडेट से आपका बैंक आपकी तय सीमा तक SIP की किस्तें अपने आप भरता है।';

  @override
  String get noMandates => 'अभी कोई मैंडेट नहीं बना।';

  @override
  String get mandateRejected => 'अस्वीकृत';

  @override
  String get mandateCancelled => 'रद्द';

  @override
  String get tapToApprove => 'अपने बैंक से मंज़ूरी के लिए टैप करें';

  @override
  String mandateLimit(String amount) {
    return '$amount प्रति माह तक';
  }

  @override
  String get mandateNeedsBank => 'पहले एक सत्यापित बैंक खाता जोड़ें।';

  @override
  String mandateAmountError(String min, String max) {
    return '$min से $max के बीच राशि डालें';
  }

  @override
  String get upiAutopayNote => 'अपने UPI ऐप में एक बार मंज़ूरी दें।';

  @override
  String get enachNote =>
      'नेट बैंकिंग या डेबिट कार्ड से मंज़ूरी दें। इसमें सीमा ज़्यादा होती है।';

  @override
  String get bankAccount => 'बैंक खाता';

  @override
  String get monthlyLimit => 'मासिक सीमा';

  @override
  String get monthlyLimitNote =>
      'एक महीने में बैंक ज़्यादा से ज़्यादा इतना काट सकता है। केवल आपकी SIP राशि कटती है।';

  @override
  String get nominees => 'नॉमिनी';

  @override
  String get nomineesIntro =>
      'आपको कुछ होने पर नॉमिनी आपके निवेश का दावा कर सकता है।';

  @override
  String get nomineeRequired =>
      'नॉमिनी जोड़ें, या किसी को नॉमिनी न बनाने का विकल्प चुनें।';

  @override
  String nomineeShareTotal(String total) {
    return 'हिस्से मिलाकर 100% होने चाहिए। अभी कुल $total% है।';
  }

  @override
  String get nomineesSaved => 'नॉमिनी सेव हो गए।';

  @override
  String get noNominees => 'अभी कोई नॉमिनी नहीं जोड़ा गया।';

  @override
  String guardianIs(String name) {
    return 'अभिभावक: $name';
  }

  @override
  String get addNominee => 'नॉमिनी जोड़ें';

  @override
  String get nomineeOptOut => 'मैं किसी को नॉमिनी नहीं बनाना चाहता/चाहती';

  @override
  String get nomineeOptOutNote =>
      'आपके परिवार को निवेश का दावा करने के लिए अदालती काग़ज़ात लग सकते हैं।';

  @override
  String get relationSpouse => 'पति/पत्नी';

  @override
  String get relationFather => 'पिता';

  @override
  String get relationMother => 'माता';

  @override
  String get relationSon => 'पुत्र';

  @override
  String get relationDaughter => 'पुत्री';

  @override
  String get relationBrother => 'भाई';

  @override
  String get relationSister => 'बहन';

  @override
  String get relationOther => 'अन्य';

  @override
  String get fullName => 'पूरा नाम';

  @override
  String get nomineeNameError => 'नॉमिनी का पूरा नाम डालें';

  @override
  String get relationship => 'रिश्ता';

  @override
  String get relationshipError => 'रिश्ता चुनें';

  @override
  String get dateOfBirth => 'जन्म तिथि';

  @override
  String get dateOfBirthError => 'जन्म तिथि चुनें';

  @override
  String get guardianName => 'अभिभावक का नाम';

  @override
  String get guardianError =>
      '18 से कम उम्र के नॉमिनी के लिए अभिभावक ज़रूरी है';

  @override
  String get share => 'हिस्सा';

  @override
  String get shareError => '1 से 100 के बीच हिस्सा डालें';

  @override
  String get goalPlanEmpty =>
      'आपके सलाहकार ने अभी इस लक्ष्य की योजना तय नहीं की है। योजना तैयार होने पर आप यहाँ निवेश कर सकेंगे।';

  @override
  String welcomeName(String name) {
    return 'स्वागत है, $name';
  }

  @override
  String get bankAccountsLinkNote => 'जिन खातों से निवेश और रिडेम्प्शन होता है';

  @override
  String get mandatesLinkNote => 'आपकी SIP के लिए ऑटोमैटिक भुगतान';

  @override
  String get nomineesLinkNote => 'आपके निवेश का दावा कौन कर सकता है';

  @override
  String get advisorChatTitle => 'सलाहकार से चैट';

  @override
  String get advisorChatEmpty =>
      'अभी कोई संदेश नहीं। नीचे अपने सलाहकार को लिखें; जवाब यहाँ दिखेंगे।';

  @override
  String get advisorChatHint => 'संदेश लिखें';

  @override
  String get sendMessage => 'भेजें';

  @override
  String get noArticles => 'अभी कोई लेख नहीं।';

  @override
  String get articleNotFound => 'यह लेख नहीं मिला।';

  @override
  String get pageEmpty => 'इस पेज पर अभी कोई सामग्री नहीं है।';

  @override
  String get riskProfile => 'क्लाइंट रिस्क प्रोफ़ाइल';

  @override
  String get riskProfileLinkNote =>
      'आपके लिए कितना जोखिम सही है, और हर लक्ष्य के लिए मॉडल पोर्टफ़ोलियो';

  @override
  String get riskProfileIntro =>
      'अपनी आर्थिक स्थिति और नुकसान के बारे में अपनी सोच पर 12 सवालों के जवाब दें। कोई जवाब सही या ग़लत नहीं है।';

  @override
  String get riskCapacitySection => 'आपकी आर्थिक स्थिति';

  @override
  String get riskToleranceSection => 'जोखिम के साथ आपकी सहजता';

  @override
  String get riskAge => 'आपकी उम्र कितनी है?';

  @override
  String get riskAge1 => '60 या उससे ज़्यादा';

  @override
  String get riskAge2 => '45–59';

  @override
  String get riskAge3 => '35–44';

  @override
  String get riskAge4 => '35 से कम';

  @override
  String get riskIncome => 'आपकी आमदनी कितनी स्थिर है?';

  @override
  String get riskIncome1 => 'अनियमित, या मैं रिटायर हूँ';

  @override
  String get riskIncome2 => 'घटती-बढ़ती रहती है';

  @override
  String get riskIncome3 => 'स्थिर वेतन';

  @override
  String get riskIncome4 => 'बहुत स्थिर और बढ़ती हुई';

  @override
  String get riskDependants => 'आपकी आमदनी पर कितने लोग निर्भर हैं?';

  @override
  String get riskDependants1 => '4 या ज़्यादा';

  @override
  String get riskDependants2 => '3';

  @override
  String get riskDependants3 => '1–2';

  @override
  String get riskDependants4 => 'कोई नहीं';

  @override
  String get riskEmergency =>
      'आपकी आपातकालीन बचत कितने महीनों का खर्च चला सकती है?';

  @override
  String get riskEmergency1 => 'मेरे पास आपातकालीन बचत नहीं है';

  @override
  String get riskEmergency2 => '3 महीने से कम';

  @override
  String get riskEmergency3 => '3–6 महीने';

  @override
  String get riskEmergency4 => '6 महीने से ज़्यादा';

  @override
  String get riskEmi => 'आपकी आमदनी का कितना हिस्सा EMI में जाता है?';

  @override
  String get riskNetWorth =>
      'आप अपनी कुल संपत्ति का कितना हिस्सा यहाँ निवेश करेंगे?';

  @override
  String get riskOver50 => '50% से ज़्यादा';

  @override
  String get riskUnder10 => '10% से कम';

  @override
  String get riskExperience =>
      'आप कितने समय से म्यूचुअल फ़ंड या शेयरों में निवेश कर रहे हैं?';

  @override
  String get riskExperience1 => 'मैंने अभी तक निवेश नहीं किया';

  @override
  String get riskExperience2 => '2 साल से कम';

  @override
  String get riskExperience3 => '2–5 साल';

  @override
  String get riskExperience4 => '5 साल से ज़्यादा';

  @override
  String get riskFall =>
      'अगर आपका पोर्टफ़ोलियो एक महीने में 20% गिर जाए, तो आप क्या करेंगे?';

  @override
  String get riskFall1 => 'सब बेच दूँगा/दूँगी';

  @override
  String get riskFall2 => 'कुछ हिस्सा बेचूँगा/बेचूँगी';

  @override
  String get riskFall3 => 'बनाए रखूँगा/रखूँगी';

  @override
  String get riskFall4 => 'और निवेश करूँगा/करूँगी';

  @override
  String get riskTradeOff => 'आप क्या चुनेंगे?';

  @override
  String get riskTradeOff1 => 'मेरी पूँजी सुरक्षित रहे';

  @override
  String get riskTradeOff2 => 'ज़्यादातर स्थिरता';

  @override
  String get riskTradeOff3 => 'स्थिरता और बढ़त का संतुलन';

  @override
  String get riskTradeOff4 => 'सबसे ज़्यादा बढ़त';

  @override
  String get riskLossPeriod =>
      'नुकसान की भरपाई के लिए आप ज़्यादा से ज़्यादा कितना इंतज़ार कर सकते हैं?';

  @override
  String get riskLossPeriod1 => '6 महीने से कम';

  @override
  String get riskLossPeriod2 => '6–12 महीने';

  @override
  String get riskLossPeriod3 => '1–3 साल';

  @override
  String get riskLossPeriod4 => '3 साल से ज़्यादा';

  @override
  String get riskObjective => 'आपका मुख्य उद्देश्य क्या है?';

  @override
  String get riskObjective1 => 'नियमित आमदनी';

  @override
  String get riskObjective2 => 'महँगाई से आगे रहना';

  @override
  String get riskObjective3 => 'लंबी अवधि की बढ़त';

  @override
  String get riskObjective4 => 'तेज़ी से संपत्ति बनाना';

  @override
  String get riskSwings => 'हर साल घटते-बढ़ते रिटर्न के साथ आप कितने सहज हैं?';

  @override
  String get riskSwings1 => 'बहुत कम सहज';

  @override
  String get riskSwings2 => 'कम सहज';

  @override
  String get riskSwings3 => 'कुछ हद तक सहज';

  @override
  String get riskSwings4 => 'बहुत सहज';

  @override
  String get riskAnswerRequired => 'एक जवाब चुनें';

  @override
  String get riskAnswerAll =>
      'अपनी प्रोफ़ाइल देखने के लिए हर सवाल का जवाब दें।';

  @override
  String get riskSeeProfile => 'मेरी प्रोफ़ाइल देखें';

  @override
  String get riskRetake => 'फिर से जवाब दें';

  @override
  String get riskKeepProfile => 'मौजूदा प्रोफ़ाइल रखें';

  @override
  String get riskResult => 'आपकी रिस्क प्रोफ़ाइल';

  @override
  String get riskResultNote => 'यह नीचे दिए गए दो नतीजों में से कम वाला है।';

  @override
  String get riskCapacity => 'जोखिम क्षमता';

  @override
  String get riskCapacityNote => 'जितना नुकसान आपकी आर्थिक स्थिति सह सकती है';

  @override
  String get riskTolerance => 'जोखिम सहनशीलता';

  @override
  String get riskToleranceNote => 'जितने नुकसान में आप सहज हैं';

  @override
  String get riskValidUntil => 'कब तक मान्य';

  @override
  String get riskExpired =>
      'यह प्रोफ़ाइल 12 महीने से ज़्यादा पुरानी है। इसे अपडेट करने के लिए सवालों के जवाब फिर से दें।';

  @override
  String get riskConservative => 'कंज़र्वेटिव';

  @override
  String get riskModerate => 'मॉडरेट';

  @override
  String get riskModeratelyAggressive => 'मॉडरेटली एग्रेसिव';

  @override
  String get riskAggressive => 'एग्रेसिव';

  @override
  String get riskModelPortfolios => 'हर लक्ष्य के लिए मॉडल पोर्टफ़ोलियो';

  @override
  String get riskModelPortfoliosNote =>
      'जिस पैसे की ज़रूरत 3 साल से कम में है, वह हमेशा शॉर्ट-टर्म गोल पोर्टफ़ोलियो में जाता है।';

  @override
  String get riskNoGoals =>
      'कौन सा मॉडल पोर्टफ़ोलियो सही है, यह देखने के लिए लक्ष्य जोड़ें।';

  @override
  String get riskPortfolioShortTerm => 'शॉर्ट-टर्म गोल';

  @override
  String get riskPortfolioRetiree => 'रिटायरी';

  @override
  String get riskPortfolioGrowthLite => 'ग्रोथ-लाइट';

  @override
  String get riskPortfolioGrowth => 'ग्रोथ';

  @override
  String riskYearsLeft(int years) {
    String _temp0 = intl.Intl.pluralLogic(
      years,
      locale: localeName,
      other: '$years साल बाकी',
      zero: 'समय आ गया है',
    );
    return '$_temp0';
  }

  @override
  String get riskApprovalNote =>
      'फ़ंड सुझाने से पहले आपके सलाहकार को इस प्रोफ़ाइल को मंज़ूरी देनी होगी। हर फ़ंड का रिस्कोमीटर आपकी प्रोफ़ाइल के बराबर या उससे कम होना चाहिए।';

  @override
  String get aboutYou => 'आपके बारे में';

  @override
  String get aboutYouLinkNote => 'आपके निवेश खाते के लिए व्यवसाय, आय और पता';

  @override
  String get aboutYouIntro =>
      'निवेश खाता खोलने के लिए फंड हाउस और एक्सचेंज को ये जानकारियाँ चाहिए। ये निजी रहती हैं।';

  @override
  String get occupationLabel => 'व्यवसाय';

  @override
  String get yearlyIncome => 'वार्षिक आय';

  @override
  String get sourceOfWealth => 'संपत्ति का स्रोत';

  @override
  String get pepQuestion =>
      'क्या आप या आपके करीबी रिश्तेदार राजनीतिक रूप से प्रभावशाली व्यक्ति हैं?';

  @override
  String get birthPlace => 'जन्म स्थान';

  @override
  String get addressLine1 => 'पता पंक्ति 1';

  @override
  String get addressLine2 => 'पता पंक्ति 2 (वैकल्पिक)';

  @override
  String get addressLine3 => 'पता पंक्ति 3 (वैकल्पिक)';

  @override
  String get cityLabel => 'शहर';

  @override
  String get stateLabel => 'राज्य';

  @override
  String get pincodeLabel => 'पिन कोड';

  @override
  String get ckycOptional => 'CKYC नंबर (वैकल्पिक)';

  @override
  String get bornInIndiaDeclaration => 'मेरा जन्म भारत में हुआ है';

  @override
  String get taxIndiaDeclaration => 'मैं केवल भारत में कर देता/देती हूँ';

  @override
  String get fatcaDeclaration =>
      'मैं पुष्टि करता/करती हूँ कि ये जानकारियाँ सही हैं';

  @override
  String get aboutYouSaved => 'आपकी जानकारी सहेज ली गई।';

  @override
  String get chooseAnOption => 'एक विकल्प चुनें';

  @override
  String get addressError => 'अपना पता लिखें (केवल अक्षर और अंक, अधिकतम 40)।';

  @override
  String get pincodeError => 'सही 6 अंकों का पिन कोड लिखें।';

  @override
  String get ckycError => 'CKYC नंबर 14 अंकों का होता है।';

  @override
  String get declarationNeeded => 'आगे बढ़ने के लिए इसे चुनें।';

  @override
  String get saveDetails => 'जानकारी सहेजें';

  @override
  String get nomineePan => 'नामित व्यक्ति का PAN (वैकल्पिक)';

  @override
  String get nomineePanError => 'सही PAN लिखें, जैसे ABCDE1234F।';

  @override
  String nomineePanOnFile(String pan) {
    return 'PAN दर्ज है: $pan। रखने के लिए खाली छोड़ें।';
  }

  @override
  String get aboutYouNeededToInvest =>
      'निवेश करने से पहले अपने बारे में थोड़ी जानकारी दें। इसमें एक मिनट लगता है।';

  @override
  String get completeAboutYou => 'अपने बारे में जानकारी पूरी करें';

  @override
  String get confirmWithFundHouse => 'फंड हाउस से पुष्टि करें';

  @override
  String get signedOutOnDevice => 'आप इस डिवाइस पर साइन आउट हो गए हैं।';

  @override
  String get investorHome => 'निवेशक होम';

  @override
  String get signingOut => 'साइन आउट हो रहा है…';

  @override
  String get signOut => 'साइन आउट';

  @override
  String get investorWorkspace => 'निवेशक कार्यक्षेत्र';

  @override
  String get welcomeInvestorHome => 'आपके निवेशक होम में स्वागत है';

  @override
  String get investorHomeSubtitle =>
      'ऑनबोर्डिंग जारी रखने, स्कीम देखने और अपनी रिसर्च पर लौटने की एक साफ़ जगह।';

  @override
  String get explorePlatform => 'अपना प्लैटफ़ॉर्म देखें';

  @override
  String get explorePlatformNote =>
      'अपनी जानकारी संभालें, फ़ंड पर रिसर्च करें और बुनियादी बातें सीखें।';

  @override
  String get yourWatchlist => 'आपकी वॉचलिस्ट';

  @override
  String get yourWatchlistNote => 'रिसर्च के लिए सहेजी गई स्कीमों पर लौटें।';

  @override
  String get planAnInvestment => 'निवेश की योजना बनाएँ';

  @override
  String get planAnInvestmentNote =>
      'लक्ष्य और SIP के अनुमान देखने के लिए मुफ़्त कैलकुलेटर इस्तेमाल करें।';

  @override
  String get learnTheBasics => 'बुनियादी बातें सीखें';

  @override
  String get learnTheBasicsNote => 'सरल भाषा में सीखकर अपनी समझ बढ़ाएँ।';

  @override
  String get researchDisclaimer =>
      'रिसर्च जानकारी व्यक्तिगत निवेश सलाह नहीं है। KYC और खाता चालू करने के लिए अधिकृत सत्यापन ज़रूरी है।';

  @override
  String get yourKyc => 'आपका KYC';

  @override
  String get startKyc => 'KYC शुरू करें';

  @override
  String get viewKycStatus => 'KYC स्थिति देखें';

  @override
  String get viewKycDetails => 'KYC विवरण देखें';

  @override
  String get continueKyc => 'KYC जारी रखें';

  @override
  String get placeOfBirthError =>
      'अपना जन्म स्थान लिखें (केवल अक्षर और अंक, अधिकतम 40)।';

  @override
  String get cityError => 'अपना शहर लिखें (केवल अक्षर और अंक, अधिकतम 35)।';

  @override
  String refundPending(String amount) {
    return 'ये फ़ंड नहीं खरीदे गए, इसलिए आपका $amount का भुगतान उसी बैंक खाते में लौटेगा जिससे आया था। अगर यह न पहुँचे, तो अपने सलाहकार से संपर्क करें।';
  }
}
