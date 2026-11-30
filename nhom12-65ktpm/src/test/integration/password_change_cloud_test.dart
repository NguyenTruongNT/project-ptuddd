import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';
import 'package:studyshare/core/auth/auth_repository.dart';
import 'package:studyshare/core/auth/auth_session_service.dart';

void main() {
  const enabled = bool.fromEnvironment('RUN_PASSWORD_CLOUD');
  const url = String.fromEnvironment('PASSWORD_TEST_URL');
  const publicKey = String.fromEnvironment('PASSWORD_TEST_PUBLIC_KEY');
  test(
    'Cloud thật: mật khẩu hiện tại, đổi mật khẩu, thu hồi phiên và recovery',
    () async {
      // Chỉ QA trên project development đã được nhóm trưởng cho phép.
      expect(url, 'https://dacrjfgleursgtnzeoix.supabase.co');
      expect(publicKey.isNotEmpty, isTrue);
      final adminKey = Platform.environment['PASSWORD_TEST_ADMIN_KEY'];
      expect(adminKey?.isNotEmpty, isTrue);
      SupabaseClient client(String key) => SupabaseClient(
        url,
        key,
        authOptions: const AuthClientOptions(autoRefreshToken: false),
      );
      final admin = client(adminKey!);
      final first = client(publicKey), other = client(publicKey);
      final auth = AuthSessionService(first);
      final recoveryEvent = Completer<void>();
      final subscription = auth.watchSession().listen((snapshot) {
        if (snapshot.recovering && !recoveryEvent.isCompleted) {
          recoveryEvent.complete();
        }
      });
      final suffix = const Uuid().v4();
      final email = 'password-sync-$suffix@example.test';
      final password = 'Cloud-$suffix!Aa1';
      final next = '${password}Next';
      final recovered = '${password}Recovered';
      String? userId;
      final manifest = File('.dart_tool/password-sync-$suffix.json');
      addTearDown(() async {
        try {
          if (userId != null) {
            // Không xóa theo tiền tố hoặc đụng đến tài khoản demo/nhóm.
            final account = await admin.auth.admin.getUserById(userId);
            if (account.user?.email != email) {
              throw StateError('Sai phạm vi tài khoản QA cần dọn.');
            }
            await admin.auth.admin.deleteUser(userId!);
          }
          if (await manifest.exists()) await manifest.delete();
        } finally {
          await subscription.cancel();
          await first.dispose();
          await other.dispose();
          await admin.dispose();
        }
      });
      // Tài khoản QA đã xác minh, không gửi thư tới người dùng thật.
      final created = await admin.auth.admin.createUser(
        AdminUserAttributes(
          email: email,
          password: password,
          emailConfirm: true,
        ),
      );
      userId = created.user!.id;
      await manifest.writeAsString(
        jsonEncode({'userId': userId, 'email': email}),
      );
      await first.auth.signInWithPassword(email: email, password: password);
      await other.auth.signInWithPassword(email: email, password: password);
      for (final current in [null, 'WrongCurrent1!']) {
        await expectLater(
          first.auth.updateUser(
            UserAttributes(password: next, currentPassword: current),
          ),
          throwsA(
            isA<AuthException>().having(
              (e) => e.code,
              'code',
              current == null
                  ? 'current_password_required'
                  : anyOf(
                      'current_password_invalid',
                      'current_password_mismatch',
                    ),
            ),
          ),
        );
      }
      expect(
        await auth.changePassword(currentPassword: password, newPassword: next),
        PasswordChangeOutcome.signedOut,
      );
      expect(first.auth.currentSession == null, isTrue);
      await expectLater(
        other.auth.refreshSession(),
        throwsA(isA<AuthException>()),
      );
      await expectLater(
        other.auth.signInWithPassword(email: email, password: password),
        throwsA(
          isA<AuthException>().having(
            (e) => e.code,
            'code',
            'invalid_credentials',
          ),
        ),
      );
      expect(
        (await other.auth.signInWithPassword(
          email: email,
          password: next,
        )).user?.id,
        userId,
      );
      // Link do Auth cấp được xác minh qua SDK; không giả sự kiện recovery.
      // generateLink không gửi email. Token chỉ nằm trong bộ nhớ của test host.
      final link = await admin.auth.admin.generateLink(
        type: GenerateLinkType.recovery,
        email: email,
      );
      await first.auth.verifyOTP(
        type: OtpType.recovery,
        tokenHash: link.properties.hashedToken,
      );
      await recoveryEvent.future.timeout(const Duration(seconds: 10));
      await auth.completePasswordRecovery(recovered);
      expect(first.auth.currentSession == null, isTrue);
      await expectLater(
        other.auth.signInWithPassword(email: email, password: next),
        throwsA(isA<AuthException>()),
      );
      expect(
        (await other.auth.signInWithPassword(
          email: email,
          password: recovered,
        )).user?.id,
        userId,
      );
    },
    skip: !enabled,
    timeout: const Timeout(Duration(minutes: 3)),
  );
}
