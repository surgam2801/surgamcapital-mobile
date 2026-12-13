import 'package:firebase_auth/firebase_auth.dart';

import '../../../core/errors/app_exception.dart';
import 'authentication_repository.dart';
import 'token_storage.dart';

/// Email and password sign-in through Firebase Authentication.
///
/// Firebase signs the user in directly, so the challenges this returns have
/// [AuthChallenge.expiresInSeconds] set to 0: the screens treat that as
/// "signed in, no OTP step". Phone OTP needs the Firebase Blaze plan and is
/// added separately.
class FirebaseAuthenticationRepository implements AuthenticationRepository {
  FirebaseAuthenticationRepository({
    required TokenStorage tokenStorage,
    FirebaseAuth? auth,
  }) : _tokenStorage = tokenStorage,
       _authOverride = auth;

  final TokenStorage _tokenStorage;
  final FirebaseAuth? _authOverride;
  FirebaseAuth get _auth => _authOverride ?? FirebaseAuth.instance;

  static const _signedIn = 'firebase-signed-in';

  @override
  Future<AuthChallenge> login({
    required String username,
    required String password,
  }) async {
    final email = username.trim();
    if (!email.contains('@')) {
      throw const AppException(
        'Sign in with the email address you registered.',
      );
    }
    await _guard(
      () => _auth.signInWithEmailAndPassword(email: email, password: password),
    );
    return _complete(email);
  }

  @override
  Future<AuthChallenge> register({
    required String username,
    required String password,
    required String email,
    required String mobileNumber,
  }) async {
    final credential = await _guard(
      () => _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      ),
    );
    await credential.user?.updateDisplayName(username.trim());
    return _complete(email.trim());
  }

  @override
  Future<AuthChallenge> forgotPassword({required String identifier}) async {
    final email = identifier.trim();
    if (!email.contains('@')) {
      throw const AppException('Enter the email address you registered.');
    }
    await _guard(() => _auth.sendPasswordResetEmail(email: email));
    return AuthChallenge(
      challengeId: 'firebase-reset-email',
      maskedDestination: _mask(email),
      expiresInSeconds: 0,
    );
  }

  @override
  Future<AuthTokens> verifyOtp({
    required String challengeId,
    required String otp,
  }) async => _tokens();

  @override
  Future<AuthChallenge> resendOtp({required String challengeId}) async =>
      AuthChallenge(
        challengeId: challengeId,
        maskedDestination: '',
        expiresInSeconds: 0,
      );

  @override
  Future<void> resetPassword({
    required String challengeId,
    required String otp,
    required String newPassword,
  }) async {
    // Firebase resets passwords through the link in its email.
  }

  @override
  Future<void> logout() async {
    await _auth.signOut();
    await _tokenStorage.clear();
  }

  Future<AuthChallenge> _complete(String email) async {
    await _tokens();
    return AuthChallenge(
      challengeId: _signedIn,
      maskedDestination: _mask(email),
      expiresInSeconds: 0,
    );
  }

  /// Saves the Firebase ID token so API calls carry it as the bearer token.
  Future<AuthTokens> _tokens() async {
    final user = _auth.currentUser;
    final idToken = await user?.getIdToken();
    if (user == null || idToken == null) {
      throw const AppException('Sign-in did not complete. Please try again.');
    }
    await _tokenStorage.saveTokens(
      accessToken: idToken,
      refreshToken: user.refreshToken ?? user.uid,
    );
    return AuthTokens(
      accessToken: idToken,
      refreshToken: user.refreshToken ?? user.uid,
      expiresInSeconds: 3600,
    );
  }

  static String _mask(String email) {
    final at = email.indexOf('@');
    if (at <= 1) return email;
    return '${email[0]}${'*' * (at - 1)}${email.substring(at)}';
  }

  static Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on FirebaseAuthException catch (error) {
      throw AppException(_message(error.code));
    }
  }

  static String _message(String code) => switch (code) {
    'invalid-email' => 'That email address does not look right.',
    'user-disabled' => 'This account has been disabled. Contact support.',
    'user-not-found' ||
    'wrong-password' ||
    'invalid-credential' => 'The email or password is incorrect.',
    'email-already-in-use' => 'An account already exists for this email.',
    'weak-password' => 'Choose a stronger password (at least 6 characters).',
    'too-many-requests' => 'Too many attempts. Wait a moment and try again.',
    'network-request-failed' => AppException.connectionMessage,
    'operation-not-allowed' =>
      'Email sign-in is not turned on for this app yet.',
    _ => 'Sign-in failed. Please try again.',
  };
}
