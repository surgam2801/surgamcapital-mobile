/// Where the investor is in the KYC journey.
enum KycStatus {
  /// PAN and Aadhaar not entered yet.
  notStarted,

  /// No existing KYC; OTP sent to the mobile linked to Aadhaar.
  otpSent,

  /// Aadhaar OTP verified and details fetched; a live selfie is needed.
  selfieRequired,

  /// Selfie uploaded; the investor reviews the details and submits.
  readyToSubmit,

  /// Submitted; verification can take a few hours to a few days.
  underReview,

  /// KYC done (existing KYC found, or review approved). Investing is allowed.
  completed,

  /// Review failed; see [OnboardingApplication.rejectionReason].
  rejected;

  static KycStatus fromJson(String? value) => switch (value) {
    'OTP_SENT' => otpSent,
    'SELFIE_REQUIRED' => selfieRequired,
    'READY_TO_SUBMIT' => readyToSubmit,
    'UNDER_REVIEW' => underReview,
    'COMPLETED' => completed,
    'REJECTED' => rejected,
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

  /// Who supplied the details, for example "Aadhaar e-KYC" or "KRA".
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
    this.submittedAt,
    this.rejectionReason,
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
  final DateTime? submittedAt;
  final String? rejectionReason;

  bool get canInvest => status == KycStatus.completed;

  /// A copy with a new [status] and any newly known values.
  OnboardingApplication copyWith({
    required KycStatus status,
    String? maskedPan,
    String? maskedAadhaar,
    String? otpSentTo,
    KycDetails? details,
    DateTime? submittedAt,
  }) => OnboardingApplication(
    applicationId: applicationId,
    applicationReference: applicationReference,
    status: status,
    maskedPan: maskedPan ?? this.maskedPan,
    maskedAadhaar: maskedAadhaar ?? this.maskedAadhaar,
    otpSentTo: otpSentTo ?? this.otpSentTo,
    details: details ?? this.details,
    submittedAt: submittedAt ?? this.submittedAt,
  );

  factory OnboardingApplication.fromJson(Map<String, dynamic> json) {
    final details = json['details'];
    final submittedAt = json['submittedAt'];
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
      submittedAt: submittedAt is String ? DateTime.parse(submittedAt) : null,
      rejectionReason: json['rejectionReason'] as String?,
    );
  }
}
