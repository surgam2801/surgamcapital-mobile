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

  Map<String, dynamic> toJson(double amount) => {
    'schemeId': schemeId,
    'schemeName': schemeName,
    'amount': (amount * share).roundToDouble(),
  };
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
}

/// Saved payment methods, nominee and advisor shown on the confirm page.
class InvestSetup {
  const InvestSetup({
    required this.sipMandates,
    required this.paymentMethods,
    required this.nominee,
    required this.advisorName,
    required this.advisorArn,
  });

  /// Auto-debit mandates usable for SIPs, e.g. "UPI AutoPay · HDFC ••4821".
  final List<String> sipMandates;

  /// One-time payment options for a lump sum.
  final List<String> paymentMethods;
  final String nominee;
  final String advisorName;
  final String advisorArn;
}

/// A confirmed order, shown on the portfolio until it is processed.
class PlacedOrder {
  const PlacedOrder({
    required this.reference,
    required this.mode,
    required this.lines,
    required this.amount,
    required this.firstDebit,
    this.goalName,
  });

  final String reference;
  final InvestMode mode;
  final List<InvestLine> lines;
  final double amount;
  final DateTime firstDebit;
  final String? goalName;
}
