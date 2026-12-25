import 'l10n/app_localizations.dart';

/// The built-in avatars, in the order of docs/design/avatars/avatars.json.
/// Each has an icon `assets/avatars/<key>.webp`.
const avatarKeys = <String>[
  'mini-barbell',
  'dumbbell-buddy',
  'angry-kettlebell',
  'barrel-lifter',
  'happy-plate',
  'cool-shaker',
  'big-biceps',
  'boxing-glove',
  'strong-heart',
  'speedy-sneaker',
  'sweat-drop',
  'full-battery',
  'coach-whistle',
  'stopwatch',
  'coach-clipboard',
  'champion-trophy',
  'gym-gorilla',
  'coach-bear',
  'pull-up-cat',
  'sleepy-sloth',
  'avocado-lifter',
  'power-egg',
  'buff-broccoli',
  'cheat-day-donut',
];

/// The icon of [key]; null without one or for a key this app version does not
/// know, such as one added by a later release.
String? avatarAsset(String? key) =>
    avatarKeys.contains(key) ? 'assets/avatars/$key.webp' : null;

/// The name of a built-in avatar, for screen readers. [key] is one of
/// [avatarKeys].
String avatarLabel(AppLocalizations l, String key) => switch (key) {
  'mini-barbell' => l.avatar_mini_barbell,
  'dumbbell-buddy' => l.avatar_dumbbell_buddy,
  'angry-kettlebell' => l.avatar_angry_kettlebell,
  'barrel-lifter' => l.avatar_barrel_lifter,
  'happy-plate' => l.avatar_happy_plate,
  'cool-shaker' => l.avatar_cool_shaker,
  'big-biceps' => l.avatar_big_biceps,
  'boxing-glove' => l.avatar_boxing_glove,
  'strong-heart' => l.avatar_strong_heart,
  'speedy-sneaker' => l.avatar_speedy_sneaker,
  'sweat-drop' => l.avatar_sweat_drop,
  'full-battery' => l.avatar_full_battery,
  'coach-whistle' => l.avatar_coach_whistle,
  'stopwatch' => l.avatar_stopwatch,
  'coach-clipboard' => l.avatar_coach_clipboard,
  'champion-trophy' => l.avatar_champion_trophy,
  'gym-gorilla' => l.avatar_gym_gorilla,
  'coach-bear' => l.avatar_coach_bear,
  'pull-up-cat' => l.avatar_pull_up_cat,
  'sleepy-sloth' => l.avatar_sleepy_sloth,
  'avocado-lifter' => l.avatar_avocado_lifter,
  'power-egg' => l.avatar_power_egg,
  'buff-broccoli' => l.avatar_buff_broccoli,
  'cheat-day-donut' => l.avatar_cheat_day_donut,
  _ => throw ArgumentError.value(key, 'key', 'unknown avatar'),
};
