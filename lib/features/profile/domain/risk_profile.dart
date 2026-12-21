import '../../../core/network/api_data.dart';

/// How much risk suits the investor, from the most careful up.
enum RiskTier {
  conservative('CONSERVATIVE'),
  moderate('MODERATE'),
  moderatelyAggressive('MODERATELY_AGGRESSIVE'),
  aggressive('AGGRESSIVE');

  const RiskTier(this.code);

  final String code;

  static RiskTier fromCode(Object? code) =>
      values.firstWhere((tier) => tier.code == code);
}

enum ModelPortfolio {
  shortTermGoal('SHORT_TERM_GOAL'),
  retiree('RETIREE'),
  growthLite('GROWTH_LITE'),
  growth('GROWTH');

  const ModelPortfolio(this.code);

  final String code;

  static ModelPortfolio fromCode(Object? code) =>
      values.firstWhere((portfolio) => portfolio.code == code);
}

/// What past behaviour in market falls says (questionnaire version 2 on).
enum Composure {
  /// Held on, or invested more, in a past fall.
  passed('PASSED'),

  /// Sold or paused in a past fall, or would sell early.
  notPassed('NOT_PASSED'),

  /// No fall to judge by yet.
  untested('UNTESTED');

  const Composure(this.code);

  final String code;

  static Composure? fromCode(Object? code) =>
      values.where((c) => c.code == code).firstOrNull;
}

/// The model portfolio that fits one of the investor's goals.
class GoalPortfolio {
  const GoalPortfolio({
    this.goalId,
    required this.goalName,
    required this.years,
    required this.portfolio,
  });

  factory GoalPortfolio.fromJson(Map<String, dynamic> json) => GoalPortfolio(
    goalId: json['goalId'] as String?,
    goalName: json['name'] as String,
    years: json['years'] as int,
    portfolio: ModelPortfolio.fromCode(json['modelPortfolio']),
  );

  final String? goalId;
  final String goalName;
  final int years;
  final ModelPortfolio portfolio;
}

/// The result of the risk questionnaire. The API does the scoring.
class RiskProfile {
  const RiskProfile({
    required this.tier,
    required this.capacity,
    required this.tolerance,
    required this.validUntil,
    required this.expired,
    required this.goals,
    this.composure,
    this.sayDoGap = false,
  });

  factory RiskProfile.fromJson(Map<String, dynamic> json) => RiskProfile(
    tier: RiskTier.fromCode(json['tier']),
    capacity: RiskTier.fromCode((json['capacity'] as Map)['tier']),
    tolerance: RiskTier.fromCode((json['tolerance'] as Map)['tier']),
    validUntil: DateTime.parse(json['validUntil'] as String),
    expired: json['expired'] as bool,
    goals: jsonObjects(json['goals']).map(GoalPortfolio.fromJson).toList(),
    composure: Composure.fromCode((json['composure'] as Map?)?['status']),
    sayDoGap: json['sayDoGap'] as bool? ?? false,
  );

  /// The lower of [capacity] and [tolerance], one step lower when
  /// [sayDoGap] is set.
  final RiskTier tier;

  /// The loss the investor's finances can bear.
  final RiskTier capacity;

  /// The loss the investor is comfortable with.
  final RiskTier tolerance;
  final DateTime validUntil;
  final bool expired;
  final List<GoalPortfolio> goals;

  /// Null for profiles answered before questionnaire version 2.
  final Composure? composure;

  /// The stated tolerance ran well ahead of past behaviour, so the tier was
  /// lowered and an advisor should talk to the investor first.
  final bool sayDoGap;
}

/// One answer to a risk question. The API knows its points; the app only
/// sends back [number].
class RiskAnswer {
  const RiskAnswer({required this.number, required this.text});

  factory RiskAnswer.fromJson(Map<String, dynamic> json) =>
      RiskAnswer(number: json['number'] as int, text: json['text'] as String);

  final int number;
  final String text;
}

