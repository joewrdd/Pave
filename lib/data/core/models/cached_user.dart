/// Minimal user model for offline session restoration.
///
/// **Layer rule:** lives in the data layer, MUST NOT import anything from
/// `lib/ui/`. Conversion between this and richer UI-layer user models
/// (e.g., `UserRead`) happens at the boundary in `UserSessionManager`.
class CachedUser {
  const CachedUser({
    required this.id,
    required this.email,
    this.name,
    this.phoneNumber,
    this.image,
    this.onboardingCompleted = false,
    this.onboarding,
    this.userStatus = 'active',
    this.lastActive,
  });

  final String id;
  final String email;
  final String? name;
  final String? phoneNumber;
  final String? image;
  final bool onboardingCompleted;
  final Map<String, dynamic>? onboarding;
  final String userStatus;
  final DateTime? lastActive;

  factory CachedUser.fromJson(Map<String, dynamic> json) {
    return CachedUser(
      id: json['id'] as String,
      email: json['email'] as String,
      name: json['name'] as String?,
      phoneNumber: json['phone_number'] as String?,
      image: json['image'] as String?,
      onboardingCompleted: json['onboarding_completed'] as bool? ?? false,
      onboarding: json['onboarding'] as Map<String, dynamic>?,
      userStatus: json['user_status'] as String? ?? 'active',
      lastActive: json['last_active'] != null
          ? DateTime.parse(json['last_active'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'email': email,
        if (name != null) 'name': name,
        if (phoneNumber != null) 'phone_number': phoneNumber,
        if (image != null) 'image': image,
        'onboarding_completed': onboardingCompleted,
        if (onboarding != null) 'onboarding': onboarding,
        'user_status': userStatus,
        if (lastActive != null) 'last_active': lastActive!.toIso8601String(),
      };

  @override
  String toString() => 'CachedUser(id: $id, email: $email, '
      'onboardingCompleted: $onboardingCompleted)';
}
