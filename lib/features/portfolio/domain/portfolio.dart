import '../../../core/network/api_data.dart';
import '../../invest/domain/exchange_setup.dart';

/// Value, cost and gain of a set of holdings.
class PortfolioTotals {
  const PortfolioTotals({
    required this.currentValue,
    required this.invested,
    required this.gain,
    required this.absoluteReturn,
  });

  factory PortfolioTotals.fromJson(Map<String, dynamic> json) =>
      PortfolioTotals(
        currentValue: (json['currentValue'] as num).toDouble(),
        invested: (json['invested'] as num).toDouble(),
        gain: (json['gain'] as num).toDouble(),
        absoluteReturn: (json['absoluteReturn'] as num).toDouble(),
      );

  final double currentValue;
  final double invested;
  final double gain;

  /// Percent of the invested amount.
  final double absoluteReturn;
}

/// A family member whose holdings the investor can see.
class PortfolioMember {
  const PortfolioMember({
    required this.memberId,
    required this.name,
    this.isSelf = false,
  });

  factory PortfolioMember.fromJson(Map<String, dynamic> json) =>
      PortfolioMember(
        memberId: json['memberId'] as String,
        name: json['name'] as String,
        isSelf: json['self'] as bool? ?? false,
      );

  final String memberId;
  final String name;

  /// The signed-in investor, as opposed to a family member they can see.
  final bool isSelf;
}

class PortfolioSummary {
  const PortfolioSummary({
    required this.totals,
    required this.monthlySip,
    this.members = const [],
    this.xirr,
    this.asOf,
  });

  factory PortfolioSummary.fromJson(Map<String, dynamic> json) =>
      PortfolioSummary(
        totals: PortfolioTotals.fromJson(json),
        monthlySip: (json['monthlySip'] as num).toDouble(),
        members: jsonObjects(
          json['members'],
        ).map(PortfolioMember.fromJson).toList(),
        xirr: jsonDouble(json['xirr']),
        asOf: jsonDate(json['asOf']),
      );

  final PortfolioTotals totals;
  final double monthlySip;
  final List<PortfolioMember> members;

  /// Null until there is about a month of history.
  final double? xirr;

  /// Date of the NAVs behind the values; null without holdings.
  final DateTime? asOf;
}

/// Units of one fund, with its value today.
class Holding {
  const Holding({
    required this.id,
    required this.schemeId,
    required this.schemeName,
    required this.assetClass,
    required this.value,
    required this.invested,
    required this.gain,
    required this.returnPct,
    this.amcName,
    this.category,
    this.sipAmount,
  });

  factory Holding.fromJson(Map<String, dynamic> json) => Holding(
    id: json['id'] as String,
    schemeId: json['schemeId'] as String,
    schemeName: json['schemeName'] as String,
    assetClass: json['assetClass'] as String,
    value: (json['value'] as num).toDouble(),
    invested: (json['invested'] as num).toDouble(),
    gain: (json['gain'] as num).toDouble(),
    returnPct: (json['returnPct'] as num).toDouble(),
    amcName: json['amcName'] as String?,
    category: json['category'] as String?,
    sipAmount: jsonDouble((json['activeSip'] as Map?)?['amount']),
  );

  final String id;
  final String schemeId;
  final String schemeName;
  final String assetClass;
  final double value;
  final double invested;
  final double gain;
  final double returnPct;
  final String? amcName;
  final String? category;

  /// Monthly amount of the active SIP in this fund, if any.
  final double? sipAmount;
}

class HoldingList {
  const HoldingList({required this.totals, required this.items});

  factory HoldingList.fromJson(Map<String, dynamic> json) => HoldingList(
    totals: PortfolioTotals.fromJson(json),
    items: jsonObjects(json['items']).map(Holding.fromJson).toList(),
  );

  final PortfolioTotals totals;
  final List<Holding> items;
}

class HoldingDetails {
  const HoldingDetails({
    required this.holding,
    required this.units,
    this.averageNav,
    this.latestNav,
    this.navDate,
    this.xirr,
    this.folio,
    this.plan,
    this.option,
  });

  factory HoldingDetails.fromJson(Map<String, dynamic> json) => HoldingDetails(
    holding: Holding.fromJson(json),
    units: (json['units'] as num).toDouble(),
    averageNav: jsonDouble(json['averageNav']),
    latestNav: jsonDouble(json['latestNav']),
    navDate: jsonDate(json['navDate']),
    xirr: jsonDouble(json['xirr']),
    folio: json['folio'] as String?,
    plan: json['plan'] as String?,
    option: json['option'] as String?,
  );

  final Holding holding;
  final double units;
  final double? averageNav;
  final double? latestNav;
  final DateTime? navDate;
  final double? xirr;
  final String? folio;
  final String? plan;
  final String? option;
}

class PerformancePoint {
  const PerformancePoint({
    required this.date,
    required this.invested,
    required this.value,
  });

  factory PerformancePoint.fromJson(Map<String, dynamic> json) =>
      PerformancePoint(
        date: DateTime.parse(json['date'] as String),
        invested: (json['invested'] as num).toDouble(),
        value: (json['value'] as num).toDouble(),
      );

  final DateTime date;
  final double invested;
  final double value;
}

enum PerformanceRange {
  oneMonth('1M'),
  threeMonths('3M'),
  sixMonths('6M'),
  oneYear('1Y'),
  threeYears('3Y'),
  fiveYears('5Y'),
  all('ALL');

  const PerformanceRange(this.code);

  final String code;
}

enum AllocationBy {
  assetClass('ASSET_CLASS'),
  category('CATEGORY'),
  amc('AMC'),
  scheme('SCHEME');

