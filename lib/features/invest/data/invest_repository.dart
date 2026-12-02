import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../../authentication/data/authentication_providers.dart';
import '../domain/invest_order.dart';

/// Placing SIP and lump-sum orders. Every order is confirmed with an OTP.
abstract interface class InvestRepository {
  Future<InvestSetup> setup();

  /// The advisor's suggested funds for a goal, as shares of the amount.
  Future<List<InvestLine>> goalPlan(String goalId);

  /// Sends the order confirmation OTP; returns the masked mobile number.
  Future<String> sendOtp();

  Future<PlacedOrder> placeOrder({
    required InvestRequest request,
    required int sipDay,
    required bool annualStepUp,
    required String payment,
    required String otp,
    String? goalName,
  });

  Future<List<PlacedOrder>> orders();
}

final investRepositoryProvider = Provider<InvestRepository>((ref) {
  if (authMode == 'mock') return MockInvestRepository();
  return ApiInvestRepository(ref.watch(apiDioProvider));
});

final investSetupProvider = FutureProvider<InvestSetup>(
  (ref) => ref.watch(investRepositoryProvider).setup(),
);

/// Orders placed from the app; invalidate after placing one.
final placedOrdersProvider = FutureProvider<List<PlacedOrder>>(
  (ref) => ref.watch(investRepositoryProvider).orders(),
);

/// First debit for a SIP on [sipDay]: this month if still ahead, else next.
DateTime nextSipDate(int sipDay, {DateTime? from}) {
  final today = from ?? DateTime.now();
  final thisMonth = DateTime(today.year, today.month, sipDay);
  return thisMonth.isAfter(today)
      ? thisMonth
      : DateTime(today.year, today.month + 1, sipDay);
}

/// Sample investor's mandates, nominee and advisor; any OTP is accepted.
class MockInvestRepository implements InvestRepository {
  final _orders = <PlacedOrder>[];

  @override
  Future<InvestSetup> setup() async => const InvestSetup(
    sipMandates: ['UPI AutoPay · HDFC ••4821', 'eNACH · ICICI ••1093'],
    paymentMethods: ['UPI · HDFC ••4821', 'Net banking · ICICI ••1093'],
    nominee: 'Rohan Nair (spouse)',
    advisorName: 'Rahul Kumar',
    advisorArn: 'ARN-000000 (sample)',
  );

  @override
  Future<List<InvestLine>> goalPlan(String goalId) async => const [
    InvestLine(
      schemeName: '[DEMO] Cedar Flexi Cap Fund',
      assetClass: 'Equity',
      share: .60,
    ),
    InvestLine(
      schemeName: '[DEMO] Harbor Mid Cap Fund',
      assetClass: 'Equity',
      share: .26,
    ),
    InvestLine(
      schemeName: '[DEMO] Willow Short Duration Fund',
      assetClass: 'Debt',
      share: .14,
    ),
  ];

  @override
  Future<String> sendOtp() async => '******3210';

  @override
  Future<PlacedOrder> placeOrder({
    required InvestRequest request,
    required int sipDay,
    required bool annualStepUp,
    required String payment,
    required String otp,
    String? goalName,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    final order = PlacedOrder(
      reference: 'SC-ORD-${1001 + _orders.length}',
      mode: request.mode,
      lines: request.lines,
      amount: request.amount,
      firstDebit: request.mode == InvestMode.sip
          ? nextSipDate(sipDay)
          : DateTime.now(),
      goalName: goalName,
    );
    _orders.add(order);
    return order;
  }

  @override
  Future<List<PlacedOrder>> orders() async => List.unmodifiable(_orders);
}

class ApiInvestRepository implements InvestRepository {
  ApiInvestRepository(this._dio);

  final Dio _dio;

  @override
  Future<InvestSetup> setup() async {
    final data = await _send(() => _dio.get('/api/v1/invest/setup')) as Map;
    return InvestSetup(
      sipMandates: List<String>.from(data['sipMandates'] as List),
      paymentMethods: List<String>.from(data['paymentMethods'] as List),
      nominee: data['nominee'] as String,
      advisorName: data['advisorName'] as String,
      advisorArn: data['advisorArn'] as String,
    );
  }

  @override
  Future<List<InvestLine>> goalPlan(String goalId) async {
    final data = await _send(() => _dio.get('/api/v1/goals/$goalId/plan'));
    return [
      for (final line in (data as List).cast<Map<String, dynamic>>())
        InvestLine(
          schemeId: line['schemeId'] as String?,
          schemeName: line['schemeName'] as String,
          assetClass: line['assetClass'] as String,
          share: (line['share'] as num).toDouble(),
        ),
    ];
  }

  @override
  Future<String> sendOtp() async =>
      await _send(() => _dio.post('/api/v1/orders/otp')) as String;

  @override
  Future<PlacedOrder> placeOrder({
    required InvestRequest request,
    required int sipDay,
    required bool annualStepUp,
    required String payment,
    required String otp,
    String? goalName,
  }) async {
    final data =
        await _send(
              () => _dio.post(
                '/api/v1/orders',
                data: {
                  'mode': request.mode.name.toUpperCase(),
                  'goalId': request.goalId,
                  'lines': [
                    for (final line in request.lines)
                      line.toJson(request.amount),
                  ],
                  'sipDay': sipDay,
                  'annualStepUpPercent': annualStepUp ? 10 : 0,
                  'payment': payment,
                  'otp': otp,
                },
              ),
            )
            as Map<String, dynamic>;
    return PlacedOrder(
      reference: data['reference'] as String,
      mode: request.mode,
      lines: request.lines,
      amount: request.amount,
      firstDebit: DateTime.parse(data['firstDebit'] as String),
      goalName: goalName,
    );
  }

  @override
  Future<List<PlacedOrder>> orders() async => const [];

  Future<Object?> _send(Future<Response<dynamic>> Function() request) async {
    try {
      final body = (await request()).data;
      if (body is! Map<String, dynamic> || body['success'] != true) {
        throw const AppException('The order service returned an error.');
      }
      return body['data'];
    } on DioException catch (error) {
      throw AppException.fromDio(error, 'Unable to place the order. Retry.');
    }
  }
}
