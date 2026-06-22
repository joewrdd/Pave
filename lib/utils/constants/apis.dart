/// Centralized API endpoint definitions.
///
/// Core auth endpoints only — domain endpoints belong in feature-local
/// `<feature>_apis.dart` files added by feature modules or by the user.
class ApiPaths {
  ApiPaths._();

  // === API VERSION ===
  static const String version = 'v1';
  static const String apiPrefix = '/api/$version';

  // === AUTHENTICATION ===
  static const String authBase = '$apiPrefix/auth';

  // OAuth
  static const String oauthApple = '$authBase/oauth/apple';
  static const String oauthGoogle = '$authBase/oauth/google';

  // Email OTP
  static const String emailSignIn = '$authBase/email/sign-in';
  static const String emailVerifyOtp = '$authBase/email/verify-otp';
  static const String emailResendOtp = '$authBase/email/resend-otp';

  // Phone OTP
  static const String phoneAdd = '$authBase/phone/add';
  static const String phoneVerifyOtp = '$authBase/phone/verify-otp';
  static const String phoneResendOtp = '$authBase/phone/resend-otp';

  // Session management
  static const String refresh = '$authBase/refresh';
  static const String logout = '$authBase/logout';

  // Dev-only secret sign-in (no OTP). Gated server-side; remove for
  // production-only deployments.
  static const String secretSignIn = '$authBase/secret/sign-in';

  // === USER ===
  static const String userBase = '$apiPrefix/user';
  static const String userMeBase = '$userBase/me';
  static const String userMe = '$userMeBase/';

  // Devices (push notification token registration)
  static const String userDevicesBase = '$userMeBase/devices';
  static const String userDevicesRegister = '$userDevicesBase/register';
  static const String userDevicesUnregister = '$userDevicesBase/unregister';

  // === HELPERS ===

  /// Append query parameters to a path.
  static String withQuery(String path, Map<String, dynamic>? params) {
    if (params == null || params.isEmpty) return path;
    final query = params.entries
        .map((e) => '${e.key}=${Uri.encodeComponent(e.value.toString())}')
        .join('&');
    return '$path?$query';
  }
}
