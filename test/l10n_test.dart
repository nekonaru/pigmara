import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pigmara/core/l10n.dart';

void main() {
  test('every static LText literal has an Indonesian translation', () {
    final pattern = RegExp(r"LText\(\s*'((?:\\.|[^'\\$])*)'");
    final missing = <String>{};
    for (final entity in Directory('lib').listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.dart')) continue;
      final text = entity.readAsStringSync();
      for (final match in pattern.allMatches(text)) {
        final key = match.group(1)!;
        if (!indonesianStrings.containsKey(key)) missing.add(key);
      }
    }
    expect(missing, isEmpty, reason: 'no translation for: $missing');
  });

  test('the language switch changes tr()', () {
    setUiLanguage('en');
    expect(tr('Shop'), 'Shop');
    setUiLanguage('id');
    expect(tr('Shop'), 'Toko');
    expect(tr('not in the map'), 'not in the map');
    setUiLanguage('en');
  });

  test('pattern rules translate mixed labels', () {
    setUiLanguage('id');
    expect(tr('8 sailors'), '8 pelaut');
    expect(tr('Ends in 12h'), 'Berakhir dalam 12h');
    expect(tr('Add Column x2'), 'Tambah Kolom x2');
    expect(tr('120 coins'), '120 koin');
    setUiLanguage('en');
  });
}
