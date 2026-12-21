import 'dart:typed_data';

import 'package:flutter_riverpod/misc.dart';
import 'package:surgam_capital/core/errors/app_exception.dart';
import 'package:surgam_capital/core/network/api_data.dart';
import 'package:surgam_capital/features/assistant/data/assistant_repository.dart';
import 'package:surgam_capital/features/authentication/data/authentication_providers.dart';
import 'package:surgam_capital/features/authentication/data/authentication_repository.dart';
import 'package:surgam_capital/features/authentication/data/mock_authentication_repository.dart';
import 'package:surgam_capital/features/authentication/data/token_storage.dart';
import 'package:surgam_capital/features/education/data/education_providers.dart';
import 'package:surgam_capital/features/education/data/education_repository.dart';
import 'package:surgam_capital/features/education/data/mock_education_repository.dart';
import 'package:surgam_capital/features/fund_scoring/data/fund_review.dart';
import 'package:surgam_capital/features/goals/data/goal_repository.dart';
import 'package:surgam_capital/features/invest/data/invest_repository.dart';
import 'package:surgam_capital/features/invest/data/mock_invest_repository.dart';
import 'package:surgam_capital/features/invest/domain/exchange_setup.dart';
import 'package:surgam_capital/features/mutual_funds/data/amfi_sample_mutual_fund_repository.dart';
import 'package:surgam_capital/features/mutual_funds/data/mutual_fund_providers.dart';
import 'package:surgam_capital/features/mutual_funds/data/mutual_fund_repository.dart';
import 'package:surgam_capital/features/onboarding/data/mock_onboarding_repository.dart';
import 'package:surgam_capital/features/onboarding/data/onboarding_providers.dart';
import 'package:surgam_capital/features/onboarding/data/onboarding_repository.dart';
import 'package:surgam_capital/features/portfolio/data/portfolio_repository.dart';
import 'package:surgam_capital/features/portfolio/domain/portfolio.dart';
import 'package:surgam_capital/features/profile/data/content_repository.dart';
import 'package:surgam_capital/features/profile/data/profile_repository.dart';
import 'package:surgam_capital/features/profile/domain/exchange_profile.dart';
import 'package:surgam_capital/features/profile/domain/investor_profile.dart';
import 'package:surgam_capital/features/profile/domain/risk_profile.dart';

/// Replaces every API repository, so widget tests never use the network.
List<Override> testOverrides({
  TokenStorage? tokenStorage,
  AuthenticationRepository? authentication,
  OnboardingRepository? onboarding,
  GoalRepository? goals,
  InvestRepository? invest,
  MutualFundRepository? funds,
  AssistantRepository? assistant,
  EducationRepository? education,
  ContentRepository? content,
  PortfolioRepository? portfolio,
  ProfileRepository? profile,
  FundReview? fundReview,
  Future<Uint8List?> Function()? selfie,
}) => [
  tokenStorageProvider.overrideWithValue(tokenStorage ?? FakeTokenStorage()),
  authenticationRepositoryProvider.overrideWithValue(
    authentication ?? MockAuthenticationRepository(),
  ),
  onboardingRepositoryProvider.overrideWithValue(
    onboarding ?? MockOnboardingRepository(),
  ),
  goalRepositoryProvider.overrideWithValue(goals ?? MockGoalRepository()),
  investRepositoryProvider.overrideWithValue(invest ?? MockInvestRepository()),
  mutualFundRepositoryProvider.overrideWithValue(
    funds ?? AmfiSampleMutualFundRepository(),
  ),
  assistantRepositoryProvider.overrideWithValue(
    assistant ?? MockAssistantRepository(),
  ),
  educationRepositoryProvider.overrideWithValue(
    education ?? MockEducationRepository(),
  ),
  contentRepositoryProvider.overrideWithValue(
    content ?? FakeContentRepository(),
  ),
  portfolioRepositoryProvider.overrideWithValue(
    portfolio ?? FakePortfolioRepository(),
  ),
  profileRepositoryProvider.overrideWithValue(
    profile ?? FakeProfileRepository(),
  ),
  fundReviewProvider.overrideWith((ref) async => fundReview),
  if (selfie != null) selfieCaptureProvider.overrideWithValue(selfie),
];

class FakeTokenStorage implements TokenStorage {
  FakeTokenStorage();

  /// Tokens from an earlier session, so the app starts signed in.
  FakeTokenStorage.signedIn() : _accessToken = 'a', _refreshToken = 'r';

  String? _accessToken;
  String? _refreshToken;

  @override
  Future<void> clear() async {
    _accessToken = null;
    _refreshToken = null;
  }

  @override
  Future<bool> hasTokens() async =>
      _accessToken != null && _refreshToken != null;

  @override
  Future<String?> readAccessToken() async => _accessToken;