class RiskQuestion {
  const RiskQuestion({
    required this.code,
    required this.text,
    required this.answers,
  });

  factory RiskQuestion.fromJson(Map<String, dynamic> json) => RiskQuestion(
    code: json['code'] as String,
    text: json['text'] as String,
    answers: jsonObjects(json['answers']).map(RiskAnswer.fromJson).toList(),
  );

  /// The API's name for the question, such as `age`.
  final String code;
  final String text;
  final List<RiskAnswer> answers;
}

/// The questions in use, in the investor's language. They come from the API,
/// so the advisory team can change them without a new app release.
class RiskQuestionnaire {
  const RiskQuestionnaire({
    required this.version,
    required this.capacity,
    required this.tolerance,
    this.composure = const [],
  });

  factory RiskQuestionnaire.fromJson(Map<String, dynamic> json) {
    List<RiskQuestion> section(String code) => jsonObjects(
      jsonObjects(json['sections']).firstWhere(
        (section) => section['code'] == code,
        orElse: () => const {},
      )['questions'],
    ).map(RiskQuestion.fromJson).toList();
    return RiskQuestionnaire(
      version: json['version'] as int,
      capacity: section('CAPACITY'),
      tolerance: section('TOLERANCE'),
      composure: section('COMPOSURE'),
    );
  }

  /// Sent back with the answers, so answers to old questions are refused.
  final int version;

  /// Questions about the loss the investor's finances can bear.
  final List<RiskQuestion> capacity;

  /// Questions about the loss the investor is comfortable with.
  final List<RiskQuestion> tolerance;

  /// Questions about behaviour in market falls; empty before version 2.
  final List<RiskQuestion> composure;

  List<RiskQuestion> get all => [...capacity, ...tolerance, ...composure];
}

/// One category of a goal's draft mix.
class ProposalLine {
  const ProposalLine({
    required this.category,
    required this.assetClass,
    required this.weightPct,
    required this.monthlySip,
  });

  factory ProposalLine.fromJson(Map<String, dynamic> json) => ProposalLine(
    category: json['category'] as String,
    assetClass: json['assetClass'] as String,
    weightPct: (json['weightPct'] as num).toDouble(),
    monthlySip: (json['monthlySip'] as num).toDouble(),
  );

  final String category;
  final String assetClass;
  final double weightPct;
  final double monthlySip;
}

/// The draft mix and SIP range for one goal. It names no fund: the advisor
/// picks those from the approved list.
class GoalProposal {
  const GoalProposal({
    required this.goalName,
    required this.portfolio,
    required this.expectedReturnPct,
    required this.sipLowReturn,
    required this.sipExpected,
    required this.sipHighReturn,
    required this.lines,
    required this.talkFirst,
    required this.note,
  });

  factory GoalProposal.fromJson(Map<String, dynamic> json) {
    final sip = json['sip'] as Map<String, dynamic>;
    double money(Object? v) => (v as num).toDouble();
    return GoalProposal(
      goalName: json['goalName'] as String,
      portfolio: ModelPortfolio.fromCode(json['portfolio']),
      expectedReturnPct: money(json['expectedReturnPct']),
      sipLowReturn: money(sip['lowReturnCase']),
      sipExpected: money(sip['expected']),
      sipHighReturn: money(sip['highReturnCase']),
      lines: jsonObjects(json['lines']).map(ProposalLine.fromJson).toList(),
      talkFirst: (json['talkFirst'] as List? ?? const []).isNotEmpty,
      note: json['note'] as String,
    );
  }

  final String goalName;
  final ModelPortfolio portfolio;
  final double expectedReturnPct;

  /// The SIP needed if returns come in lower than expected.
  final double sipLowReturn;
  final double sipExpected;

  /// The SIP needed if returns come in higher than expected.
  final double sipHighReturn;
  final List<ProposalLine> lines;

  /// An advisor should talk to the investor before anything is bought.
  final bool talkFirst;
  final String note;
}
