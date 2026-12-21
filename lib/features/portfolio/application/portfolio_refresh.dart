import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../goals/data/goal_repository.dart';
import '../../invest/data/invest_repository.dart';
import '../data/portfolio_repository.dart';

/// Reloads everything an order or a SIP change can affect.
void refreshPortfolio(WidgetRef ref) {
  ref
    ..invalidate(portfolioSummaryProvider)
    ..invalidate(holdingsProvider)
    ..invalidate(holdingProvider)
    ..invalidate(holdingPerformanceProvider)
    ..invalidate(allocationProvider)
    ..invalidate(transactionsProvider)
    ..invalidate(sipsProvider)
    ..invalidate(sipProvider)
    ..invalidate(ordersProvider)
    ..invalidate(orderProvider)
    ..invalidate(goalsProvider);
}
