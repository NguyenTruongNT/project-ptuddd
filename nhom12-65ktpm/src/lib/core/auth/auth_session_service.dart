import 'dart:convert';
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/supabase_settings.dart';
import 'auth_repository.dart';

/// Chỉ bao bọc thao tác đăng nhập cơ bản, dễ dùng từ các màn Auth sau này.
/// Server Supabase chịu trách nhiệm kiểm tra mật khẩu và phiên đăng nhập.
class AuthSessionService implements AuthRepository {
  AuthSessionService(
    this._client, {
    this._settings = SupabaseSettings.fromEnvironment,
    this._oauthSettingsClient,
    this._oauthLauncher,
  });

  final SupabaseClient _client;
  final SupabaseSettings _settings;
  final http.Client? _oauthSettingsClient;
  final Future<bool> Function(OAuthProvider, String)? _oauthLauncher;
  bool _recovering = false;
  PasswordChangeOutcome? _passwordChangePending;
  bool _changingPassword = false;
  String? _passwordChangeActor;
  @override
  PasswordChangeOutcome? get pendingPasswordChange =>
      _client.auth.currentUser?.id == _passwordChangeActor
      ? _passwordChangePending
      : null;
  static const callbackUrl = 'studyshare://auth/callback';

  /// Web quay về origin hiện tại; Android dùng deep link đã đăng ký.
  /// Không đưa query hoặc fragment chứa thông tin phiên vào redirect mới.
  static String callbackUrlForPlatform({bool isWeb = kIsWeb, Uri? baseUri}) =>
      isWeb ? (baseUri ?? Uri.base).resolve('/').toString() : callbackUrl;

  User? get currentUser => _client.auth.currentUser;

  @override
  Future<void> signIn({required String email, required String password}) async {
    await _client.auth.signInWithPassword(
      email: email.trim(),
      password: password,
    );
    // Đăng nhập lại đã xác minh kết quả bằng mật khẩu người dùng vừa cung cấp.
    _passwordChangePending = null;
    _passwordChangeActor = null;
  }

  @override
  Future<void> signInWithProvider(SocialAuthProvider provider) async {
    // Check the public provider status before opening a browser. A disabled
    // provider must not navigate the user to a raw Auth error page.
    final url = Uri.parse('${_settings.url}/auth/v1/settings');
    final headers = {'apikey': _settings.publishableKey};
    final response =
        await (_oauthSettingsClient?.get(url, headers: headers) ??
                http.get(url, headers: headers))
            .timeout(const Duration(seconds: 10));
    if (response.statusCode != 200) throw const SocialAuthUnavailable();
    final settings = jsonDecode(response.body) as Map<String, dynamic>;
    final external = settings['external'] as Map<String, dynamic>?;
    if (external?[provider.name] != true) throw const SocialAuthUnavailable();
    final oauthProvider = switch (provider) {
      SocialAuthProvider.google => OAuthProvider.google,
      SocialAuthProvider.github => OAuthProvider.github,
    };
    final redirect = callbackUrlForPlatform();
    final launched =
        await (_oauthLauncher?.call(oauthProvider, redirect) ??
            _client.auth.signInWithOAuth(oauthProvider, redirectTo: redirect));
    if (!launched) throw const SocialAuthUnavailable();
    // Opening the provider is not authentication. watchSession receives the
    // verified SDK callback and drives the router after sign-in succeeds.
  }

  Future<AuthResponse> signUp({
    required String email,
    required String password,
  }) {
    return _client.auth.signUp(
      email: email.trim(),
      password: password,
      emailRedirectTo: callbackUrlForPlatform(),
    );
  }

  @override
  Future<void> signOut() => _client.auth.signOut();

  AuthSnapshot _snapshot() {
    final session = _client.auth.currentSession;
    if (session == null || session.isExpired) {
      return const AuthSnapshot.signedOut();
    }
    final user = session.user;
    final metadata = user.userMetadata;
    final name =
        metadata?['display_name'] ??
        metadata?['full_name'] ??
        metadata?['name'] ??
        metadata?['user_name'];
    return AuthSnapshot.signedIn(
      AuthIdentity(
        id: user.id,
        email: user.email,
        displayName: name is String ? name : null,
        // OAuth-only chưa có danh tính email: không âm thầm tạo mật khẩu lần đầu.
        supportsPasswordChange:
            user.identities?.any((i) => i.provider == 'email') ?? false,
      ),
      recovering: _recovering,
    );
  }

  @override
  Stream<AuthSnapshot> watchSession() => Stream<AuthSnapshot>.multi((sink) {
    final subscription = _client.auth.onAuthStateChange.listen(
      (data) {
        if (data.event == AuthChangeEvent.signedIn) _recovering = false;
        if (data.event == AuthChangeEvent.passwordRecovery) _recovering = true;
        if (data.event == AuthChangeEvent.signedOut) _recovering = false;
        sink.add(_snapshot());
      },
      onError: (Object _, StackTrace _) {
        _recovering = false;
        sink.add(const AuthSnapshot.failure());
      },
    );
    sink.add(_snapshot());
    sink.onCancel = subscription.cancel;
  });