  @override
  Future<String?> readRefreshToken() async => _refreshToken;

  @override
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    _accessToken = accessToken;
    _refreshToken = refreshToken;
  }
}

class FakeContentRepository implements ContentRepository {
  @override
  Future<String> pageBody(String slug) async => 'Text of the $slug page.';
}

class FakeProfileRepository implements ProfileRepository {
  FakeProfileRepository({this.fullName, List<BankAccount>? accounts})
    : accounts = [...?accounts];

  final String? fullName;
  final List<BankAccount> accounts;
  final savedMandates = <Mandate>[];
  final savedPreferences = <(String?, String?)>[];
  NomineeChoice choice = const NomineeChoice(optedOut: false, nominees: []);

  /// When set, every load fails with this message.
  String? failure;

  /// Result of the next bank account check.
  BankStatus nextCheck = BankStatus.verified;

  static const verifiedAccount = BankAccount(
    id: 'bank-1',
    bankName: 'HDFC Bank',
    maskedAccount: '••4821',
    ifsc: 'HDFC0001234',
    accountType: BankAccountType.savings,
    status: BankStatus.verified,
    isPrimary: true,
  );

  Future<T> _load<T>(T value) async {
    if (failure case final message?) throw AppException(message);
    return value;
  }

  @override
  Future<InvestorProfile> profile() => _load(
    InvestorProfile(
      fullName: fullName,
      advisor: const Advisor(name: 'Test Advisor', arn: 'ARN-000000'),
    ),
  );

  @override
  Future<void> savePreferences({String? language, String? theme}) async =>
      savedPreferences.add((language, theme));

  @override
  Future<List<BankAccount>> bankAccounts() => _load([...accounts]);

  @override
  Future<BankAccount> addBankAccount({
    required String accountNumber,
    required String ifsc,
    required BankAccountType accountType,
  }) async {
    final account = BankAccount(
      id: 'bank-${accounts.length + 1}',
      bankName: 'HDFC Bank',
      maskedAccount: '••${accountNumber.substring(accountNumber.length - 4)}',
      ifsc: ifsc,
      accountType: accountType,
      status: nextCheck,
      isPrimary: accounts.isEmpty,
    );
    accounts.add(account);
    return account;
  }

  @override
  Future<List<Mandate>> mandates() => _load([...savedMandates]);

  @override
  Future<Mandate> addMandate({
    required String bankAccountId,
    required MandateType type,
    required int maxAmount,
  }) async {
    final mandate = Mandate(
      id: 'mandate-${savedMandates.length + 1}',
      label: 'UPI AutoPay · HDFC ••4821',
      status: MandateStatus.active,
      maxAmount: maxAmount.toDouble(),
    );
    savedMandates.add(mandate);
    return mandate;
  }

  @override
  Future<NomineeChoice> nominees() => _load(choice);

  @override
  Future<NomineeChoice> saveNominees(List<Nominee> nominees) async =>
      choice = NomineeChoice(optedOut: nominees.isEmpty, nominees: nominees);

  ExchangeProfile? savedExchangeProfile;

  static const exchangeOptions = ExchangeProfileOptions(
    occupations: [Choice(code: 'SERVICE', label: 'Salaried')],
    incomeSlabs: [Choice(code: '10_TO_25_LAKH', label: '₹10 to 25 lakh')],
    sourcesOfWealth: [Choice(code: 'SALARY', label: 'Salary')],
    pepStatuses: [Choice(code: 'NO', label: 'No')],
    states: [Choice(code: 'KA', label: 'Karnataka')],
  );

  @override
  Future<ExchangeProfileOptions> exchangeProfileOptions() =>
      _load(exchangeOptions);

  @override
  Future<ExchangeProfile?> exchangeProfile() => _load(savedExchangeProfile);

  @override
  Future<ExchangeProfile> saveExchangeProfile(ExchangeProfile profile) async =>
      savedExchangeProfile = profile;

  RiskProfile? savedRiskProfile;
  final savedRiskAnswers = <Map<String, int>>[];

  /// The questionnaire version the fake API has in use. Change it after the
  /// questions are shown to make saving fail as if they changed meanwhile.
  int riskVersion = 1;

  /// Serve version 2's COMPOSURE section too.
  bool composureQuestions = false;

  /// The languages the questions were asked for, in order.
  final riskLanguages = <String>[];

  @override
  Future<RiskQuestionnaire> riskQuestionnaire(String language) {
    riskLanguages.add(language);
    final q = sampleRiskQuestionnaire(riskVersion);
    return _load(
      composureQuestions
          ? RiskQuestionnaire(
              version: q.version,
              capacity: q.capacity,
              tolerance: q.tolerance,
              composure: const [
                RiskQuestion(
                  code: 'pastFall',
                  text: 'In a past fall, what did you do?',
                  answers: [
                    RiskAnswer(number: 1, text: 'I was not investing then'),
                    RiskAnswer(number: 2, text: 'Sold most'),
                    RiskAnswer(number: 3, text: 'Held on'),
                  ],
                ),
              ],
            )
          : q,
    );
  }

