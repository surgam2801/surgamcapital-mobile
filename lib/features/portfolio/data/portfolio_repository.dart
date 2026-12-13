import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_data.dart';
import '../../authentication/application/auth_state.dart';
import '../../authentication/data/authentication_providers.dart';
import '../domain/portfolio.dart';

/// Holdings, SIPs and confirmed transactions. A null `memberId` covers the
/// whole family.
abstract interface class PortfolioRepository {
  Future<PortfolioSummary> summary({String? memberId});
  Future<HoldingList> holdings({
    String? memberId,
    String? assetClass,
    bool sortByReturn = false,
  });
  Future<HoldingDetails> holding(String id);
  Future<List<PerformancePoint>> performance({
    required PerformanceRange range,
    String? holdingId,
  });
  Future<Allocation> allocation({required AllocationBy by, String? memberId});
  Future<PagedList<PortfolioTransaction>> transactions({
    TransactionType? type,
    int page = 0,
  });

  Future<SipList> sips({SipStatus? status});
  Future<Sip> sip(String id);

  /// Skips the next [instalments]; the SIP then starts again by itself.
  Future<Sip> pauseSip(String id, {required int instalments});
  Future<Sip> resumeSip(String id);
  Future<Sip> stopSip(String id);

  /// A download link for the report; it stops working after a few minutes.
  Future<String> taxReportUrl({
    required TaxReportType type,
    required String financialYear,
  });
}

final portfolioRepositoryProvider = Provider<PortfolioRepository>(
  (ref) => ApiPortfolioRepository(ref.watch(apiDioProvider)),
);

/// The repository, watched so that data reloads when the account changes.
PortfolioRepository _repository(Ref ref) {
  ref.watch(authenticatedProvider);
  return ref.watch(portfolioRepositoryProvider);
}

final portfolioSummaryProvider = FutureProvider.autoDispose
    .family<PortfolioSummary, String?>(
      (ref, memberId) => _repository(ref).summary(memberId: memberId),
    );

typedef HoldingsQuery = ({
  String? memberId,
  String? assetClass,
  bool sortByReturn,
});

final holdingsProvider = FutureProvider.autoDispose
    .family<HoldingList, HoldingsQuery>(
      (ref, query) => _repository(ref).holdings(
        memberId: query.memberId,
        assetClass: query.assetClass,
        sortByReturn: query.sortByReturn,
      ),
    );

final holdingProvider = FutureProvider.autoDispose
    .family<HoldingDetails, String>((ref, id) => _repository(ref).holding(id));

final holdingPerformanceProvider = FutureProvider.autoDispose
    .family<
      List<PerformancePoint>,
      ({String holdingId, PerformanceRange range})
    >(
      (ref, query) => _repository(
        ref,
      ).performance(range: query.range, holdingId: query.holdingId),
    );

final allocationProvider = FutureProvider.autoDispose
    .family<Allocation, ({AllocationBy by, String? memberId})>(
      (ref, query) =>
          _repository(ref).allocation(by: query.by, memberId: query.memberId),
    );

final transactionsProvider = FutureProvider.autoDispose
    .family<
      PagedList<PortfolioTransaction>,
      ({TransactionType? type, int page})
    >(
      (ref, query) =>
          _repository(ref).transactions(type: query.type, page: query.page),
    );

final sipsProvider = FutureProvider.autoDispose.family<SipList, SipStatus?>(
  (ref, status) => _repository(ref).sips(status: status),
);

final sipProvider = FutureProvider.autoDispose.family<Sip, String>(
  (ref, id) => _repository(ref).sip(id),
);

class ApiPortfolioRepository implements PortfolioRepository {
  ApiPortfolioRepository(this._dio);

  static const _loadFailed = 'Unable to load your portfolio. Please retry.';
  static const _sipFailed = 'Unable to update the SIP. Please retry.';

  final Dio _dio;

  Future<T> _get<T>(String path, [Map<String, Object?> query = const {}]) =>
      apiData(
        () => _dio.get<dynamic>(
          '/api/v1$path',
          queryParameters: {
            for (final MapEntry(:key, :value) in query.entries) key: ?value,
          },
        ),
        fallback: _loadFailed,
      );

  @override
  Future<PortfolioSummary> summary({String? memberId}) async =>
      PortfolioSummary.fromJson(
        await _get('/portfolio/summary', {'memberId': memberId}),
      );

  @override
  Future<HoldingList> holdings({
    String? memberId,
    String? assetClass,
    bool sortByReturn = false,
  }) async => HoldingList.fromJson(
    await _get('/portfolio/holdings', {
      'memberId': memberId,
      'assetClass': assetClass,
      'sortBy': sortByReturn ? 'return' : 'value',
    }),
  );

  @override
  Future<HoldingDetails> holding(String id) async =>
      HoldingDetails.fromJson(await _get('/portfolio/holdings/$id'));

  @override
  Future<List<PerformancePoint>> performance({
    required PerformanceRange range,
    String? holdingId,
  }) async {
    final data = await _get<Map<String, dynamic>>('/portfolio/performance', {
      'range': range.code,
      'holdingId': holdingId,
    });
    return jsonObjects(data['points']).map(PerformancePoint.fromJson).toList();
  }

  @override
  Future<Allocation> allocation({
    required AllocationBy by,
    String? memberId,
  }) async => Allocation.fromJson(
    await _get('/portfolio/allocation', {'by': by.code, 'memberId': memberId}),
  );

  @override
  Future<PagedList<PortfolioTransaction>> transactions({
    TransactionType? type,
    int page = 0,
  }) async => PagedList.fromJson(
    await _get('/portfolio/transactions', {'type': type?.code, 'page': page}),
    PortfolioTransaction.fromJson,
  );

  @override
  Future<SipList> sips({SipStatus? status}) async => SipList.fromJson(
    await _get('/sips', {'status': status?.name.toUpperCase()}),
  );

  @override
  Future<Sip> sip(String id) async => Sip.fromJson(await _get('/sips/$id'));

  @override
  Future<Sip> pauseSip(String id, {required int instalments}) =>
      _changeSip(id, 'pause', {'instalments': instalments});

  @override
  Future<Sip> resumeSip(String id) => _changeSip(id, 'resume', const {});

  @override
  Future<Sip> stopSip(String id) => _changeSip(id, 'stop', const {});

  Future<Sip> _changeSip(
    String id,
    String action,
    Map<String, dynamic> body,
  ) async => Sip.fromJson(
    await apiData(
      () => _dio.post<dynamic>('/api/v1/sips/$id/$action', data: body),
      fallback: _sipFailed,
    ),
  );

  @override
  Future<String> taxReportUrl({
    required TaxReportType type,
    required String financialYear,
  }) async {
    final data = await _get<Map<String, dynamic>>('/reports/tax', {
      'type': type.code,
      'financialYear': financialYear,
    });
    return data['url'] as String;
  }
}
