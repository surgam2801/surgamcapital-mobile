/// A savings goal the investor tracks, such as a child's education.
class InvestmentGoal {
  const InvestmentGoal({
    required this.id,
    required this.name,
    required this.targetYear,
    required this.targetAmount,
    required this.savedAmount,
    required this.monthlySip,
    required this.requiredMonthlySip,
  });

  final String id;
  final String name;
  final int targetYear;

  /// Inflation-adjusted amount needed in [targetYear].
  final double targetAmount;
  final double savedAmount;

  /// What the investor currently puts in each month.
  final double monthlySip;

  /// What the plan needs each month to reach [targetAmount].
  final double requiredMonthlySip;

  double get progress =>
      targetAmount <= 0 ? 0 : (savedAmount / targetAmount).clamp(0, 1);

  /// Extra monthly amount needed to get back on track; 0 when on track.
  double get monthlyShortfall =>
      requiredMonthlySip > monthlySip ? requiredMonthlySip - monthlySip : 0;

  bool get onTrack => monthlyShortfall < 1;

  factory InvestmentGoal.fromJson(Map<String, dynamic> json) => InvestmentGoal(
    id: json['id'] as String,
    name: json['name'] as String,
    targetYear: json['targetYear'] as int,
    targetAmount: (json['targetAmount'] as num).toDouble(),
    savedAmount: (json['savedAmount'] as num).toDouble(),
    monthlySip: (json['monthlySip'] as num).toDouble(),
    requiredMonthlySip: (json['requiredMonthlySip'] as num).toDouble(),
  );

  Map<String, dynamic> toJson() => {
    'name': name,
    'targetYear': targetYear,
    'targetAmount': targetAmount,
    'savedAmount': savedAmount,
    'monthlySip': monthlySip,
    'requiredMonthlySip': requiredMonthlySip,
  };
}