  const AllocationBy(this.code);

  final String code;
}

class AllocationSlice {
  const AllocationSlice({
    required this.name,
    required this.value,
    required this.pct,
  });

  factory AllocationSlice.fromJson(Map<String, dynamic> json) =>
      AllocationSlice(
        name: json['name'] as String,
        value: (json['value'] as num).toDouble(),
        pct: (json['pct'] as num).toDouble(),
      );

  final String name;
  final double value;
  final double pct;
}

class Allocation {
  const Allocation({required this.items, this.targetPct});

  factory Allocation.fromJson(Map<String, dynamic> json) => Allocation(
    items: jsonObjects(json['items']).map(AllocationSlice.fromJson).toList(),
    targetPct: json['targetMix'] == null
        ? null
        : {
            for (final target in jsonObjects(json['targetMix']))
              target['assetClass'] as String: (target['targetPct'] as num)
                  .toDouble(),
          },
  );

  final List<AllocationSlice> items;

  /// The advisor's target percent for each asset class; null until set.
  final Map<String, double>? targetPct;
}

enum TransactionType {
  purchase('PURCHASE'),
  sip('SIP'),
  redemption('REDEMPTION'),
  switchIn('SWITCH_IN'),
  switchOut('SWITCH_OUT');

  const TransactionType(this.code);

  final String code;
}

/// Units confirmed by the fund house.
class PortfolioTransaction {
  const PortfolioTransaction({
    required this.schemeName,
    required this.type,
    required this.date,
    this.amount,
    this.units,
  });

  factory PortfolioTransaction.fromJson(Map<String, dynamic> json) =>
      PortfolioTransaction(
        schemeName: json['schemeName'] as String,
        type: TransactionType.values.firstWhere(
          (type) => type.code == json['type'],
        ),
        date: jsonDate(json['date']),
        amount: jsonDouble(json['amount']),
        units: jsonDouble(json['units']),
      );

  final String schemeName;
  final TransactionType type;
  final DateTime? date;
  final double? amount;
  final double? units;
}

enum SipStatus { active, paused, stopped }

/// A running, paused or stopped SIP.
class Sip {
  const Sip({
    required this.id,
    required this.schemeName,
    required this.amount,
    required this.sipDay,
    required this.status,
    required this.annualStepUpPercent,
    required this.paidInstalments,
    this.startDate,
    this.nextInstalment,
    this.pausedUntil,
    this.mandateStatus,
    this.instalments = const [],
    this.capabilities = const SipCapabilities(),
  });

  factory Sip.fromJson(Map<String, dynamic> json) => Sip(
    id: json['id'] as String,
    schemeName: json['schemeName'] as String,
    amount: (json['amount'] as num).toDouble(),
    sipDay: json['sipDay'] as int,
    status: SipStatus.values.byName((json['status'] as String).toLowerCase()),
    annualStepUpPercent: (json['annualStepUpPercent'] as num).toDouble(),
    paidInstalments: json['paidInstalments'] as int,
    startDate: jsonDate(json['startDate']),
    nextInstalment: jsonDate(json['nextInstalment']),
    pausedUntil: jsonDate(json['pausedUntil']),
    mandateStatus: json['mandateStatus'] as String?,
    instalments: jsonObjects(
      json['instalments'],
    ).map(SipInstalment.fromJson).toList(),
    capabilities: SipCapabilities.fromJson(json['capabilities']),
  );

  final String id;
  final String schemeName;
  final double amount;
  final int sipDay;
  final SipStatus status;
  final double annualStepUpPercent;
  final int paidInstalments;
  final DateTime? startDate;
  final DateTime? nextInstalment;
  final DateTime? pausedUntil;
  final String? mandateStatus;

  /// Only with the details of one SIP.
  final List<SipInstalment> instalments;

  /// What the exchange lets the investor do with this SIP.
  final SipCapabilities capabilities;
}

class SipInstalment {
  const SipInstalment({
    required this.number,
    required this.amount,
    required this.status,
    this.dueOn,
    this.failureReason,
  });

  factory SipInstalment.fromJson(Map<String, dynamic> json) => SipInstalment(
    number: json['number'] as int,
    amount: (json['amount'] as num).toDouble(),
    status: json['status'] as String,
    dueOn: jsonDate(json['dueOn']),
    failureReason: json['failureReason'] as String?,
  );

  final int number;
  final double amount;

  /// DUE, PAID, SUBMITTED, ALLOTTED, FAILED or SKIPPED.
  final String status;
  final DateTime? dueOn;
  final String? failureReason;
}

class SipList {
  const SipList({
    required this.monthlyTotal,
    required this.runningCount,
    required this.items,
  });

  factory SipList.fromJson(Map<String, dynamic> json) => SipList(
    monthlyTotal: (json['monthlyTotal'] as num).toDouble(),
    runningCount: json['runningCount'] as int,
    items: jsonObjects(json['items']).map(Sip.fromJson).toList(),
  );

  final double monthlyTotal;
  final int runningCount;
  final List<Sip> items;
}

enum TaxReportType {
  capitalGains('CAPITAL_GAINS'),
  statement('STATEMENT');

  const TaxReportType(this.code);

  final String code;
}

/// Indian financial years (April to March), newest first: 2026-27, 2025-26…
List<String> recentFinancialYears(DateTime today, {int count = 3}) {
  final current = today.month >= 4 ? today.year : today.year - 1;
  return [
    for (var year = current; year > current - count; year--)
      '$year-${((year + 1) % 100).toString().padLeft(2, '0')}',
  ];
}