  @override
  Future<RiskProfile?> riskProfile() => _load(savedRiskProfile);

  /// Served for every goal once a profile is saved, like the API.
  GoalProposal? proposal = sampleProposal();

  @override
  Future<GoalProposal?> goalProposal(String goalId) =>
      _load(savedRiskProfile == null ? null : proposal);

  static GoalProposal sampleProposal() => const GoalProposal(
    goalName: 'Retirement',
    portfolio: ModelPortfolio.growthLite,
    expectedReturnPct: 8.9,
    sipLowReturn: 41000,
    sipExpected: 35000,
    sipHighReturn: 29800,
    lines: [
      ProposalLine(
        category: 'Large Cap',
        assetClass: 'Equity',
        weightPct: 25,
        monthlySip: 8800,
      ),
      ProposalLine(
        category: 'Short Duration',
        assetClass: 'Debt',
        weightPct: 25,
        monthlySip: 8800,
      ),
    ],
    talkFirst: true,
    note: 'A draft for discussion with your advisor.',
  );

  /// Always gives the sample client's result; the API does the scoring.
  @override
  Future<void> saveRiskProfile(int version, Map<String, int> answers) async {
    if (version != riskVersion) {
      throw const AppException(
        'The questions have changed. Please answer them again.',
        statusCode: 409,
        code: 'QUESTIONNAIRE_CHANGED',
      );
    }
    savedRiskAnswers.add({...answers});
    savedRiskProfile = sampleRiskProfile();
  }

  /// Twelve questions of four answers, as the API serves them. Version 2
  /// rewords the first question.
  static RiskQuestionnaire sampleRiskQuestionnaire([int version = 1]) {
    RiskQuestion question(String code, String text) => RiskQuestion(
      code: code,
      text: text,
      answers: [
        for (var n = 1; n <= 4; n++)
          RiskAnswer(number: n, text: '$code answer $n'),
      ],
    );
    return RiskQuestionnaire(
      version: version,
      capacity: [
        question(
          'age',
          version == 1 ? 'How old are you?' : 'What is your age?',
        ),
        question('incomeStability', 'How steady is your income?'),
        question('dependants', 'How many people depend on your income?'),
        question('emergencyFund', 'How many months could your savings cover?'),
        question('emiShare', 'How much of your income goes to EMIs?'),
        question('netWorthShare', 'How much of your net worth is invested?'),
      ],
      tolerance: [
        question('experience', 'How long have you invested?'),
        question(
          'marketFall',
          'If your portfolio fell 20%, what would you do?',
        ),
        question('tradeOff', 'Which would you choose?'),
        question(
          'lossPeriod',
          'How long could you wait for a loss to recover?',
        ),
        question('objective', 'What is your main objective?'),
        question('swings', 'How comfortable are you with ups and downs?'),
      ],
    );
  }

  static RiskProfile sampleRiskProfile({bool expired = false}) => RiskProfile(
    tier: RiskTier.conservative,
    capacity: RiskTier.moderate,
    tolerance: RiskTier.conservative,
    validUntil: DateTime(2027, 12, 16),
    expired: expired,
    goals: const [
      GoalPortfolio(
        goalName: 'International trip',
        years: 5,
        portfolio: ModelPortfolio.retiree,
      ),
      GoalPortfolio(
        goalName: 'New car',
        years: 1,
        portfolio: ModelPortfolio.shortTermGoal,
      ),
    ],
  );
}

/// Empty unless created [FakePortfolioRepository.withRecords].
class FakePortfolioRepository implements PortfolioRepository {
  FakePortfolioRepository() : _filled = false;
  FakePortfolioRepository.withRecords() : _filled = true;

  final bool _filled;

  /// Adds a family member, 'spouse', whose holding shows in the family view.
  bool withFamily = false;

  static const spouseHolding = Holding(
    id: 'holding-3',
    schemeId: '119771',
    schemeName: 'Spouse Index Fund',
    assetClass: 'Equity',
    value: 80000,
    invested: 70000,
    gain: 10000,
    returnPct: 14.3,
  );

  /// What the pretend exchange allows for SIPs.
  SipCapabilities sipCapabilities = const SipCapabilities();

  /// When set, every load fails with this message.
  String? failure;

  static const equity = Holding(
    id: 'holding-1',
    schemeId: '119769',
    schemeName: 'Test Contra Fund',
    assetClass: 'Equity',
    value: 120000,
    invested: 100000,
    gain: 20000,
    returnPct: 20,
    amcName: 'Test AMC',
    category: 'Contra',
    sipAmount: 5000,
  );
  static const debt = Holding(
    id: 'holding-2',
    schemeId: '119770',
    schemeName: 'Test Debt Fund',
    assetClass: 'Debt',
    value: 50000,
    invested: 50000,
    gain: 0,
    returnPct: 0,
  );

