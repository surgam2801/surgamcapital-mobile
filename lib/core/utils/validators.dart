class Validators {
  static String? requiredUsername(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Username cannot be empty';
    }
    return null;
  }

  /// Username, registered mobile number or email, for password resets.
  static String? requiredIdentifier(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Enter your username or registered mobile/email';
    }
    return null;
  }

  static String? requiredPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password cannot be empty';
    }
    return null;
  }

  static String? otp(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Enter the six-digit OTP';
    }
    if (!RegExp(r'^\d{6}$').hasMatch(value)) {
      return 'OTP must contain exactly six digits';
    }
    return null;
  }

  /// Indian PAN, for example ABCDE1234F.
  static String? pan(String? value) =>
      RegExp(r'^[A-Z]{5}[0-9]{4}[A-Z]$').hasMatch(value?.trim() ?? '')
      ? null
      : 'Enter a valid 10-character PAN, for example ABCDE1234F';

  /// 12-digit Aadhaar number; spaces are allowed.
  static String? aadhaar(String? value) =>
      RegExp(r'^[2-9][0-9]{11}$').hasMatch(digitsOnly(value))
      ? null
      : 'Enter your 12-digit Aadhaar number';

  /// 10-digit Indian mobile number, without +91.
  static String? indianMobile(String? value) =>
      RegExp(r'^[6-9][0-9]{9}$').hasMatch(digitsOnly(value))
      ? null
      : 'Enter a valid 10-digit mobile number';

  static String digitsOnly(String? value) =>
      (value ?? '').replaceAll(RegExp(r'[^0-9]'), '');
}
