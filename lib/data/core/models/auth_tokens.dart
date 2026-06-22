import 'cached_user.dart';

/// Authentication token bundle returned by login / OAuth / refresh endpoints.
class AuthTokens {
  const AuthTokens({
    required this.accessToken,
    required this.refreshToken,
    required this.tokenType,
    this.expiresIn,
    this.isNewUser = false,
    this.user,
  });

  final String accessToken;
  final String refreshToken;
  final String tokenType;

  /// Server-supplied access-token TTL in seconds (optional).
  final int? expiresIn;

  /// True when this auth response was for a freshly created account.
  final bool isNewUser;

  /// Optional inline user payload (some auth endpoints return user info
  /// alongside tokens to skip a separate `/me` round-trip).
  final CachedUser? user;

  factory AuthTokens.fromJson(Map<String, dynamic> json) {
    final accessToken = json['access_token'] as String?;
    final refreshToken = json['refresh_token'] as String?;
    final tokenType = json['token_type'] as String?;

    if (accessToken == null || accessToken.isEmpty) {
      throw const FormatException('Missing or empty access_token in response');
    }
    if (refreshToken == null || refreshToken.isEmpty) {
      throw const FormatException(
          'Missing or empty refresh_token in response');
    }

    return AuthTokens(
      accessToken: accessToken,
      refreshToken: refreshToken,
      tokenType: tokenType ?? 'Bearer',
      expiresIn: json['expires_in'] as int?,
      isNewUser: json['is_new_user'] as bool? ?? false,
      user: json['user'] != null
          ? CachedUser.fromJson(json['user'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'access_token': accessToken,
        'refresh_token': refreshToken,
        'token_type': tokenType,
        if (expiresIn != null) 'expires_in': expiresIn,
        'is_new_user': isNewUser,
        if (user != null) 'user': user!.toJson(),
      };

  bool get isValid => accessToken.isNotEmpty && refreshToken.isNotEmpty;

  @override
  String toString() => 'AuthTokens(tokenType: $tokenType, '
      'hasAccess: ${accessToken.isNotEmpty}, '
      'hasRefresh: ${refreshToken.isNotEmpty}, isNewUser: $isNewUser)';
}
