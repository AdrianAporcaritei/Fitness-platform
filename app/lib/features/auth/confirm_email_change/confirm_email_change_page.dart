import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/generated/export.dart';
import '../../../core/auth/auth_controller.dart';
import '../../../core/errors/api_error.dart';
import '../../../core/errors/error_messages.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/routing/router.dart';
import '../../../core/widgets/auth_scaffold.dart';
import '../../../core/widgets/form_error_banner.dart';
import '../../../core/widgets/link_problem_view.dart';

enum _Phase { confirming, confirmed, invalid, refused, failed }

/// Confirms an email change from the link
/// `/confirm-email-change?token=...`, signed in or not. The token is single
/// use, so the request is started once per page instance (in [initState]);
/// only a failure that did not consume the token can be retried.
class ConfirmEmailChangePage extends ConsumerStatefulWidget {
  const ConfirmEmailChangePage({super.key, required this.token});

  final String? token;

  @override
  ConsumerState<ConfirmEmailChangePage> createState() =>
      _ConfirmEmailChangePageState();
}

class _ConfirmEmailChangePageState
    extends ConsumerState<ConfirmEmailChangePage> {
  _Phase _phase = _Phase.confirming;
  ApiError? _error;

  @override
  void initState() {
    super.initState();
    final token = widget.token;
    if (token == null || token.isEmpty) {
      _phase = _Phase.invalid;
    } else {
      _confirm(token);
    }
  }

  Future<void> _confirm(String token) async {
    setState(() {
      _phase = _Phase.confirming;
      _error = null;
    });
    var result = _Phase.confirmed;
    ApiError? error;
    try {
      await apiCall(
        () => ref
            .read(apiProvider)
            .openapi
            .confirmEmailChange(body: ConfirmEmailChangeRequest(token: token)),
      );
    } on ApiError catch (e) {
      error = e;
      result = switch (e.code) {
        'INVALID_TOKEN' => _Phase.invalid,
        'EMAIL_TAKEN' || 'ACCOUNT_SUSPENDED' => _Phase.refused,
        _ => _Phase.failed,
      };
    } catch (_) {
      result = _Phase.failed;
      error = const ApiError(code: 'INTERNAL_ERROR');
    }
    // The server revoked every session of the changed account: find out
    // whether this one is among them.
    if (result == _Phase.confirmed && mounted) {
      await ref.read(authControllerProvider.notifier).recheckSession();
    }
    if (!mounted) return;
    setState(() {
      _phase = result;
      _error = error;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final signedIn = ref.watch(authControllerProvider) is SignedIn;

    Widget result(IconData icon, String title, String text) => LinkProblemView(
      icon: icon,
      title: title,
      text: text,
      actionLabel: signedIn ? l.goHome : l.goToLogin,
      onAction: () => context.go(signedIn ? Routes.home : Routes.login),
    );

    switch (_phase) {
      case _Phase.confirming:
        return AuthScaffold(
          title: l.confirmingNewEmail,
          child: const Center(child: CircularProgressIndicator()),
        );
      case _Phase.confirmed:
        return result(
          Icons.check_circle_outline,
          l.emailChangedTitle,
          // Still signed in: the changed account is another one.
          signedIn ? l.emailChangedOtherAccountText : l.emailChangedText,
        );
      case _Phase.invalid:
        return result(
          Icons.link_off,
          l.linkVerifyInvalidTitle,
          l.emailChangeLinkInvalidText,
        );
      case _Phase.refused:
        return result(
          Icons.error_outline,
          l.emailChangeFailedTitle,
          errorMessage(l, _error!),
        );
      case _Phase.failed:
        return AuthScaffold(
          title: l.emailChangeFailedTitle,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FormErrorBanner(errorMessage(l, _error!)),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () => _confirm(widget.token!),
                child: Text(
                  l.retry,
                  style: Theme.of(context).textTheme.labelLarge,
                ),
              ),
            ],
          ),
        );
    }
  }
}
