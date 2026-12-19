import '../../../core/network/api_data.dart';

/// One choice in a list the API offers: a code to send back and a label.
class Choice {
  const Choice({required this.code, required this.label});

  factory Choice.fromJson(Map<String, dynamic> json) =>
      Choice(code: json['code'] as String, label: json['label'] as String);

  final String code;
  final String label;
}

/// The choices for each question on the About you form.
class ExchangeProfileOptions {
  const ExchangeProfileOptions({
    required this.occupations,
    required this.incomeSlabs,
    required this.sourcesOfWealth,
    required this.pepStatuses,
    required this.states,
  });

  factory ExchangeProfileOptions.fromJson(Map<String, dynamic> json) {
    List<Choice> list(String key) =>
        jsonObjects(json[key]).map(Choice.fromJson).toList(growable: false);
    return ExchangeProfileOptions(
      occupations: list('occupations'),
      incomeSlabs: list('incomeSlabs'),
      sourcesOfWealth: list('sourcesOfWealth'),
      pepStatuses: list('pepStatuses'),
      states: list('states'),
    );
  }

  final List<Choice> occupations;
  final List<Choice> incomeSlabs;
  final List<Choice> sourcesOfWealth;
  final List<Choice> pepStatuses;
  final List<Choice> states;
}

/// What the investor has told us beyond KYC. Codes are the API's own.
class ExchangeProfile {
  const ExchangeProfile({
    required this.occupation,
    required this.incomeSlab,
    required this.sourceOfWealth,
    required this.pepStatus,
    required this.birthPlace,
    required this.addressLine1,
    required this.city,
    required this.stateCode,
    required this.pincode,
    this.addressLine2,
    this.addressLine3,
    this.ckycNumber,
  });

  factory ExchangeProfile.fromJson(Map<String, dynamic> json) {
    final address = json['address'] as Map<String, dynamic>;
    return ExchangeProfile(
      occupation: json['occupation'] as String,
      incomeSlab: json['incomeSlab'] as String,
      sourceOfWealth: json['sourceOfWealth'] as String,
      pepStatus: json['pepStatus'] as String,
      birthPlace: json['birthPlace'] as String,
      addressLine1: address['line1'] as String,
      addressLine2: address['line2'] as String?,
      addressLine3: address['line3'] as String?,
      city: address['city'] as String,
      stateCode: address['stateCode'] as String,
      pincode: address['pincode'] as String,
      ckycNumber: json['ckycNumber'] as String?,
    );
  }

  final String occupation;
  final String incomeSlab;
  final String sourceOfWealth;
  final String pepStatus;
  final String birthPlace;
  final String addressLine1;
  final String? addressLine2;
  final String? addressLine3;
  final String city;
  final String stateCode;
  final String pincode;
  final String? ckycNumber;

  /// The request body. The three declarations are only sent as ticked.
  Map<String, dynamic> toJson() => {
    'occupation': occupation,
    'incomeSlab': incomeSlab,
    'sourceOfWealth': sourceOfWealth,
    'pepStatus': pepStatus,
    'birthPlace': birthPlace,
    'addressLine1': addressLine1,
    'addressLine2': ?addressLine2,
    'addressLine3': ?addressLine3,
    'city': city,
    'stateCode': stateCode,
    'pincode': pincode,
    'ckycNumber': ?ckycNumber,
    'bornInIndia': true,
    'taxResidentOnlyInIndia': true,
    'fatcaConfirmed': true,
  };
}
