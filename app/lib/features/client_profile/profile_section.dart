import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:ana_fit_lab/core/theme/text_styles.dart';

import '../../core/api/generated/export.dart';
import '../../core/l10n/app_localizations.dart';
import 'client_profile_repository.dart';
import 'profile_form_dialog.dart';
import 'profile_labels.dart';
import 'section_card.dart';

/// The client's profile: values, plus Complete / Edit when [canWrite].
class ProfileSection extends ConsumerWidget {
  const ProfileSection({
    super.key,
    required this.clientId,
    required this.canWrite,
    required this.isCoach,
  });

  final String clientId;
  final bool canWrite;
  final bool isCoach;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final value = ref.watch(clientProfileProvider(clientId));

    // Reloads whether or not the dialog saved (a failed save may mean the
    // data changed), unless the page was left meanwhile.
    Future<void> open(ClientProfile? initial) async {
      await ProfileFormDialog.show(
        context,
        clientId: clientId,
        initial: initial,
        isCoach: isCoach,
      );
      if (context.mounted) ref.invalidate(clientProfileProvider(clientId));
    }

    final profile = value.value;
    return SectionCard.async<ClientProfile?>(
      title: l.profileSectionTitle,
      action: canWrite
          ? TextButton(
              onPressed: () => open(profile),
              child: Text(profile == null ? l.completeProfile : l.editProfile),
            )
          : null,
      value: value,
      onRetry: () => ref.invalidate(clientProfileProvider(clientId)),
      data: (profile) => profile == null
          ? Text(
              isCoach ? l.profileNotCompleted : l.profileNotCompletedOwn,
              style: Theme.of(context).textTheme.bodyMedium!.muted,
            )
          : _ProfileValues(profile, showFormula: isCoach),
    );
  }
}

class _ProfileValues extends StatelessWidget {
  const _ProfileValues(this.profile, {required this.showFormula});

  final ClientProfile profile;
  final bool showFormula;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final height = NumberFormat.decimalPattern(locale).format(profile.heightCm);
    final diet = profile.dietaryPreference;
    return Column(
      children: [
        _Row(
          l.profileBirthDate,
          DateFormat.yMMMd(locale).format(profile.birthDate),
        ),
        _Row(l.profileSex, sexLabel(l, profile.sex)),
        _Row(l.profileHeight, '$height cm'),
        _Row(
          l.profileActivityLevel,
          activityLevelLabel(l, profile.activityLevel),
        ),
        _Row(
          l.profileDiet,
          diet == null ? l.profileDietNone : dietLabel(l, diet),
        ),
        if (showFormula)
          _Row(l.profileBmrFormula, bmrFormulaLabel(l, profile.bmrFormula)),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 130,
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium!.subtle,
          ),
        ),
        Expanded(child: Text(value)),
      ],
    ),
  );
}
