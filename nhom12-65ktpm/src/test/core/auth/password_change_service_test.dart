import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:studyshare/core/auth/auth_repository.dart';
import 'package:studyshare/core/auth/auth_session_service.dart';

class _Backend {
  _Backend() {
    client = SupabaseClient(
      'https://auth.example.test',
      'test-public-key',
      authOptions: const AuthClientOptions(autoRefreshToken: false),
      httpClient: MockClient((r) async {
        if (r.url.path.endsWith('/token')) {
          return _json({
            'access_token': 'test-token',
            'refresh_token': 'test-refresh',
            'token_type': 'bearer',
            'expires_in': 3600,
            'user': user,
          });
        }
        if (r.url.path.endsWith('/user') && r.method == 'PUT') {
          updates++;
          payload = jsonDecode(r.body) as Map;
          if (unknown) throw http.ClientException('Network interrupted');
          if (mismatch) {
            return _json({
              'error_code': 'current_password_mismatch',
              'msg': 'Invalid current password',
            }, 400);
          }
          return _json(user);
        }
        if (r.url.path.endsWith('/logout')) {
          logouts++;
          if (r.url.queryParameters['scope'] == 'global') scope = 'global';
          return logoutFails ? _json({'msg': 'Unavailable'}, 503) : _json({});
        }
        return _json(user);
      }),
    );
    service = AuthSessionService(client);
  }
  late SupabaseClient client;
  late AuthSessionService service;
  bool unknown = false,
      mismatch = false,
      logoutFails = false,
      oauthOnly = false;
  int updates = 0, logouts = 0;
  String? scope;
  Map? payload;
  Map<String, Object?> get user => {
    'id': 'a5100000-0000-4000-8000-000000000001',
    'aud': 'authenticated',
    'email': 'a@example.test',
    'app_metadata': {},
    'user_metadata': {},
    'created_at': '2026-11-29T00:00:00Z',
    'identities': [
      {
        'id': 'identity-1',
        'user_id': 'a5100000-0000-4000-8000-000000000001',
        'provider': oauthOnly ? 'google' : 'email',
        'identity_data': {},
      },
    ],
  };
  http.Response _json(Object body, [int status = 200]) => http.Response(
    jsonEncode(body),
    status,
    headers: {'content-type': 'application/json'},
  );
  Future<void> login() => client.auth
      .signInWithPassword(email: 'a@example.test', password: 'OldPass1!')
      .then((_) {});
}

void main() {
  late _Backend b;
  setUp(() {
    b = _Backend();
  });
  tearDown(() => b.client.dispose());

  test(
    'Gửi nguyên mật khẩu hiện tại và mới; logout explicit global sau ACK',
    () async {
      await b.login();
      expect(
        await b.service.changePassword(
          currentPassword: ' OldPass1! ',
          newPassword: ' NewPass2! ',
        ),
        PasswordChangeOutcome.signedOut,
      );
      expect(b.payload!['current_password'], ' OldPass1! ');
      expect(b.payload!['password'], ' NewPass2! ');
      expect(b.scope, 'global');
      expect(b.client.auth.currentSession, isNull);
    },
  );
  test('Mật khẩu cũ sai không gọi logout và không mất phiên', () async {
    await b.login();
    b.mismatch = true;
    await expectLater(
      b.service.changePassword(
        currentPassword: 'Wrong1!',
        newPassword: 'NewPass2!',
      ),
      throwsA(
        isA<AuthException>().having(
          (e) => e.code,
          'code',
          'current_password_mismatch',
        ),
      ),
    );
    expect(b.logouts, 0);
    expect(b.client.auth.currentUser, isNotNull);
  });
  test('ACK thành công, logout lỗi: lần thử tiếp không update lại', () async {
    await b.login();
    b.logoutFails = true;
    expect(
      await b.service.changePassword(
        currentPassword: 'OldPass1!',
        newPassword: 'NewPass2!',
      ),
      PasswordChangeOutcome.signOutPending,
    );
    expect(
      await b.service.changePassword(
        currentPassword: 'OldPass1!',
        newPassword: 'NewPass2!',
      ),
      PasswordChangeOutcome.signOutPending,
    );
    expect(b.updates, 1);
    b.logoutFails = false;
    await b.service.finishPasswordChangeSignOut();
    expect(b.updates, 1);
    expect(b.client.auth.currentSession, isNull);
  });
  test('Lỗi mạng giữ trạng thái chưa rõ; không tự gửi lại update', () async {
    await b.login();
    b.unknown = true;
    expect(
      await b.service.changePassword(
        currentPassword: 'OldPass1!',
        newPassword: 'NewPass2!',
      ),
      PasswordChangeOutcome.unknown,
    );
    expect(
      await b.service.changePassword(
        currentPassword: 'OldPass1!',
        newPassword: 'NewPass2!',
      ),
      PasswordChangeOutcome.unknown,
    );
    expect(b.updates, 1);
    await b.service.finishPasswordChangeSignOut();
    expect(b.updates, 1);
  });
  test(
    'Không phiên hoặc OAuth-only không được tạo mật khẩu bằng luồng đổi',
    () async {
      await expectLater(
        b.service.changePassword(
          currentPassword: 'OldPass1!',
          newPassword: 'NewPass2!',
        ),
        throwsA(isA<AuthSessionMissingException>()),
      );
      b.oauthOnly = true;
      await b.login();
      await expectLater(
        b.service.changePassword(
          currentPassword: 'OldPass1!',
          newPassword: 'NewPass2!',
        ),
        throwsA(
          isA<AuthException>().having(
            (e) => e.code,
            'code',
            'password_identity_required',
          ),
        ),
      );
      expect(b.updates, 0);
    },
  );
}
