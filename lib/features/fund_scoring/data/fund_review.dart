import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_data.dart';
import '../../authentication/data/authentication_providers.dart';

/// The newest scoring run; null when no funds have been scored yet.
final fundReviewProvider = FutureProvider.autoDispose<FundReview?>((ref) async {
  final data = await apiData<Map<String, dynamic>>(
    () => ref.watch(apiDioProvider).get<dynamic>('/api/v1/fund-review'),
    fallback: 'Unable to load the fund scores. Please retry.',
  );
  final review = data['review'] as Map<String, dynamic>?;
  return review == null ? null : FundReview.fromJson(review);
});

/// Funds scored against the others in their category. A draft until somebody
/// signs it off.
class FundReview {
  const FundReview({
    required this.id,
    required this.sourceName,
    required this.approved,
    required this.scoredAt,
    required this.approvedBy,
    required this.validTo,
    required this.concerns,
    required this.categories,
  });

  factory FundReview.fromJson(Map<String, dynamic> json) => FundReview(
    id: json['id'] as int,
    sourceName: json['sourceName'] as String,
    approved: json['status'] == 'APPROVED',
    scoredAt: jsonDate(json['scoredAt']),
    approvedBy: json['approvedBy'] as String?,
    validTo: json['validTo'] as String?,
    concerns: (json['concerns'] as List<dynamic>).cast<String>(),
    categories: [
      for (final group in jsonObjects(json['categories']))
        (
          name: group['category'] as String,
          funds: jsonObjects(group['funds']).map(ScoredFund.fromJson).toList(),
        ),
    ],
  );

  final int id;

  /// Where the numbers came from and how recent they are.
  final String sourceName;
  final bool approved;
  final DateTime? scoredAt;
  final String? approvedBy;
  final String? validTo;

  /// What to look at before signing off.
  final List<String> concerns;
  final List<({String name, List<ScoredFund> funds})> categories;
}

class ScoredFund {
  const ScoredFund({
    required this.name,
    required this.score,
    required this.rank,
    required this.onShelf,
    required this.failures,
    required this.missing,
    required this.coverage,
    required this.factors,
  });

  factory ScoredFund.fromJson(Map<String, dynamic> json) => ScoredFund(
    name: json['name'] as String,
    score: jsonDouble(json['score']),
    rank: json['rank'] as int?,
    onShelf: json['onShelf'] as bool,
    failures: (json['failures'] as List<dynamic>).cast<String>(),
    missing: (json['missing'] as List<dynamic>).cast<String>(),
    coverage: json['coverage'] as int,
    factors: [
      for (final factor in jsonObjects(json['factors']))
        (
          name: factor['name'] as String,
          weight: factor['weight'] as int,
          value: jsonDouble(factor['value']),
          percentile: jsonDouble(factor['percentile']),
        ),
    ],
  );

  final String name;

  /// 0 to 100; null when too many numbers are missing.
  final double? score;

  /// Among the funds of the category that pass every filter.
  final int? rank;
  final bool onShelf;

  /// The filters the fund fails; empty when it passes them all.
  final List<String> failures;

  /// Numbers nobody has supplied yet. They keep the fund off the shelf.
  final List<String> missing;

  /// Share of the score that rests on real numbers; provisional under 100.
  final int coverage;

  /// Percentile in the category: 100 is always the best fund.
  final List<({String name, int weight, double? value, double? percentile})>
  factors;
}