  Future<T> _load<T>(T value) async {
    if (failure case final message?) throw AppException(message);
    return value;
  }

  PortfolioTotals get _totals => _filled
      ? const PortfolioTotals(
          currentValue: 170000,
          invested: 150000,
          gain: 20000,
          absoluteReturn: 13.3,
        )
      : const PortfolioTotals(
          currentValue: 0,
          invested: 0,
          gain: 0,
          absoluteReturn: 0,
        );

  @override
  Future<PortfolioSummary> summary({String? memberId}) => _load(
    PortfolioSummary(
      totals: _totals,
      monthlySip: _filled ? 5000 : 0,
      members: withFamily
          ? const [
              PortfolioMember(memberId: 'me', name: 'Me', isSelf: true),
              PortfolioMember(memberId: 'spouse', name: 'Spouse'),
            ]
          : const [],
    ),
  );

  @override
  Future<HoldingList> holdings({
    String? memberId,
    String? assetClass,
    bool sortByReturn = false,
  }) => _load(
    HoldingList(
      totals: _totals,
      items: [
        for (final holding in [
          if (_filled && memberId != 'spouse') ...const [equity, debt],
          if (withFamily && (memberId == null || memberId == 'spouse'))
            spouseHolding,
        ])
          if (assetClass == null || holding.assetClass == assetClass) holding,
      ],
    ),
  );

  @override
  Future<HoldingDetails> holding(String id) => _load(
    HoldingDetails(
      holding: id == equity.id ? equity : debt,
      units: 636.5879,
      averageNav: 157.0875,
      latestNav: 188.505,
      navDate: DateTime(2026, 12, 11),
    ),
  );

  @override
  Future<List<PerformancePoint>> performance({
    required PerformanceRange range,
    String? holdingId,
  }) => _load(const []);

  @override
  Future<Allocation> allocation({required AllocationBy by, String? memberId}) =>
      _load(
        Allocation(
          items: [
            if (_filled) ...const [
              AllocationSlice(name: 'Equity', value: 120000, pct: 70.6),
              AllocationSlice(name: 'Debt', value: 50000, pct: 29.4),
            ],
          ],
        ),
      );

  @override
  Future<PagedList<PortfolioTransaction>> transactions({
    TransactionType? type,
    int page = 0,
  }) => _load(
    PagedList(
      items: [
        if (_filled && (type == null || type == TransactionType.sip))
          PortfolioTransaction(
            schemeName: equity.schemeName,
            type: TransactionType.sip,
            date: DateTime(2026, 12, 5),
          ),
      ],
    ),
  );

  Sip _sip = Sip(
    id: 'sip-1',
    schemeName: equity.schemeName,
    amount: 5000,
    sipDay: 5,
    status: SipStatus.active,
    annualStepUpPercent: 0,
    paidInstalments: 3,
    startDate: DateTime(2026, 10, 5),
    nextInstalment: DateTime(2027, 1, 5),
  );

  @override
  Future<SipList> sips({SipStatus? status}) {
    final items = [
      if (_filled && (status == null || status == _sip.status)) _sip,
    ];
    return _load(
      SipList(
        monthlyTotal: _filled ? 5000 : 0,
        runningCount: _filled ? 1 : 0,
        items: items,
      ),
    );
  }

  @override
  Future<Sip> sip(String id) => _load(_withCapabilities(_sip));

  Sip _withCapabilities(Sip s) => Sip(
    id: s.id,
    schemeName: s.schemeName,
    amount: s.amount,
    sipDay: s.sipDay,
    status: s.status,
    annualStepUpPercent: s.annualStepUpPercent,
    paidInstalments: s.paidInstalments,
    startDate: s.startDate,
    nextInstalment: s.nextInstalment,
    capabilities: sipCapabilities,
  );

  Future<Sip> _change(SipStatus status) async => _sip = Sip(
    id: _sip.id,
    schemeName: _sip.schemeName,
    amount: _sip.amount,
    sipDay: _sip.sipDay,
    status: status,
    annualStepUpPercent: 0,
    paidInstalments: _sip.paidInstalments,
    startDate: _sip.startDate,
  );

  @override
  Future<Sip> pauseSip(String id, {required int instalments}) =>
      _change(SipStatus.paused);

  @override
  Future<Sip> resumeSip(String id) => _change(SipStatus.active);

  @override
  Future<Sip> stopSip(String id) => _change(SipStatus.stopped);

  @override
  Future<String> taxReportUrl({
    required TaxReportType type,
    required String financialYear,
  }) async => 'https://example.test/report';
}
