import '../../../core/network/api_data.dart';
import '../../authentication/data/authentication_repository.dart';
import '../domain/exchange_setup.dart';
import '../domain/invest_order.dart';
import 'invest_repository.dart';

/// For AUTH_MODE=mock and tests only; any OTP is accepted.
class MockInvestRepository implements InvestRepository {
  MockInvestRepository({this.exchange = const ExchangeSetup()});

  /// What the pretend exchange needs and allows.
  final ExchangeSetup exchange;
  final _orders = <PlacedOrder>[];

  @override
  Future<InvestSetup> setup() async => InvestSetup(
    exchange: exchange,
    sipMandates: [
      PaymentOption(
        id: 'mandate:1',
        label: 'UPI AutoPay · HDFC ••4821',
        maxAmount: 15000,
      ),
    ],
    paymentMethods: [
      PaymentOption(id: 'upi:1', label: 'UPI · HDFC ••4821'),
      PaymentOption(id: 'netbanking:1', label: 'Net banking · HDFC ••4821'),
    ],
    nominee: 'Rohan Nair (spouse)',
    advisorName: 'Mock advisor',
    advisorArn: 'ARN-000000',
  );

  @override
  Future<List<InvestLine>> goalPlan(String goalId) async => const [
    InvestLine(
      schemeId: 'mock-1',
      schemeName: 'Mock Flexi Cap Fund',
      assetClass: 'Equity',
      share: .60,
    ),
    InvestLine(
      schemeId: 'mock-2',
      schemeName: 'Mock Short Duration Fund',
      assetClass: 'Debt',
      share: .40,
    ),
  ];

  @override
  Future<AuthChallenge> sendOtp(OrderDraft draft) async => const AuthChallenge(
    challengeId: 'local-mock-order',
    maskedDestination: '******3210',
    expiresInSeconds: 300,
  );

  @override
  Future<PlacedOrder> placeOrder({
    required OrderDraft draft,
    required String challengeId,
    required String otp,
    required String idempotencyKey,
  }) async {
    final order = switch (draft) {
      PurchaseDraft(:final request, :final sipDay) => PlacedOrder(
        reference: _reference,
        type: request.mode == InvestMode.sip
            ? OrderType.sip
            : OrderType.lumpsum,
        status: OrderStatus.processing,
        createdAt: DateTime.now(),
        amount: request.amount,
        firstDebit: sipDay == null ? DateTime.now() : nextSipDate(sipDay),
        lines: [
          for (final (index, amount) in request.lineAmounts.indexed)
            OrderLine(
              schemeName: request.lines[index].schemeName,
              amount: amount.toDouble(),
            ),
        ],
      ),
      RedemptionDraft(:final amount) => PlacedOrder(
        reference: _reference,
        type: OrderType.redemption,
        status: OrderStatus.processing,
        createdAt: DateTime.now(),
        amount: amount,
        lines: const [],
      ),
    };
    _orders.insert(0, order);
    return order;
  }

  String get _reference => 'SC-ORD-${1001 + _orders.length}';

  @override
  Future<PagedList<PlacedOrder>> orders({
    OrderStatus? status,
    int page = 0,
  }) async => PagedList(
    items: [
      for (final order in _orders)
        if (status == null || order.status == status) order,
    ],
  );

  @override
  Future<PlacedOrder> order(String reference) async =>
      _orders.firstWhere((order) => order.reference == reference);
}
