import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../authentication/data/authentication_providers.dart';
import 'api_mutual_fund_repository.dart';
import 'amfi_sample_mutual_fund_repository.dart';
import 'mutual_fund_repository.dart';
import '../domain/mutual_fund_scheme.dart';

/// Bundled AMFI sample instead of the API, set with
/// --dart-define=AMFI_SAMPLE_MODE=true.
const isAmfiSampleMode = bool.fromEnvironment('AMFI_SAMPLE_MODE');

final mutualFundRepositoryProvider = Provider<MutualFundRepository>((ref) {
  if (isAmfiSampleMode) return AmfiSampleMutualFundRepository();
  return ApiMutualFundRepository(ref.watch(apiDioProvider));
});

final featuredEquitySchemesProvider = FutureProvider<List<MutualFundScheme>>((
  ref,
) async {
  final page = await ref
      .watch(mutualFundRepositoryProvider)
      .search(
        schemeClass: 'Equity',
        sortBy: 'schemeName',
        sortDirection: 'ASC',
      );
  return page.items.take(3).toList(growable: false);
});

final comparisonSelectionProvider =
    NotifierProvider<ComparisonSelection, List<MutualFundScheme>>(
      ComparisonSelection.new,
    );

class ComparisonSelection extends Notifier<List<MutualFundScheme>> {
  @override
  List<MutualFundScheme> build() => const [];

  void toggle(MutualFundScheme scheme) {
    if (state.any((item) => item.id == scheme.id)) {
      state = state.where((item) => item.id != scheme.id).toList();
      return;
    }
    if (state.length < 4) state = [...state, scheme];
  }

  void clear() => state = const [];
}
