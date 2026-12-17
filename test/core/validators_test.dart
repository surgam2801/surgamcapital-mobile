import 'package:flutter_test/flutter_test.dart';
import 'package:surgam_capital/core/utils/validators.dart';

void main() {
  test('username validation rejects empty values', () {
    expect(Validators.requiredUsername(''), 'Username cannot be empty');
  });

  test('reset identifier validation names what to enter', () {
    expect(
      Validators.requiredIdentifier(' '),
      'Enter your username or registered mobile/email',
    );
    expect(Validators.requiredIdentifier('9876543210'), isNull);
  });

  test('password validation rejects empty values', () {
    expect(Validators.requiredPassword(''), 'Password cannot be empty');
  });

  test('OTP validation requires six digits', () {
    expect(Validators.otp('123'), 'OTP must contain exactly six digits');
    expect(Validators.otp('123456'), null);
  });

  test('PAN, Aadhaar and mobile validation', () {
    expect(Validators.pan('ABCDE1234F'), null);
    expect(Validators.pan('ABCDE12345'), isNotNull);
    expect(Validators.aadhaar('2345 6789 1234'), null);
    expect(Validators.aadhaar('1234 5678 9012'), isNotNull);
    expect(Validators.aadhaar('23456789'), isNotNull);
    expect(Validators.indianMobile('9876543210'), null);
    expect(Validators.indianMobile('1234567890'), isNotNull);
  });
}
