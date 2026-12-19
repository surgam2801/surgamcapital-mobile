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
  String get invested => 'Invested';

  @override
  String get gain => 'Gain';

  @override
  String get monthlySip => 'Monthly SIP';

  @override
  String get yourGoals => 'Your goals';

  @override
  String get seeAll => 'See all';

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

  @override
  String get somethingWentWrong => 'Something went wrong. Please retry.';

  @override
  String get retry => 'Retry';

  @override
  String get ok => 'OK';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get edit => 'Edit';

  @override
  String get change => 'Change';

  @override
  String get done => 'Done';

  @override
  String get remove => 'Remove';

  @override
  String get confirm => 'Confirm';

  @override
  String get none => 'None';

  @override
  String get amount => 'Amount';

  @override
  String get total => 'Total';

  @override
  String get value => 'Value';

  @override
  String get returns => 'Returns';

  @override
  String get filterAll => 'All';

  @override
  String get nothingForFilter => 'Nothing to show for this filter.';

  @override
  String get previousPage => 'Previous page';

  @override
  String get nextPage => 'Next page';

  @override
  String get linkNotOpened => 'The page could not be opened. Please retry.';

  @override
  String get confirmYourSip => 'Confirm your SIP';

  @override
  String get confirmYourInvestment => 'Confirm your investment';

  @override
  String get forGoal => 'For';

  @override
  String get noGoal => 'No goal';

  @override
  String get investFor => 'Invest for';

  @override
  String get monthlyTotal => 'Monthly total';

  @override
  String get sipDate => 'SIP date';

  @override
  String get debitedMonthly => 'Debited every month';

  @override
  String dayOfMonth(String day) {
    return '$day of month';
  }

  @override
  String get raiseSip => 'Raise SIP 10% every year';

  @override
  String get raiseSipNote => 'Keeps pace with your income and cost inflation';

  @override
  String get nominee => 'Nominee';

  @override
  String get setUpMandate => 'Set up mandate';

  @override
  String get addBankAccount => 'Add bank account';

  @override
  String get payWith => 'Pay with';

  @override
  String get needMandate => 'A SIP needs an active mandate.';

  @override
  String get needBankAccount => 'A verified bank account is needed.';

  @override
  String mandateTooLow(String amount) {
    return 'This mandate allows up to $amount. Choose another one or lower the amount.';
  }

  @override
  String firstInstalmentNote(String amount, String date) {
    return 'First instalment of $amount is debited on $date. You can pause or stop any time from Portfolio.';
  }

  @override
  String lumpSumNote(String amount) {
    return '$amount is debited now. Units are allotted at the NAV of the day the money reaches the fund house.';
  }

  @override
  String advisorServices(String name, String arn) {
    return 'Your advisor $name ($arn) services this account.';
  }

  @override
  String get confirmWithOtp => 'Confirm with OTP';

  @override
  String get marketRisk =>
      'Mutual fund investments are subject to market risks.';

  @override
  String get monthlyAmount => 'Monthly amount';

  @override
  String minimumAmount(String amount) {
    return 'Minimum $amount';
  }

  @override
  String get orderFailed => 'The order could not be completed.';

  @override
  String completePayment(String reference) {
    return 'Complete the payment · $reference';
  }

  @override
  String sipConfirmed(String reference) {
    return 'SIP confirmed · $reference';
  }

  @override
  String orderPlaced(String reference) {
    return 'Order placed · $reference';
  }

  @override
  String get enterOtp => 'Enter OTP';

  @override
  String otpSentToConfirm(String destination) {
    return 'Sent to $destination to confirm this request.';
  }

  @override
  String get sixDigitOtp => 'Six-digit OTP';

  @override
  String get resendOtp => 'Resend OTP';

  @override
  String get holdingDetails => 'Holding details';

  @override
  String get currentValue => 'Current value';

  @override
  String get units => 'Units';

  @override
  String get averageNav => 'Average NAV';

  @override
  String get latestNav => 'Latest NAV';

  @override
  String get folio => 'Folio';

  @override
  String get planAndOption => 'Plan · option';

  @override
  String get valueVsInvested => 'Value vs invested';

  @override
  String get noHistoryYet =>
      'The chart will show once there is enough history.';

  @override
  String get investMore => 'Invest more';

  @override
  String get myHoldings => 'My holdings';

  @override
  String get noHoldings =>
      'No holdings yet. Units show here after your first investment is allotted.';

  @override
  String get redeemFrom => 'Redeem from';

  @override
  String get assetMix => 'Asset mix';

  @override
  String get exploreFunds => 'Explore funds';

  @override
  String navAsOf(String date) {
    return 'NAV as of $date';
  }

  @override
  String get xirrUnavailable => 'XIRR needs a longer history.';

  @override
  String get absoluteReturn => 'Absolute return';

  @override
  String get switchReturn => 'Switch between XIRR and absolute return';

  @override
  String get mySips => 'My SIPs';

  @override
  String get sipStatusActive => 'Active';

  @override
  String get sipStatusPaused => 'Paused';

  @override
  String get sipStatusStopped => 'Stopped';

  @override
  String get noSips => 'No SIPs yet. Start one from any fund page.';

  @override
  String get runningSips => 'Running';

  @override
  String sipNext(String date) {
    return 'Next $date';
  }

  @override
  String sipPausedUntil(String date) {
    return 'Paused until $date';
  }

  @override
  String instalmentsPaid(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count instalments paid',
      one: '1 instalment paid',
    );
    return '$_temp0';
  }

  @override
  String get orderHistory => 'Order history';

  @override
  String get statusPending => 'Pending';

  @override
  String get statusProcessing => 'Processing';

  @override
  String get statusSuccessful => 'Successful';

  @override
  String get statusFailed => 'Failed';

  @override
  String get noOrders => 'No orders yet.';

  @override
  String get transactionHistory => 'Transaction history';

  @override
  String get noTransactions =>
      'No transactions yet. They show here once units are allotted or redeemed.';

  @override
  String get purchase => 'Purchase';

  @override
  String get redemption => 'Redemption';

  @override
  String get switchIn => 'Switch in';

  @override
  String get switchOut => 'Switch out';

  @override
  String get lumpSum => 'Lump sum';

  @override
  String unitsCount(String units) {
    return '$units units';
  }

  @override
  String get assetClass => 'Asset class';

  @override
  String get category => 'Category';

  @override
  String get fundHouse => 'Fund house';

  @override
  String get fund => 'Fund';

  @override
  String get targetMix => 'Target mix';

  @override
  String get orderType => 'Type';

  @override
  String get orderedOn => 'Ordered on';

  @override
  String get goal => 'Goal';

  @override
  String get firstDebit => 'First debit';

  @override
  String get expectedPayout => 'Expected payout';

  @override
  String get payment => 'Payment';

  @override
  String get paymentReceived => 'Received';

  @override
  String get payNow => 'Pay now';

  @override
  String get approvePayment =>
      'Approve the payment request in your bank or UPI app.';

  @override
  String get refreshStatus => 'Refresh status';

  @override
  String redeemAmountError(String max) {
    return 'Enter an amount up to $max';
  }

  @override
  String get redeemAll => 'Redeem everything';

  @override
  String get redeemNote =>
      'The money goes to your verified bank account. Exit load and tax may apply.';

  @override
  String get stopSipTitle => 'Stop this SIP?';

  @override
  String get stopSipNote =>
      'No more instalments will be debited. Units you already hold stay invested.';

  @override
  String get stopSip => 'Stop SIP';

  @override
  String get started => 'Started';

  @override
  String get nextInstalment => 'Next instalment';

  @override
  String get startsAgain => 'Starts again';

  @override
  String get yearlyStepUp => 'Yearly step-up';

  @override
  String get paidSoFar => 'Instalments paid';

  @override
  String get mandate => 'Mandate';

  @override
  String get pauseSip => 'Pause SIP';

  @override
  String get resumeSip => 'Resume SIP';

  @override
  String get skipHowMany => 'How many instalments to skip?';

  @override
  String get taxReports => 'Tax reports';

  @override
  String get capitalGains => 'Capital gains';

  @override
  String get transactionStatement => 'Transaction statement';

  @override
  String get financialYear => 'Financial year';

  @override
  String get downloadReport => 'Download report';

  @override
  String get bankChecking => 'Checking';

  @override
  String get bankVerified => 'Verified';

  @override
  String get bankNotVerified => 'Not verified';

  @override
  String get bankNameMismatch => 'Name mismatch';

  @override
  String get bankAccounts => 'Bank accounts';

  @override
  String get bankAccountsIntro =>
      'Investments are paid from, and redemptions paid to, an account in your own name.';

  @override
  String get noBankAccounts => 'No bank account added yet.';

  @override
  String get primaryAccount => 'Primary';

  @override
  String get accountSavings => 'Savings';

  @override
  String get accountCurrent => 'Current';

  @override
  String get bankFailedNote =>
      'The bank could not verify this account. Check the number and IFSC, then add it again.';

  @override
  String get bankMismatchNote =>
      'The name on this account does not match your KYC name. Use an account in your own name.';

  @override
  String get accountNumber => 'Account number';

  @override
  String get accountNumberError => 'Enter a valid account number';

  @override
  String get confirmAccountNumber => 'Confirm account number';

  @override
  String get accountNumberMismatch => 'The account numbers do not match';

  @override
  String get ifscError => 'Enter a valid IFSC, such as HDFC0001234';

  @override
  String get accountType => 'Account type';

  @override
  String get bankCheckNote =>
      'We check with your bank that the account is in your name.';

  @override
  String get verifyAccount => 'Verify account';

  @override
  String get mandates => 'Mandates';

  @override
  String get mandatesIntro =>
      'A mandate lets your bank pay SIP instalments automatically, up to the limit you set.';

  @override
  String get noMandates => 'No mandate set up yet.';

  @override
  String get mandateRejected => 'Rejected';

  @override
  String get mandateCancelled => 'Cancelled';

  @override
  String get tapToApprove => 'Tap to approve with your bank';

  @override
  String mandateLimit(String amount) {
    return 'Up to $amount a month';
  }

  @override
  String get mandateNeedsBank => 'Add a verified bank account first.';

  @override
  String mandateAmountError(String min, String max) {
    return 'Enter an amount from $min to $max';
  }

  @override
  String get upiAutopayNote => 'Approve once in your UPI app.';

  @override
  String get enachNote =>
      'Approve with net banking or your debit card. Allows higher limits.';

  @override
  String get bankAccount => 'Bank account';

  @override
  String get monthlyLimit => 'Monthly limit';

  @override
  String get monthlyLimitNote =>
      'The most your bank may debit in a month. Only your SIP amount is debited.';

  @override
  String get nominees => 'Nominees';

  @override
  String get nomineesIntro =>
      'A nominee can claim your investments if something happens to you.';

  @override
  String get nomineeRequired =>
      'Add a nominee, or choose not to nominate anyone.';

  @override
  String nomineeShareTotal(String total) {
    return 'Shares must add up to 100%. They now add up to $total%.';
  }

  @override
  String get nomineesSaved => 'Nominees saved.';

  @override
  String get noNominees => 'No nominee added yet.';

  @override
  String guardianIs(String name) {
    return 'Guardian: $name';
  }

  @override
  String get addNominee => 'Add nominee';

  @override
  String get nomineeOptOut => 'I do not want to nominate anyone';

  @override
  String get nomineeOptOutNote =>
      'Your family may need court papers to claim your investments.';

  @override
  String get relationSpouse => 'Spouse';

  @override
  String get relationFather => 'Father';

  @override
  String get relationMother => 'Mother';

  @override
  String get relationSon => 'Son';

  @override
  String get relationDaughter => 'Daughter';

  @override
  String get relationBrother => 'Brother';

  @override
  String get relationSister => 'Sister';

  @override
  String get relationOther => 'Other';

  @override
  String get fullName => 'Full name';

  @override
  String get nomineeNameError => 'Enter the nominee’s full name';

  @override
  String get relationship => 'Relationship';

  @override
  String get relationshipError => 'Choose a relationship';

  @override
  String get dateOfBirth => 'Date of birth';

  @override
  String get dateOfBirthError => 'Choose the date of birth';

  @override
  String get guardianName => 'Guardian’s name';

  @override
  String get guardianError => 'A nominee under 18 needs a guardian';

  @override
  String get share => 'Share';

  @override
  String get shareError => 'Enter a share from 1 to 100';

  @override
  String get goalPlanEmpty =>
      'Your advisor has not set a plan for this goal yet. You can invest here once the plan is ready.';

  @override
  String welcomeName(String name) {
    return 'Welcome, $name';
  }

  @override
  String get bankAccountsLinkNote =>
      'The accounts you invest from and redeem to';

  @override
  String get mandatesLinkNote => 'Automatic payments for your SIPs';

  @override
  String get nomineesLinkNote => 'Who can claim your investments';

  @override
  String get advisorChatTitle => 'Advisor chat';

  @override
  String get advisorChatEmpty =>
      'No messages yet. Write to your advisor below; replies show here.';

  @override
  String get advisorChatHint => 'Write a message';

  @override
  String get sendMessage => 'Send';

  @override
  String get noArticles => 'No articles yet.';

  @override
  String get articleNotFound => 'This article could not be found.';

  @override
  String get pageEmpty => 'This page has no content yet.';

  @override
  String get riskProfile => 'Client risk profile';

  @override
  String get riskProfileLinkNote =>
      'How much risk suits you, and a model portfolio for each goal';

  @override
  String get riskProfileIntro =>
      'Answer 12 questions about your finances and how you feel about losses. There are no right or wrong answers.';

  @override
  String get riskCapacitySection => 'Your finances';

  @override
  String get riskToleranceSection => 'Your comfort with risk';

  @override
  String get riskAge => 'How old are you?';

  @override
  String get riskAge1 => '60 or older';

  @override
  String get riskAge2 => '45–59';

  @override
  String get riskAge3 => '35–44';

  @override
  String get riskAge4 => 'Under 35';

  @override
  String get riskIncome => 'How steady is your income?';

  @override
  String get riskIncome1 => 'Irregular, or I am retired';

  @override
  String get riskIncome2 => 'It varies';

  @override
  String get riskIncome3 => 'Stable salary';

  @override
  String get riskIncome4 => 'Very stable and growing';

  @override
  String get riskDependants => 'How many people depend on your income?';

  @override
  String get riskDependants1 => '4 or more';

  @override
  String get riskDependants2 => '3';

  @override
  String get riskDependants3 => '1–2';

  @override
  String get riskDependants4 => 'None';

  @override
  String get riskEmergency =>
      'How many months of expenses could your emergency savings cover?';

  @override
  String get riskEmergency1 => 'I have no emergency savings';

  @override
  String get riskEmergency2 => 'Under 3 months';

  @override
  String get riskEmergency3 => '3–6 months';

  @override
  String get riskEmergency4 => 'More than 6 months';

  @override
  String get riskEmi => 'How much of your income goes to EMIs?';

  @override
  String get riskNetWorth => 'How much of your net worth will you invest here?';

  @override
  String get riskOver50 => 'Over 50%';

  @override
  String get riskUnder10 => 'Under 10%';

  @override
  String get riskExperience =>
      'How long have you invested in mutual funds or shares?';

  @override
  String get riskExperience1 => 'I have not invested yet';

  @override
  String get riskExperience2 => 'Under 2 years';

  @override
  String get riskExperience3 => '2–5 years';

  @override
  String get riskExperience4 => 'Over 5 years';

  @override
  String get riskFall =>
      'If your portfolio fell 20% in a month, what would you do?';

  @override
  String get riskFall1 => 'Sell everything';

  @override
  String get riskFall2 => 'Sell some';

  @override
  String get riskFall3 => 'Hold';

  @override
  String get riskFall4 => 'Invest more';

  @override
  String get riskTradeOff => 'Which would you choose?';

  @override
  String get riskTradeOff1 => 'Protect my capital';

  @override
  String get riskTradeOff2 => 'Mostly stability';

  @override
  String get riskTradeOff3 => 'A balance of stability and growth';

  @override
  String get riskTradeOff4 => 'Maximum growth';

  @override
  String get riskLossPeriod =>
      'What is the longest you could wait for a loss to recover?';

  @override
  String get riskLossPeriod1 => 'Under 6 months';

  @override
  String get riskLossPeriod2 => '6–12 months';

  @override
  String get riskLossPeriod3 => '1–3 years';

  @override
  String get riskLossPeriod4 => 'Over 3 years';

  @override
  String get riskObjective => 'What is your main objective?';

  @override
  String get riskObjective1 => 'Regular income';

  @override
  String get riskObjective2 => 'Beat inflation';

  @override
  String get riskObjective3 => 'Long-term growth';

  @override
  String get riskObjective4 => 'Aggressive wealth building';

  @override
  String get riskSwings =>
      'How comfortable are you with returns that rise and fall each year?';

  @override
  String get riskSwings1 => 'Very low comfort';

  @override
  String get riskSwings2 => 'Low comfort';

  @override
  String get riskSwings3 => 'Medium comfort';

  @override
  String get riskSwings4 => 'High comfort';

  @override
  String get riskAnswerRequired => 'Choose an answer';

  @override
  String get riskAnswerAll => 'Answer every question to see your profile.';

  @override
  String get riskSeeProfile => 'See my profile';

  @override
  String get riskRetake => 'Answer again';

  @override
  String get riskKeepProfile => 'Keep my current profile';

  @override
  String get riskResult => 'Your risk profile';

  @override
  String get riskResultNote => 'This is the lower of the two results below.';

  @override
  String get riskCapacity => 'Risk capacity';

  @override
  String get riskCapacityNote => 'The loss your finances can bear';

  @override
  String get riskTolerance => 'Risk tolerance';

  @override
  String get riskToleranceNote => 'The loss you are comfortable with';

  @override
  String get riskValidUntil => 'Valid until';

  @override
  String get riskExpired =>
      'This profile is more than 12 months old. Answer the questions again to update it.';

  @override
  String get riskConservative => 'Conservative';

  @override
  String get riskModerate => 'Moderate';

  @override
  String get riskModeratelyAggressive => 'Moderately aggressive';

  @override
  String get riskAggressive => 'Aggressive';

  @override
  String get riskModelPortfolios => 'Model portfolio for each goal';

  @override
  String get riskModelPortfoliosNote =>
      'Money you need in under 3 years always goes to the short-term goal portfolio.';

  @override
  String get riskNoGoals => 'Add a goal to see which model portfolio fits it.';

  @override
  String get riskPortfolioShortTerm => 'Short-term goal';

  @override
  String get riskPortfolioRetiree => 'Retiree';

  @override
  String get riskPortfolioGrowthLite => 'Growth-lite';

  @override
  String get riskPortfolioGrowth => 'Growth';

  @override
  String riskYearsLeft(int years) {
    String _temp0 = intl.Intl.pluralLogic(
      years,
      locale: localeName,
      other: '$years years left',
      one: '1 year left',
      zero: 'Due now',
    );
    return '$_temp0';
  }

  @override
  String get riskApprovalNote =>
      'Your advisor needs to approve this profile before recommending funds. Each fund’s riskometer should be at or below your profile.';

  @override
  String get aboutYou => 'About you';

  @override
  String get aboutYouLinkNote =>
      'Occupation, income and address for your investment account';

  @override
  String get aboutYouIntro =>
      'Fund houses and the exchange need these details to open your investment account. They stay private.';

  @override
  String get occupationLabel => 'Occupation';

  @override
  String get yearlyIncome => 'Yearly income';

  @override
  String get sourceOfWealth => 'Source of wealth';

  @override
  String get pepQuestion =>
      'Are you, or a close relative, politically exposed?';

  @override
  String get birthPlace => 'Place of birth';

  @override
  String get addressLine1 => 'Address line 1';

  @override
  String get addressLine2 => 'Address line 2 (optional)';

  @override
  String get addressLine3 => 'Address line 3 (optional)';

  @override
  String get cityLabel => 'City';

  @override
  String get stateLabel => 'State';

  @override
  String get pincodeLabel => 'PIN code';

  @override
  String get ckycOptional => 'CKYC number (optional)';

  @override
  String get bornInIndiaDeclaration => 'I was born in India';

  @override
  String get taxIndiaDeclaration => 'I pay tax only in India';

  @override
  String get fatcaDeclaration => 'I confirm these details are correct';

  @override
  String get aboutYouSaved => 'Your details are saved.';

  @override
  String get chooseAnOption => 'Choose an option';

  @override
  String get addressError =>
      'Enter your address (letters and numbers only, up to 40 characters).';

  @override
  String get pincodeError => 'Enter a valid 6-digit PIN code.';

  @override
  String get ckycError => 'A CKYC number has 14 digits.';

  @override
  String get declarationNeeded => 'Please tick this to continue.';

  @override
  String get saveDetails => 'Save details';

  @override
  String get nomineePan => 'Nominee\'s PAN (optional)';

  @override
  String get nomineePanError => 'Enter a valid PAN, for example ABCDE1234F.';

  @override
  String nomineePanOnFile(String pan) {
    return 'PAN on file: $pan. Leave blank to keep it.';
  }

  @override
  String get aboutYouNeededToInvest =>
      'Tell us a little more about you before you invest. It takes a minute.';

  @override
  String get completeAboutYou => 'Complete About you';

  @override
  String get confirmWithFundHouse => 'Confirm with the fund house';

  @override
  String get signedOutOnDevice => 'You have been signed out on this device.';

  @override
  String get investorHome => 'Investor home';

  @override
  String get signingOut => 'Signing out…';

  @override
  String get signOut => 'Sign out';

  @override
  String get investorWorkspace => 'Investor workspace';

  @override
  String get welcomeInvestorHome => 'Welcome to your investor home';

  @override
  String get investorHomeSubtitle =>
      'A clear place to continue onboarding, explore schemes and revisit your research.';

  @override
  String get explorePlatform => 'Explore your platform';

  @override
  String get explorePlatformNote =>
      'Manage your details, research funds and learn the basics.';

  @override
  String get yourWatchlist => 'Your watchlist';

  @override
  String get yourWatchlistNote =>
      'Return to the schemes you have saved for research.';

  @override
  String get planAnInvestment => 'Plan an investment';

  @override
  String get planAnInvestmentNote =>
      'Use free calculators to explore goal and SIP projections.';

  @override
  String get learnTheBasics => 'Learn the basics';

  @override
  String get learnTheBasicsNote =>
      'Build your understanding with plain-language education.';

  @override
  String get researchDisclaimer =>
      'Research information is not personalised investment advice. KYC and account activation require authorised verification.';

  @override
  String get yourKyc => 'Your KYC';

  @override
  String get startKyc => 'Start KYC';

  @override
  String get viewKycStatus => 'View KYC status';

  @override
  String get viewKycDetails => 'View KYC details';

  @override
  String get continueKyc => 'Continue KYC';

  @override
  String get placeOfBirthError =>
      'Enter your place of birth (letters and numbers only, up to 40 characters).';

  @override
  String get cityError =>
      'Enter your city (letters and numbers only, up to 35 characters).';

  @override
  String refundPending(String amount) {
    return 'These funds were not bought, so the $amount you paid goes back to the bank account it came from. If it does not arrive, contact your advisor.';
  }
}
