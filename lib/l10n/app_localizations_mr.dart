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
  String get invested => 'गुंतवणूक';

  @override
  String get gain => 'नफा';

  @override
  String get monthlySip => 'मासिक SIP';

  @override
  String get yourGoals => 'तुमची उद्दिष्टे';

  @override
  String get seeAll => 'सर्व पहा';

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

  @override
  String get somethingWentWrong => 'काहीतरी चुकले. पुन्हा प्रयत्न करा.';

  @override
  String get retry => 'पुन्हा प्रयत्न करा';

  @override
  String get ok => 'ठीक आहे';

  @override
  String get cancel => 'रद्द करा';

  @override
  String get save => 'सेव्ह करा';

  @override
  String get edit => 'बदला';

  @override
  String get change => 'बदला';

  @override
  String get done => 'झाले';

  @override
  String get remove => 'काढून टाका';

  @override
  String get confirm => 'पुष्टी करा';

  @override
  String get none => 'नाही';

  @override
  String get amount => 'रक्कम';

  @override
  String get total => 'एकूण';

  @override
  String get value => 'मूल्य';

  @override
  String get returns => 'परतावा';

  @override
  String get filterAll => 'सर्व';

  @override
  String get nothingForFilter => 'या फिल्टरसाठी काहीही नाही.';

  @override
  String get previousPage => 'मागील पान';

  @override
  String get nextPage => 'पुढील पान';

  @override
  String get linkNotOpened => 'पान उघडता आले नाही. पुन्हा प्रयत्न करा.';

  @override
  String get confirmYourSip => 'तुमच्या SIP ची पुष्टी करा';

  @override
  String get confirmYourInvestment => 'तुमच्या गुंतवणुकीची पुष्टी करा';

  @override
  String get forGoal => 'उद्दिष्ट:';

  @override
  String get noGoal => 'उद्दिष्ट नाही';

  @override
  String get investFor => 'कशासाठी गुंतवणूक';

  @override
  String get monthlyTotal => 'मासिक एकूण';

  @override
  String get sipDate => 'SIP ची तारीख';

  @override
  String get debitedMonthly => 'दर महिन्याला वजा होईल';

  @override
  String dayOfMonth(String day) {
    return 'महिन्याची $day';
  }

  @override
  String get raiseSip => 'दरवर्षी SIP 10% वाढवा';

  @override
  String get raiseSipNote => 'तुमचे उत्पन्न आणि महागाईसोबत राहते';

  @override
  String get nominee => 'नॉमिनी';

  @override
  String get setUpMandate => 'मँडेट तयार करा';

  @override
  String get addBankAccount => 'बँक खाते जोडा';

  @override
  String get payWith => 'पेमेंटची पद्धत';

  @override
  String get needMandate => 'SIP साठी सक्रिय मँडेट आवश्यक आहे.';

  @override
  String get needBankAccount => 'पडताळलेले बँक खाते आवश्यक आहे.';

  @override
  String mandateTooLow(String amount) {
    return 'या मँडेटची मर्यादा $amount आहे. दुसरे मँडेट निवडा किंवा रक्कम कमी करा.';
  }

  @override
  String firstInstalmentNote(String amount, String date) {
    return '$amount चा पहिला हप्ता $date रोजी वजा होईल. तुम्ही पोर्टफोलिओमधून कधीही थांबवू किंवा बंद करू शकता.';
  }

  @override
  String lumpSumNote(String amount) {
    return '$amount आता वजा होईल. पैसे फंड हाउसला पोहोचतील त्या दिवसाच्या NAV ने युनिट मिळतील.';
  }

  @override
  String advisorServices(String name, String arn) {
    return 'तुमचे सल्लागार $name ($arn) या खात्याला सेवा देतात.';
  }

  @override
  String get confirmWithOtp => 'OTP ने पुष्टी करा';

  @override
  String get marketRisk =>
      'Mutual fund investments are subject to market risks.';

  @override
  String get monthlyAmount => 'मासिक रक्कम';

  @override
  String minimumAmount(String amount) {
    return 'किमान $amount';
  }

  @override
  String get orderFailed => 'ऑर्डर पूर्ण होऊ शकली नाही.';

  @override
  String completePayment(String reference) {
    return 'पेमेंट पूर्ण करा · $reference';
  }

  @override
  String sipConfirmed(String reference) {
    return 'SIP ची पुष्टी झाली · $reference';
  }

  @override
  String orderPlaced(String reference) {
    return 'ऑर्डर दिली · $reference';
  }

  @override
  String get enterOtp => 'OTP टाका';

  @override
  String otpSentToConfirm(String destination) {
    return 'या विनंतीच्या पुष्टीसाठी $destination वर पाठवला.';
  }

  @override
  String get sixDigitOtp => 'सहा अंकी OTP';

  @override
  String get resendOtp => 'OTP पुन्हा पाठवा';

  @override
  String get holdingDetails => 'होल्डिंगचा तपशील';

  @override
  String get currentValue => 'सध्याचे मूल्य';

  @override
  String get units => 'युनिट';

  @override
  String get averageNav => 'सरासरी NAV';

  @override
  String get latestNav => 'नवीनतम NAV';

  @override
  String get folio => 'फोलिओ';

  @override
  String get planAndOption => 'प्लॅन · पर्याय';

  @override
  String get valueVsInvested => 'मूल्य विरुद्ध गुंतवणूक';

  @override
  String get noHistoryYet => 'पुरेसा इतिहास झाल्यावर चार्ट दिसेल.';

  @override
  String get investMore => 'आणखी गुंतवा';

  @override
  String get myHoldings => 'माझ्या होल्डिंग्ज';

  @override
  String get noHoldings =>
      'अजून होल्डिंग नाही. पहिल्या गुंतवणुकीची युनिट मिळाल्यावर येथे दिसतील.';

  @override
  String get redeemFrom => 'कोणत्या फंडातून रिडीम करायचे';

  @override
  String get assetMix => 'मालमत्ता मिश्रण';

  @override
  String get exploreFunds => 'फंड शोधा';

  @override
  String navAsOf(String date) {
    return '$date ची NAV';
  }

  @override
  String get xirrUnavailable => 'XIRR साठी जास्त कालावधीचा इतिहास लागतो.';

  @override
  String get absoluteReturn => 'एकूण परतावा';

  @override
  String get switchReturn => 'XIRR आणि एकूण परतावा यांत बदला';

  @override
  String get mySips => 'माझ्या SIP';

  @override
  String get sipStatusActive => 'सक्रिय';

  @override
  String get sipStatusPaused => 'थांबवलेली';

  @override
  String get sipStatusStopped => 'बंद';

  @override
  String get noSips => 'अजून SIP नाही. कोणत्याही फंड पानावरून सुरू करा.';

  @override
  String get runningSips => 'चालू';

  @override
  String sipNext(String date) {
    return 'पुढील $date';
  }

  @override
  String sipPausedUntil(String date) {
    return '$date पर्यंत थांबवली आहे';
  }

  @override
  String instalmentsPaid(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count हप्ते भरले',
      one: '1 हप्ता भरला',
    );
    return '$_temp0';
  }

  @override
  String get orderHistory => 'ऑर्डरचा इतिहास';

  @override
  String get statusPending => 'प्रलंबित';

  @override
  String get statusProcessing => 'प्रक्रियेत';

  @override
  String get statusSuccessful => 'यशस्वी';

  @override
  String get statusFailed => 'अयशस्वी';

  @override
  String get noOrders => 'अजून ऑर्डर नाही.';

  @override
  String get transactionHistory => 'व्यवहारांचा इतिहास';

  @override
  String get noTransactions =>
      'अजून व्यवहार नाहीत. युनिट मिळाल्यावर किंवा रिडीम झाल्यावर येथे दिसतील.';

  @override
  String get purchase => 'खरेदी';

  @override
  String get redemption => 'रिडेम्प्शन';

  @override
  String get switchIn => 'स्विच इन';

  @override
  String get switchOut => 'स्विच आउट';

  @override
  String get lumpSum => 'एकरकमी';

  @override
  String unitsCount(String units) {
    return '$units युनिट';
  }

  @override
  String get assetClass => 'मालमत्ता वर्ग';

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
  String get orderedOn => 'ऑर्डरची तारीख';

  @override
  String get goal => 'उद्दिष्ट';

  @override
  String get firstDebit => 'पहिली वजावट';

  @override
  String get expectedPayout => 'पैसे मिळण्याची अपेक्षित तारीख';

  @override
  String get payment => 'पेमेंट';

  @override
  String get paymentReceived => 'मिळाले';

  @override
  String get payNow => 'आता पैसे भरा';

  @override
  String get approvePayment =>
      'तुमच्या बँक किंवा UPI ॲपमध्ये पेमेंट विनंतीला मंजुरी द्या.';

  @override
  String get refreshStatus => 'स्थिती रिफ्रेश करा';

  @override
  String redeemAmountError(String max) {
    return '$max पर्यंतची रक्कम टाका';
  }

  @override
  String get redeemAll => 'सर्व रिडीम करा';

  @override
  String get redeemNote =>
      'पैसे तुमच्या पडताळलेल्या बँक खात्यात जातात. एक्झिट लोड आणि कर लागू होऊ शकतो.';

  @override
  String get stopSipTitle => 'ही SIP बंद करायची?';

  @override
  String get stopSipNote =>
      'यापुढे हप्ते वजा होणार नाहीत. तुमची सध्याची युनिट गुंतवलेली राहतील.';

  @override
  String get stopSip => 'SIP बंद करा';

  @override
  String get started => 'सुरू झाली';

  @override
  String get nextInstalment => 'पुढील हप्ता';

  @override
  String get startsAgain => 'पुन्हा सुरू होईल';

  @override
  String get yearlyStepUp => 'वार्षिक वाढ';

  @override
  String get paidSoFar => 'भरलेले हप्ते';

  @override
  String get mandate => 'मँडेट';

  @override
  String get pauseSip => 'SIP थांबवा';

  @override
  String get resumeSip => 'SIP पुन्हा सुरू करा';

  @override
  String get skipHowMany => 'किती हप्ते वगळायचे?';

  @override
  String get taxReports => 'कर अहवाल';

  @override
  String get capitalGains => 'भांडवली नफा';

  @override
  String get transactionStatement => 'व्यवहार विवरण';

  @override
  String get financialYear => 'आर्थिक वर्ष';

  @override
  String get downloadReport => 'अहवाल डाउनलोड करा';

  @override
  String get bankChecking => 'तपासणी सुरू';

  @override
  String get bankVerified => 'पडताळलेले';

  @override
  String get bankNotVerified => 'पडताळलेले नाही';

  @override
  String get bankNameMismatch => 'नाव जुळत नाही';

  @override
  String get bankAccounts => 'बँक खाती';

  @override
  String get bankAccountsIntro =>
      'गुंतवणूक आणि रिडेम्प्शनचे पैसे तुमच्या स्वतःच्या नावाच्या खात्यातूनच होतात.';

  @override
  String get noBankAccounts => 'अजून बँक खाते जोडलेले नाही.';

  @override
  String get primaryAccount => 'मुख्य';

  @override
  String get accountSavings => 'बचत';

  @override
  String get accountCurrent => 'चालू';

  @override
  String get bankFailedNote =>
      'बँक हे खाते पडताळू शकली नाही. क्रमांक आणि IFSC तपासून पुन्हा जोडा.';

  @override
  String get bankMismatchNote =>
      'या खात्यावरील नाव तुमच्या KYC नावाशी जुळत नाही. स्वतःच्या नावाचे खाते वापरा.';

  @override
  String get accountNumber => 'खाते क्रमांक';

  @override
  String get accountNumberError => 'योग्य खाते क्रमांक टाका';

  @override
  String get confirmAccountNumber => 'खाते क्रमांक पुन्हा टाका';

  @override
  String get accountNumberMismatch => 'खाते क्रमांक जुळत नाहीत';

  @override
  String get ifscError => 'योग्य IFSC टाका, जसे HDFC0001234';

  @override
  String get accountType => 'खात्याचा प्रकार';

  @override
  String get bankCheckNote =>
      'खाते तुमच्या नावावर असल्याची आम्ही बँकेकडून खात्री करतो.';

  @override
  String get verifyAccount => 'खाते पडताळा';

  @override
  String get mandates => 'मँडेट';

  @override
  String get mandatesIntro =>
      'मँडेटमुळे तुमची बँक तुम्ही ठरवलेल्या मर्यादेपर्यंत SIP चे हप्ते आपोआप भरते.';

  @override
  String get noMandates => 'अजून मँडेट तयार केलेले नाही.';

  @override
  String get mandateRejected => 'नाकारले';

  @override
  String get mandateCancelled => 'रद्द';

  @override
  String get tapToApprove => 'बँकेकडून मंजुरीसाठी टॅप करा';

  @override
  String mandateLimit(String amount) {
    return 'दरमहा $amount पर्यंत';
  }

  @override
  String get mandateNeedsBank => 'आधी पडताळलेले बँक खाते जोडा.';

  @override
  String mandateAmountError(String min, String max) {
    return '$min ते $max दरम्यान रक्कम टाका';
  }

  @override
  String get upiAutopayNote => 'तुमच्या UPI ॲपमध्ये एकदा मंजुरी द्या.';

  @override
  String get enachNote =>
      'नेट बँकिंग किंवा डेबिट कार्डने मंजुरी द्या. यात मर्यादा जास्त असते.';

  @override
  String get bankAccount => 'बँक खाते';

  @override
  String get monthlyLimit => 'मासिक मर्यादा';

  @override
  String get monthlyLimitNote =>
      'बँक एका महिन्यात जास्तीत जास्त इतके वजा करू शकते. फक्त तुमची SIP रक्कम वजा होते.';

  @override
  String get nominees => 'नॉमिनी';

  @override
  String get nomineesIntro =>
      'तुम्हाला काही झाल्यास नॉमिनी तुमच्या गुंतवणुकीवर दावा करू शकतो.';

  @override
  String get nomineeRequired =>
      'नॉमिनी जोडा, किंवा कोणालाही नॉमिनी न करण्याचा पर्याय निवडा.';

  @override
  String nomineeShareTotal(String total) {
    return 'हिस्से मिळून 100% व्हायला हवेत. सध्या एकूण $total% आहे.';
  }

  @override
  String get nomineesSaved => 'नॉमिनी सेव्ह झाले.';

  @override
  String get noNominees => 'अजून नॉमिनी जोडलेला नाही.';

  @override
  String guardianIs(String name) {
    return 'पालक: $name';
  }

  @override
  String get addNominee => 'नॉमिनी जोडा';

  @override
  String get nomineeOptOut => 'मला कोणालाही नॉमिनी करायचे नाही';

  @override
  String get nomineeOptOutNote =>
      'तुमच्या कुटुंबाला गुंतवणुकीवर दावा करण्यासाठी न्यायालयाची कागदपत्रे लागू शकतात.';

  @override
  String get relationSpouse => 'पती/पत्नी';

  @override
  String get relationFather => 'वडील';

  @override
  String get relationMother => 'आई';

  @override
  String get relationSon => 'मुलगा';

  @override
  String get relationDaughter => 'मुलगी';

  @override
  String get relationBrother => 'भाऊ';

  @override
  String get relationSister => 'बहीण';

  @override
  String get relationOther => 'इतर';

  @override
  String get fullName => 'पूर्ण नाव';

  @override
  String get nomineeNameError => 'नॉमिनीचे पूर्ण नाव टाका';

  @override
  String get relationship => 'नाते';

  @override
  String get relationshipError => 'नाते निवडा';

  @override
  String get dateOfBirth => 'जन्मतारीख';

  @override
  String get dateOfBirthError => 'जन्मतारीख निवडा';

  @override
  String get guardianName => 'पालकाचे नाव';

  @override
  String get guardianError => '18 वर्षांखालील नॉमिनीसाठी पालक आवश्यक आहे';

  @override
  String get share => 'हिस्सा';

  @override
  String get shareError => '1 ते 100 दरम्यान हिस्सा टाका';

  @override
  String get goalPlanEmpty =>
      'तुमच्या सल्लागारांनी अजून या उद्दिष्टाची योजना ठरवलेली नाही. योजना तयार झाल्यावर तुम्ही येथे गुंतवणूक करू शकाल.';

  @override
  String welcomeName(String name) {
    return 'स्वागत आहे, $name';
  }

  @override
  String get bankAccountsLinkNote => 'गुंतवणूक आणि रिडेम्प्शनसाठीची खाती';

  @override
  String get mandatesLinkNote => 'तुमच्या SIP साठी स्वयंचलित पेमेंट';

  @override
  String get nomineesLinkNote => 'तुमच्या गुंतवणुकीवर कोण दावा करू शकते';

  @override
  String get advisorChatTitle => 'सल्लागाराशी चॅट';

  @override
  String get advisorChatEmpty =>
      'अजून संदेश नाहीत. खाली तुमच्या सल्लागाराला लिहा; उत्तरे येथे दिसतील.';

  @override
  String get advisorChatHint => 'संदेश लिहा';

  @override
  String get sendMessage => 'पाठवा';

  @override
  String get noArticles => 'अजून लेख नाहीत.';

  @override
  String get articleNotFound => 'हा लेख सापडला नाही.';

  @override
  String get pageEmpty => 'या पानावर अजून मजकूर नाही.';

  @override
  String get riskProfile => 'क्लायंट रिस्क प्रोफाइल';

  @override
  String get riskProfileLinkNote =>
      'तुमच्यासाठी किती जोखीम योग्य आहे, आणि प्रत्येक ध्येयासाठी मॉडेल पोर्टफोलिओ';

  @override
  String get riskProfileIntro =>
      'तुमची आर्थिक स्थिती आणि तोट्याबद्दल तुम्हाला काय वाटते यावर 12 प्रश्नांची उत्तरे द्या. कोणतेही उत्तर बरोबर किंवा चूक नाही.';

  @override
  String get riskCapacitySection => 'तुमची आर्थिक स्थिती';

  @override
  String get riskToleranceSection => 'जोखमीबाबत तुमची सहजता';

  @override
  String get riskAge => 'तुमचे वय किती आहे?';

  @override
  String get riskAge1 => '60 किंवा त्याहून जास्त';

  @override
  String get riskAge2 => '45–59';

  @override
  String get riskAge3 => '35–44';

  @override
  String get riskAge4 => '35 पेक्षा कमी';

  @override
  String get riskIncome => 'तुमचे उत्पन्न किती स्थिर आहे?';

  @override
  String get riskIncome1 => 'अनियमित, किंवा मी निवृत्त आहे';

  @override
  String get riskIncome2 => 'कमी-जास्त होते';

  @override
  String get riskIncome3 => 'स्थिर पगार';

  @override
  String get riskIncome4 => 'खूप स्थिर आणि वाढणारे';

  @override
  String get riskDependants => 'तुमच्या उत्पन्नावर किती जण अवलंबून आहेत?';

  @override
  String get riskDependants1 => '4 किंवा जास्त';

  @override
  String get riskDependants2 => '3';

  @override
  String get riskDependants3 => '1–2';

  @override
  String get riskDependants4 => 'कोणीही नाही';

  @override
  String get riskEmergency =>
      'तुमची आपत्कालीन बचत किती महिन्यांचा खर्च भागवू शकते?';

  @override
  String get riskEmergency1 => 'माझ्याकडे आपत्कालीन बचत नाही';

  @override
  String get riskEmergency2 => '3 महिन्यांपेक्षा कमी';

  @override
  String get riskEmergency3 => '3–6 महिने';

  @override
  String get riskEmergency4 => '6 महिन्यांपेक्षा जास्त';

  @override
  String get riskEmi => 'तुमच्या उत्पन्नाचा किती भाग EMI मध्ये जातो?';

  @override
  String get riskNetWorth =>
      'तुम्ही तुमच्या एकूण संपत्तीचा किती भाग इथे गुंतवणार आहात?';

  @override
  String get riskOver50 => '50% पेक्षा जास्त';

  @override
  String get riskUnder10 => '10% पेक्षा कमी';

  @override
  String get riskExperience =>
      'तुम्ही किती काळापासून म्युच्युअल फंड किंवा शेअर्समध्ये गुंतवणूक करत आहात?';

  @override
  String get riskExperience1 => 'मी अजून गुंतवणूक केलेली नाही';

  @override
  String get riskExperience2 => '2 वर्षांपेक्षा कमी';

  @override
  String get riskExperience3 => '2–5 वर्षे';

  @override
  String get riskExperience4 => '5 वर्षांपेक्षा जास्त';

  @override
  String get riskFall =>
      'तुमचा पोर्टफोलिओ एका महिन्यात 20% घसरला, तर तुम्ही काय कराल?';

  @override
  String get riskFall1 => 'सर्व विकेन';

  @override
  String get riskFall2 => 'काही भाग विकेन';

  @override
  String get riskFall3 => 'तसेच ठेवेन';

  @override
  String get riskFall4 => 'आणखी गुंतवणूक करेन';

  @override
  String get riskTradeOff => 'तुम्ही काय निवडाल?';

  @override
  String get riskTradeOff1 => 'माझे भांडवल सुरक्षित राहावे';

  @override
  String get riskTradeOff2 => 'मुख्यतः स्थिरता';

  @override
  String get riskTradeOff3 => 'स्थिरता आणि वाढ यांचा समतोल';

  @override
  String get riskTradeOff4 => 'जास्तीत जास्त वाढ';

  @override
  String get riskLossPeriod =>
      'तोटा भरून निघण्यासाठी तुम्ही जास्तीत जास्त किती काळ थांबू शकता?';

  @override
  String get riskLossPeriod1 => '6 महिन्यांपेक्षा कमी';

  @override
  String get riskLossPeriod2 => '6–12 महिने';

  @override
  String get riskLossPeriod3 => '1–3 वर्षे';

  @override
  String get riskLossPeriod4 => '3 वर्षांपेक्षा जास्त';

  @override
  String get riskObjective => 'तुमचे मुख्य उद्दिष्ट काय आहे?';

  @override
  String get riskObjective1 => 'नियमित उत्पन्न';

  @override
  String get riskObjective2 => 'महागाईवर मात करणे';

  @override
  String get riskObjective3 => 'दीर्घकालीन वाढ';

  @override
  String get riskObjective4 => 'वेगाने संपत्ती निर्माण';

  @override
  String get riskSwings =>
      'दरवर्षी कमी-जास्त होणाऱ्या परताव्याबाबत तुम्ही किती सहज आहात?';

  @override
  String get riskSwings1 => 'खूप कमी सहज';

  @override
  String get riskSwings2 => 'कमी सहज';

  @override
  String get riskSwings3 => 'मध्यम सहज';

  @override
  String get riskSwings4 => 'खूप सहज';

  @override
  String get riskAnswerRequired => 'एक उत्तर निवडा';

  @override
  String get riskAnswerAll =>
      'तुमचे प्रोफाइल पाहण्यासाठी प्रत्येक प्रश्नाचे उत्तर द्या.';

  @override
  String get riskSeeProfile => 'माझे प्रोफाइल पहा';

  @override
  String get riskRetake => 'पुन्हा उत्तरे द्या';

  @override
  String get riskKeepProfile => 'सध्याचे प्रोफाइल ठेवा';

  @override
  String get riskResult => 'तुमचे रिस्क प्रोफाइल';

  @override
  String get riskResultNote => 'हे खालील दोन निकालांपैकी कमी असलेले आहे.';

  @override
  String get riskCapacity => 'जोखीम क्षमता';

  @override
  String get riskCapacityNote => 'तुमची आर्थिक स्थिती सहन करू शकेल असा तोटा';

  @override
  String get riskTolerance => 'जोखीम सहनशीलता';

  @override
  String get riskToleranceNote => 'तुम्हाला सहज वाटेल इतका तोटा';

  @override
  String get riskValidUntil => 'कधीपर्यंत वैध';

  @override
  String get riskExpired =>
      'हे प्रोफाइल 12 महिन्यांपेक्षा जुने आहे. ते अपडेट करण्यासाठी प्रश्नांची उत्तरे पुन्हा द्या.';

  @override
  String get riskConservative => 'कंझर्व्हेटिव्ह';

  @override
  String get riskModerate => 'मॉडरेट';

  @override
  String get riskModeratelyAggressive => 'मॉडरेटली अ‍ॅग्रेसिव्ह';

  @override
  String get riskAggressive => 'अ‍ॅग्रेसिव्ह';

  @override
  String get riskModelPortfolios => 'प्रत्येक ध्येयासाठी मॉडेल पोर्टफोलिओ';

  @override
  String get riskModelPortfoliosNote =>
      '3 वर्षांपेक्षा कमी काळात लागणारे पैसे नेहमी शॉर्ट-टर्म गोल पोर्टफोलिओमध्ये जातात.';

  @override
  String get riskNoGoals =>
      'कोणता मॉडेल पोर्टफोलिओ योग्य आहे हे पाहण्यासाठी ध्येय जोडा.';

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
      other: '$years वर्षे बाकी',
      one: '1 वर्ष बाकी',
      zero: 'वेळ आली आहे',
    );
    return '$_temp0';
  }

  @override
  String get riskApprovalNote =>
      'फंड सुचवण्यापूर्वी तुमच्या सल्लागाराने हे प्रोफाइल मंजूर करणे आवश्यक आहे. प्रत्येक फंडाचा रिस्कोमीटर तुमच्या प्रोफाइलइतका किंवा त्यापेक्षा कमी असावा.';

  @override
  String get aboutYou => 'तुमच्याबद्दल';

  @override
  String get aboutYouLinkNote =>
      'तुमच्या गुंतवणूक खात्यासाठी व्यवसाय, उत्पन्न आणि पत्ता';

  @override
  String get aboutYouIntro =>
      'गुंतवणूक खाते उघडण्यासाठी फंड हाऊस आणि एक्स्चेंजला ही माहिती लागते. ती खासगी राहते.';

  @override
  String get occupationLabel => 'व्यवसाय';

  @override
  String get yearlyIncome => 'वार्षिक उत्पन्न';

  @override
  String get sourceOfWealth => 'संपत्तीचा स्रोत';

  @override
  String get pepQuestion =>
      'तुम्ही किंवा जवळचे नातेवाईक राजकीयदृष्ट्या प्रभावशाली व्यक्ती आहात का?';

  @override
  String get birthPlace => 'जन्मस्थान';

  @override
  String get addressLine1 => 'पत्ता ओळ 1';

  @override
  String get addressLine2 => 'पत्ता ओळ 2 (ऐच्छिक)';

  @override
  String get addressLine3 => 'पत्ता ओळ 3 (ऐच्छिक)';

  @override
  String get cityLabel => 'शहर';

  @override
  String get stateLabel => 'राज्य';

  @override
  String get pincodeLabel => 'पिन कोड';

  @override
  String get ckycOptional => 'CKYC क्रमांक (ऐच्छिक)';

  @override
  String get bornInIndiaDeclaration => 'माझा जन्म भारतात झाला आहे';

  @override
  String get taxIndiaDeclaration => 'मी फक्त भारतात कर भरतो/भरते';

  @override
  String get fatcaDeclaration => 'मी पुष्टी करतो/करते की ही माहिती बरोबर आहे';

  @override
  String get aboutYouSaved => 'तुमची माहिती जतन झाली.';

  @override
  String get chooseAnOption => 'एक पर्याय निवडा';

  @override
  String get addressError => 'तुमचा पत्ता लिहा (फक्त अक्षरे आणि अंक, कमाल 40).';

  @override
  String get pincodeError => 'योग्य 6 अंकी पिन कोड लिहा.';

  @override
  String get ckycError => 'CKYC क्रमांक 14 अंकी असतो.';

  @override
  String get declarationNeeded => 'पुढे जाण्यासाठी हे निवडा.';

  @override
  String get saveDetails => 'माहिती जतन करा';

  @override
  String get nomineePan => 'नामनिर्देशित व्यक्तीचा PAN (ऐच्छिक)';

  @override
  String get nomineePanError => 'योग्य PAN लिहा, उदा. ABCDE1234F.';

  @override
  String nomineePanOnFile(String pan) {
    return 'PAN नोंदवलेला आहे: $pan. ठेवण्यासाठी रिकामे सोडा.';
  }

  @override
  String get aboutYouNeededToInvest =>
      'गुंतवणूक करण्यापूर्वी तुमच्याबद्दल थोडी माहिती द्या. यास एक मिनिट लागतो.';

  @override
  String get completeAboutYou => 'तुमच्याबद्दलची माहिती पूर्ण करा';

  @override
  String get confirmWithFundHouse => 'फंड हाऊसकडे पुष्टी करा';

  @override
  String get signedOutOnDevice => 'तुम्ही या डिव्हाइसवर साइन आउट झाला आहात.';

  @override
  String get investorHome => 'गुंतवणूकदार होम';

  @override
  String get signingOut => 'साइन आउट होत आहे…';

  @override
  String get signOut => 'साइन आउट';

  @override
  String get investorWorkspace => 'गुंतवणूकदार कार्यक्षेत्र';

  @override
  String get welcomeInvestorHome => 'तुमच्या गुंतवणूकदार होममध्ये स्वागत आहे';

  @override
  String get investorHomeSubtitle =>
      'ऑनबोर्डिंग पुढे सुरू ठेवण्यासाठी, स्कीम पाहण्यासाठी आणि तुमचे संशोधन पुन्हा पाहण्यासाठी एक स्पष्ट जागा.';

  @override
  String get explorePlatform => 'तुमचे प्लॅटफॉर्म पाहा';

  @override
  String get explorePlatformNote =>
      'तुमची माहिती सांभाळा, फंडांचा अभ्यास करा आणि मूलभूत गोष्टी शिका.';

  @override
  String get yourWatchlist => 'तुमची वॉचलिस्ट';

  @override
  String get yourWatchlistNote => 'संशोधनासाठी जतन केलेल्या स्कीमकडे परत जा.';

  @override
  String get planAnInvestment => 'गुंतवणुकीचे नियोजन करा';

  @override
  String get planAnInvestmentNote =>
      'ध्येय आणि SIP अंदाज पाहण्यासाठी मोफत कॅल्क्युलेटर वापरा.';

  @override
  String get learnTheBasics => 'मूलभूत गोष्टी शिका';

  @override
  String get learnTheBasicsNote => 'सोप्या भाषेतील माहितीतून तुमची समज वाढवा.';

  @override
  String get researchDisclaimer =>
      'संशोधन माहिती हा वैयक्तिक गुंतवणूक सल्ला नाही. KYC आणि खाते सुरू करण्यासाठी अधिकृत पडताळणी आवश्यक आहे.';

  @override
  String get yourKyc => 'तुमचे KYC';

  @override
  String get startKyc => 'KYC सुरू करा';

  @override
  String get viewKycStatus => 'KYC स्थिती पाहा';

  @override
  String get viewKycDetails => 'KYC तपशील पाहा';

  @override
  String get continueKyc => 'KYC पुढे सुरू ठेवा';

  @override
  String get placeOfBirthError =>
      'तुमचे जन्मस्थान लिहा (फक्त अक्षरे आणि अंक, जास्तीत जास्त 40).';

  @override
  String get cityError =>
      'तुमचे शहर लिहा (फक्त अक्षरे आणि अंक, जास्तीत जास्त 35).';

  @override
  String refundPending(String amount) {
    return 'हे फंड खरेदी झाले नाहीत, त्यामुळे तुम्ही भरलेले $amount ज्या बँक खात्यातून आले त्याच खात्यात परत जातील. ते न आल्यास तुमच्या सल्लागाराशी संपर्क साधा.';
  }
}
