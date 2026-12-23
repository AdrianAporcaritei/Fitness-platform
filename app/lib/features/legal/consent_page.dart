import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/generated/export.dart';
import '../../core/auth/auth_controller.dart';
import '../../core/errors/api_error.dart';
import '../../core/errors/error_messages.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/widgets/auth_scaffold.dart';
import '../../core/widgets/form_error_banner.dart';
import '../../core/widgets/primary_button.dart';
import '../client_profile/delete_account_dialog.dart';
import 'consent_fields.dart';

/// `/consent`: the only page of a signed-in user who has not accepted the
/// current texts. The router guard moves on once they are accepted.
class ConsentPage extends ConsumerStatefulWidget {
  const ConsentPage({super.key});

  @override
  ConsumerState<ConsentPage> createState() => _ConsentPageState();
}

class _ConsentPageState extends ConsumerState<ConsentPage> {
  ConsentChoice _choice = const ConsentChoice();
  ApiError? _error;
  bool _submitted = false;
  bool _loading = false;

  Future<void> _submit(bool forClient) async {
    setState(() {
      _submitted = true;
      _error = null;
    });
    if (_loading || !_choice.isComplete(forClient: forClient)) return;
    setState(() => _loading = true);
    ApiError? error;
    try {
      await ref
          .read(authControllerProvider.notifier)
          .acceptConsents(_choice.toRequest());
    } on ApiError catch (e) {
      error = e;
    } catch (_) {
      error = const ApiError(code: 'UNKNOWN');
    }
    if (!mounted) return;
    setState(() {
      _loading = false;
      _error = error;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final auth = ref.watch(authControllerProvider);
    if (auth is! SignedIn) return const Scaffold();
    final forClient = auth.user.role == UserResponseRole.client;
    final error = _error;
    return AuthScaffold(
      title: l.consentTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (error != null) ...[
            FormErrorBanner(errorMessage(l, error)),
            const SizedBox(height: 16),
          ],
          Text(l.consentIntro),
          const SizedBox(height: 8),
          ConsentFields(
            forClient: forClient,
            value: _choice,
            showMissing: _submitted,
            onChanged: _loading ? null : (v) => setState(() => _choice = v),
          ),
          const SizedBox(height: 16),
          PrimaryButton(
            label: l.consentContinue,
            loading: _loading,
            onPressed: () => _submit(forClient),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => ref.read(authControllerProvider.notifier).logout(),
            child: Text(l.signOut),
          ),
          if (forClient)
            TextButton(
              onPressed: () => DeleteAccountDialog.show(context),
              child: Text(l.deleteAccountTitle),
            ),
        ],
      ),
    );
  }
}
