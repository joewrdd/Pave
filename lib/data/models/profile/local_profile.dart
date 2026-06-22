import 'package:flutter/foundation.dart';

/// Local, on-device personalization layered over the signed-in account. Editing
/// name/avatar never leaves the device (Pave has no user backend); these
/// override what the app shows for the account identity.
@immutable
class LocalProfile {
  const LocalProfile({this.displayName, this.accentColor});

  /// Local display-name override. Null falls back to the account name.
  final String? displayName;

  /// Chosen avatar/identity accent (ARGB int). Null = signature neon.
  final int? accentColor;

  static const empty = LocalProfile();

  LocalProfile copyWith({
    String? displayName,
    int? accentColor,
    bool clearName = false,
    bool clearAccent = false,
  }) =>
      LocalProfile(
        displayName: clearName ? null : (displayName ?? this.displayName),
        accentColor: clearAccent ? null : (accentColor ?? this.accentColor),
      );

  factory LocalProfile.fromJson(Map<String, dynamic> json) => LocalProfile(
        displayName: json['displayName'] as String?,
        accentColor: (json['accentColor'] as num?)?.toInt(),
      );

  Map<String, dynamic> toJson() => {
        'displayName': displayName,
        'accentColor': accentColor,
      };
}
