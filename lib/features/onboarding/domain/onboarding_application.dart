/// Where the investor is in the KYC journey.
enum KycStatus {
  /// PAN and Aadhaar not entered yet.
  notStarted,

  /// OTP sent to the mobile linked to the Aadhaar number.
  otpSent,

  /// Details fetched from the KYC provider, waiting for the investor to confirm.
  detailsFetched,

  /// Investor confirmed the details; KYC is complete.
  completed;

  static KycStatus fromJson(String? value) => switch (value) {
    'OTP_SENT' => otpSent,
    'DETAILS_FETCHED' => detailsFetched,
    'COMPLETED' => completed,
    _ => notStarted,
  };
}

/// Identity details returned by the KYC provider. Read-only for the investor.
class KycDetails {
  const KycDetails({
    required this.fullName,
    required this.dateOfBirth,
    required this.gender,
    required this.address,
    required this.source,
  });

  final String fullName;
  final String dateOfBirth;
  final String gender;
  final String address;

  /// Who supplied the details, for example "Aadhaar e-KYC".
  final String source;

  factory KycDetails.fromJson(Map<String, dynamic> json) => KycDetails(
    fullName: json['fullName'] as String,
    dateOfBirth: json['dateOfBirth'] as String,
    gender: json['gender'] as String,
    address: json['address'] as String,
    source: json['source'] as String,
  );
}

class OnboardingApplication {
  const OnboardingApplication({
    required this.applicationId,
    required this.applicationReference,
    required this.status,
    this.maskedPan,
    this.maskedAadhaar,
    this.otpSentTo,
    this.details,
  });

  final String applicationId;
  final String applicationReference;
  final KycStatus status;

  /// Only masked identifiers ever reach the app, for example "XXXX XXXX 1234".
  final String? maskedPan;
  final String? maskedAadhaar;

  /// Masked mobile number the Aadhaar OTP was sent to.
  final String? otpSentTo;
  final KycDetails? details;

  factory OnboardingApplication.fromJson(Map<String, dynamic> json) {
    final details = json['details'];
    return OnboardingApplication(
      applicationId: json['applicationId'] as String,
      applicationReference: json['applicationReference'] as String,
      status: KycStatus.fromJson(json['status'] as String?),
      maskedPan: json['maskedPan'] as String?,
      maskedAadhaar: json['maskedAadhaar'] as String?,
      otpSentTo: json['otpSentTo'] as String?,
      details: details is Map<String, dynamic>
          ? KycDetails.fromJson(details)
          : null,
    );
  }
}
