import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/auth/auth_controller.dart';
import '../../../core/errors/api_error.dart';
import '../../../core/errors/error_messages.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/routing/router.dart';
import '../../../core/validation/validators.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/auth_scaffold.dart';
import '../../../core/widgets/form_error_banner.dart';
import '../../../core/widgets/link_problem_view.dart';
import '../../../core/widgets/primary_button.dart';
import '../two_factor/code_step.dart';

/// Sets a new password from the link `/reset-password?token=...`. Success
/// signs the user in (replacing any current session); this page navigates
/// itself because the route is reachable while signed in, so the router guard
/// would not move the user. An account with two-factor login gets a second step
/// for the code; until then nothing is changed and the link stays usable. The
/// second request sends the password as first submitted: the fields can still be
/// edited while the first one runs, without being checked again.
class ResetPasswordPage extends ConsumerStatefulWidget {
  const ResetPasswordPage({super.key, required this.token});

  final String? token;

  @override
  ConsumerState<ResetPasswordPage> createState() => _ResetPasswordPageState();
}

class _ResetPasswordPageState extends ConsumerState<ResetPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  /// What the code step sends again; set only during that step.
  ({String token, String password})? _submitted;
  bool _loading = false;
  bool _invalid = false;
  ApiError? _error;
  String? _serverPasswordCode;

  @override
  void dispose() {
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final token = widget.token;
    if (_loading || token == null || token.isEmpty) return;
    setState(() {
      _error = null;
      _serverPasswordCode = null;
    });
    if (!_formKey.currentState!.validate()) return;
    final submitted = (token: token, password: _password.text);
    setState(() => _loading = true);
    ApiError? error;
    try {
      await ref
          .read(authControllerProvider.notifier)
          .confirmPasswordReset(submitted.token, submitted.password);
    } on ApiError catch (e) {
      error = e;
    } catch (_) {
      error = const ApiError(code: 'UNKNOWN');
    }
    if (!mounted) return;
    if (error == null) {
      context.go(Routes.home);
      return;
    }
    setState(() {
      _loading = false;
      if (error!.code == 'TWO_FACTOR_REQUIRED') {
        _submitted = submitted;
      } else {
        _showError(error);
      }
    });
  }

  /// Call inside `setState`.
  void _showError(ApiError error) {
    if (error.code == 'INVALID_TOKEN') {
      _invalid = true;
      return;
    }
    final fieldCode = error.fieldCode('newPassword');
    if (fieldCode != null) {
      _serverPasswordCode = fieldCode;
    } else {
      _error = error;
    }
  }

  /// Errors about the code itself are left to [CodeStep].
  Future<void> _submitCode(String code) async {
    final submitted = _submitted!;
    try {
      await ref
          .read(authControllerProvider.notifier)
          .confirmPasswordReset(
            submitted.token,
            submitted.password,
            code: code,
          );
    } on ApiError catch (e) {
      if (e.code != 'INVALID_TOKEN' &&
          e.code != 'ACCOUNT_SUSPENDED' &&
          e.fieldCode('newPassword') == null) {
        rethrow;
      }
      if (mounted) _backToForm(e);
      return;
    }
    if (mounted) context.go(Routes.home);
  }

  void _backToForm([ApiError? error]) {
    _password.clear();
    _confirm.clear();
    setState(() {
      _submitted = null;
      if (error != null) _showError(error);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final token = widget.token;
    if (_invalid || token == null || token.isEmpty) {
      return LinkProblemView(
        icon: Icons.link_off,
        title: l.linkResetInvalidTitle,
        text: errorMessage(l, const ApiError(code: 'INVALID_TOKEN')),
        actionLabel: l.linkResetAction,
        onAction: () => context.go(Routes.forgotPassword),
      );
    }

    final codeStep = _submitted != null;
    return AuthScaffold(
      title: codeStep ? l.twoFactorTitle : l.resetTitle,
      // Shared by both steps, so the browser is asked to save the password
      // only when the page closes.
      child: AutofillGroup(
        child: codeStep
            ? CodeStep(onSubmit: _submitCode, onBack: _backToForm)
            : _form(l),
      ),
    );
  }

  Widget _form(AppLocalizations l) {
    final error = _error;
    final code = _serverPasswordCode;
    final serverError = code == null ? null : fieldErrorMessage(l, code);

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (error != null) ...[
            FormErrorBanner(errorMessage(l, error)),
            const SizedBox(height: 16),
          ],
          AppTextField(
            label: l.newPasswordLabel,
            controller: _password,
            obscure: true,
            hint: l.passwordHint,
            textInputAction: TextInputAction.next,
            // Not newPassword: see SignupForm (iOS hides the keyboard).
            autofillHints: const [AutofillHints.password],
            errorText: serverError,
            validator: validateNewPassword,
          ),
          const SizedBox(height: 16),
          AppTextField(
            label: l.confirmPasswordLabel,
            controller: _confirm,
            obscure: true,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.password],
            validator: (v) => validatePasswordConfirmation(v, _password.text),
            onSubmitted: (_) => _submit(),
          ),
          const SizedBox(height: 24),
          PrimaryButton(
            label: l.resetButton,
            loading: _loading,
            onPressed: _submit,
          ),
        ],
      ),
    );
  }
}
