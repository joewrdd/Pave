import 'package:pave/data/core/models/auth_tokens.dart';
import 'package:pave/data/core/models/cached_user.dart';
import 'package:pave/data/repositories/auth/i_auth_service.dart';
import 'package:pave/utils/local_storage/storage.dart';

/// Fully local, no-backend [IAuthService] — Pave is a mock/offline app, so
/// "signing in" just mints and persists a local [CachedUser] on the device.
///
/// This is the ONLY auth implementation wired today. To move to a real backend
/// later, implement [IAuthService] against your API (the existing `AuthService`
/// already does) and swap the `Get.put<IAuthService>(...)` line in
/// `InfraBindings` — nothing else in the app needs to change.
class LocalAuthService implements IAuthService {
  LocalAuthService(this._storage);

  final LocalStorage _storage;

  static const _userKey = 'local_auth_user';

  // OTP flows have nothing to wait for locally → no cooldown.
  static const int _noCooldown = 0;

  // Pending email/phone captured between the "send code" and "verify" steps.
  String? _pendingEmail;
  String? _pendingPhone;

  CachedUser? _read() {
    final raw = _storage.readData<dynamic>(_userKey);
    if (raw is Map) return CachedUser.fromJson(Map<String, dynamic>.from(raw));
    return null;
  }

  Future<CachedUser> _persist(CachedUser user) async {
    await _storage.saveData(_userKey, user.toJson());
    return user;
  }

  CachedUser _mint({required String email, String? name, String? phone}) {
    final handle = email.contains('@') ? email.split('@').first : email;
    return CachedUser(
      id: 'local-${email.toLowerCase().hashCode.toUnsigned(31)}',
      email: email,
      name: name ?? _titleCase(handle),
      phoneNumber: phone,
      onboardingCompleted: true,
    );
  }

  String _titleCase(String s) {
    final cleaned = s.replaceAll(RegExp('[._-]+'), ' ').trim();
    if (cleaned.isEmpty) return 'Reader';
    return cleaned
        .split(' ')
        .map((w) => w.isEmpty ? w : '${w[0].toUpperCase()}${w.substring(1)}')
        .join(' ');
  }

  AuthTokens _tokens(CachedUser user, {bool isNew = false}) => AuthTokens(
        accessToken: 'local-access',
        refreshToken: 'local-refresh',
        tokenType: 'bearer',
        isNewUser: isNew,
        user: user,
      );

  // ── OAuth (mock) ─────────────────────────────────────────────────────────
  @override
  Future<AuthTokens?> signInWithGoogle() async {
    final user = await _persist(_mint(email: 'reader@gmail.com', name: 'Reader'));
    return _tokens(user);
  }

  @override
  Future<AuthTokens?> signInWithApple() async {
    final user = await _persist(_mint(email: 'reader@icloud.com', name: 'Reader'));
    return _tokens(user);
  }

  // ── Email OTP (mock — any 6-digit code is accepted) ─────────────────────
  @override
  Future<int> emailSignIn(String email) async {
    _pendingEmail = email;
    return _noCooldown;
  }

  @override
  Future<int> emailResendOtp(String email) async {
    _pendingEmail = email;
    return _noCooldown;
  }

  @override
  Future<AuthTokens?> emailVerifyOtp(String email, String code) async {
    final target = email.isNotEmpty ? email : (_pendingEmail ?? 'reader@pave.app');
    final user = await _persist(_mint(email: target));
    return _tokens(user, isNew: true);
  }

  // ── Phone OTP (mock) ─────────────────────────────────────────────────────
  @override
  Future<int> phoneAdd(String phoneNumber) async {
    _pendingPhone = phoneNumber;
    return _noCooldown;
  }

  @override
  Future<int> phoneResendOtp(String phoneNumber) async {
    _pendingPhone = phoneNumber;
    return _noCooldown;
  }

  @override
  Future<void> phoneVerifyOtp(String phoneNumber, String code) async {
    final existing = _read();
    if (existing != null) {
      await _persist(_mint(
        email: existing.email,
        name: existing.name,
        phone: phoneNumber.isNotEmpty ? phoneNumber : _pendingPhone,
      ));
    }
  }

  // ── Email/password + secret (mock) ───────────────────────────────────────
  @override
  Future<bool> login(String email, String password) async {
    await _persist(_mint(email: email));
    return true;
  }

  @override
  Future<AuthTokens?> secretSignIn({
    required String email,
    required String phoneNumber,
    String? password,
  }) async {
    final user = await _persist(_mint(email: email, phone: phoneNumber));
    return _tokens(user);
  }

  // ── Session state ─────────────────────────────────────────────────────────
  @override
  bool get isLoggedIn => _read() != null;

  @override
  Future<bool> checkIsLoggedIn() async => _read() != null;

  @override
  Future<CachedUser?> getCurrentUser() async => _read();

  @override
  Future<void> logout() async {
    _pendingEmail = null;
    _pendingPhone = null;
    await _storage.removeData(_userKey);
  }

  // ── Tokens (no-ops — there's no server to authorize against) ─────────────
  @override
  Future<bool> refreshToken() async => isLoggedIn;

  @override
  Future<AuthTokens?> getTokens() async {
    final user = _read();
    return user == null ? null : _tokens(user);
  }

  @override
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {}

  @override
  Future<void> clearTokens() async {}
}
