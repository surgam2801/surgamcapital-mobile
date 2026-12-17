import '../../../core/network/api_data.dart';
import '../../../core/utils/formatters.dart';
import 'exchange_setup.dart';

enum InvestMode { sip, lumpsum }

/// One fund in an order and its share of the total amount.
class InvestLine {
  const InvestLine({
    required this.schemeName,
    required this.assetClass,
    required this.share,
    this.schemeId,
  });

  final String? schemeId;
  final String schemeName;
  final String assetClass;

  /// Fraction of the order amount, 0–1. Lines in an order add up to 1.
  final double share;
}

/// What the investor chose before confirming: funds, amount, goal and how
/// to pay. Opens the confirm page.
class InvestRequest {
  const InvestRequest({
    required this.mode,
    required this.lines,
    required this.amount,
    this.goalId,
  });

  final InvestMode mode;
  final List<InvestLine> lines;

  /// Monthly amount for a SIP, one-off amount for a lump sum.
  final double amount;
  final String? goalId;

  /// A single fund at 100%, e.g. from the fund page.
  factory InvestRequest.single({
    required InvestMode mode,
    required String? schemeId,
    required String schemeName,
    required String assetClass,
    required double amount,
  }) => InvestRequest(
    mode: mode,
    amount: amount,
    lines: [
      InvestLine(
        schemeId: schemeId,
        schemeName: schemeName,
        assetClass: assetClass,
        share: 1,
      ),
    ],
  );

  /// Whole rupees for each line, in order. They always add up to [amount]:
  /// what rounding leaves over goes to the largest line.
  List<int> get lineAmounts {
    final total = amount.round();
    final amounts = [for (final line in lines) (total * line.share).floor()];
    if (amounts.isEmpty) return amounts;
    var largest = 0;
    for (var index = 1; index < amounts.length; index++) {
      if (amounts[index] > amounts[largest]) largest = index;
    }
    amounts[largest] += total - amounts.reduce((a, b) => a + b);
    return amounts;
  }
}

/// A saved way to pay, as offered by the API. Orders send [id].
class PaymentOption {
  const PaymentOption({required this.id, required this.label, this.maxAmount});

  factory PaymentOption.fromJson(Map<String, dynamic> json) => PaymentOption(
    id: json['id'] as String,
    label: json['label'] as String,
    maxAmount: jsonDouble(json['maxAmount']),
  );

  final String id;

  /// For example "UPI AutoPay · HDFC ••4821".
  final String label;

  /// Monthly limit of a SIP mandate.
  final double? maxAmount;
}

/// Saved payment methods, nominee and advisor shown on the confirm page.
class InvestSetup {
  const InvestSetup({
    required this.sipMandates,
    required this.paymentMethods,
    required this.nominee,
    required this.advisorName,
    required this.advisorArn,
    this.minimumSip = 500,
    this.minimumLumpsum = 1000,
    this.exchange = const ExchangeSetup(),
  });

  factory InvestSetup.fromJson(Map<String, dynamic> json) {
    List<PaymentOption> options(String key) =>
        jsonObjects(json[key]).map(PaymentOption.fromJson).toList();
    final minimums = json['minimums'] as Map<String, dynamic>? ?? const {};
    return InvestSetup(
      sipMandates: options('sipMandateOptions'),
      paymentMethods: options('paymentMethodOptions'),
      nominee: json['nominee'] as String,
      advisorName: json['advisorName'] as String,
      advisorArn: json['advisorArn'] as String,
      minimumSip: jsonDouble(minimums['SIP']) ?? 500,
      minimumLumpsum: jsonDouble(minimums['LUMPSUM']) ?? 1000,
      exchange: ExchangeSetup.fromJson(json['exchange']),
    );
  }

  /// Auto-debit mandates usable for SIPs; empty until one is set up.
  final List<PaymentOption> sipMandates;

  /// One-time payment options; empty until a bank account is verified.
  final List<PaymentOption> paymentMethods;
  final String nominee;
  final String advisorName;
  final String advisorArn;
  final double minimumSip;
  final double minimumLumpsum;
  final ExchangeSetup exchange;
}

/// An order ready to confirm. The same [toJson] goes to the OTP request and
/// to [path], because the API ties the OTP to the order's contents.
sealed class OrderDraft {
  const OrderDraft();

  String get path;
  Map<String, dynamic> toJson();
}

class PurchaseDraft extends OrderDraft {
  const PurchaseDraft({
    required this.request,
    required this.paymentMethodId,
    this.sipDay,
    this.annualStepUpPercent = 0,
  });

  final InvestRequest request;
  final String paymentMethodId;

  /// Day of the month, 1–28, for a SIP; null for a lump sum.
  final int? sipDay;
  final int annualStepUpPercent;

