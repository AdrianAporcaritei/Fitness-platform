import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/api/generated/export.dart';
import '../../core/auth/auth_controller.dart';
import '../../core/errors/api_error.dart';
import '../../core/errors/error_messages.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/routing/router.dart';
import '../../core/theme/tokens.dart';
import 'client_profile_repository.dart';
import 'profile_section.dart';
import 'section_card.dart';

/// A client's profile, health notes and goals. Each section loads and fails
/// on its own.
class ClientProfilePage extends ConsumerWidget {
  const ClientProfilePage({super.key, required this.clientId});

  final String clientId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final summary = ref.watch(clientSummaryProvider(clientId));
    final auth = ref.watch(authControllerProvider);
    final isCoach =
        auth is SignedIn && auth.user.role == UserResponseRole.coach;

    return LayoutBuilder(
      builder: (context, constraints) {
        final gutter = constraints.maxWidth < 600 ? 16.0 : 32.0;
        return ListView(
          padding: EdgeInsets.fromLTRB(gutter, 16, gutter, 32),
          children: [
            if (isCoach)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () => context.go(Routes.coachClients),
                  icon: const Icon(Icons.arrow_back, size: 18),
                  label: Text(l.clientBackToClients),
                  style: TextButton.styleFrom(
                    foregroundColor: AppTokens.textMuted,
                  ),
                ),
              ),
            const SizedBox(height: 8),
            ...switch (summary) {
              AsyncValue(:final value?) => [
                _Header(value),
                const SizedBox(height: 20),
                ProfileSection(
                  clientId: clientId,
                  canWrite: value.canWrite,
                  isCoach: isCoach,
                ),
                _HealthNotesSlot(clientId),
                _GoalsSlot(clientId),
              ],
              AsyncValue(:final error?) => [
                _LoadError(
                  error: error is ApiError
                      ? error
                      : const ApiError(code: 'UNKNOWN'),
                  onRetry: () =>
                      ref.invalidate(clientSummaryProvider(clientId)),
                ),
              ],
              _ => [
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 48),
                  child: Center(child: CircularProgressIndicator()),
                ),
              ],
            },
          ],
        );
      },
    );
  }
}

class _Header extends StatelessWidget {
  const _Header(this.summary);

  final ClientSummary summary;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 12,
      runSpacing: 4,
      children: [
        Text(
          '${summary.firstName} ${summary.lastName}',
          style: Theme.of(context).textTheme.headlineSmall
              ?.copyWith(fontWeight: FontWeight.w600),
        ),
        if (!summary.canWrite)
          DecoratedBox(
            decoration: BoxDecoration(
              color: AppTokens.surface3,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              child: Text(
                l.clientReadOnlyBadge,
                style: const TextStyle(
                  color: AppTokens.textMuted,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        Text(
          summary.email,
          style: const TextStyle(color: AppTokens.textSubtle),
        ),
      ],
    );
  }
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.error, required this.onRetry});

  final ApiError error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          errorMessage(l, error),
          style: const TextStyle(color: AppTokens.errorText),
        ),
        const SizedBox(height: 8),
        OutlinedButton(onPressed: onRetry, child: Text(l.retry)),
      ],
    );
  }
}

// Task 8 replaces the bodies of the two slots below.

class _HealthNotesSlot extends ConsumerWidget {
  const _HealthNotesSlot(this.clientId);

  final String clientId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return SectionCard.async<List<HealthNote>>(
      title: l.healthNotesSectionTitle,
      value: ref.watch(healthNotesProvider(clientId)),
      onRetry: () => ref.invalidate(healthNotesProvider(clientId)),
      data: (notes) => Text(l.healthNotesCount(notes.length)),
    );
  }
}

class _GoalsSlot extends ConsumerWidget {
  const _GoalsSlot(this.clientId);

  final String clientId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return SectionCard.async<List<Goal>>(
      title: l.goalsSectionTitle,
      value: ref.watch(goalsProvider(clientId)),
      onRetry: () => ref.invalidate(goalsProvider(clientId)),
      data: (goals) => Text(l.goalsCount(goals.length)),
    );
  }
}