  @override
  Future<RegistrationOutcome> register({
    required String displayName,
    required String email,
    required String password,
  }) async {
    final result = await _client.auth.signUp(
      email: email.trim(),
      password: password,
      emailRedirectTo: callbackUrlForPlatform(),
      data: {'display_name': displayName.trim()},
    );
    return RegistrationOutcome(needsEmailConfirmation: result.session == null);
  }

  @override
  Future<void> requestPasswordReset(String email) =>
      _client.auth.resetPasswordForEmail(
        email.trim(),
        redirectTo: callbackUrlForPlatform(),
      );

  @override
  Future<void> resendConfirmation(String email) async {
    await _client.auth.resend(
      type: OtpType.signup,
      email: email.trim(),
      emailRedirectTo: callbackUrlForPlatform(),
    );
  }

  @override
  Future<void> completePasswordRecovery(String password) async {
    // URL/query do client gửi không cấp quyền recovery; cần sự kiện SDK xác thực.
    if (!_recovering ||
        _client.auth.currentSession == null ||
        _client.auth.currentSession!.isExpired) {
      throw const RecoverySessionRequired();
    }
    await _client.auth.updateUser(UserAttributes(password: password));
    await _client.auth.signOut(scope: SignOutScope.global);
    _recovering = false;
  }

  @override
  Future<PasswordChangeOutcome> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final session = _client.auth.currentSession;
    if (session == null || session.isExpired || _recovering) {
      throw AuthSessionMissingException();
    }
    if (_passwordChangeActor != session.user.id) _passwordChangePending = null;
    if (_passwordChangePending != null) return _passwordChangePending!;
    if (_changingPassword) {
      throw const AuthException('Please wait', code: 'over_request_rate_limit');
    }
    if (!_snapshot().identity!.supportsPasswordChange) {
      throw const AuthException(
        'Password identity required',
        code: 'password_identity_required',
      );
    }
    if (currentPassword.isEmpty) {
      throw const AuthException(
        'Current password required',
        code: 'current_password_required',
      );
    }
    if (newPassword == currentPassword) {
      throw const AuthException(
        'Different password required',
        code: 'same_password',
      );
    }
    if (newPassword.isEmpty) {
      throw const AuthException('Password required', code: 'weak_password');
    }
    _changingPassword = true;
    _passwordChangeActor = session.user.id;
    try {
      // Server kiểm tra current_password nguyên tử với update. Cần bật cấu hình
      // require_current_password cả local/Cloud; không đăng nhập lại gây đổi actor.
      try {
        await _client.auth
            .updateUser(
              UserAttributes(
                password: newPassword,
                currentPassword: currentPassword,
              ),
            )
            .timeout(const Duration(seconds: 20));
      } on AuthException catch (e) {
        if ((int.tryParse(e.statusCode ?? '') ?? 0) < 500 &&
            e is! AuthRetryableFetchException) {
          rethrow;
        }
        _passwordChangePending = PasswordChangeOutcome.unknown;
        return PasswordChangeOutcome.unknown;
      } catch (_) {
        // Không có receipt Auth: timeout không có nghĩa mật khẩu chưa thay đổi.
        // Lần bấm tiếp chỉ được kết thúc phiên, không gửi lại mật khẩu.
        _passwordChangePending = PasswordChangeOutcome.unknown;
        return PasswordChangeOutcome.unknown;
      }
      _passwordChangePending = PasswordChangeOutcome.signOutPending;
      if (_client.auth.currentUser?.id != _passwordChangeActor) {
        throw AuthSessionMissingException();
      }
      try {
        await finishPasswordChangeSignOut();
        return PasswordChangeOutcome.signedOut;
      } catch (_) {
        return PasswordChangeOutcome.signOutPending;
      }
    } finally {
      _changingPassword = false;
    }
  }

  @override
  Future<void> finishPasswordChangeSignOut() async {
    if (_passwordChangeActor != null &&
        _client.auth.currentUser?.id != _passwordChangeActor) {
      throw AuthSessionMissingException();
    }
    final session = _client.auth.currentSession;
    if (session == null) throw AuthSessionMissingException();
    // SDK signOut xóa phiên local TRƯỚC khi gọi server. Gọi endpoint logout với
    // chính access token người dùng trước để còn thử lại nếu server/mạng lỗi.
    // admin.signOut ở đây không dùng service_role và không có quyền đổi người khác.
    await _client.auth.admin
        .signOut(session.accessToken, scope: SignOutScope.global)
        .timeout(const Duration(seconds: 20));
    if (_client.auth.currentUser?.id == session.user.id) {
      try {
        await _client.auth
            .signOut(scope: SignOutScope.local)
            .timeout(const Duration(seconds: 20));
      } catch (_) {
        // Global đã ACK; local đã bị SDK xóa. Không báo đổi mật khẩu thất bại.
        if (_client.auth.currentSession != null) rethrow;
      }
    } else if (_client.auth.currentUser != null) {
      // Global vừa kết thúc phiên A; không điều hướng/logout phiên B mới mở.
      throw AuthSessionMissingException();
    }
    _passwordChangePending = null;
    _recovering = false;
  }
}