  @override
  String get path => '/api/v1/orders';

  @override
  Map<String, dynamic> toJson() => {
    'mode': request.mode.name.toUpperCase(),
    'goalId': request.goalId,
    'lines': [
      for (final (index, amount) in request.lineAmounts.indexed)
        {'schemeId': request.lines[index].schemeId, 'amount': amount},
    ],
    'sipDay': ?sipDay,
    'annualStepUpPercent': annualStepUpPercent,
    'paymentMethodId': paymentMethodId,
  };
}

/// Sells part of a holding by [amount], or all of it.
class RedemptionDraft extends OrderDraft {
  const RedemptionDraft.amount({
    required this.holdingId,
    required double this.amount,
  });

  const RedemptionDraft.all({required this.holdingId}) : amount = null;

  final String holdingId;

  /// Rupees to redeem; null redeems every unit.
  final double? amount;

  @override
  String get path => '/api/v1/orders/redemptions';

  @override
  Map<String, dynamic> toJson() => {
    'holdingId': holdingId,
    if (amount == null) 'all': true else 'amount': amount,
  };
}

enum OrderType { sip, lumpsum, redemption }

enum OrderStatus { pending, processing, successful, failed }

enum PaymentStatus { pending, success, failed }

/// How the money for a purchase is collected.
class OrderPayment {
  const OrderPayment({
    required this.status,
    this.method,
    this.url,
    this.failureReason,
  });

  factory OrderPayment.fromJson(Map<String, dynamic> json) => OrderPayment(
    status: PaymentStatus.values.byName(
      (json['status'] as String).toLowerCase(),
    ),
    method: json['method'] as String?,
    url: json['url'] as String?,
    failureReason: json['failureReason'] as String?,
  );

  final PaymentStatus status;
  final String? method;

  /// Where the investor completes a [PaymentStatus.pending] payment.
  final String? url;
  final String? failureReason;
}

/// One fund in a placed order.
class OrderLine {
  const OrderLine({
    required this.schemeName,
    this.amount,
    this.units,
    this.reason,
    this.allottedUnits,
    this.allottedNav,
    this.allottedOn,
    this.authUrl,
  });

  factory OrderLine.fromJson(Map<String, dynamic> json) => OrderLine(
    schemeName: json['schemeName'] as String,
    amount: jsonDouble(json['amount']),
    units: jsonDouble(json['units']),
    reason: json['reason'] as String?,
    allottedUnits: jsonDouble(json['allottedUnits']),
    allottedNav: jsonDouble(json['allottedNav']),
    allottedOn: jsonDate(json['allottedOn']),
    authUrl: json['authUrl'] as String?,
  );

  final String schemeName;
  final double? amount;
  final double? units;

  /// Why the fund house refused this line.
  final String? reason;
  final double? allottedUnits;
  final double? allottedNav;
  final DateTime? allottedOn;

  /// Page where the investor confirms this order with the fund house, while it waits.
  final String? authUrl;
}

/// An order as the API reports it.
class PlacedOrder {
  const PlacedOrder({
    required this.reference,
    required this.type,
    required this.status,
    required this.lines,
    required this.createdAt,
    this.amount,
    this.goalName,
    this.firstDebit,
    this.expectedPayoutDate,
    this.payment,
  });

  factory PlacedOrder.fromJson(Map<String, dynamic> json) => PlacedOrder(
    reference: json['reference'] as String,
    type: OrderType.values.byName((json['mode'] as String).toLowerCase()),
    status: OrderStatus.values.byName((json['status'] as String).toLowerCase()),
    lines: jsonObjects(json['lines']).map(OrderLine.fromJson).toList(),
    createdAt: jsonDate(json['createdAt']),
    amount: jsonDouble(json['amount']),
    goalName: json['goalName'] as String?,
    firstDebit: jsonDate(json['firstDebit']),
    expectedPayoutDate: jsonDate(json['expectedPayoutDate']),
    payment: json['payment'] == null
        ? null
        : OrderPayment.fromJson(json['payment'] as Map<String, dynamic>),
  );

  final String reference;
  final OrderType type;
  final OrderStatus status;
  final List<OrderLine> lines;
  final DateTime? createdAt;

  /// Null when the order is for units, such as redeeming everything.
  final double? amount;
  final String? goalName;
  final DateTime? firstDebit;
  final DateTime? expectedPayoutDate;
  final OrderPayment? payment;

  String get title => lines.isEmpty
      ? reference
      : goalName ??
            (lines.length == 1
                ? lines.first.schemeName
                : '${lines.first.schemeName} +${lines.length - 1}');

  String get amountLabel => amount == null ? '—' : formatInr(amount!);

  /// The payment still has to be completed by the investor.
  bool get awaitingPayment => payment?.status == PaymentStatus.pending;
}
