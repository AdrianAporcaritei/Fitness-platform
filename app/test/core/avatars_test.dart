import 'dart:convert';
import 'dart:io';
import 'dart:ui';

import 'package:ana_fit_lab/core/avatars.dart';
import 'package:ana_fit_lab/core/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the keys match the files in assets/avatars', () {
    final files = [
      for (final f in Directory('assets/avatars').listSync())
        f.uri.pathSegments.last,
    ];
    expect(files, unorderedEquals([for (final k in avatarKeys) '$k.webp']));
    for (final key in avatarKeys) {
      expect(avatarAsset(key), 'assets/avatars/$key.webp');
    }
    expect(avatarAsset(null), isNull);
    expect(avatarAsset('not-shipped-yet'), isNull);
  });

  test('the keys follow the order of avatars.json', () {
    final json = File('../docs/design/avatars/avatars.json').readAsStringSync();
    expect(avatarKeys, [for (final a in jsonDecode(json) as List) a['id']]);
  });

  test('every key has an English and a Romanian label', () {
    for (final locale in const [Locale('en'), Locale('ro')]) {
      final l = lookupAppLocalizations(locale);
      final labels = [for (final k in avatarKeys) avatarLabel(l, k)];
      expect(labels, everyElement(isNotEmpty));
      expect(labels.toSet(), hasLength(avatarKeys.length));
    }
  });

  test('every key has the format the server accepts', () {
    final format = RegExp(r'^[a-z0-9_-]{1,40}$');
    for (final key in avatarKeys) {
      expect(format.hasMatch(key), isTrue, reason: key);
    }
  });
}
