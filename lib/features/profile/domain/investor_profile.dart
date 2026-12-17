import '../../../core/network/api_data.dart';

class InvestorProfile {
  const InvestorProfile({
    required this.advisor,
    this.fullName,
    this.maskedMobile,
    this.email,
  });

  factory InvestorProfile.fromJson(Map<String, dynamic> json) =>
      InvestorProfile(
        fullName: json['fullName'] as String?,
        maskedMobile: json['maskedMobile'] as String?,
        email: json['email'] as String?,
        advisor: Advisor.fromJson(json['advisor'] as Map<String, dynamic>),
      );

  /// Taken from the KYC record, so null until KYC is done.
  final String? fullName;
  final String? maskedMobile;
  final String? email;
  final Advisor advisor;
}

class Advisor {
  const Advisor({
    required this.name,
    required this.arn,
    this.phone,
    this.nextReviewOn,
  });

  factory Advisor.fromJson(Map<String, dynamic> json) => Advisor(
    name: json['name'] as String,
    arn: json['arn'] as String,
    phone: json['phone'] as String?,
    nextReviewOn: jsonDate(json['nextReviewOn']),
  );

  final String name;
  final String arn;
  final String? phone;
  final DateTime? nextReviewOn;

  /// For example "SC" for Surgam Capital.
  String get initials => name
      .split(RegExp(r'\s+'))
      .where((word) => word.isNotEmpty)
      .take(2)
      .map((word) => word[0].toUpperCase())
      .join();
}

enum BankAccountType { savings, current, nre, nro }

enum BankStatus { pending, verified, failed, mismatch }

/// A bank account. The API only ever returns the masked number.
class BankAccount {
  const BankAccount({
    required this.id,
    required this.bankName,
    required this.maskedAccount,
    required this.ifsc,
    required this.accountType,
    required this.status,
    required this.isPrimary,
  });

  factory BankAccount.fromJson(Map<String, dynamic> json) => BankAccount(
    id: json['id'] as String,
    bankName: json['bankName'] as String,
    maskedAccount: json['maskedAccount'] as String,
    ifsc: json['ifsc'] as String,
    accountType: BankAccountType.values.byName(
      (json['accountType'] as String).toLowerCase(),
    ),
    status: BankStatus.values.byName(
      (json['verificationStatus'] as String).toLowerCase(),
    ),
    isPrimary: json['isPrimary'] as bool,
  );

  final String id;
  final String bankName;
  final String maskedAccount;
  final String ifsc;
  final BankAccountType accountType;
  final BankStatus status;
  final bool isPrimary;

  String get label => '$bankName $maskedAccount';
}

/// How SIP money is debited, with the API's highest monthly limit for each.
enum MandateType {
  upiAutopay('UPI_AUTOPAY', 100000),
  enach('ENACH', 10000000);

  const MandateType(this.code, this.maxAmount);

  static const minAmount = 500;

  final String code;
  final int maxAmount;
}

enum MandateStatus { pending, active, paused, rejected, cancelled }

class Mandate {
  const Mandate({
    required this.id,
    required this.label,
    required this.status,
    required this.maxAmount,
    this.authorisationUrl,
  });

  factory Mandate.fromJson(Map<String, dynamic> json) => Mandate(
    id: json['mandateId'] as String,
    label: json['label'] as String,
    status: MandateStatus.values.byName(
      (json['status'] as String).toLowerCase(),
    ),
    maxAmount: (json['maxAmount'] as num).toDouble(),
    authorisationUrl: json['authorisationUrl'] as String?,
  );

  final String id;
  final String label;
  final MandateStatus status;
  final double maxAmount;

  /// Where the investor approves a [MandateStatus.pending] mandate.
  final String? authorisationUrl;
}

class Nominee {
  const Nominee({
    required this.fullName,
    required this.relationship,
    required this.dateOfBirth,
    required this.sharePct,
    this.guardianName,
    this.pan,
    this.panMasked,
  });

  factory Nominee.fromJson(Map<String, dynamic> json) => Nominee(
    fullName: json['fullName'] as String,
    relationship: json['relationship'] as String,
    dateOfBirth: DateTime.parse(json['dateOfBirth'] as String),
    sharePct: (json['sharePct'] as num).toDouble(),
    guardianName: json['guardianName'] as String?,
    panMasked: json['panMasked'] as String?,
  );

  final String fullName;
  final String relationship;
  final DateTime dateOfBirth;
  final double sharePct;

  /// Needed while the nominee is under 18.
  final String? guardianName;

  /// Only set when the investor types a PAN; the API never sends it back.
  final String? pan;

  /// What the API shows of a PAN already saved, such as "XXXXXX234F".
  final String? panMasked;
}

/// Whether someone born on [dateOfBirth] is under 18 on [today].
bool isMinor(DateTime dateOfBirth, {DateTime? today}) => DateTime(
  dateOfBirth.year + 18,
  dateOfBirth.month,
  dateOfBirth.day,
).isAfter(today ?? DateTime.now());

class NomineeChoice {
  const NomineeChoice({required this.optedOut, required this.nominees});

  factory NomineeChoice.fromJson(Map<String, dynamic> json) => NomineeChoice(
    optedOut: json['optedOut'] as bool,
    nominees: jsonObjects(json['nominees']).map(Nominee.fromJson).toList(),
  );

  final bool optedOut;
  final List<Nominee> nominees;
}
