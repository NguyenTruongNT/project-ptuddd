import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../app/app_routes.dart';
import '../../../core/auth/auth_repository.dart';
import '../../../core/auth/auth_session_providers.dart';
import '../../../design_system/widgets/feature_scaffold.dart';
import '../../../design_system/widgets/study_feedback.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/auth_validation.dart';
import 'auth_error_message.dart';
import 'password_requirements.dart';

class ChangePasswordPage extends ConsumerStatefulWidget {
  const ChangePasswordPage({super.key});
  @override
  ConsumerState<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends ConsumerState<ChangePasswordPage> {
  final _form = GlobalKey<FormState>();
  final _scroll = ScrollController();
  final _current = TextEditingController(),
      _next = TextEditingController(),
      _repeat = TextEditingController();
  final _focus = FocusNode();
  final _hidden = [true, true, true];
  String? _actor;
  bool _busy = false;
  bool _differentAccount = false;
  bool _requiresSignIn = false;
  Timer? _cooldown;
  String Function(AppLocalizations)? _error, _currentError, _nextError, _notice;
  PasswordChangeOutcome? _outcome;
  bool get _same =>
      mounted &&
      (_actor?.isNotEmpty ?? false) &&
      ref.read(sessionBoundaryProvider) == _actor;

  @override
  void initState() {
    super.initState();
    final actor = ref.read(sessionBoundaryProvider);
    _actor = actor.isEmpty ? null : actor;
  }

  void _clear() {
    _current.clear();
    _next.clear();
    _repeat.clear();
  }

  @override
  void dispose() {
    // Mật khẩu không có bản nháp và không sống qua lần mở màn hình kế tiếp.
    _cooldown?.cancel();
    _current.dispose();
    _next.dispose();
    _repeat.dispose();
    _focus.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _submit({bool finishOnly = false}) async {
    if (_busy || !_same) return;
    if (!finishOnly && !(_form.currentState?.validate() ?? false)) {
      if (_scroll.hasClients) {
        await _scroll.animateTo(
          0,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
      return;
    }
    final repo = ref.read(authRepositoryProvider);
    if (repo == null) return;
    final t = AppLocalizations.of(context)!;
    final feedback = StudyFeedbackHost.of(context);
    final router = GoRouter.of(context);
    final container = ProviderScope.containerOf(context, listen: false);
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _error = null;
      _currentError = null;
      _nextError = null;
    });
    try {
      final outcome = finishOnly
          ? await repo.finishPasswordChangeSignOut().then(
              (_) => PasswordChangeOutcome.signedOut,
            )
          : await repo.changePassword(
              currentPassword: _current.text,
              newPassword: _next.text,
            );
      if (_differentAccount) return;
      // Logout có thể hủy màn này trước khi Future trả về; feedback thuộc app.
      if (outcome == PasswordChangeOutcome.signedOut) {
        final viewer = container
            .read(authSnapshotProvider)
            .asData
            ?.value
            .identity;
        if (viewer != null && viewer.id != _actor) return;
        feedback?.show(
          _outcome == PasswordChangeOutcome.unknown
              ? t.authPasswordChangeUnknown
              : t.authPasswordUpdated,
        );
        // Router còn sống sau khi auth guard đã hủy màn này; bỏ returnTo cũ
        // để lần đăng nhập kế tiếp không tự mở lại form vừa hoàn tất.
        router.go(
          AppRoutes.signIn,
          extra: _outcome == PasswordChangeOutcome.unknown
              ? null
              : 'password-updated',
        );
      } else if (_same) {
        setState(() => _outcome = outcome);
      }
    } catch (e) {
      if (!_same) return;
      setState(() {
        final code = e is AuthException ? e.code : null;
        if (e is AuthSessionMissingException ||
            {
              'session_not_found',
              'session_expired',
              'refresh_token_not_found',
              'bad_jwt',
            }.contains(code)) {
          _requiresSignIn = true;
          _error = (t) => t.authPasswordChangeSessionExpired;
        } else if (code == 'current_password_mismatch' ||
            code == 'current_password_invalid' ||
            code == 'current_password_required') {
          _currentError = (t) => t.authCurrentPasswordWrong;
        } else if (code == 'same_password') {
          _nextError = (t) => t.authPasswordDifferent;
        } else if (code == 'weak_password') {
          _nextError = (t) => t.authWeakPassword;
        } else if (code == 'reauthentication_needed' ||
            code == 'reauthentication_not_valid') {
          _error = (t) => t.authReauthenticationRequired;
        } else {
          _error = (t) => authErrorMessage(e, t);
        }
      });
      if (_scroll.hasClients) {
        await _scroll.animateTo(
          0,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
    } finally {
      if (mounted) {
        _clear();
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _recover(String email) async {
    if (_busy || !_same || (_cooldown?.isActive ?? false)) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      // Gửi cho chính email phiên hiện tại; không đi vào route Auth bị guard đẩy về Home.
      await ref
          .read(authRepositoryProvider)!
          .requestPasswordReset(email)
          .timeout(const Duration(seconds: 20));
      if (_same) {
        setState(() => _notice = (t) => t.authResetSent);
        _cooldown = Timer(const Duration(minutes: 1), () {
          if (mounted) setState(() {});
        });
      }
    } catch (e) {
      if (_same) setState(() => _error = (t) => authErrorMessage(e, t));
    } finally {
      if (mounted) {
        _clear();
        setState(() => _busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final identity = ref.watch(authSnapshotProvider).asData?.value.identity;
    _actor ??= identity?.id;
    _outcome ??= ref.read(authRepositoryProvider)?.pendingPasswordChange;
    ref.listen(sessionBoundaryProvider, (_, next) {
      if (_actor != null && next != _actor) {
        if (next.isNotEmpty) _differentAccount = true;
        _clear();
      }
    });
    final validActor =
        !_requiresSignIn &&
        identity?.id == _actor &&
        (_actor?.isNotEmpty ?? false);
    final passwordAccount = validActor && identity!.supportsPasswordChange;
    final blocked = _busy || _outcome != null;
    return FeatureScaffold(
      title: t.authChangePasswordTitle,
      fallbackLocation: AppRoutes.profile,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Form(
            key: _form,
            child: ListView(
              controller: _scroll,
              padding: const EdgeInsets.all(20),
              children: [
                Text(
                  identity?.email ?? '',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                Text(t.authChangePasswordHint),
                const SizedBox(height: 24),
                if (!validActor) ...[
                  Text(t.authPasswordChangeSessionExpired),
                  TextButton(
                    onPressed: _busy
                        ? null
                        : () async {
                            // SignOut local xóa phiên SDK trước khi mạng trả về.
                            try {
                              if (_same) {
                                await ref
                                    .read(authRepositoryProvider)
                                    ?.signOut();
                              }
                            } catch (_) {}
                            if (context.mounted && !_differentAccount) {
                              context.go(AppRoutes.signIn);
                            }
                          },
                    child: Text(t.authSignIn),
                  ),
                ] else if (!passwordAccount)
                  Text(t.authPasswordProviderOnly)
                else ...[
                  for (var i = 0; i < 3; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: TextFormField(
                        key: ValueKey('change-password-$i'),
                        controller: [_current, _next, _repeat][i],
                        focusNode: i == 1 ? _focus : null,
                        enabled: !blocked,
                        obscureText: _hidden[i],
                        autocorrect: false,
                        enableSuggestions: false,
                        autofillHints: [
                          i == 0
                              ? AutofillHints.password
                              : AutofillHints.newPassword,
                        ],
                        textInputAction: i == 2
                            ? TextInputAction.done
                            : TextInputAction.next,
                        decoration: InputDecoration(
                          labelText: [
                            t.authCurrentPassword,
                            t.authNewPassword,
                            t.authRepeatNewPassword,
                          ][i],
                          errorText: i == 0
                              ? _currentError?.call(t)
                              : i == 1
                              ? _nextError?.call(t)
                              : null,
                          suffixIcon: IconButton(
                            tooltip: _hidden[i]
                                ? t.authShowPassword
                                : t.authHidePassword,
                            onPressed: blocked
                                ? null
                                : () =>
                                      setState(() => _hidden[i] = !_hidden[i]),
                            icon: Icon(
                              _hidden[i]
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                            ),
                          ),
                        ),
                        onChanged: (_) {
                          if (_currentError != null || _nextError != null) {
                            setState(() {
                              _currentError = null;
                              _nextError = null;
                            });
                          }
                        },
                        validator: (v) {
                          if ((v ?? '').isEmpty) return t.authRequiredPassword;
                          if (i == 0) {
                            return null; // Không áp policy mới cho mật khẩu cũ.
                          }
                          if (i == 2) {
                            return v == _next.text
                                ? null
                                : t.authPasswordMismatch;
                          }
                          if (v == _current.text) {
                            return t.authPasswordDifferent;
                          }
                          final missing =
                              AuthValidation.missingPasswordRequirements(v!);
                          return missing.isEmpty
                              ? null
                              : t.authPasswordNeeds(
                                  missing
                                      .map(
                                        (r) => passwordRequirementLabel(r, t),
                                      )
                                      .join(', '),
                                );
                        },
                        onFieldSubmitted: i == 2 && !blocked
                            ? (_) => _submit()
                            : null,
                      ),
                    ),
                  PasswordRequirements(
                    password: _next,
                    focusNode: _focus,
                    showErrors: false,
                  ),
                  if (_notice != null)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Text(_notice!(t)),
                    ),
                  if (_error != null)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Text(
                        _error!(t),
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ),
                  if (_outcome != null) ...[
                    Text(
                      _outcome == PasswordChangeOutcome.unknown
                          ? t.authPasswordChangeUnknown
                          : t.authPasswordChangeSignOutPending,
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: _busy ? null : () => _submit(finishOnly: true),
                      child: Text(t.authFinishSignOut),
                    ),
                  ] else ...[
                    const SizedBox(height: 16),
                    FilledButton(
                      key: const ValueKey('change-password-submit'),
                      onPressed: _busy ? null : () => _submit(),
                      child: Text(t.authChangePasswordTitle),
                    ),
                    if (identity.email?.isNotEmpty ?? false)
                      TextButton(
                        onPressed: _busy || (_cooldown?.isActive ?? false)
                            ? null
                            : () => _recover(identity.email!),
                        child: Text(t.authPasswordRecoveryLink),
                      ),
                  ],
                  if (_busy) const LinearProgressIndicator(),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
