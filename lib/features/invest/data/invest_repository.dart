import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_data.dart';
import '../../authentication/application/auth_state.dart';
import '../../authentication/data/authentication_providers.dart';
import '../../authentication/data/authentication_repository.dart';
import '../domain/invest_order.dart';
import 'mock_invest_repository.dart';

/// Placing SIP, lump-sum and redemption orders. Every order is confirmed
/// with an OTP.
abstract interface class InvestRepository {
  Future<InvestSetup> setup();

  /// The advisor's suggested funds for a goal, as shares of the amount.
  /// Empty until the advisor sets the plan.
  Future<List<InvestLine>> goalPlan(String goalId);

  /// Sends the OTP that confirms [draft], and only [draft].
  Future<AuthChallenge> sendOtp(OrderDraft draft);

  /// Places [draft]. Use one [idempotencyKey] per order and send it again
  /// when retrying, so a lost reply never invests twice.
  Future<PlacedOrder> placeOrder({
    required OrderDraft draft,
    required String challengeId,
    required String otp,
    required String idempotencyKey,
  });

  /// Newest first; all statuses when [status] is null.
  Future<PagedList<PlacedOrder>> orders({OrderStatus? status, int page = 0});

  Future<PlacedOrder> order(String reference);
}

final investRepositoryProvider = Provider<InvestRepository>((ref) {
  if (authMode == 'mock') return MockInvestRepository();
  return ApiInvestRepository(ref.watch(apiDioProvider));
});

final investSetupProvider = FutureProvider.autoDispose<InvestSetup>((ref) {
  ref.watch(authenticatedProvider);
  return ref.watch(investRepositoryProvider).setup();
});

final goalPlanProvider = FutureProvider.autoDispose
    .family<List<InvestLine>, String>((ref, goalId) {
      ref.watch(authenticatedProvider);
      return ref.watch(investRepositoryProvider).goalPlan(goalId);
    });

/// A page of orders with one status, or with any when it is null.
final ordersProvider = FutureProvider.autoDispose
    .family<PagedList<PlacedOrder>, ({OrderStatus? status, int page})>((
      ref,
      query,
    ) {
      ref.watch(authenticatedProvider);
      return ref
          .watch(investRepositoryProvider)
          .orders(status: query.status, page: query.page);
    });

final orderProvider = FutureProvider.autoDispose.family<PlacedOrder, String>((
  ref,
  reference,
) {
  ref.watch(authenticatedProvider);
  return ref.watch(investRepositoryProvider).order(reference);
});

/// First debit for a SIP on [sipDay]: this month if still ahead, else next.
DateTime nextSipDate(int sipDay, {DateTime? from}) {
  final today = from ?? DateTime.now();
  final thisMonth = DateTime(today.year, today.month, sipDay);
  return thisMonth.isAfter(today)
      ? thisMonth
      : DateTime(today.year, today.month + 1, sipDay);
}

class ApiInvestRepository implements InvestRepository {
  ApiInvestRepository(this._dio);

  static const _orderFailed = 'Unable to place the order. Please retry.';
  static const _loadFailed = 'Unable to load your orders. Please retry.';

  final Dio _dio;

  @override
  Future<InvestSetup> setup() async => InvestSetup.fromJson(
    await apiData(
      () => _dio.get<dynamic>('/api/v1/invest/setup'),
      fallback: 'Unable to load your payment details. Please retry.',
    ),
  );

  @override
  Future<List<InvestLine>> goalPlan(String goalId) async => [
    for (final line in jsonObjects(
      await apiData<List<dynamic>>(
        () => _dio.get<dynamic>('/api/v1/goals/$goalId/plan'),
        fallback: 'Unable to load the funds for this goal. Please retry.',
      ),
    ))
      InvestLine(
        schemeId: line['schemeId'] as String?,
        schemeName: line['schemeName'] as String,
        assetClass: line['assetClass'] as String,
        share: (line['share'] as num).toDouble(),
      ),
  ];

  @override
  Future<AuthChallenge> sendOtp(OrderDraft draft) async =>
      AuthChallenge.fromJson(
        await apiData(
          () => _dio.post<dynamic>('/api/v1/orders/otp', data: draft.toJson()),
          fallback: _orderFailed,
        ),
      );

  @override
  Future<PlacedOrder> placeOrder({
    required OrderDraft draft,
    required String challengeId,
    required String otp,
    required String idempotencyKey,
  }) async => PlacedOrder.fromJson(
    await apiData(
      () => _dio.post<dynamic>(
        draft.path,
        data: {...draft.toJson(), 'challengeId': challengeId, 'otp': otp},
        options: Options(headers: {'Idempotency-Key': idempotencyKey}),
      ),
      fallback: _orderFailed,
    ),
  );

  @override
  Future<PagedList<PlacedOrder>> orders({
    OrderStatus? status,
    int page = 0,
  }) async => PagedList.fromJson(
    await apiData(
      () => _dio.get<dynamic>(
        '/api/v1/orders',
        queryParameters: {'status': ?status?.name.toUpperCase(), 'page': page},
      ),
      fallback: _loadFailed,
    ),
    PlacedOrder.fromJson,
  );

  @override
  Future<PlacedOrder> order(String reference) async => PlacedOrder.fromJson(
    await apiData(
      () => _dio.get<dynamic>('/api/v1/orders/$reference'),
      fallback: _loadFailed,
    ),
  );
}
