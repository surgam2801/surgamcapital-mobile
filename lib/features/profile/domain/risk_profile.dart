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

/// The model portfolio that fits one of the investor's goals.
class GoalPortfolio {
  const GoalPortfolio({
    required this.goalName,
    required this.years,
    required this.portfolio,
  });

  factory GoalPortfolio.fromJson(Map<String, dynamic> json) => GoalPortfolio(
    goalName: json['name'] as String,
    years: json['years'] as int,
    portfolio: ModelPortfolio.fromCode(json['modelPortfolio']),
  );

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
  });

  factory RiskProfile.fromJson(Map<String, dynamic> json) => RiskProfile(
    tier: RiskTier.fromCode(json['tier']),
    capacity: RiskTier.fromCode((json['capacity'] as Map)['tier']),
    tolerance: RiskTier.fromCode((json['tolerance'] as Map)['tier']),
    validUntil: DateTime.parse(json['validUntil'] as String),
    expired: json['expired'] as bool,
    goals: jsonObjects(json['goals']).map(GoalPortfolio.fromJson).toList(),
  );

  /// The lower of [capacity] and [tolerance].
  final RiskTier tier;

  /// The loss the investor's finances can bear.
  final RiskTier capacity;

  /// The loss the investor is comfortable with.
  final RiskTier tolerance;
  final DateTime validUntil;
  final bool expired;
  final List<GoalPortfolio> goals;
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
    );
  }

  /// Sent back with the answers, so answers to old questions are refused.
  final int version;

  /// Questions about the loss the investor's finances can bear.
  final List<RiskQuestion> capacity;

  /// Questions about the loss the investor is comfortable with.
  final List<RiskQuestion> tolerance;

  List<RiskQuestion> get all => [...capacity, ...tolerance];
}
