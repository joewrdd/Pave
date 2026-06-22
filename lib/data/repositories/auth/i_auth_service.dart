import 'package:pave/data/core/models/auth_tokens.dart';
import 'package:pave/data/core/models/cached_user.dart';

/// Auth contract — implementations swap for testing or alternate backends.
abstract class IAuthService {
  Future<bool> login(String email, String password);
  Future<AuthTokens?> signInWithGoogle();
  Future<AuthTokens?> signInWithApple();
  Future<void> logout();
  Future<bool> refreshToken();

  bool get isLoggedIn;

  Future<bool> checkIsLoggedIn();
  Future<AuthTokens?> getTokens();
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  });
  Future<void> clearTokens();
  Future<CachedUser?> getCurrentUser();

  /// Dev-only no-OTP sign-in. Server-side gates this to non-production.
  Future<AuthTokens?> secretSignIn({
    required String email,
    required String phoneNumber,
    String? password,
  });

  // Email OTP
  Future<int> emailSignIn(String email);
  Future<int> emailResendOtp(String email);
  Future<AuthTokens?> emailVerifyOtp(String email, String code);

  // Phone OTP (auth-gated)
  Future<int> phoneAdd(String phoneNumber);
  Future<int> phoneResendOtp(String phoneNumber);
  Future<void> phoneVerifyOtp(String phoneNumber, String code);
}
