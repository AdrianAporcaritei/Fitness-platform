import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ana_fit_lab/core/theme/text_styles.dart';

import '../../core/api/generated/export.dart';
import '../../core/auth/auth_controller.dart';
import '../../core/errors/api_error.dart';
import '../../core/errors/error_messages.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/routing/router.dart';
import '../../core/ui/app_card.dart';
import '../../core/ui/status_badge.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/user_avatar.dart';
import '../messages/messages_repository.dart';
import '../nutrition/coach/client_meal_plans_card.dart';
import '../nutrition/targets/nutrition_target_card.dart';
import '../overview/overview_view.dart';
import '../progress/progress_card.dart';
import '../reviews/weekly_reviews_card.dart';
import '../tasks/tasks_card.dart';
import 'client_profile_repository.dart';
import 'goals_section.dart';
import 'health_notes_section.dart';
import 'profile_section.dart';

/// A client's profile, health notes and goals. Each section loads and fails
/// on its own; all four requests start together.
class ClientProfilePage extends ConsumerWidget {
  const ClientProfilePage({
    super.key,
    required this.clientId,
    this.header,
    this.footer,
  });

  final String clientId;

  /// Shown above everything else.
  final Widget? header;

  /// Shown below everything else.
  final Widget? footer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final summary = ref.watch(clientSummaryProvider(clientId));
    // Start the sections' requests now rather than after the summary arrives.
    ref.watch(clientProfileProvider(clientId));
    ref.watch(healthNotesProvider(clientId));
    ref.watch(goalsProvider(clientId));
    final auth = ref.watch(authControllerProvider);
    final isCoach =
        auth is SignedIn && auth.user.role == UserResponseRole.coach;
    // The conversation with this client (the current one comes first).
    final conversation = isCoach
        ? ref
              .watch(conversationsProvider)
              .value
              ?.where((c) => c.clientId == clientId)
              .firstOrNull
        : null;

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
            ?header,
            ...switch (summary) {
              AsyncValue(:final value?) => [
                // On the client's own page the Account card above already
                // shows the name and email.
                if (isCoach || !value.canWrite) ...[
                  _Header(
                    value,
                    showIdentity: isCoach,
                    onMessage: conversation == null
                        ? null
                        : () => context.go(
                            Routes.coachMessagesSelected(conversation.id),
                          ),
                  ),
                  const SizedBox(height: 20),
                ],
                if (isCoach) ...[
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          l.overviewTitle,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 12),
                        OverviewView(clientId: clientId, isCoach: true),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  WeeklyReviewsCard(
                    clientId: clientId,
                    isCoach: true,
                    canWrite: value.canWrite,
                  ),
                  TasksCard(clientId: clientId, isCoach: true),
                ],
                ProfileSection(
                  clientId: clientId,
                  canWrite: value.canWrite,
                  isCoach: isCoach,
                ),
                HealthNotesSection(
                  clientId: clientId,
                  canWrite: value.canWrite,
                ),
                GoalsSection(clientId: clientId, canWrite: value.canWrite),
                ProgressCard(
                  clientId: clientId,
                  canWrite: value.canWrite,
                  isOwn: !isCoach,
                ),
                NutritionTargetCard(
                  clientId: clientId,
                  isCoach: isCoach,
                  canWrite: value.canWrite,
                ),
                if (isCoach)
                  ClientMealPlansCard(
                    clientId: clientId,
                    canWrite: value.canWrite,
                  ),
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
            ?footer,
          ],
        );
      },
    );
  }
}

class _Header extends StatelessWidget {
  const _Header(this.summary, {required this.showIdentity, this.onMessage});

  final ClientSummary summary;

  /// The avatar, name and email: for the coach.
  final bool showIdentity;

  /// Opens the conversation with the client; no button when null.
  final VoidCallback? onMessage;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final name = '${summary.firstName} ${summary.lastName}';
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 12,
      runSpacing: 4,
      children: [
        if (showIdentity)
          // One child, so the avatar never wraps away from the name.
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              UserAvatar(name: name, avatar: summary.avatar, radius: 16),
              const SizedBox(width: 12),
              Flexible(
                child: Text(
                  name,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ),
            ],
          ),
        if (!summary.canWrite)
          StatusBadge(StatusKind.warning, l.clientReadOnlyBadge),
        if (showIdentity)
          Text(
            summary.email,
            style: Theme.of(context).textTheme.bodyMedium!.subtle,
          ),
        if (onMessage != null)
          OutlinedButton.icon(
            onPressed: onMessage,
            icon: const Icon(Icons.chat_bubble_outline, size: 18),
            label: Text(l.clientMessageButton),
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
          style: Theme.of(context).textTheme.bodyMedium!
              .copyWith(color: AppTokens.errorText),
        ),
        const SizedBox(height: 8),
        OutlinedButton(onPressed: onRetry, child: Text(l.retry)),
      ],
    );
  }
}
