import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/app_routes.dart';
import '../../../app/auth_redirect.dart';
import '../../../core/auth/auth_session_providers.dart';
import '../../../design_system/widgets/study_confirm.dart';
import '../../../design_system/widgets/study_feedback.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/auth_validation.dart';
import 'auth_error_message.dart';
import 'auth_page_layout.dart';
import 'auth_oauth_buttons.dart';
import 'password_requirements.dart';

enum AuthFlow { signIn, signUp, forgotPassword, checkEmail, resetPassword }

class AuthFormPage extends ConsumerStatefulWidget {
  const AuthFormPage({
    super.key,
    required this.flow,
    this.returnTo,
    this.email,
    this.notice,
  });
  final AuthFlow flow;
  final String? returnTo;
  final String? email;
  final String? notice;
  @override
  ConsumerState<AuthFormPage> createState() => _AuthFormPageState();
}

class _AuthFormPageState extends ConsumerState<AuthFormPage> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _name = TextEditingController();
  final _password = TextEditingController();
  final _confirmation = TextEditingController();
  final _passwordFocus = FocusNode();
  bool _busy = false;
  bool _obscure = true;
  bool _obscureConfirmation = true;
  bool _validationAttempted = false;
  String Function(AppLocalizations)? _error;
  String Function(AppLocalizations)? _emailError;
  String Function(AppLocalizations)? _passwordError;
  String Function(AppLocalizations)? _message;
  Timer? _cooldown;

  @override
  void initState() {
    super.initState();
    _email.text = widget.email ?? '';
  }

  @override
  void dispose() {
    _cooldown?.cancel();
    _email.dispose();
    _name.dispose();
    _password.dispose();
    _confirmation.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  String _location(String path) => Uri(
    path: path,
    queryParameters: widget.returnTo == null
        ? null
        : {'from': safeAuthDestination(widget.returnTo)},
  ).toString();

  void _backToSignIn() {
    if (_busy) return;
    final router = GoRouter.maybeOf(context);
    if (router == null) return;
    if (widget.flow == AuthFlow.forgotPassword && router.canPop()) {
      router.pop();
    } else {
      router.go(_location(AppRoutes.signIn));
    }
  }

  Future<void> _submit() async {
    if (_busy) return;
    setState(() {
      _validationAttempted = true;
      _emailError = null;
      _passwordError = null;
    });
    final form = _form.currentState;
    if (form == null) return;
    final invalid = form.validateGranularly();
    if (invalid.isNotEmpty) {
      final first = invalid.first;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && first.mounted) {
          Scrollable.ensureVisible(
            first.context,
            alignment: .2,
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 200),
          );
        }
      });
      return;
    }
    final repository = ref.read(authRepositoryProvider);
    if (repository == null) return;
    final text = AppLocalizations.of(context)!;
    final feedback = StudyFeedbackHost.of(context);
    var submitted = false;
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _error = null;
      _emailError = null;
      _passwordError = null;
      _message = null;
    });
    try {
      if (widget.flow == AuthFlow.signUp ||
          widget.flow == AuthFlow.resetPassword) {
        final creating = widget.flow == AuthFlow.signUp;
        final confirmed = await showStudyConfirm(
          context,
          title: creating ? text.authCreateConfirm : text.authPasswordConfirm,
          message: creating
              ? text.authCreateConfirmBody(
                  _name.text.trim(),
                  _email.text.trim(),
                )
              : text.authPasswordConfirmBody,
          confirmLabel: creating ? text.authSignUp : text.authUpdatePassword,
          icon: creating ? Icons.person_add_outlined : Icons.lock_reset,
        );
        if (!confirmed || !mounted) return;
      }
      submitted = true;
      switch (widget.flow) {
        case AuthFlow.signIn:
          await repository.signIn(
            email: _email.text.trim(),
            password: _password.text,
          );
          feedback?.show(text.authSignedIn);
          if (mounted) context.go(safeAuthDestination(widget.returnTo));
        case AuthFlow.signUp:
          final outcome = await repository.register(
            displayName: _name.text.trim(),
            email: _email.text.trim(),
            password: _password.text,
          );
          feedback?.show(text.authCreated);
          if (!mounted) return;
          if (outcome.needsEmailConfirmation) {
            context.go(
              _location(AppRoutes.checkEmail),
              extra: _email.text.trim(),
            );
          } else {
            context.go(safeAuthDestination(widget.returnTo));
          }
        case AuthFlow.forgotPassword:
          await repository.requestPasswordReset(_email.text.trim());
          if (mounted) {
            setState(() => _message = (t) => t.authResetSent);
            feedback?.show(text.authResetSent);
            _startCooldown();
          }
        case AuthFlow.checkEmail:
          await repository.resendConfirmation(_email.text.trim());
          if (mounted) {
            setState(() => _message = (t) => t.authConfirmationSent);
            feedback?.show(text.authConfirmationSent);
            _startCooldown();
          }
        case AuthFlow.resetPassword:
          await repository.completePasswordRecovery(_password.text);
          feedback?.show(text.authPasswordUpdated);
          if (mounted) context.go(AppRoutes.signIn, extra: 'password-updated');
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          String message(AppLocalizations t) => authErrorMessage(error, t);
          switch (authErrorTarget(error)) {
            case AuthErrorTarget.email:
              _emailError = message;
            case AuthErrorTarget.password:
              _passwordError = message;
            case null:
              _error = message;
          }
        });
      }
    } finally {
      // Giữ email khi lỗi; không giữ plaintext password sau submit.
      if (mounted) {
        if (submitted) {
          _password.clear();
          _confirmation.clear();
        }
        setState(() => _busy = false);
      }
    }
  }

  void _startCooldown() {
    _cooldown?.cancel();
    _cooldown = Timer(const Duration(minutes: 1), () {
      if (mounted) setState(() {});
    });
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    final snapshot = ref.watch(authSnapshotProvider).asData?.value;
    final configured = ref.watch(authRepositoryProvider) != null;
    final signUp = widget.flow == AuthFlow.signUp;
    final reset = widget.flow == AuthFlow.resetPassword;
    final hasPassword = signUp || reset || widget.flow == AuthFlow.signIn;
    final title = switch (widget.flow) {
      AuthFlow.signIn => text.authSignIn,
      AuthFlow.signUp => text.authSignUp,
      AuthFlow.forgotPassword => text.authResetTitle,
      AuthFlow.checkEmail => text.authCheckEmail,
      AuthFlow.resetPassword => text.authUpdateTitle,
    };
    final button = switch (widget.flow) {
      AuthFlow.signIn => text.authSignIn,
      AuthFlow.signUp => text.authSignUp,
      AuthFlow.forgotPassword => text.authSendReset,
      AuthFlow.checkEmail => text.authResend,
      AuthFlow.resetPassword => text.authUpdatePassword,
    };
    final page = AuthPageLayout(
      showMobileMessage: widget.flow == AuthFlow.signIn || signUp,
      title: title,
      subtitle: switch (widget.flow) {
        AuthFlow.signIn => text.authContinueSharing,
        AuthFlow.signUp => text.authSignUpSubtitle,
        AuthFlow.forgotPassword => text.authResetSubtitle,
        AuthFlow.checkEmail => text.authCheckEmailHint,
        AuthFlow.resetPassword => text.authNewPasswordSubtitle,
      },
      formKey: _form,
      onBack: widget.flow == AuthFlow.signIn || _busy ? null : _backToSignIn,
      children: [
        if (!configured) ...[
          AuthMessage(
            snapshot?.failed == true
                ? text.authInitializationError
                : text.authNotConfigured,
          ),
        ],
        if (widget.notice == 'password-updated')
          AuthMessage(text.authPasswordUpdated),
        if (configured && snapshot?.failed == true)
          AuthMessage(text.authGenericError, error: true),
        if (signUp) ...[
          TextFormField(
            key: const ValueKey('auth-name'),
            controller: _name,
            enabled: !_busy,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.name],
            decoration: InputDecoration(
              labelText: text.authDisplayName,
              prefixIcon: const Icon(Icons.person_outline),
            ),
            validator: (v) =>
                AuthValidation.validName(v ?? '') ? null : text.authInvalidName,
          ),
          const SizedBox(height: 16),
        ],
        if (!reset) ...[
          TextFormField(
            key: const ValueKey('auth-email'),
            controller: _email,
            enabled: !_busy,
            keyboardType: TextInputType.emailAddress,
            textInputAction: hasPassword
                ? TextInputAction.next
                : TextInputAction.done,
            autocorrect: false,
            autofillHints: const [AutofillHints.email],
            decoration: InputDecoration(
              labelText: text.authEmail,
              prefixIcon: const Icon(Icons.mail_outline),
              errorMaxLines: 4,
            ),
            onChanged: (_) {
              if (_emailError != null || _passwordError != null) {
                setState(() {
                  _emailError = null;
                  _passwordError = null;
                });
              }
            },
            autovalidateMode: _validationAttempted
                ? AutovalidateMode.onUserInteraction
                : AutovalidateMode.disabled,
            onFieldSubmitted: (_) {
              if (!hasPassword) _submit();
            },
            validator: (v) =>
                _emailError?.call(text) ??
                (AuthValidation.validEmail(v ?? '')
                    ? null
                    : text.authInvalidEmail),
          ),
          const SizedBox(height: 16),
        ],
        if (hasPassword) ...[
          TextFormField(
            key: const ValueKey('auth-password'),
            controller: _password,
            focusNode: _passwordFocus,
            enabled: !_busy,
            obscureText: _obscure,
            textInputAction: signUp || reset
                ? TextInputAction.next
                : TextInputAction.done,
            autocorrect: false,
            enableSuggestions: false,
            autofillHints: [
              signUp || reset
                  ? AutofillHints.newPassword
                  : AutofillHints.password,
            ],
            decoration: InputDecoration(
              labelText: text.authPassword,
              prefixIcon: const Icon(Icons.lock_outline),
              errorMaxLines: 6,
              suffixIcon: IconButton(
                tooltip: _obscure
                    ? text.authShowPassword
                    : text.authHidePassword,
                onPressed: _busy
                    ? null
                    : () => setState(() => _obscure = !_obscure),
                icon: Icon(
                  _obscure
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
              ),
            ),
            onChanged: (_) {
              if (_passwordError != null) {
                setState(() => _passwordError = null);
              }
            },
            autovalidateMode: _validationAttempted
                ? AutovalidateMode.onUserInteraction
                : AutovalidateMode.disabled,
            validator: (v) {
              if (_passwordError != null) return _passwordError?.call(text);
              if ((v ?? '').isEmpty) return text.authRequiredPassword;
              if (!signUp && !reset) return null;
              final missing = AuthValidation.missingPasswordRequirements(v!);
              return missing.isEmpty
                  ? null
                  : text.authPasswordNeeds(
                      missing
                          .map((rule) => passwordRequirementLabel(rule, text))
                          .join(', '),
                    );
            },
            onFieldSubmitted: (_) {
              if (!signUp && !reset) _submit();
            },
          ),
          if (widget.flow == AuthFlow.signIn)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: _busy
                    ? null
                    : () => context.push(_location(AppRoutes.forgotPassword)),
                child: Text(text.authForgot),
              ),
            )
          else
            const SizedBox(height: 16),
        ],
        if (signUp || reset) ...[
          PasswordRequirements(
            password: _password,
            focusNode: _passwordFocus,
            showErrors: _validationAttempted,
          ),
          TextFormField(
            key: const ValueKey('auth-confirmation'),
            controller: _confirmation,
            enabled: !_busy,
            obscureText: _obscureConfirmation,
            textInputAction: TextInputAction.done,
            autocorrect: false,
            enableSuggestions: false,
            autofillHints: const [AutofillHints.newPassword],
            decoration: InputDecoration(
              labelText: text.authConfirmPassword,
              prefixIcon: const Icon(Icons.lock_outline),
              suffixIcon: ListenableBuilder(
                listenable: Listenable.merge([_password, _confirmation]),
                builder: (context, _) => Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (_confirmation.text.isNotEmpty &&
                        _confirmation.text == _password.text)
                      Semantics(
                        label: text.authPasswordsMatch,
                        child: Icon(
                          Icons.check_circle_rounded,
                          key: const ValueKey('auth-passwords-match'),
                          color: Theme.of(context).colorScheme.primary,
                          size: 20,
                        ),
                      ),
                    IconButton(
                      tooltip: _obscureConfirmation
                          ? text.authShowPassword
                          : text.authHidePassword,
                      onPressed: _busy
                          ? null
                          : () => setState(
                              () =>
                                  _obscureConfirmation = !_obscureConfirmation,
                            ),
                      icon: Icon(
                        _obscureConfirmation
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            validator: (v) =>
                v == _password.text ? null : text.authPasswordMismatch,
            onFieldSubmitted: (_) => _submit(),
          ),
          const SizedBox(height: 16),
        ],
        if (_error != null) AuthMessage(_error!(text), error: true),
        if (_message != null) AuthMessage(_message!(text)),
        if (_cooldown?.isActive ?? false)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(text.authCooldown),
          ),
        FilledButton(
          key: const ValueKey('auth-submit'),
          onPressed: !_busy && configured && !(_cooldown?.isActive ?? false)
              ? _submit
              : null,
          child: _busy
              ? SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Theme.of(context).colorScheme.onPrimary,
                  ),
                )
              : widget.flow == AuthFlow.signIn
              ? Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(child: Text(button, textAlign: TextAlign.center)),
                    const SizedBox(width: 10),
                    const Icon(Icons.arrow_forward_rounded, size: 20),
                  ],
                )
              : Text(button),
        ),
        const SizedBox(height: 12),
        if (widget.flow == AuthFlow.signIn) ...[
          const SizedBox(height: 8),
          Wrap(
            key: const ValueKey('auth-join-prompt'),
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(text.authJoinPrompt),
              TextButton(
                onPressed: _busy
                    ? null
                    : () => context.go(_location(AppRoutes.signUp)),
                child: Text(text.authSignUp),
              ),
            ],
          ),
          AuthOAuthButtons(
            onSelected: _busy
                ? null
                : (_) =>
                      StudyFeedbackHost.of(context)
                          ?.show(text.authSocialDeveloping),
          ),
          if (!configured && snapshot?.failed != true)
            TextButton(
              onPressed: () {
                ref.read(demoModeProvider.notifier).enable();
                context.go(AppRoutes.home);
              },
              child: Text(text.authDemo),
            ),
        ] else if (signUp)
          AuthOAuthButtons(
            onSelected: _busy
                ? null
                : (_) =>
                      StudyFeedbackHost.of(context)
                          ?.show(text.authSocialDeveloping),
          )
        else if (widget.flow != AuthFlow.forgotPassword)
          TextButton(
            onPressed: _busy ? null : _backToSignIn,
            child: Text(text.authBackToLogin),
          ),
      ],
    );
    // Deep link vào Quên mật khẩu có thể không có màn đăng nhập trong stack.
    // Back khi đó phải về đăng nhập, không đóng ứng dụng hoặc làm mất đích đến.
    return PopScope(
      canPop:
          widget.flow != AuthFlow.forgotPassword ||
          (!_busy && (GoRouter.maybeOf(context)?.canPop() ?? false)),
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && widget.flow == AuthFlow.forgotPassword) {
          _backToSignIn();
        }
      },
      child: page,
    );
  }
}
